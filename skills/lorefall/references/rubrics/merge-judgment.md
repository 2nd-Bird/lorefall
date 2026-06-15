# rubric: merge-judgment（マージ判断）

> 共通の5観点・3層分離・原則は `judge_rubric.md`。ここは merge-judgment モード固有の成果物条件だけ。

**パネリストへの指示の要点**: 「base に対する候補 diff/branch を要件に照らし、merge 可否と統合方針を」。
diff と既存コードを実際に読む。**実際の merge はしない。** コードは変更しない。

**主成果物の必須構成**: base と候補の特定 / 要件 / 判定（accept / accept-with-changes / reject）/ 正しさ・
競合・回帰の評価 / 採用・棄却する変更の内訳（provenance）/ 統合手順の方針 + `## Decision provenance` +
`## Audit Trail`。

**judge の重点**: 正しさ・競合の解決方針・回帰リスク・どの変更がどこ由来か（provenance）。

**禁止**: 実際に merge/コミットする / diff を読まずに判定する。

**検証条件**: diff を確認した形跡があり、採用・棄却した変更が追跡可能で、回帰リスクが述べられている。
