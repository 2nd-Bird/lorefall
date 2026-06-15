#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1; pwd)"
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
SKILL_DEST="$CLAUDE_DIR/skills/lorefall"
COMMAND_DEST="$CLAUDE_DIR/commands/lorefall.md"

mkdir -p "$CLAUDE_DIR/skills" "$CLAUDE_DIR/commands"
rm -rf "$SKILL_DEST"
cp -R "$ROOT_DIR/skills/lorefall" "$SKILL_DEST"
cp "$ROOT_DIR/commands/lorefall.md" "$COMMAND_DEST"
find "$SKILL_DEST/scripts" -type f -name '*.sh' -exec chmod +x {} +

printf 'Installed Lorefall skill: %s\n' "$SKILL_DEST"
printf 'Installed Lorefall command: %s\n' "$COMMAND_DEST"
printf 'Restart Claude Code or run /reload-skills to load Lorefall.\n'
