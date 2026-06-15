#!/usr/bin/env bash
# smoke.sh — Lorefall の集約テストランナー。存在確認 + ユニット + 統合 + shellcheck。
#
# 使い方:
#   bash tests/smoke.sh            # ローカル(shellcheck が無ければ skip)
#   LF_REQUIRE_SHELLCHECK=1 bash tests/smoke.sh   # CI(shellcheck 必須)

set -uo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." >/dev/null 2>&1 && pwd)"
. "$ROOT_DIR/tests/test_helpers.sh"

# --- 存在確認 ---
for f in \
  skills/lorefall/SKILL.md \
  skills/lorefall/references/panel.md \
  skills/lorefall/references/judge_rubric.md \
  skills/lorefall/references/fable_persona.md \
  skills/lorefall/references/modes.md \
  skills/lorefall/references/rubrics/plan.md \
  skills/lorefall/references/rubrics/analysis.md \
  skills/lorefall/references/rubrics/audit.md \
  skills/lorefall/references/rubrics/hard-decision.md \
  skills/lorefall/references/rubrics/merge-judgment.md \
  skills/lorefall/scripts/detect_panel.sh \
  skills/lorefall/scripts/run_codex.sh \
  skills/lorefall/scripts/common.sh \
  commands/lorefall.md \
  LICENSE \
  README.md
do
  lf_require_file "$ROOT_DIR/$f"
done

# detect_panel.sh が機械可読な SLUG= を出すこと
panel_output="$(bash "$ROOT_DIR/skills/lorefall/scripts/detect_panel.sh" 2>&1)"
lf_assert_contains "$panel_output" "SLUG=" "detect_panel.sh emits SLUG="

# 蒸留元の全文プロンプトが漏れていないこと
leak_path="$(find "$ROOT_DIR" -type f -name 'fable_prompt_full.md' -print -quit)"
lf_assert_eq "" "$leak_path" "fable_prompt_full.md is absent"

# 上流著作権(provenance)が LICENSE に保持されていること
license="$(cat "$ROOT_DIR/LICENSE")"
lf_assert_contains "$license" "duolahypercho" "LICENSE retains upstream copyright (MIT compliance)"

# --- ユニット + 統合テスト ---
run_suite() {
  local dir="$1" t
  [ -d "$ROOT_DIR/$dir" ] || return 0
  for t in "$ROOT_DIR/$dir"/test_*.sh; do
    [ -f "$t" ] || continue
    if bash "$t"; then
      lf_pass "suite: ${dir}/$(basename "$t")"
    else
      lf_fail "suite: ${dir}/$(basename "$t")"
    fi
  done
}
run_suite "tests/unit"
run_suite "tests/integration"

# --- shellcheck ---
if command -v shellcheck >/dev/null 2>&1; then
  if find "$ROOT_DIR" -type f -name '*.sh' -not -path '*/fixtures/*' -exec shellcheck -x {} +; then
    lf_pass "shellcheck"
  else
    lf_fail "shellcheck"
  fi
elif [ -n "${LF_REQUIRE_SHELLCHECK:-}" ]; then
  lf_fail "shellcheck required (LF_REQUIRE_SHELLCHECK set) but not installed"
else
  lf_pass "shellcheck not installed; skipped"
fi

lf_summary
