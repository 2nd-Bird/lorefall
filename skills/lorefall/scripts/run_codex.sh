#!/usr/bin/env bash
# run_codex.sh — 1人の GPT-5.5 パネリスト(codex)を、Web検索 + bash 付きで計画タスクに走らせる。
#
# 使い方:
#   run_codex.sh <prompt_file> <output_file> [reasoning_effort] [timeout_sec]
#
# - <prompt_file>    : パネリストプロンプト全文(ユーザータスク verbatim + 短い指示)のファイルパス
# - <output_file>    : パネリストの最終回答(計画案)だけを書き出す先
# - reasoning_effort : low | medium | high   (既定: medium)
# - timeout_sec      : watchdog 秒数        (既定: 900)
#
# Codex を安全にバックグラウンド実行するための作法:
# - モデルは -m を付けず Codex CLI の config 既定(~/.codex/config.toml)を使う。
# - 沈黙ハング対策に `timeout` watchdog 必須・stdin はプロンプトファイルから供給。
# - stderr は scratch のログに保存(BG実行での 2>/dev/null は禁止)。失敗時はログ末尾を出す。
# - `-o` で最終メッセージだけを out に書く(ストリームのノイズを残さない)。
# - `-s workspace-write` で隔離 scratch 内の bash を許可、`-c tools.web_search=true` で Web検索。

set -uo pipefail

prompt_file="${1:?usage: run_codex.sh <prompt_file> <output_file> [reasoning_effort] [timeout_sec]}"
output_file="${2:?usage: run_codex.sh <prompt_file> <output_file> [reasoning_effort] [timeout_sec]}"
effort="${3:-medium}"
timeout_sec="${4:-900}"

if ! command -v codex >/dev/null 2>&1; then
  echo "[run_codex.sh] codex CLI not found — drop the GPT-5.5 panelist and fall back to opus4.8-4.8" >&2
  exit 127
fi

scratch="$(mktemp -d "${TMPDIR:-/tmp}/fusion-codex.XXXXXX")"
trap 'rm -rf "$scratch"' EXIT

timeout "$timeout_sec" codex exec \
  --skip-git-repo-check \
  --cd "$scratch" \
  -s workspace-write \
  -c tools.web_search=true \
  -c "model_reasoning_effort=$effort" \
  -o "$output_file" \
  - < "$prompt_file" \
  > "$scratch/stream.log" 2>&1

status=$?
if [ $status -eq 124 ]; then
  echo "[run_codex.sh] codex timed out after ${timeout_sec}s (watchdog killed it); tail of log:" >&2
  tail -20 "$scratch/stream.log" >&2
  exit 124
fi
if [ $status -ne 0 ] || [ ! -s "$output_file" ]; then
  echo "[run_codex.sh] codex exited $status; tail of log:" >&2
  tail -20 "$scratch/stream.log" >&2
  exit 1
fi
echo "[run_codex.sh] ok -> $output_file"
