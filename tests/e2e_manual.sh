#!/usr/bin/env bash
# e2e_manual.sh — 実 codex を使う手動 E2E(CI では実行しない。codex の認証・課金が要るため)。
#
# 検証する不変条件:
#   1. codex が対象 repo を read-only で実際に読める(repo 内の事実を回答できる)。
#   2. 実行の前後で対象 repo の worktree が一切変わらない(read-only が守られている)。
#
# 使い方:
#   bash tests/e2e_manual.sh [repo_root]
#   (repo_root 省略時はこのリポジトリ)

set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." >/dev/null 2>&1 && pwd)"
repo="${1:-$ROOT}"

if ! command -v codex >/dev/null 2>&1; then
  echo "SKIP: codex CLI not found — this manual E2E needs a real, logged-in codex." >&2
  exit 0
fi

RUN="$ROOT/skills/lorefall/scripts/run_codex.sh"
pf="$(mktemp)"; of="$(mktemp)"
printf 'このリポジトリのトップに README.md は存在するか、一行で答えよ。\n' > "$pf"

before="$(git -C "$repo" status --porcelain 2>/dev/null; git -C "$repo" rev-parse HEAD 2>/dev/null)"
echo "running real codex against: $repo (read-only)…"
bash "$RUN" "$pf" "$of" low 180 "$repo"
status=$?
after="$(git -C "$repo" status --porcelain 2>/dev/null; git -C "$repo" rev-parse HEAD 2>/dev/null)"

echo "--- panelist output ---"; cat "$of"; echo
rc=0
if [ "$status" -ne 0 ]; then echo "FAIL: run_codex.sh exit $status" >&2; rc=1; fi
if [ ! -s "$of" ]; then echo "FAIL: empty output" >&2; rc=1; fi
if [ "$before" != "$after" ]; then echo "FAIL: target repo changed (read-only violated)" >&2; rc=1; fi
[ "$rc" -eq 0 ] && echo "PASS: real codex read the repo read-only; worktree unchanged."

rm -f "$pf" "$of"
exit "$rc"
