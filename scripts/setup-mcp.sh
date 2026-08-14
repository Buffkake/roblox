#!/usr/bin/env bash
# Merges the Roblox Studio MCP server entry into a client's config file
# (macOS only — Roblox Studio has no Linux build) without disturbing any
# other servers already configured there.
set -euo pipefail

CLIENT=""
SCOPE=""

usage() {
  echo "Usage: $0 --client <claude-desktop|cursor|vscode|claude-code> [--scope <project|global>]"
  exit 1
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --client) CLIENT="$2"; shift 2 ;;
    --scope) SCOPE="$2"; shift 2 ;;
    -h|--help) usage ;;
    *) echo "Unknown argument: $1"; usage ;;
  esac
done

[[ -z "$CLIENT" ]] && usage

case "$CLIENT" in
  claude-desktop) SCOPE="${SCOPE:-global}" ;;
  cursor)         SCOPE="${SCOPE:-global}" ;;
  vscode)         SCOPE="${SCOPE:-project}" ;;
  claude-code)    SCOPE="${SCOPE:-project}" ;;
  *) echo "Unknown client: $CLIENT"; usage ;;
esac

case "$CLIENT" in
  claude-desktop)
    CONFIG_PATH="$HOME/Library/Application Support/Claude/claude_desktop_config.json"
    SERVER_KEY="mcpServers"
    ;;
  cursor)
    if [[ "$SCOPE" == "project" ]]; then
      CONFIG_PATH="$(pwd)/.cursor/mcp.json"
    else
      CONFIG_PATH="$HOME/.cursor/mcp.json"
    fi
    SERVER_KEY="mcpServers"
    ;;
  vscode)
    if [[ "$SCOPE" == "project" ]]; then
      CONFIG_PATH="$(pwd)/.vscode/mcp.json"
    else
      CONFIG_PATH="$HOME/Library/Application Support/Code/User/mcp.json"
    fi
    SERVER_KEY="servers"
    ;;
  claude-code)
    CONFIG_PATH="$(pwd)/.mcp.json"
    SERVER_KEY="mcpServers"
    ;;
esac

mkdir -p "$(dirname "$CONFIG_PATH")"

if [[ -f "$CONFIG_PATH" ]]; then
  BACKUP_PATH="${CONFIG_PATH}.$(date +%Y%m%d%H%M%S).bak"
  cp "$CONFIG_PATH" "$BACKUP_PATH"
  echo "Backed up existing config to $BACKUP_PATH"
fi

python3 - "$CONFIG_PATH" "$SERVER_KEY" <<'PYEOF'
import json
import os
import sys

config_path, server_key = sys.argv[1], sys.argv[2]

if os.path.exists(config_path):
    with open(config_path) as f:
        config = json.load(f)
else:
    config = {}

config.setdefault(server_key, {})

if server_key == "servers":
    config[server_key]["Roblox_Studio"] = {
        "type": "stdio",
        "command": "/Applications/RobloxStudio.app/Contents/MacOS/StudioMCP",
    }
else:
    config[server_key]["Roblox_Studio"] = {
        "command": "/Applications/RobloxStudio.app/Contents/MacOS/StudioMCP",
    }

with open(config_path, "w") as f:
    json.dump(config, f, indent=2)
    f.write("\n")

print(f"Wrote Roblox_Studio MCP server entry to {config_path}")
PYEOF

echo "Restart Studio and your MCP client to pick up the change."
