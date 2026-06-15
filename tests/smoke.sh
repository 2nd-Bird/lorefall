#!/usr/bin/env bash

set -uo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." >/dev/null 2>&1; pwd)"
failures=0

pass() {
  printf 'PASS: %s\n' "$1"
}

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  failures=$((failures + 1))
}

require_file() {
  if [ -f "$ROOT_DIR/$1" ]; then
    pass "$1 exists"
  else
    fail "$1 is missing"
  fi
}

panel_output="$(bash "$ROOT_DIR/skills/lorefall/scripts/detect_panel.sh" 2>&1)"
if printf '%s\n' "$panel_output" | grep -Eq '^SLUG=.+$'; then
  pass "detect_panel.sh emits SLUG="
else
  fail "detect_panel.sh did not emit SLUG="
fi

require_file "skills/lorefall/SKILL.md"
require_file "skills/lorefall/references/panel.md"
require_file "skills/lorefall/references/judge_rubric.md"
require_file "skills/lorefall/references/fable_persona.md"
require_file "skills/lorefall/scripts/detect_panel.sh"
require_file "skills/lorefall/scripts/run_codex.sh"
require_file "commands/lorefall.md"
require_file "LICENSE"
require_file "README.md"

leak_path="$(find "$ROOT_DIR" -type f -name 'fable_prompt_full.md' -print -quit)"
if [ -z "$leak_path" ]; then
  pass "fable_prompt_full.md is absent"
else
  fail "leaked prompt found at $leak_path"
fi

if command -v shellcheck >/dev/null 2>&1; then
  if find "$ROOT_DIR" -type f -name '*.sh' -exec shellcheck {} +; then
    pass "shellcheck"
  else
    fail "shellcheck"
  fi
else
  pass "shellcheck not installed; skipped"
fi

if [ "$failures" -eq 0 ]; then
  printf 'PASS: smoke test completed\n'
  exit 0
fi

printf 'FAIL: smoke test completed with %d failure(s)\n' "$failures" >&2
exit 1
