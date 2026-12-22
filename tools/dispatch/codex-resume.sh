#!/bin/bash
# Resume a Codex run in its own session after it stopped (for example on a server capacity error), with the reader profile.
# Usage: KIND=<kind> CODEX_MODEL=<model> codex-resume.sh <rundir> <effort>   Appends to <rundir>/codex.log; the rules gate reads the whole log.
set -u
. "$(dirname "${BASH_SOURCE[0]}")/codex-lib.sh"
R=$(cd "$1" && pwd -P) || exit 1; E=${2:-}
sid=$(codex_sid "$R/codex.log"); [ -n "$sid" ] || { echo "no session id in $R/codex.log"; exit 2; }
codex_args "$R" "$E"
cd "$R" && codex -p "$DISPATCH_CODEX_READER_PROFILE" exec resume "$sid" "${ARGS[@]}" \
  "The previous turn stopped on a server error. Continue the task of PROMPT.md from where you stopped, reusing the files already in your working directory." \
  < /dev/null >> "$R/codex.log" 2>&1; rc=$?
codex_finish "$R" - gate
