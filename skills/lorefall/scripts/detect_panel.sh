#!/usr/bin/env bash
# detect_panel.sh — どのパネリスト CLI が使えるかを調べ、Fusion(計画)のパネルを推奨する。
#
# Fusion は計画タスクをパネルに並列 fan-out し、Opus 4.8 が judge する。Opus 4.8 は Agent サブエージェント
# として常にパネリスト兼 judge なので CLI チェック不要。このスクリプトは外部パネリスト CLI(GPT-5.5 via
# codex)だけを調べ、このマシンで使える最良パネルを出す。gemini は本環境では対象外。
#
# 出力: 可読な行 + 末尾に grep 用の `SLUG=...` 行。

have() { command -v "$1" >/dev/null 2>&1; }

codex_ok=false
have codex && codex_ok=true

echo "panelist availability (Opus 4.8 は常にパネリスト + judge / Agent サブエージェント):"
echo "  opus4.8  : yes (Agent サブエージェント — 常時可)"
printf "  gpt5.5   : %s (codex CLI)\n" "$([ "$codex_ok" = true ] && echo yes || echo NO)"
echo

if $codex_ok; then slug="opus4.8-gpt5.5"
else               slug="opus4.8-4.8"
fi

echo "recommended panel: $slug"
echo "SLUG=$slug"
