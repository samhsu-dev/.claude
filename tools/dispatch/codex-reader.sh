#!/bin/bash
# Launch a read-only Codex review or analysis run (reader profile): it writes only in its run directory and the run roots.
# Usage: KIND=<kind> CODEX_MODEL=<model> codex-reader.sh <rundir> <worktree> <effort>   (rundir holds PROMPT.md; output in rundir;
# kind, model and effort from execution.route.*)
set -u
. "$(dirname "${BASH_SOURCE[0]}")/codex-lib.sh"
R=$(cd "$1" && pwd -P) || exit 1; W=$2; E=${3:-}; P=${CODEX_PROFILE:-$DISPATCH_CODEX_READER_PROFILE}
"$DISPATCH_DIR/codex-quota.sh" --guard || exit 1
codex_pack_check "$W" || exit 1
python3 "$CODEX_RULES" pack "$R" "$W" || exit 1
codex_args "$R" "$E"
ADD=(); for d in ${DISPATCH_RUN_ROOTS[@]+"${DISPATCH_RUN_ROOTS[@]}"}; do ADD+=(--add-dir "$d"); done
codex exec -C "$R" -p "$P" ${ADD[@]+"${ADD[@]}"} "${ARGS[@]}" "$(cat "$R/PROMPT.md")" < /dev/null > "$R/codex.log" 2>&1; rc=$?
codex_capacity_retry "$P" "$R/codex.log" "The previous turn stopped on a server error. Continue the task of PROMPT.md from where you stopped, reusing the files already in your working directory." "${ARGS[@]}"
codex_finish "$R" - gate
