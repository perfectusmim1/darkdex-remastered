#!/usr/bin/env node
'use strict';

const { TOOLS } = require('./tools');
const { DarkDexBridge } = require('./bridge');

const SERVER_INFO = {
  name: 'darkdex-mcp',
  version: '1.0.0',
};

const bridge = new DarkDexBridge();
let stdoutFraming = 'ndjson'; // auto-switches to 'lsp' if client sends Content-Length headers

function writeMessage(obj) {
  const json = JSON.stringify(obj);
  if (stdoutFraming === 'lsp') {
    const len = Buffer.byteLength(json, 'utf8');
    process.stdout.write(`Content-Length: ${len}\r\n\r\n${json}`);
  } else {
    process.stdout.write(json + '\n');
  }
}

function sendResult(id, result) {
  writeMessage({ jsonrpc: '2.0', id, result });
}

function sendError(id, code, message, data) {
  const err = { code, message };
  if (data !== undefined) err.data = data;
  writeMessage({ jsonrpc: '2.0', id, error: err });
}

async function handleRequest(msg) {
  if (!msg || typeof msg !== 'object') return;
  const { id, method, params } = msg;

  // Notifications (no id)
  if (id === undefined || id === null) {
    return;
  }

  try {
    if (method === 'initialize') {
      const clientProto = (params && params.protocolVersion) || '2024-11-05';
      return sendResult(id, {
        protocolVersion: clientProto,
        capabilities: {
          tools: { listChanged: false },
        },
        serverInfo: SERVER_INFO,
        instructions:
          'DarkDex MCP connects directly to a live Roblox game running DarkDex Remastered. ' +
          'Start with ping or list_clients to verify the game connection and check the user\'s active permission preset ' +
          '(Read-Only, Developer, Full Access, or Custom — configured in DarkDex Settings -> MCP Bridge).',
      });
    }

    if (method === 'ping') {
      return sendResult(id, {});
    }

    if (method === 'tools/list') {
      return sendResult(id, { tools: TOOLS });
    }

    if (method === 'resources/list') {
      return sendResult(id, { resources: [] });
    }

    if (method === 'prompts/list') {
      return sendResult(id, { prompts: [] });
    }

    if (method === 'tools/call') {
      const toolName = params && params.name;
      const toolArgs = (params && params.arguments) || {};
      if (!toolName) {
        return sendError(id, -32602, 'Missing tool name');
      }
      try {
        const result = await bridge.invoke(toolName, toolArgs);
        return sendResult(id, {
          content: [
            {
              type: 'text',
              text: typeof result === 'string' ? result : JSON.stringify(result, null, 2),
            },
          ],
        });
      } catch (toolErr) {
        return sendResult(id, {
          isError: true,
          content: [
            {
              type: 'text',
              text: toolErr && toolErr.message ? toolErr.message : String(toolErr),
            },
          ],
        });
      }
    }

    return sendError(id, -32601, `Method not found: ${method}`);
  } catch (err) {
    return sendError(id, -32603, err && err.message ? err.message : String(err));
  }
}

// Dual stdio parser: supports both NDJSON (MCP 2024-11-05+) and Content-Length framing
let inputBuf = Buffer.alloc(0);

function pumpInput() {
  while (inputBuf.length > 0) {
    // Trim leading whitespace/newlines
    let start = 0;
    while (start < inputBuf.length && (inputBuf[start] === 0x0d || inputBuf[start] === 0x0a || inputBuf[start] === 0x20 || inputBuf[start] === 0x09)) {
      start++;
    }
    if (start > 0) {
      inputBuf = inputBuf.subarray(start);
      if (inputBuf.length === 0) return;
    }

    // Check if Content-Length framed
    const headPreview = inputBuf.subarray(0, Math.min(32, inputBuf.length)).toString('ascii');
    if (/^Content-Length:/i.test(headPreview)) {
      const sepIdx = inputBuf.indexOf('\r\n\r\n');
      if (sepIdx === -1) return;
      const headers = inputBuf.subarray(0, sepIdx).toString('ascii');
      const m = headers.match(/Content-Length:\s*(\d+)/i);
      if (!m) {
        inputBuf = inputBuf.subarray(sepIdx + 4);
        continue;
      }
      const bodyLen = parseInt(m[1], 10);
      const totalLen = sepIdx + 4 + bodyLen;
      if (inputBuf.length < totalLen) return;
      stdoutFraming = 'lsp';
      const bodyStr = inputBuf.subarray(sepIdx + 4, totalLen).toString('utf8');
      inputBuf = inputBuf.subarray(totalLen);
      try {
        const parsed = JSON.parse(bodyStr);
        handleRequest(parsed);
      } catch (e) {
        process.stderr.write(`[darkdex-mcp] JSON parse error: ${e.message}\n`);
      }
      continue;
    }

    // Otherwise NDJSON (newline-delimited)
    const nlIdx = inputBuf.indexOf(0x0a);
    if (nlIdx === -1) return;
    const line = inputBuf.subarray(0, nlIdx).toString('utf8').trim();
    inputBuf = inputBuf.subarray(nlIdx + 1);
    if (!line) continue;
    try {
      const parsed = JSON.parse(line);
      handleRequest(parsed);
    } catch (e) {
      process.stderr.write(`[darkdex-mcp] JSON parse error: ${e.message}\n`);
    }
  }
}

async function main() {
  const status = await bridge.start();
  process.stderr.write(`[darkdex-mcp] started (${status.mode}) on ${bridge.host}:${bridge.port}\n`);

  process.stdin.on('data', (chunk) => {
    inputBuf = Buffer.concat([inputBuf, chunk]);
    pumpInput();
  });

  const shutdown = () => {
    bridge.stop();
    process.exit(0);
  };

  process.stdin.on('end', shutdown);
  process.on('SIGINT', shutdown);
  process.on('SIGTERM', shutdown);
}

main();
