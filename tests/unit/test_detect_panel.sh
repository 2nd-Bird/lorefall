#!/usr/bin/env bash
# detect_panel.sh の slug 判定: codex があれば opus4.8-gpt5.5、無ければ opus4.8-4.8。
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." >/dev/null 2>&1 && pwd)"
. "$ROOT/tests/test_helpers.sh"

DETECT="$ROOT/skills/lorefall/scripts/detect_panel.sh"
FAKE="$ROOT/tests/fixtures/bin"

# codex あり(fake を PATH 先頭に)
out_present="$(PATH="$FAKE:$PATH" bash "$DETECT" 2>&1)"
slug_present="$(printf '%s\n' "$out_present" | sed -n 's/^SLUG=//p')"
lf_assert_eq "opus4.8-gpt5.5" "$slug_present" "codex present -> opus4.8-gpt5.5"

# codex なし(空 PATH。detect_panel は組込みのみで動く)。
# bash 自体は絶対パスで起動する(空 PATH だとインタプリタ探索に失敗するため)。
BASH_BIN="$(command -v bash)"
empty="$(mktemp -d "${TMPDIR:-/tmp}/lf-emptypath.XXXXXX")"
out_absent="$(PATH="$empty" "$BASH_BIN" "$DETECT" 2>&1)"
slug_absent="$(printf '%s\n' "$out_absent" | sed -n 's/^SLUG=//p')"
lf_assert_eq "opus4.8-4.8" "$slug_absent" "codex absent -> opus4.8-4.8"
rmdir "$empty" 2>/dev/null || true

lf_summary
