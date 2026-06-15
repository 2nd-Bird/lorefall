---
description: 計画専用 Lorefall — 同一タスクを Opus 4.8 + GPT-5.5(codex) に並列で投げ、Fable ペルソナを纏った Opus が judge して統合 PLAN をファイル化
argument-hint: <計画したいプロジェクト/開発タスク>
---
下のタスクに対して `/lorefall` コマンドから **lorefall** スキルを起動する。既定パネル `opus4.8-gpt5.5`:
Opus 4.8(Agent サブエージェント)と GPT-5.5(`codex exec` 経由)が**同じプロンプトを並列**に、各自独立に
Web検索 + bash で現状コード・制約を調べ、互いの回答を見ずに**実装計画案**を出す →
Fable ペルソナを纏った Opus 4.8 が両案を judge → Opus が構造化分析に根拠づけた
**統合 PLAN** を書く。

SKILL.md の手順(Step0 パネル判定 → Step1 並列 fan-out(レンズ無し・verbatim) → Step2 judge(Track P) →
Step3 PLAN をファイル化 → Step4 メインに要約 + パス + 5セクション監査証跡を提示)を厳密に従う。

- **計画専用**: コードは書かない。成果物は実行可能な粒度の統合 PLAN ファイル。
- パネリストにはタスクを**そのまま**渡す。レンズ/ペルソナは振らない。
- `codex` CLI が無ければ、その旨を述べて `opus4.8-4.8`(Opus×2 の独立2回)に降格して続行する。
- Fable ペルソナは実行中だけ参照し、セッションに永続注入しない(実行後は通常モードに戻る)。

Task: $ARGUMENTS
