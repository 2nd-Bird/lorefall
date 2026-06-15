#!/usr/bin/env bash
# test_helpers.sh — Lorefall テスト共通ヘルパー。各テストは冒頭で source する。
#
#   . "$(dirname "$0")/../test_helpers.sh"   (unit/ からなら ../../tests/test_helpers.sh)
#
# 提供:
#   lf_pass MSG / lf_fail MSG       — 結果を記録(FAILURES をインクリメント)
#   lf_assert_eq EXPECT ACTUAL MSG  — 文字列一致
#   lf_assert_contains HAYSTACK NEEDLE MSG
#   lf_assert_not_contains HAYSTACK NEEDLE MSG
#   lf_require_file PATH            — ファイル存在
#   lf_fake_bin_dir                 — fake 実行ファイルを置く一時 PATH ディレクトリを作って echo
#   lf_summary                      — 集計を出して FAILURES>0 なら exit 1

FAILURES=0

lf_pass() { printf 'PASS: %s\n' "$1"; }
lf_fail() { printf 'FAIL: %s\n' "$1" >&2; FAILURES=$((FAILURES + 1)); }

lf_assert_eq() {
  if [ "$1" = "$2" ]; then lf_pass "$3"; else lf_fail "$3 (expected [$1], got [$2])"; fi
}

lf_assert_contains() {
  case "$1" in
    *"$2"*) lf_pass "$3" ;;
    *) lf_fail "$3 (missing [$2])" ;;
  esac
}

lf_assert_not_contains() {
  case "$1" in
    *"$2"*) lf_fail "$3 (unexpected [$2])" ;;
    *) lf_pass "$3" ;;
  esac
}

lf_require_file() {
  if [ -f "$1" ]; then lf_pass "${2:-$1 exists}"; else lf_fail "${2:-$1 is missing}"; fi
}

# fake 実行ファイル用の一時ディレクトリ。PATH の先頭に足して本物を隠すのに使う。
lf_fake_bin_dir() {
  mktemp -d "${TMPDIR:-/tmp}/lf-fakebin.XXXXXX"
}

lf_summary() {
  if [ "$FAILURES" -eq 0 ]; then
    printf 'PASS: %s (all checks)\n' "${0##*/}"
    exit 0
  fi
  printf 'FAIL: %s — %d failure(s)\n' "${0##*/}" "$FAILURES" >&2
  exit 1
}
