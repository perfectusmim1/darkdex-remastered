#!/usr/bin/env node
'use strict';

const fs = require('fs');
const path = require('path');
const os = require('os');
const { spawn } = require('child_process');

const SERVER_PATH = path.resolve(__dirname, 'server.js');
const HOME = os.homedir();
const PLATFORM = process.platform;

function parseArgs(argv) {
  const opts = { client: 'auto', port: '17420', token: '', selfTest: false, dryRun: false };
  for (let i = 0; i < argv.length; i++) {
    const a = argv[i];
    if (a === '--client' && argv[i + 1]) opts.client = argv[++i];
    else if (a === '--port' && argv[i + 1]) opts.port = argv[++i];
    else if (a === '--token' && argv[i + 1]) opts.token = argv[++i];
    else if (a === '--self-test') opts.selfTest = true;
    else if (a === '--dry-run') opts.dryRun = true;
  }
  return opts;
}

function getClientTargets() {
  const appData = process.env.APPDATA || path.join(HOME, 'AppData', 'Roaming');
  const macSupport = path.join(HOME, 'Library', 'Application Support');
  const xdgConfig = process.env.XDG_CONFIG_HOME || path.join(HOME, '.config');

  return [
    {
      id: 'antigravity',
      name: 'Google Antigravity',
      configPath: path.join(HOME, '.gemini', 'config', 'mcp_config.json'),
      rootKey: 'mcpServers',
      detectDir: path.join(HOME, '.gemini', 'config'),
    },
    {
      id: 'antigravity',
      name: 'Google Antigravity (Legacy)',
      configPath: path.join(HOME, '.gemini', 'antigravity', 'mcp_config.json'),
      rootKey: 'mcpServers',
      detectDir: path.join(HOME, '.gemini', 'antigravity'),
    },
    {
      id: 'claude-desktop',
      name: 'Claude Desktop',
      configPath:
        PLATFORM === 'win32'
          ? path.join(appData, 'Claude', 'claude_desktop_config.json')
          : PLATFORM === 'darwin'
          ? path.join(macSupport, 'Claude', 'claude_desktop_config.json')
          : path.join(xdgConfig, 'Claude', 'claude_desktop_config.json'),
      rootKey: 'mcpServers',
      detectDir:
        PLATFORM === 'win32'
          ? path.join(appData, 'Claude')
          : PLATFORM === 'darwin'
          ? path.join(macSupport, 'Claude')
          : path.join(xdgConfig, 'Claude'),
    },
    {
      id: 'claude-code',
      name: 'Claude Code CLI',
      configPath: path.join(HOME, '.claude.json'),
      rootKey: 'mcpServers',
      detectDir: path.join(HOME, '.claude'),
    },
    {
      id: 'cursor',
      name: 'Cursor',
      configPath: path.join(HOME, '.cursor', 'mcp.json'),
      rootKey: 'mcpServers',
      detectDir: path.join(HOME, '.cursor'),
    },
    {
      id: 'windsurf',
      name: 'Windsurf',
      configPath: path.join(HOME, '.codeium', 'windsurf', 'mcp_config.json'),
      rootKey: 'mcpServers',
      detectDir: path.join(HOME, '.codeium', 'windsurf'),
    },
    {
      id: 'vscode',
      name: 'VS Code (User MCP)',
      configPath:
        PLATFORM === 'win32'
          ? path.join(appData, 'Code', 'User', 'mcp.json')
          : PLATFORM === 'darwin'
          ? path.join(macSupport, 'Code', 'User', 'mcp.json')
          : path.join(xdgConfig, 'Code', 'User', 'mcp.json'),
      rootKey: 'servers',
      detectDir:
        PLATFORM === 'win32'
          ? path.join(appData, 'Code', 'User')
          : PLATFORM === 'darwin'
          ? path.join(macSupport, 'Code', 'User')
          : path.join(xdgConfig, 'Code', 'User'),
    },
  ];
}

function buildServerEntry(opts, rootKey) {
  const env = { DARKDEX_MCP_PORT: String(opts.port) };
  if (opts.token) env.DARKDEX_MCP_TOKEN = opts.token;
  const entry = {
    command: 'node',
    args: [SERVER_PATH],
    env,
  };
  if (rootKey === 'servers') {
    entry.type = 'stdio';
  }
  return entry;
}

function upsertConfig(target, opts) {
  let data = {};
  if (fs.existsSync(target.configPath)) {
    const raw = fs.readFileSync(target.configPath, 'utf8').trim();
    if (raw) {
      data = JSON.parse(raw);
    }
  }
  if (!data[target.rootKey] || typeof data[target.rootKey] !== 'object') {
    data[target.rootKey] = {};
  }
  data[target.rootKey].darkdex = buildServerEntry(opts, target.rootKey);

  if (!opts.dryRun) {
    fs.mkdirSync(path.dirname(target.configPath), { recursive: true });
    fs.writeFileSync(target.configPath, JSON.stringify(data, null, 2) + '\n', 'utf8');
  }
}

function runSelfTest() {
  return new Promise((resolve, reject) => {
    const testPort = String(18420 + Math.floor(Math.random() * 500));
    const child = spawn(process.execPath, [SERVER_PATH], {
      env: { ...process.env, DARKDEX_MCP_PORT: testPort },
      stdio: ['pipe', 'pipe', 'pipe'],
    });

    let stdout = '';
    const responses = [];
    const timer = setTimeout(() => {
      child.kill();
      reject(new Error('MCP self-test timed out'));
    }, 6000);

    child.stdout.on('data', (chunk) => {
      stdout += chunk.toString('utf8');
      const lines = stdout.split('\n');
      stdout = lines.pop();
      for (const line of lines) {
        if (!line.trim()) continue;
        try { responses.push(JSON.parse(line)); } catch (_) {}
      }
      if (responses.length >= 2) {
        clearTimeout(timer);
        child.kill();
        const initRes = responses.find((r) => r.id === 1);
        const listRes = responses.find((r) => r.id === 2);
        const toolCount = listRes && listRes.result && Array.isArray(listRes.result.tools)
          ? listRes.result.tools.length
          : 0;
        if (initRes && initRes.result && toolCount >= 30) {
          resolve({ serverInfo: initRes.result.serverInfo, toolCount });
        } else {
          reject(new Error('Unexpected MCP handshake response'));
        }
      }
    });

    child.on('error', (err) => {
      clearTimeout(timer);
      reject(err);
    });

    child.stdin.write(
      JSON.stringify({
        jsonrpc: '2.0',
        id: 1,
        method: 'initialize',
        params: { protocolVersion: '2024-11-05', capabilities: {}, clientInfo: { name: 'self-test', version: '1.0' } },
      }) + '\n'
    );
    child.stdin.write(JSON.stringify({ jsonrpc: '2.0', id: 2, method: 'tools/list', params: {} }) + '\n');
  });
}

async function main() {
  const opts = parseArgs(process.argv.slice(2));
  const major = Number(process.versions.node.split('.')[0]);
  if (major < 18) {
    console.error(`[darkdex-mcp] Node.js >= 18 is required (found ${process.versions.node}).`);
    process.exit(1);
  }

  console.log(`[darkdex-mcp] Running stdio MCP protocol self-test...`);
  const testResult = await runSelfTest();
  console.log(`[darkdex-mcp] Self-test PASSED: ${testResult.serverInfo.name} v${testResult.serverInfo.version} (${testResult.toolCount} tools)`);

  if (opts.selfTest) {
    process.exit(0);
  }

  const allTargets = getClientTargets();
  let selected = [];

  if (opts.client === 'auto') {
    selected = allTargets.filter((t) => fs.existsSync(t.configPath) || fs.existsSync(t.detectDir));
  } else if (opts.client === 'all') {
    selected = allTargets;
  } else {
    const wanted = opts.client.split(',').map((s) => s.trim().toLowerCase());
    selected = allTargets.filter((t) => wanted.includes(t.id));
  }

  if (selected.length === 0) {
    console.log('[darkdex-mcp] No supported AI clients auto-detected. Add this entry manually to your MCP config:');
    console.log(JSON.stringify({ mcpServers: { darkdex: buildServerEntry(opts, 'mcpServers') } }, null, 2));
    process.exit(0);
  }

  for (const t of selected) {
    try {
      upsertConfig(t, opts);
      console.log(`[darkdex-mcp] ${opts.dryRun ? '(dry-run) ' : ''}Configured ${t.name} -> ${t.configPath}`);
    } catch (err) {
      console.error(`[darkdex-mcp] Failed to configure ${t.name}: ${err.message}`);
    }
  }

  console.log(`\n[darkdex-mcp] Done! Restart your AI client, run DarkDex in Roblox, and configure permissions in Settings -> MCP Bridge.`);
  process.exit(0);
}

main().catch((err) => {
  console.error(`[darkdex-mcp] Error: ${err.message}`);
  process.exit(1);
});
