#!/bin/bash
# Launch a Codex run that writes into a worktree while its rules stay outside the repository (reader profile).
# Usage: KIND=<kind> CODEX_MODEL=<model> codex-writer.sh <rundir> <worktree> <effort> [extra-dir]   (rundir holds PROMPT.md; output in rundir; extra-dir is a second writable directory)
set -u
. "$(dirname "${BASH_SOURCE[0]}")/codex-lib.sh"
R=$(cd "$1" && pwd -P) || exit 1; W=$2; E=${3:-}; X=${4:-}
codex_pack_check "$W" || exit 1
python3 "$CODEX_RULES" pack "$R" "$W" || exit 1
"$DISPATCH_DIR/codex-quota.sh" --guard && host_guard || exit 1
codex_args "$R" "$E"
ev launch "$R" reader "wt=$W"
codex_note_absent "$W"
ADD=(); for d in ${DISPATCH_RUN_ROOTS[@]+"${DISPATCH_RUN_ROOTS[@]}"}; do ADD+=(--add-dir "$d"); done
codex exec -C "$R" -p "$DISPATCH_CODEX_READER_PROFILE" --add-dir "$W" ${X:+--add-dir "$X"} ${ADD[@]+"${ADD[@]}"} "${ARGS[@]}" "$(cat "$R/PROMPT.md")" < /dev/null > "$R/codex.log" 2>&1; rc=$?
codex_finish "$R" "$W" gate
