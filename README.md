# DarkDex Remastered

Handcrafted **Obsidian Foundry** UI remaster, modular build system, performance optimizations, Wave compatibility fix, live dual-theme switcher (**Classic Dark Blue** & **Obsidian Purple**), and a zero-dependency **Model Context Protocol (MCP)** server for connecting **Antigravity, Claude, Cursor, Windsurf, and VS Code** directly to your live Roblox client.

## Quick Run (Roblox)

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/perfectusmim1/darkdex-remastered/main/darkdex.lua"))()
```

> **Want the pre-remaster classic UI?** Check out the preserved release tag [`v2.1-classic-ui`](https://github.com/perfectusmim1/darkdex-remastered/tree/v2.1-classic-ui):
> ```lua
> loadstring(game:HttpGet("https://raw.githubusercontent.com/perfectusmim1/darkdex-remastered/v2.1-classic-ui/darkdex.lua"))()
> ```

---

## DarkDex MCP Server (40 Live Roblox Tools)

Connect any MCP-compatible AI agent (**Google Antigravity**, **Claude Desktop**, **Claude Code**, **Cursor**, **Windsurf**, **VS Code**) to your live Roblox session with real-time DataModel inspection, Reflection property dumps, script decompilation/grep, Luau eval/execute, Remote Spy, UI automation, and in-game permission presets.

### 1-Step AI Agent Setup
Give **[`mcp/PROMPT.md`](./mcp/PROMPT.md)** to your AI agent (or paste its raw URL) — it installs and configures everything automatically with **zero npm dependencies** (only Node.js >= 18).

### Features
- **Dual Transport:** Native localhost WebSocket (`ws://127.0.0.1:17420/dex`) with automatic HTTP long-poll fallback (`request` / `http_request`) for executors without WebSocket.
- **Multi-Session Bridge Proxy:** Open multiple AI chats/IDEs simultaneously without `EADDRINUSE` conflicts — secondary MCP processes automatically proxy through the active local host.
- **Multi-Client Support:** `list_clients` & `set_active_client` when multiple Roblox windows are open.
- **In-Game Permission Presets (`Settings -> MCP Bridge`):** Switch live between **Read-Only**, **Developer**, **Full Access**, or **Custom** granular permissions enforced right inside Roblox.
- **40 Tools:** `ping`, `list_clients`, `set_active_client`, `get_permissions`, `get_game_info`, `get_descendants_tree`, `search_instances`, `get_instance_properties`, `get_property`, `list_players`, `get_nil_instances`, `get_tagged`, `dump_visible_ui`, `get_selected`, `select_instance`, `get_console_output`, `profile_frames`, `search_scripts`, `get_script_content`, `script_grep`, `get_script_strings`, `open_in_notepad`, `check_script`, `eval`, `execute`, `set_property`, `create_instance`, `clone_instance`, `destroy_instance`, `teleport_player`, `list_remotes`, `fire_remote`, `remote_spy`, `list_connections`, `click_button`, `type_text_box`, `list_files`, `read_file`, `write_file`, `save_instance`.

---

## Themes & UI

Open the top **Dex** pill and click the **Settings** gear icon in the bottom-right corner of the drawer:
- **Classic Dark (Blue)** — Deep steel-slate surfaces with crisp cobalt blue accents.
- **Obsidian Purple** — Warm obsidian surfaces with electric indigo-violet accents.
- Instant live theme switching with zero restart, persisted to `DexSettings.json`.

---

## Modular Build System

The source code lives cleanly under `src/` and bundles into single-file `darkdex.lua` in ~10 ms:

```bash
node compile.js          # Build darkdex.lua from src/
node compile.js --check  # Verify bundle integrity
node compile.js --watch  # Rebuild automatically on edit
```
