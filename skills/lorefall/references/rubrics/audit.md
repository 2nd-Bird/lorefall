# rubric: audit（監査）

> 共通の5観点・3層分離・原則は `judge_rubric.md`。ここは audit モード固有の成果物条件だけ。

**パネリストへの指示の要点**: 「監査範囲と基準に照らした findings を自己完結で」。各指摘に severity と
再現手順を付ける。コードは変更しない。

**主成果物の必須構成**: 監査範囲 / 基準・対象 revision / findings（各: severity・場所・再現・影響・推奨対応）/
false positive の検討 + `## Decision provenance` + `## Audit Trail`。

**judge の重点**: 再現性・影響度・severity の妥当性・false positive の抑制（過剰指摘を増やさない）。

**禁止**: コードを直す / 単なる印象を finding にする / 再現手順の無い指摘。

**検証条件**: 各 finding に証拠・再現・影響・改善策があり、severity が一貫した基準で付いている。
