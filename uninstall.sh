#!/usr/bin/env bash

set -euo pipefail

CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
SKILL_DEST="$CLAUDE_DIR/skills/lorefall"
COMMAND_DEST="$CLAUDE_DIR/commands/lorefall.md"

rm -rf "$SKILL_DEST"
rm -f "$COMMAND_DEST"

printf 'Removed Lorefall skill: %s\n' "$SKILL_DEST"
printf 'Removed Lorefall command: %s\n' "$COMMAND_DEST"
