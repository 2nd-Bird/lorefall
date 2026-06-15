#!/usr/bin/env bash
# common.sh — Lorefall のスクリプト共通部品。run_codex.sh と将来のモード用スクリプトから source する。
#
# 提供する関数:
#   lorefall_run_id                  — 並行・同日再実行でも衝突しない一意 run ID を出す
#   lorefall_artifact_name MODE SLUG — 成果物ファイル名 lorefall-<mode>-<slug>-<utc>-<id>.md を出す
#   lorefall_pick_timeout            — 使える watchdog コマンド名(timeout/gtimeout)を出す。無ければ空
#   lorefall_run_with_timeout S CMD… — S 秒の watchdog 付きで CMD を実行。timeout 時は終了コード 124
#
# 設計メモ:
# - macOS には GNU `timeout` が無い(Homebrew coreutils の `gtimeout` が代替・任意)。両方無い環境では
#   bash の sleep+kill watchdog にフォールバックする。
# - `date +%N`(ナノ秒)は macOS の BSD date で非対応のため使わない。一意性は UTC秒 + PID + mktemp 乱数で得る。

# 一意な run ID: <UTC秒タイムスタンプ>-<PID>-<6文字ランダム>
lorefall_run_id() {
  local ts pid rand
  ts="$(date -u +%Y%m%dT%H%M%SZ)"
  pid="$$"
  rand="$(basename "$(mktemp -u "${TMPDIR:-/tmp}/XXXXXX")")"
  printf '%s-%s-%s\n' "$ts" "$pid" "$rand"
}

# 成果物ファイル名(同秒・並行でも衝突しない)
lorefall_artifact_name() {
  local mode="${1:?usage: lorefall_artifact_name <mode> <slug>}"
  local slug="${2:?usage: lorefall_artifact_name <mode> <slug>}"
  printf 'lorefall-%s-%s-%s.md\n' "$mode" "$slug" "$(lorefall_run_id)"
}

# 使える watchdog コマンドを選ぶ(優先: GNU timeout → gtimeout → 無し)
lorefall_pick_timeout() {
  if command -v timeout >/dev/null 2>&1; then
    printf 'timeout\n'
  elif command -v gtimeout >/dev/null 2>&1; then
    printf 'gtimeout\n'
  fi
}

# bash 製 watchdog フォールバック。timeout/gtimeout が無い環境用。
# 注意: 子プロセスは止めるが、孫プロセスが別プロセスグループで残る環境があり得る(ベストエフォート)。
_lorefall_bash_watchdog() {
  local secs="$1"; shift
  "$@" &
  local cmd_pid=$!
  ( sleep "$secs"; kill -TERM "$cmd_pid" 2>/dev/null; sleep 3; kill -KILL "$cmd_pid" 2>/dev/null ) &
  local wd_pid=$!
  local status=0
  wait "$cmd_pid" 2>/dev/null || status=$?
  # watchdog がまだ生きていれば止める(= 期限内に正常終了したケース)
  kill "$wd_pid" 2>/dev/null
  wait "$wd_pid" 2>/dev/null || true
  # シグナルで殺された(TERM=143 / KILL=137)= watchdog 発火 → timeout の終了コード 124 に正規化
  if [ "$status" -ge 128 ]; then
    local sig=$((status - 128))
    if [ "$sig" -eq 15 ] || [ "$sig" -eq 9 ]; then
      status=124
    fi
  fi
  return "$status"
}

# S 秒の watchdog 付きで CMD を実行する。timeout 発火時は終了コード 124 を返す(GNU timeout と同じ契約)。
lorefall_run_with_timeout() {
  local secs="${1:?usage: lorefall_run_with_timeout <secs> <cmd...>}"; shift
  local tcmd
  tcmd="$(lorefall_pick_timeout)"
  if [ -n "$tcmd" ]; then
    "$tcmd" "$secs" "$@"
    return $?
  fi
  _lorefall_bash_watchdog "$secs" "$@"
}
