'use strict';

const http = require('http');
const crypto = require('crypto');

const WS_MAGIC = '258EAFA5-E914-47DA-95CA-C5AB0DC85B11';

// Minimal, RFC 6455 compliant zero-dependency WebSocket connection wrapper
class WsConnection {
  constructor(socket, onMessage, onClose) {
    this.socket = socket;
    this.onMessage = onMessage;
    this.onClose = onClose;
    this.buffer = Buffer.alloc(0);
    this.closed = false;
    this.fragments = [];
    this.fragOpcode = null;

    socket.on('data', (chunk) => this._onData(chunk));
    socket.on('close', () => this._handleClose());
    socket.on('error', () => this._handleClose());
  }

  _handleClose() {
    if (this.closed) return;
    this.closed = true;
    try { this.socket.destroy(); } catch (_) {}
    if (this.onClose) this.onClose();
  }

  _sendFrame(opcode, payloadBuf) {
    if (this.closed || this.socket.destroyed) return false;
    const payload = Buffer.isBuffer(payloadBuf) ? payloadBuf : Buffer.from(String(payloadBuf), 'utf8');
    const len = payload.length;
    let header;
    if (len < 126) {
      header = Buffer.alloc(2);
      header[0] = 0x80 | opcode;
      header[1] = len;
    } else if (len < 65536) {
      header = Buffer.alloc(4);
      header[0] = 0x80 | opcode;
      header[1] = 126;
      header.writeUInt16BE(len, 2);
    } else {
      header = Buffer.alloc(10);
      header[0] = 0x80 | opcode;
      header[1] = 127;
      header.writeBigUInt64BE(BigInt(len), 2);
    }
    try {
      this.socket.write(Buffer.concat([header, payload]));
      return true;
    } catch (_) {
      this._handleClose();
      return false;
    }
  }

  sendText(text) {
    return this._sendFrame(0x1, Buffer.from(String(text), 'utf8'));
  }

  sendJson(obj) {
    return this.sendText(JSON.stringify(obj));
  }

  sendPong(payload) {
    return this._sendFrame(0xA, payload || Buffer.alloc(0));
  }

  close() {
    if (this.closed) return;
    this._sendFrame(0x8, Buffer.alloc(0));
    this._handleClose();
  }

  _onData(chunk) {
    this.buffer = Buffer.concat([this.buffer, chunk]);
    while (this.buffer.length >= 2) {
      const b0 = this.buffer[0];
      const b1 = this.buffer[1];
      const fin = (b0 & 0x80) !== 0;
      const opcode = b0 & 0x0F;
      const masked = (b1 & 0x80) !== 0;
      let payloadLen = b1 & 0x7F;
      let offset = 2;

      if (payloadLen === 126) {
        if (this.buffer.length < 4) return;
        payloadLen = this.buffer.readUInt16BE(2);
        offset = 4;
      } else if (payloadLen === 127) {
        if (this.buffer.length < 10) return;
        payloadLen = Number(this.buffer.readBigUInt64BE(2));
        offset = 10;
      }

      const maskBytes = masked ? 4 : 0;
      const frameLen = offset + maskBytes + payloadLen;
      if (this.buffer.length < frameLen) return;

      let payload = this.buffer.subarray(offset + maskBytes, frameLen);
      if (masked) {
        const mask = this.buffer.subarray(offset, offset + 4);
        const unmasked = Buffer.allocUnsafe(payloadLen);
        for (let i = 0; i < payloadLen; i++) {
          unmasked[i] = payload[i] ^ mask[i & 3];
        }
        payload = unmasked;
      } else {
        payload = Buffer.from(payload);
      }

      this.buffer = this.buffer.subarray(frameLen);

      if (opcode === 0x8) {
        this._handleClose();
        return;
      } else if (opcode === 0x9) {
        this.sendPong(payload);
      } else if (opcode === 0xA) {
        // Pong received
      } else if (opcode === 0x0) {
        this.fragments.push(payload);
        if (fin && this.fragOpcode === 0x1) {
          const full = Buffer.concat(this.fragments).toString('utf8');
          this.fragments = [];
          this.fragOpcode = null;
          if (this.onMessage) this.onMessage(full);
        }
      } else if (opcode === 0x1 || opcode === 0x2) {
        if (fin) {
          if (opcode === 0x1 && this.onMessage) {
            this.onMessage(payload.toString('utf8'));
          }
        } else {
          this.fragOpcode = opcode;
          this.fragments = [payload];
        }
      }
    }
  }
}

// Local DarkDex Bridge Host + Automatic Sibling Proxy
class DarkDexBridge {
  constructor(opts = {}) {
    this.host = opts.host || process.env.DARKDEX_MCP_HOST || '127.0.0.1';
    this.port = Number(opts.port || process.env.DARKDEX_MCP_PORT || 17420);
    this.token = opts.token !== undefined ? opts.token : (process.env.DARKDEX_MCP_TOKEN || '');
    this.mode = 'init'; // 'host' | 'proxy'
    this.server = null;

    // Host state
    this.clients = new Map(); // clientId -> { id, transport, ws, meta, lastSeen, queue, pollRes }
    this.activeClientId = null;
    this.pending = new Map(); // callId -> { resolve, reject, timer }
    this.callSeq = 0;
    this.gcTimer = null;
  }

  async start() {
    return new Promise((resolve) => {
      const server = http.createServer((req, res) => this._handleHttp(req, res));
      server.on('upgrade', (req, socket) => this._handleUpgrade(req, socket));

      server.on('error', (err) => {
        if (err && err.code === 'EADDRINUSE') {
          this.mode = 'proxy';
          resolve({ mode: 'proxy', host: this.host, port: this.port });
        } else {
          this.mode = 'error';
          resolve({ mode: 'error', error: err.message });
        }
      });

      server.listen(this.port, this.host, () => {
        this.server = server;
        this.mode = 'host';
        this.gcTimer = setInterval(() => this._pruneStaleClients(), 5000);
        if (this.gcTimer.unref) this.gcTimer.unref();
        resolve({ mode: 'host', host: this.host, port: this.port });
      });
    });
  }

  stop() {
    if (this.gcTimer) clearInterval(this.gcTimer);
    for (const c of this.clients.values()) {
      if (c.ws) c.ws.close();
      if (c.pollRes && !c.pollRes.writableEnded) {
        try { c.pollRes.writeHead(204); c.pollRes.end(); } catch (_) {}
      }
    }
    this.clients.clear();
    for (const p of this.pending.values()) {
      clearTimeout(p.timer);
      p.reject(new Error('Bridge shutting down'));
    }
    this.pending.clear();
    if (this.server) {
      try { this.server.close(); } catch (_) {}
      this.server = null;
    }
  }

  _pruneStaleClients() {
    const now = Date.now();
    for (const [id, c] of this.clients.entries()) {
      const ttl = c.transport === 'ws' ? 30000 : 28000;
      if (now - c.lastSeen > ttl) {
        if (c.ws) c.ws.close();
        this.clients.delete(id);
        if (this.activeClientId === id) {
          this.activeClientId = this.clients.size > 0 ? this.clients.keys().next().value : null;
        }
      }
    }
  }

  _handleUpgrade(req, socket) {
    const urlPath = (req.url || '/').split('?')[0];
    if (urlPath !== '/dex') {
      socket.write('HTTP/1.1 404 Not Found\r\n\r\n');
      socket.destroy();
      return;
    }
    const key = req.headers['sec-websocket-key'];
    if (!key) {
      socket.write('HTTP/1.1 400 Bad Request\r\n\r\n');
      socket.destroy();
      return;
    }
    const accept = crypto.createHash('sha1').update(key + WS_MAGIC).digest('base64');
    socket.write(
      'HTTP/1.1 101 Switching Protocols\r\n' +
      'Upgrade: websocket\r\n' +
      'Connection: Upgrade\r\n' +
      `Sec-WebSocket-Accept: ${accept}\r\n\r\n`
    );

    let boundClientId = null;
    const ws = new WsConnection(
      socket,
      (raw) => {
        let msg;
        try { msg = JSON.parse(raw); } catch (_) { return; }
        if (!msg || typeof msg !== 'object') return;

        if (msg.type === 'hello' || msg.type === 'heartbeat' || msg.type === 'pong') {
          if (this.token && msg.type === 'hello' && msg.token !== this.token) {
            ws.close();
            return;
          }
          const meta = msg.meta || {};
          const cid = meta.clientId || boundClientId || `ws-${Date.now()}-${Math.floor(Math.random() * 1000)}`;
          boundClientId = cid;
          const existing = this.clients.get(cid);
          if (existing && existing.ws && existing.ws !== ws) {
            existing.ws.close();
          }
          this.clients.set(cid, {
            id: cid,
            transport: 'ws',
            ws,
            meta,
            lastSeen: Date.now(),
            queue: [],
            pollRes: null,
          });
          if (!this.activeClientId || !this.clients.has(this.activeClientId)) {
            this.activeClientId = cid;
          }
        } else if (msg.type === 'reply') {
          if (boundClientId && this.clients.has(boundClientId)) {
            this.clients.get(boundClientId).lastSeen = Date.now();
          }
          this._resolvePending(msg);
        }
      },
      () => {
        if (boundClientId) {
          const cur = this.clients.get(boundClientId);
          if (cur && cur.ws === ws) {
            this.clients.delete(boundClientId);
            if (this.activeClientId === boundClientId) {
              this.activeClientId = this.clients.size > 0 ? this.clients.keys().next().value : null;
            }
          }
        }
      }
    );
  }

  _readBody(req) {
    return new Promise((resolve) => {
      const chunks = [];
      let size = 0;
      req.on('data', (c) => {
        size += c.length;
        if (size <= 4 * 1024 * 1024) chunks.push(c);
      });
      req.on('end', () => resolve(Buffer.concat(chunks).toString('utf8')));
      req.on('error', () => resolve(''));
    });
  }

  _sendJson(res, status, data) {
    if (res.writableEnded) return;
    const body = JSON.stringify(data);
    res.writeHead(status, {
      'Content-Type': 'application/json',
      'Content-Length': Buffer.byteLength(body),
    });
    res.end(body);
  }

  async _handleHttp(req, res) {
    const parsedUrl = new URL(req.url || '/', `http://${this.host}:${this.port}`);
    const pathname = parsedUrl.pathname;

    if (req.method === 'GET' && pathname === '/bridge-health') {
      return this._sendJson(res, 200, {
        ok: true,
        bridge: 'darkdex-mcp',
        clients: this.getClientsSummary(),
        activeClientId: this.activeClientId,
      });
    }

    // Sibling MCP stdio process forwarding a tool call to the active bridge host
    if (req.method === 'POST' && pathname === '/bridge-rpc') {
      const raw = await this._readBody(req);
      let payload;
      try { payload = JSON.parse(raw); } catch (_) {
        return this._sendJson(res, 400, { ok: false, error: 'Invalid JSON' });
      }
      try {
        const result = await this.invokeLocal(payload.tool, payload.args || {});
        return this._sendJson(res, 200, { ok: true, result });
      } catch (err) {
        return this._sendJson(res, 200, { ok: false, error: err.message || String(err) });
      }
    }

    // HTTP Long-Poll Fallback for Roblox executors without WebSocket
    if (req.method === 'POST' && pathname === '/register') {
      const raw = await this._readBody(req);
      let payload;
      try { payload = JSON.parse(raw); } catch (_) {
        return this._sendJson(res, 400, { ok: false, error: 'Invalid JSON' });
      }
      if (this.token && payload.token !== this.token) {
        return this._sendJson(res, 403, { ok: false, error: 'Invalid token' });
      }
      const meta = payload.meta || {};
      const cid = meta.clientId || `http-${Date.now()}`;
      const existing = this.clients.get(cid);
      this.clients.set(cid, {
        id: cid,
        transport: 'http',
        ws: null,
        meta,
        lastSeen: Date.now(),
        queue: existing ? existing.queue : [],
        pollRes: existing ? existing.pollRes : null,
      });
      if (!this.activeClientId || !this.clients.has(this.activeClientId)) {
        this.activeClientId = cid;
      }
      return this._sendJson(res, 200, { ok: true, clientId: cid });
    }

    if (req.method === 'GET' && pathname === '/poll') {
      const cid = parsedUrl.searchParams.get('clientId');
      const client = cid && this.clients.get(cid);
      if (!client) {
        return this._sendJson(res, 404, { ok: false, error: 'Unknown clientId' });
      }
      client.lastSeen = Date.now();
      if (client.queue.length > 0) {
        const nextMsg = client.queue.shift();
        return this._sendJson(res, 200, nextMsg);
      }
      // Hold long-poll open up to 18 seconds
      if (client.pollRes && !client.pollRes.writableEnded) {
        try { client.pollRes.writeHead(204); client.pollRes.end(); } catch (_) {}
      }
      client.pollRes = res;
      const timer = setTimeout(() => {
        if (client.pollRes === res) {
          client.pollRes = null;
          if (!res.writableEnded) {
            res.writeHead(204);
            res.end();
          }
        }
      }, 18000);
      req.on('close', () => {
        clearTimeout(timer);
        if (client.pollRes === res) client.pollRes = null;
      });
      return;
    }

    if (req.method === 'POST' && pathname === '/reply') {
      const raw = await this._readBody(req);
      let msg;
      try { msg = JSON.parse(raw); } catch (_) {
        return this._sendJson(res, 400, { ok: false, error: 'Invalid JSON' });
      }
      if (msg.clientId && this.clients.has(msg.clientId)) {
        this.clients.get(msg.clientId).lastSeen = Date.now();
      }
      this._resolvePending(msg);
      return this._sendJson(res, 200, { ok: true });
    }

    res.writeHead(404);
    res.end('Not Found');
  }

  _resolvePending(msg) {
    const id = msg && msg.id;
    const entry = id && this.pending.get(id);
    if (!entry) return;
    this.pending.delete(id);
    clearTimeout(entry.timer);
    if (msg.ok) {
      entry.resolve(msg.result);
    } else {
      entry.reject(new Error(msg.error || 'DarkDex client returned an error'));
    }
  }

  getClientsSummary() {
    this._pruneStaleClients();
    const list = [];
    for (const c of this.clients.values()) {
      list.push({
        clientId: c.id,
        active: c.id === this.activeClientId,
        transport: c.transport,
        lastSeenMsAgo: Date.now() - c.lastSeen,
        ...c.meta,
      });
    }
    return list;
  }

  // Forward call when running in sibling proxy mode
  _proxyRequest(tool, args) {
    return new Promise((resolve, reject) => {
      const body = JSON.stringify({ tool, args });
      const req = http.request(
        {
          hostname: this.host,
          port: this.port,
          path: '/bridge-rpc',
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            'Content-Length': Buffer.byteLength(body),
          },
          timeout: 35000,
        },
        (res) => {
          const chunks = [];
          res.on('data', (c) => chunks.push(c));
          res.on('end', () => {
            try {
              const parsed = JSON.parse(Buffer.concat(chunks).toString('utf8'));
              if (parsed.ok) resolve(parsed.result);
              else reject(new Error(parsed.error || 'Bridge proxy error'));
            } catch (err) {
              reject(err);
            }
          });
        }
      );
      req.on('error', async () => {
        // Host disappeared! Attempt to self-promote to host
        const started = await this.start();
        if (started.mode === 'host') {
          this.invokeLocal(tool, args).then(resolve, reject);
        } else {
          reject(new Error('DarkDex MCP Bridge host unreachable.'));
        }
      });
      req.on('timeout', () => {
        req.destroy();
        reject(new Error('Timed out communicating with DarkDex MCP Bridge host.'));
      });
      req.write(body);
      req.end();
    });
  }

  async invoke(tool, args = {}) {
    if (this.mode === 'proxy') {
      return this._proxyRequest(tool, args);
    }
    return this.invokeLocal(tool, args);
  }

  async invokeLocal(tool, args = {}) {
    this._pruneStaleClients();

    if (tool === 'list_clients') {
      return {
        bridgeMode: this.mode,
        endpoint: `${this.host}:${this.port}`,
        activeClientId: this.activeClientId,
        count: this.clients.size,
        clients: this.getClientsSummary(),
      };
    }

    if (tool === 'set_active_client') {
      const cid = args.clientId;
      if (!cid || !this.clients.has(cid)) {
        throw new Error(`Client not found: ${cid}. Call list_clients to see connected clients.`);
      }
      this.activeClientId = cid;
      return { ok: true, activeClientId: cid, client: this.clients.get(cid).meta };
    }

    if (tool === 'ping') {
      const clients = this.getClientsSummary();
      if (clients.length === 0) {
        return {
          bridge: 'online',
          endpoint: `${this.host}:${this.port}`,
          connectedClients: 0,
          hint: 'No Roblox client connected yet. Execute DarkDex Remastered in Roblox and ensure Settings -> MCP Bridge -> Enable Local MCP Bridge is ON.',
        };
      }
      const t0 = Date.now();
      const meta = await this._dispatchToClient('ping', {}, 8000);
      return {
        bridge: 'online',
        endpoint: `${this.host}:${this.port}`,
        connectedClients: clients.length,
        activeClientId: this.activeClientId,
        latencyMs: Date.now() - t0,
        client: meta,
      };
    }

    const timeoutMs =
      tool === 'remote_spy' ? Math.max(20000, ((Number(args.duration) || 4) + 6) * 1000) :
      tool === 'profile_frames' ? Math.max(12000, (Number(args.durationMs) || 1000) + 5000) :
      tool === 'script_grep' ? 45000 :
      25000;

    return this._dispatchToClient(tool, args, timeoutMs);
  }

  _dispatchToClient(tool, args, timeoutMs) {
    const client = this.activeClientId ? this.clients.get(this.activeClientId) : null;
    if (!client) {
      return Promise.reject(
        new Error(
          `No Roblox DarkDex client is connected to ${this.host}:${this.port}. ` +
          `Execute darkdex.lua in Roblox and make sure Settings -> MCP Bridge is enabled.`
        )
      );
    }

    const callId = `c-${++this.callSeq}-${Date.now()}`;
    const msg = {
      type: 'call',
      id: callId,
      tool,
      args,
      token: this.token || '',
    };

    return new Promise((resolve, reject) => {
      const timer = setTimeout(() => {
        this.pending.delete(callId);
        reject(new Error(`DarkDex tool '${tool}' timed out after ${Math.round(timeoutMs / 1000)}s.`));
      }, timeoutMs);

      this.pending.set(callId, { resolve, reject, timer });

      if (client.transport === 'ws' && client.ws && !client.ws.closed) {
        const sent = client.ws.sendJson(msg);
        if (!sent) {
          this.pending.delete(callId);
          clearTimeout(timer);
          reject(new Error('Failed to send command over WebSocket to Roblox client.'));
        }
      } else if (client.transport === 'http') {
        if (client.pollRes && !client.pollRes.writableEnded) {
          const pollRes = client.pollRes;
          client.pollRes = null;
          this._sendJson(pollRes, 200, msg);
        } else {
          client.queue.push(msg);
        }
      } else {
        this.pending.delete(callId);
        clearTimeout(timer);
        reject(new Error('Active client transport is unavailable.'));
      }
    });
  }
}

module.exports = { DarkDexBridge };
