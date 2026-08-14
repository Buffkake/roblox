# Connecting a client to the Roblox Studio MCP server

Roblox Studio ships a built-in MCP server. Enable it once in Studio
(**Assistant** → **…** → **Manage MCP Servers** → **Enable Studio as MCP
server**), then point any MCP-capable client at the launcher below.

## Connection commands

| Platform | Command |
|---|---|
| Windows | `cmd.exe /c cd /d %LOCALAPPDATA%\Roblox && .\mcp.bat` |
| macOS | `/Applications/RobloxStudio.app/Contents/MacOS/StudioMCP` |

There is no Linux build of Roblox Studio, so there's no Linux launcher.

## Registering with the Claude Code CLI

Instead of editing `.mcp.json` by hand, `claude mcp add` registers the
server directly:

```
claude mcp add --transport stdio Roblox_Studio -- "cmd.exe" "/c" "cd /d %LOCALAPPDATA%\Roblox && .\mcp.bat"
```

This is the command this repo's top-level [`.mcp.json`](../.mcp.json)
encodes. The `cd /d ... && .\mcp.bat` form runs the batch file relatively
from inside its own directory rather than invoking it by absolute path —
useful if the direct-path form in the table above misbehaves for you (see
Troubleshooting below).

## Per-client config files

Each file below is a ready-to-copy snippet. Drop its contents into the
named client's config, merging under any servers you already have — don't
overwrite the whole file if it has other entries.

| Client | Config file location | Snippet |
|---|---|---|
| Claude Code | `.mcp.json` in the project root | [`claude_code.macos.json`](claude_code.macos.json) (Windows version is the repo's top-level [`.mcp.json`](../.mcp.json)) |
| Claude Desktop | Settings → Developer → Edit Config | [`claude_desktop_config.windows.json`](claude_desktop_config.windows.json) / [`claude_desktop_config.macos.json`](claude_desktop_config.macos.json) |
| Cursor | `.cursor/mcp.json` (project) or `~/.cursor/mcp.json` (global) | [`cursor.windows.json`](cursor.windows.json) / [`cursor.macos.json`](cursor.macos.json) |
| VS Code | `.vscode/mcp.json` (workspace) or user profile `mcp.json` | [`vscode.windows.json`](vscode.windows.json) / [`vscode.macos.json`](vscode.macos.json) |

Claude Code, Cursor, and Claude Desktop all use the same
`{"mcpServers": {...}}` shape. VS Code differs: it uses a top-level
`"servers"` key and requires an explicit `"type": "stdio"` on each entry.

## Available tools

Once connected, the server exposes:

- **Scripts** — `script_read`, `multi_edit`, `script_search`, `script_grep`
- **Asset generation** — `generate_mesh`, `generate_material`,
  `generate_procedural_model`, `wait_job_finished`, `search_asset`,
  `insert_asset`, `upload_image`, `store_image`
- **Data model** — `subagent`, `search_game_tree`, `inspect_instance`
- **Execution** — `execute_luau`
- **Playtesting** — `get_studio_state`, `start_stop_play`,
  `get_console_output`, `screen_capture`
- **Player input** — `character_navigation`, `user_keyboard_input`,
  `user_mouse_input`
- **Documentation** — `http_get`, `skill`
- **Session management** — `list_roblox_studios`, `set_active_studio`

## Verifying the connection

- In Studio, **Manage MCP Servers** shows a green indicator once a client
  connects.
- In the client, the tool/hammer icon should list the Roblox Studio tools
  above.

## Troubleshooting

- **Server won't start / client can't find it**: confirm the path in your
  config actually exists (`%LOCALAPPDATA%\Roblox\mcp.bat` on Windows,
  `/Applications/RobloxStudio.app/Contents/MacOS/StudioMCP` on macOS), and
  that Studio itself has the MCP server enabled and a place open.
- **Windows username has a space in it**: Studio's generated `mcp.bat` has
  a known bug where it fails to launch `StudioMCP.exe` when the profile
  path contains a space. Two workarounds, in order of preference: (1) use
  the `cd /d %LOCALAPPDATA%\Roblox && .\mcp.bat` form from the table above
  instead of invoking the absolute path directly, or (2) if a client still
  fails to expand `%LOCALAPPDATA%` at all, substitute the literal absolute
  path (`C:\Users\<name>\AppData\Local\Roblox\mcp.bat`) in your config.
- **JSON errors**: check for missing commas/brackets — most clients fail
  silently on malformed config rather than showing a parse error.
- Restart both Studio and the MCP client after any config change.
