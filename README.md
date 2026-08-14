# Roblox Studio MCP Integration

Scaffolding for connecting AI clients (Claude Code, Claude Desktop, Cursor, VS
Code, etc.) to Roblox Studio's built-in **Model Context Protocol (MCP)**
server. Once connected, the client can read/write scripts, run Luau code,
inspect the data model, generate assets, and drive playtests directly inside
your open Studio session.

This repo does not implement an MCP server itself — Roblox Studio ships one
built in. What lives here is the connection config and setup tooling for
wiring an MCP client up to it.

## Prerequisites

1. Roblox Studio, up to date.
2. In Studio: open **Assistant** → **…** → **Manage MCP Servers** → enable
   **Enable Studio as MCP server**.
3. Keep Studio open with a place loaded while your MCP client is connected.

## Quick start

**Claude Code** — this repo's [`.mcp.json`](./.mcp.json) already points at
the Windows launcher. Open this repo in Claude Code on the same machine as
Studio and it picks the server up automatically. On macOS, swap in
[`mcp/claude_code.macos.json`](mcp/claude_code.macos.json) instead (see
below). To register it outside a project instead (or with a different
project), use the CLI directly:

```
claude mcp add --transport stdio Roblox_Studio -- "cmd.exe" "/c" "cd /d %LOCALAPPDATA%\Roblox && .\mcp.bat"
```

**Other clients** — copy the relevant snippet from [`mcp/`](mcp/) into your
client's config, or run the setup script for your OS:

```powershell
# Windows (PowerShell)
./scripts/setup-mcp.ps1 -Client claude-desktop   # or: cursor, vscode
```

```bash
# macOS
./scripts/setup-mcp.sh --client claude-desktop   # or: cursor, vscode
```

The scripts merge the `Roblox_Studio` server entry into the target client's
config file without clobbering any other servers already configured there,
and write a timestamped `.bak` alongside the original before touching it.

## Connection details

| Platform | Command |
|---|---|
| Windows | `cmd.exe /c cd /d %LOCALAPPDATA%\Roblox && .\mcp.bat` |
| macOS | `/Applications/RobloxStudio.app/Contents/MacOS/StudioMCP` |

Full JSON snippets per client live in [`mcp/`](mcp/); see
[`mcp/README.md`](mcp/README.md) for the complete list of MCP tools Studio
exposes (script editing, asset generation, Luau execution, playtesting,
input simulation, etc.).

## Known gotcha: spaces in your Windows username

Studio's generated `mcp.bat` has been observed to break when the Windows
user profile path contains a space (e.g. `C:\Users\Jane Doe\...`), because
the generated batch syntax mishandles the `if/else` across lines. The
`cd /d %LOCALAPPDATA%\Roblox && .\mcp.bat` form used by this repo's configs
(rather than invoking the absolute path directly) is the workaround for
that. If it still fails, file a bug with Roblox — this is a Studio-side
issue.

## Security

MCP clients you connect can read and modify content in your open Roblox
place. Only connect clients you trust, and don't enable the MCP server on a
machine where untrusted processes could reach the local port it listens on.
