#!/usr/bin/env bash
# run_codex.sh: codex 不在なら exit 127(GPT-5.5 パネリストを外して opus4.8-4.8 へ降格する合図)。
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." >/dev/null 2>&1 && pwd)"
. "$ROOT/tests/test_helpers.sh"

RUN="$ROOT/skills/lorefall/scripts/run_codex.sh"
empty="$(mktemp -d "${TMPDIR:-/tmp}/lf-emptypath.XXXXXX")"
pf="$(mktemp)"; of="$(mktemp)"
printf 'task\n' > "$pf"

# codex 検査は mktemp 等より前にあるので、空 PATH でも 127 で落ちる。
# bash 自体は絶対パスで起動する(空 PATH だとインタプリタ探索に失敗するため)。
BASH_BIN="$(command -v bash)"
PATH="$empty" "$BASH_BIN" "$RUN" "$pf" "$of" low 5 "$ROOT" >/dev/null 2>&1
status=$?
lf_assert_eq "127" "$status" "codex absent -> exit 127"

rm -f "$pf" "$of"; rmdir "$empty" 2>/dev/null || true
lf_summary
