# モード（mode）— Lorefall の対応工程

Lorefall は計画専用ではない。同じ panel→judge 基盤を、Fable に集中させてきた**高難度の判断工程**へ適用する。
パネルの独立性・証拠優先・5観点の統合は**全モード共通**。モードごとに変わるのは「パネリストへの指示文」
「judge が追加で読む rubric」「成果物テンプレ」だけ。

## 鉄則: 全モード非変更型

初期リリースのモードは**すべて非変更型**。調査・判断・成果物（ファイル）の生成だけを行い、
**対象リポジトリのコードを変更しない／merge を実行しない／マイグレーションを走らせない**。
`merge-judgment` も「マージの可否と統合方針を出す」までで、実際の merge はしない。`audit` もコードを直さない。
（パネリストの codex は `-s read-only`、Opus パネリストも調査と計画に徹する。）

## 発動とルーティング

**発動は明示のみ**: ユーザーが `/lorefall` を打つ、または「lorefallで」と指名したときだけ起動する。
「計画して」「監査して」等の一般的 intent では自動起動しない（パネルは高コスト＝意図的に撃つ道具）。

**モードはユーザーに選ばせない**。呼び出し形は `/lorefall <mode> -- <task>`（`--` の前が mode、後ろが task）:

- `--` が無い／先頭が既知 mode でない → **全文を task とし、mode は task から推定。曖昧なら `plan`**。
- ユーザーが `--` で mode を明示したらそれに従う（上級者向けの任意上書き。必須ではない）。
- 既知 mode: `plan`（既定）/ `analysis` / `audit` / `hard-decision` / `merge-judgment`。
- ルーティングはコードではなく、この表と各 `rubrics/<mode>.md` の明示規則で行う。mode の判定で聞き返さない。

## モード一覧

| Mode | 入力 | 成果物 | judge の重点 | 適用例 / 非適用例 |
| --- | --- | --- | --- | --- |
| `plan` | 変更要求・対象 repo・制約 | 実行可能な実装 PLAN | 実行可能性・依存順・再利用 | 着手前の設計 / 単純な1行修正には使わない |
| `analysis` | 問い・対象システム・前提 | 分析結果 + 推奨 | 因果・証拠・反証・未知 | 「なぜ遅い？」原因分析 / 実装手順が要るなら plan |
| `audit` | 監査範囲・基準・対象 revision | severity 付き findings | 再現性・影響・false positive 抑制 | セキュリティ/一貫性監査 / 単なる感想は不可 |
| `hard-decision` | 選択肢・評価軸・制約 | ADR 形式の決定 | trade-off・不可逆性・感度 | 技術選定・make or buy / 自明な選択には使わない |
| `merge-judgment` | base・候補 diff/branch・要件 | merge 判定 + 統合方針 | 正しさ・競合・回帰・provenance | 競合する実装案の裁定 / 実 merge はしない |

`orchestration`（複数タスクの DAG runbook: 依存・checkpoint・rollback）は **初期リリースでは見送り**。
`plan` との境界が曖昧なため。将来モードとしてここに保留する。

## 共通骨格（全モード同一）

1. mode 解決（上のルーティング）。
2. 同一入力を独立パネリストへ fan-out（`panel.md`：レンズ無し・verbatim・ブラインド）。
3. judge が共通 5観点（`judge_rubric.md`）で構造化。
4. **選択 mode の `rubrics/<mode>.md` だけ**を追加で読む（プロンプト肥大化を避ける）。
5. mode 固有の成果物テンプレで主成果物を生成。
6. 共通の `## Decision provenance` 表と `## Audit Trail` を成果物に収める。
7. Fable の声で凝縮した単一回答をチャットへ返す（`SKILL.md` Step 4）。
