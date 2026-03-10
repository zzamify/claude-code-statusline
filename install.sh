#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
SETTINGS="$CLAUDE_DIR/settings.json"
TARGET="$CLAUDE_DIR/statusline-command.sh"

# Check dependencies
if ! command -v jq &>/dev/null; then
  echo "Error: jq is required. Install it with your package manager (e.g. apt install jq / brew install jq)."
  exit 1
fi

# Create ~/.claude if it doesn't exist
mkdir -p "$CLAUDE_DIR"

# Copy the script
cp "$SCRIPT_DIR/statusline-command.sh" "$TARGET"
chmod +x "$TARGET"
echo "Installed statusline-command.sh -> $TARGET"

# Wire into settings.json
if [ ! -f "$SETTINGS" ]; then
  echo '{}' > "$SETTINGS"
fi

# Check if statusLine key already exists
existing=$(jq -r '.statusLine // empty' "$SETTINGS")
if [ -n "$existing" ]; then
  echo "Warning: settings.json already has a 'statusLine' entry:"
  echo "  $existing"
  echo "Edit $SETTINGS manually to point statusLine to: $TARGET"
else
  tmp=$(mktemp)
  jq --arg path "$TARGET" '. + {statusLine: $path}' "$SETTINGS" > "$tmp" && mv "$tmp" "$SETTINGS"
  echo "Wired into $SETTINGS"
fi

echo ""
echo "Done. Restart Claude Code to activate the statusline."
