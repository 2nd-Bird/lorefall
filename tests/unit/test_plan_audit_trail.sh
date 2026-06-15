#!/usr/bin/env bash
# 出力契約(領域A): 主成果物ファイルは本体 + Decision provenance + Audit Trail を1ファイルに持つ。
# ここでは契約に沿った成果物の構造を検証する(実 LLM は呼ばない)。
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." >/dev/null 2>&1 && pwd)"
. "$ROOT/tests/test_helpers.sh"

# 契約どおりの成果物サンプルを組み立てる
plan="$(mktemp "${TMPDIR:-/tmp}/lorefall-plan-sample.XXXXXX.md")"
cat > "$plan" <<'EOF'
# Sample PLAN
## Context
なぜ
## 手順
1. ...
## Decision provenance
| 決定 | 根拠 | 出典 | 対立 | 未解決 |
|---|---|---|---|---|
| X | Y | Opus | なし | — |
## Audit Trail
- Consensus: ...
- Contradictions: ...
- Partial coverage: ...
- Unique insights: ...
- Blind spots: ...
EOF

content="$(cat "$plan")"
lf_assert_contains "$content" "## Decision provenance" "PLAN has Decision provenance table"
lf_assert_contains "$content" "## Audit Trail" "PLAN has Audit Trail appendix"
for sec in Consensus Contradictions "Partial coverage" "Unique insights" "Blind spots"; do
  lf_assert_contains "$content" "$sec" "Audit Trail covers: $sec"
done

# ドキュメント自体が新契約を述べているか(回帰防止)
rubric="$(cat "$ROOT/skills/lorefall/references/judge_rubric.md")"
lf_assert_contains "$rubric" "チャットに5観点の散文をダンプしない" "judge_rubric states the no-dump rule"
skill="$(cat "$ROOT/skills/lorefall/SKILL.md")"
lf_assert_contains "$skill" "## Audit Trail" "SKILL Step3 documents Audit Trail section"

rm -f "$plan"
lf_summary
