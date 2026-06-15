#!/usr/bin/env bash
# common.sh の一意命名: run_id は並行でも重複しない / artifact 名は規定フォーマット。
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." >/dev/null 2>&1 && pwd)"
. "$ROOT/tests/test_helpers.sh"
. "$ROOT/skills/lorefall/scripts/common.sh"

# 20 並列で run_id を生成 → 重複ゼロ
tmp="$(mktemp)"
for _ in $(seq 20); do lorefall_run_id & done > "$tmp"
wait
dups="$(sort "$tmp" | uniq -d | wc -l | tr -d ' ')"
lf_assert_eq "0" "$dups" "run_id: 20 parallel ids are unique"
rm -f "$tmp"

# artifact 名フォーマット: lorefall-<mode>-<slug>-<...>.md
name="$(lorefall_artifact_name plan opus4.8-gpt5.5)"
case "$name" in
  lorefall-plan-opus4.8-gpt5.5-*.md) lf_pass "artifact name matches lorefall-<mode>-<slug>-*.md" ;;
  *) lf_fail "artifact name unexpected: $name" ;;
esac

# 連続2回で別名(同秒でも衝突しない)
a="$(lorefall_artifact_name plan x)"; b="$(lorefall_artifact_name plan x)"
if [ "$a" != "$b" ]; then lf_pass "two artifact names differ"; else lf_fail "artifact names collided: $a"; fi

lf_summary
