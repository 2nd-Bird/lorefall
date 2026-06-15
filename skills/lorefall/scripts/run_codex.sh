#!/usr/bin/env bash
# run_codex.sh — 1人の GPT-5.5 パネリスト(codex)を、対象リポジトリを read-only で調べさせつつ計画タスクに走らせる。
#
# 使い方:
#   run_codex.sh <prompt_file> <output_file> [reasoning_effort] [timeout_sec] [repo_root]
#
# - <prompt_file>    : パネリストプロンプト全文(ユーザータスク verbatim + 短い指示)のファイルパス
# - <output_file>    : パネリストの最終回答(計画案)だけを書き出す先(repo の外に置くこと)
# - reasoning_effort : low | medium | high   (既定: medium)
# - timeout_sec      : watchdog 秒数        (既定: 900)
# - repo_root        : codex に読ませる対象リポジトリ(既定: カレントディレクトリ)
#
# Codex を安全にバックグラウンド実行するための作法:
# - モデルは -m を付けず Codex CLI の config 既定(~/.codex/config.toml)を使う。
# - `--cd <repo_root>` で対象 repo を作業ディレクトリにし、`-s read-only` で repo を変更させない
#   (codex-cli 0.139 実測: -s の値は read-only|workspace-write|danger-full-access)。
# - Web検索は `-c tools.web_search=true`(0.139 で動作確認済み。`--search` は exec に存在しない)。
# - 沈黙ハング対策に watchdog 必須(common.sh の lorefall_run_with_timeout: timeout→gtimeout→bash)。
# - `-o`(=--output-last-message)で最終メッセージだけを out に書く。out は repo 外に置く。
# - stderr は scratch のログに保存(BG実行での 2>/dev/null は禁止)。失敗時はログ末尾を出す。

set -uo pipefail

prompt_file="${1:?usage: run_codex.sh <prompt_file> <output_file> [reasoning_effort] [timeout_sec] [repo_root]}"
output_file="${2:?usage: run_codex.sh <prompt_file> <output_file> [reasoning_effort] [timeout_sec] [repo_root]}"
effort="${3:-medium}"
timeout_sec="${4:-900}"
repo_root="${5:-$PWD}"

_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"
# shellcheck source=common.sh
if [ -f "$_here/common.sh" ]; then
  . "$_here/common.sh"
fi

if ! command -v codex >/dev/null 2>&1; then
  echo "[run_codex.sh] codex CLI not found — drop the GPT-5.5 panelist and fall back to opus4.8-4.8" >&2
  exit 127
fi

if [ ! -d "$repo_root" ]; then
  echo "[run_codex.sh] repo_root is not a directory: $repo_root" >&2
  exit 2
fi
repo_root="$(cd "$repo_root" >/dev/null 2>&1 && pwd)"

scratch="$(mktemp -d "${TMPDIR:-/tmp}/lorefall-codex.XXXXXX")"
trap 'rm -rf "$scratch"' EXIT

# codex の argv を組み立てる(リダイレクトは watchdog 呼び出し側で適用する)。
# 注意: macOS の bash 3.2 + `set -u` では空配列の "${arr[@]}" 展開が unbound エラーになるため、
# 条件付き += で積む(空配列を展開しない)。
codex_argv=(codex exec)
# 対象 repo が git 管理外のときだけ git チェックを飛ばす(管理下なら付けない)。
if ! git -C "$repo_root" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  codex_argv+=(--skip-git-repo-check)
fi
codex_argv+=(
  --cd "$repo_root"
  -s read-only
  -c tools.web_search=true
  -c "model_reasoning_effort=$effort"
  -o "$output_file"
  -)

# watchdog: common.sh があれば lorefall_run_with_timeout(timeout→gtimeout→bash)、無ければ素の timeout。
if command -v lorefall_run_with_timeout >/dev/null 2>&1; then
  lorefall_run_with_timeout "$timeout_sec" "${codex_argv[@]}" \
    < "$prompt_file" > "$scratch/stream.log" 2>&1
  status=$?
else
  timeout "$timeout_sec" "${codex_argv[@]}" \
    < "$prompt_file" > "$scratch/stream.log" 2>&1
  status=$?
fi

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
