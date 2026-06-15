---
description: Lorefall — 同一タスクを Opus 4.8 + GPT-5.5(codex) に並列で投げ、Fable ペルソナを纏った Opus が judge して成果物をファイル化(計画/分析/監査/難所判断/マージ判断)
argument-hint: "[mode] -- <タスク>  (mode 省略時は plan)"
---
**Step 0a — mode 解決**: 引数を `<mode> -- <task>` と解釈する。`--` の前が mode、後ろが task。**ユーザーに
mode を選ばせない** — `--` が無い／先頭が既知 mode(`plan`/`analysis`/`audit`/`hard-decision`/`merge-judgment`)
でなければ、**全文を task とし mode は task から推定、曖昧なら `plan`**(後方互換の主経路。聞き返さない)。
`references/modes.md` を読む。**全モード非変更型**(コード変更・merge 実行をしない)。

下のタスクに対して `/lorefall` コマンドから **lorefall** スキルを起動する。既定パネル `opus4.8-gpt5.5`:
Opus 4.8(Agent サブエージェント)と GPT-5.5(`codex exec` 経由)が**同じプロンプトを並列**に、各自独立に
Web検索 + bash で現状コード・制約を調べ、互いの回答を見ずに**実装計画案**を出す →
Fable ペルソナを纏った Opus 4.8 が両案を judge → Opus が構造化分析に根拠づけた
**統合 PLAN** を書く。

SKILL.md の手順(Step0 パネル判定 → Step1 並列 fan-out(レンズ無し・verbatim) → Step2 judge(Track P) →
Step3 PLAN を単一ファイルへ(本体 + Decision provenance + Audit Trail、一意命名) → Step4 メインには
**Fable の声による凝縮回答 + 保存先パス**だけを提示。5セクションの監査証跡はチャットに貼らず PLAN ファイル
内に置く)を厳密に従う。

- **非変更型**: どの mode でもコードは書かず、対象 repo を変更しない。成果物は mode 固有のファイル
  （`references/rubrics/<mode>.md`）。
- パネリストにはタスクを**そのまま**渡す。レンズ/ペルソナは振らない。
- `codex` CLI が無ければ、その旨を述べて `opus4.8-4.8`(Opus×2 の独立2回)に降格して続行する。
- Fable ペルソナは実行中だけ参照し、セッションに永続注入しない(実行後は通常モードに戻る)。

Task: $ARGUMENTS
