#!/usr/bin/env bash
# モード拡張(領域C)の契約検査: modes.md・各 rubric の構造、ルーティング規定、非変更型の明示。
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." >/dev/null 2>&1 && pwd)"
. "$ROOT/tests/test_helpers.sh"
REF="$ROOT/skills/lorefall/references"

# modes.md
lf_require_file "$REF/modes.md" "modes.md exists"
modes="$(cat "$REF/modes.md")"
for m in plan analysis audit hard-decision merge-judgment; do
  lf_assert_contains "$modes" "$m" "modes.md lists mode: $m"
done
lf_assert_contains "$modes" "非変更型" "modes.md states non-mutating rule"
lf_assert_contains "$modes" '/lorefall <mode> -- <task>' "modes.md documents routing form"
lf_assert_contains "$modes" "曖昧なら" "modes.md: ambiguous -> plan default"

# 各 mode rubric: 存在 + 共通rubricへの参照 + 必須構成 + 禁止
for m in plan analysis audit hard-decision merge-judgment; do
  f="$REF/rubrics/$m.md"
  lf_require_file "$f" "rubrics/$m.md exists"
  [ -f "$f" ] || continue
  c="$(cat "$f")"
  lf_assert_contains "$c" "judge_rubric.md" "rubrics/$m.md points to common judge_rubric"
  lf_assert_contains "$c" "必須構成" "rubrics/$m.md defines required structure"
  lf_assert_contains "$c" "禁止" "rubrics/$m.md defines forbidden actions"
  lf_assert_contains "$c" "検証条件" "rubrics/$m.md defines verification"
done

# 非変更型の徹底: コードを書かない/repoを変更しない旨が各 rubric か共通に必ずある
for m in audit merge-judgment; do
  c="$(cat "$REF/rubrics/$m.md")"
  lf_assert_contains "$c" "変更しない" "rubrics/$m.md forbids mutating the repo"
done

# SKILL / commands のルーティング規定(後方互換: 省略時 plan)
skill="$(cat "$ROOT/skills/lorefall/SKILL.md")"
lf_assert_contains "$skill" "Step 0a" "SKILL documents mode resolution (Step 0a)"
lf_assert_contains "$skill" "rubrics/<mode>.md" "SKILL reads per-mode rubric"
cmd="$(cat "$ROOT/commands/lorefall.md")"
lf_assert_contains "$cmd" "全文を task" "commands defaults to plan when no mode"

lf_summary
