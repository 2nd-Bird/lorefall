#!/usr/bin/env bash
# 統合: fixture repo + fake codex で run_codex.sh を通し、出力が出ること・対象 repo が不変であることを確認。
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." >/dev/null 2>&1 && pwd)"
. "$ROOT/tests/test_helpers.sh"

RUN="$ROOT/skills/lorefall/scripts/run_codex.sh"
FAKE="$ROOT/tests/fixtures/bin"

# fixture git repo を作る(read-only 保証 = 実行後に worktree が不変であることを検査)
repo="$(cd "$(mktemp -d "${TMPDIR:-/tmp}/lf-fixrepo.XXXXXX")" && pwd)"
( cd "$repo" && git init -q && printf 'hello\n' > a.txt && git add -A && git -c user.email=t@t -c user.name=t commit -qm init )
before="$(git -C "$repo" status --porcelain; git -C "$repo" rev-parse HEAD)"

pf="$(mktemp)"; of="$(mktemp)"
printf 'fixture plan task\n' > "$pf"

LF_CODEX_ARGV_LOG="$(mktemp)" PATH="$FAKE:$PATH" \
  bash "$RUN" "$pf" "$of" low 30 "$repo" >/dev/null 2>&1
status=$?

lf_assert_eq "0" "$status" "run_codex.sh flow exits 0"
lf_assert_contains "$(cat "$of")" "FAKE CODEX PLAN OUTPUT" "flow writes panelist output to out file"

after="$(git -C "$repo" status --porcelain; git -C "$repo" rev-parse HEAD)"
lf_assert_eq "$before" "$after" "target repo worktree unchanged (read-only honored)"

rm -f "$pf" "$of"; rm -rf "$repo"
lf_summary
