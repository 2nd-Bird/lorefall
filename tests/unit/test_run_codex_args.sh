#!/usr/bin/env bash
# run_codex.sh が codex を正しい引数契約で起動するか: --cd <repo> / -s read-only / -o <out>。
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." >/dev/null 2>&1 && pwd)"
. "$ROOT/tests/test_helpers.sh"

RUN="$ROOT/skills/lorefall/scripts/run_codex.sh"
FAKE="$ROOT/tests/fixtures/bin"

# 正規化(macOS の $TMPDIR は末尾スラッシュ付きで二重スラッシュになるため、run_codex 側の cd&&pwd と揃える)
repo="$(cd "$(mktemp -d "${TMPDIR:-/tmp}/lf-repo.XXXXXX")" && pwd)"
pf="$(mktemp)"; of="$(mktemp)"
argv_log="$(mktemp)"
printf 'plan task\n' > "$pf"

LF_CODEX_ARGV_LOG="$argv_log" PATH="$FAKE:$PATH" \
  bash "$RUN" "$pf" "$of" medium 30 "$repo" >/dev/null 2>&1
status=$?
argv="$(cat "$argv_log")"

lf_assert_eq "0" "$status" "run_codex.sh exits 0 with fake codex"
lf_assert_contains "$argv" "--cd $repo" "argv passes --cd <repo_root>"
lf_assert_contains "$argv" "-s read-only" "argv passes -s read-only"
lf_assert_contains "$argv" "-o $of" "argv passes -o <output_file>"
lf_assert_contains "$argv" "tools.web_search=true" "argv enables web search"
lf_assert_not_contains "$argv" "workspace-write" "argv does NOT use workspace-write"
lf_assert_not_contains "$argv" "--search" "argv does NOT use nonexistent --search"
# fake codex は -o 先に固定文字列を書く → out に内容がある
out_content="$(cat "$of")"
lf_assert_contains "$out_content" "FAKE CODEX PLAN OUTPUT" "output file is populated"

rm -f "$pf" "$of" "$argv_log"; rm -rf "$repo"
lf_summary
