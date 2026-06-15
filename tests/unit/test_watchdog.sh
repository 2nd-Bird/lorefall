#!/usr/bin/env bash
# common.sh の watchdog: timeout 経路と bash フォールバック経路の両方で、正常=元コード/期限超過=124。
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." >/dev/null 2>&1 && pwd)"
. "$ROOT/tests/test_helpers.sh"
. "$ROOT/skills/lorefall/scripts/common.sh"

# 選択ロジック: timeout か gtimeout があれば名前を返す(この環境では通常 timeout)
picked="$(lorefall_pick_timeout)"
if command -v timeout >/dev/null 2>&1 || command -v gtimeout >/dev/null 2>&1; then
  lf_assert_contains "${picked}" "timeout" "pick_timeout returns a timeout command when available"
else
  lf_assert_eq "" "$picked" "pick_timeout empty when no timeout/gtimeout"
fi

# lorefall_run_with_timeout: 正常終了
lorefall_run_with_timeout 5 true; lf_assert_eq "0" "$?" "run_with_timeout: success -> 0"

# lorefall_run_with_timeout: 期限超過 -> 124
lorefall_run_with_timeout 1 sleep 5; lf_assert_eq "124" "$?" "run_with_timeout: timeout -> 124"

# bash フォールバックを直接: 正常 / 期限超過
_lorefall_bash_watchdog 5 true; lf_assert_eq "0" "$?" "bash watchdog: success -> 0"
_lorefall_bash_watchdog 1 sleep 5; lf_assert_eq "124" "$?" "bash watchdog: timeout -> 124"

lf_summary
