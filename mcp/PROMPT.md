# DarkDex MCP — Universal AI Agent Installation Prompt

> **How to use:** Copy everything inside the prompt block below (or paste the raw URL of this file) into **any AI coding agent** — **Google Antigravity**, **Claude Code**, **Claude Desktop**, **Cursor**, **Windsurf**, **VS Code Copilot**, **Cline**, or **Codex**. The agent will install, configure, and verify the DarkDex MCP server automatically with zero npm dependencies.

---

```text
Install and configure the DarkDex Remastered MCP server on my machine so you can connect directly to my live Roblox game through DarkDex.

Repository: https://github.com/perfectusmim1/darkdex-remastered
Zero external npm dependencies required — only Node.js >= 18.

Follow these exact steps:

1. Verify Node.js >= 18 is installed (`node -v`). If missing or older than 18, tell me how to install Node.js 18+ and stop.

2. Choose a permanent installation directory:
   - Windows: `%USERPROFILE%\.darkdex-mcp`
   - macOS / Linux: `~/.darkdex-mcp`
   If that directory already exists and is a git repo, run `git pull --ff-only`.
   Otherwise, clone `https://github.com/perfectusmim1/darkdex-remastered.git` into that directory (`git clone --depth 1 https://github.com/perfectusmim1/darkdex-remastered.git <INSTALL_DIR>`).
   (If git is not installed, download `mcp/server.js`, `mcp/bridge.js`, `mcp/tools.js`, `mcp/install.js`, and `mcp/package.json` from the repo's `main` branch into `<INSTALL_DIR>/mcp/`.)

3. Verify the MCP server works by running:
   `node "<INSTALL_DIR>/mcp/install.js" --self-test`
   Confirm output prints `Self-test PASSED: darkdex-mcp v1.0.0 (40 tools)`.

4. Register the `"darkdex"` MCP server in my AI client configuration WITHOUT removing or overwriting any existing MCP servers:
   - First try running the auto-installer for my client (or all detected clients):
     `node "<INSTALL_DIR>/mcp/install.js"`
   - If my current AI client was not auto-detected, manually merge the `"darkdex"` entry into the appropriate config file using the absolute path to `<INSTALL_DIR>/mcp/server.js`:
     * Google Antigravity: `~/.gemini/config/mcp_config.json` (or legacy `~/.gemini/antigravity/mcp_config.json`) -> `mcpServers.darkdex`
     * Claude Desktop: `%APPDATA%\Claude\claude_desktop_config.json` (Win) or `~/Library/Application Support/Claude/claude_desktop_config.json` (macOS) -> `mcpServers.darkdex`
     * Claude Code CLI: run `claude mcp add darkdex -- node "<INSTALL_DIR>/mcp/server.js"` (or add to `~/.claude.json` -> `mcpServers.darkdex`)
     * Cursor: `~/.cursor/mcp.json` -> `mcpServers.darkdex`
     * Windsurf: `~/.codeium/windsurf/mcp_config.json` -> `mcpServers.darkdex`
     * VS Code: User `mcp.json` -> `servers.darkdex` (include `"type": "stdio"`)

   Standard JSON entry format:
   {
     "command": "node",
     "args": ["<ABSOLUTE_PATH_TO_INSTALL_DIR>/mcp/server.js"],
     "env": {
       "DARKDEX_MCP_PORT": "17420"
     }
   }

   IMPORTANT:
   - Use forward slashes or properly escaped backslashes in JSON paths.
   - Multiple AI sessions can safely run `server.js` at the same time; the server automatically shares port `17420` via its built-in localhost bridge proxy.

5. Report back concisely:
   - Exact config file(s) updated and the resolved path to `server.js`.
   - Self-test result (tool count).
   - Remind me to:
     1) Reload/restart my AI client (or reload MCP servers) so the `darkdex` tools appear.
     2) Execute DarkDex Remastered in Roblox:
        `loadstring(game:HttpGet("https://raw.githubusercontent.com/perfectusmim1/darkdex-remastered/main/darkdex.lua"))()`
     3) Open the top `Dex` pill -> Gear icon (`Settings`) -> `MCP Bridge` tab to choose my permission preset (`Read-Only`, `Developer`, `Full Access`, or `Custom`) and verify the green `Connected` status.
     4) Test the live link by asking the AI to run `ping` or `get_game_info`.
```

---

## Manual Quick Install (Optional)

If you already cloned the repo locally:

```bash
# Auto-detect and configure Antigravity / Claude / Cursor / Windsurf / VS Code
node mcp/install.js

# Or target a specific client and custom port/token:
node mcp/install.js --client antigravity --port 17420
node mcp/install.js --client claude-desktop,cursor --port 17420 --token my-secret
```

## Available MCP Permission Presets (Controlled Inside DarkDex Settings)

| Preset | Inspect | Decompile | Execute/Eval | Modify/TP | Remotes/Spy | UI Auto | Files/Save |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Read-Only** | ON | ON | OFF | OFF | OFF | OFF | OFF |
| **Developer** *(default)* | ON | ON | ON | ON | OFF | ON | OFF |
| **Full Access** | ON | ON | ON | ON | ON | ON | ON |
| **Custom** | Toggle any combination live inside DarkDex `Settings -> MCP Bridge` |

All permissions are enforced **inside the Roblox DarkDex client itself** — changing a preset or toggle takes effect immediately without restarting Roblox or your AI client.
