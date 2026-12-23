#!/bin/bash
# Launch a Codex run that writes into a worktree while its rules stay outside the repository (reader profile).
# Usage: KIND=<kind> CODEX_MODEL=<model> codex-writer.sh <rundir> <worktree> <effort> [extra-dir]   (rundir holds PROMPT.md; output in rundir; extra-dir is a second writable directory)
set -u
. "$(dirname "${BASH_SOURCE[0]}")/codex-lib.sh"
R=$(cd "$1" && pwd -P) || exit 1; W=$2; E=${3:-}; X=${4:-}
# <worktree> is a checkout of the project, or a records directory under DISPATCH_RUNS (a bookkeeping run, which uses no
# worktree). For a records directory the rules come from the project checkout DISPATCH_PROJECT, the directory is only
# made writable, and the run is finished without a worktree: no rule file is placed in it and no revision is recorded.
PW=$W; FW=$W
dispatch_require DISPATCH_PROJECT DISPATCH_RUNS
Wabs=$(cd "$W" 2>/dev/null && pwd -P) || { echo "LAUNCH REFUSED: $W is no directory" >&2; exit 1; }
top=$(git -C "$Wabs" rev-parse --show-toplevel 2>/dev/null) || top=""
main=""; [ -z "$top" ] || main=$(cd "$(dirname "$(git -C "$Wabs" rev-parse --path-format=absolute --git-common-dir)")" && pwd -P)
if [ -z "$top" ] || [ "$(cd "$top" && pwd -P)" != "$Wabs" ] || [ "$main" != "$(cd "$DISPATCH_PROJECT" && pwd -P)" ]; then
  case "$Wabs/" in
    "$(cd "$DISPATCH_RUNS" && pwd -P)"/*) PW=$DISPATCH_PROJECT; FW=-; W=$Wabs ;;
    *) echo "LAUNCH REFUSED: $W is neither a checkout of $DISPATCH_PROJECT nor a directory under $DISPATCH_RUNS" >&2; exit 1 ;;
  esac
fi
codex_pack_check "$PW" || exit 1
python3 "$CODEX_RULES" pack "$R" "$PW" || exit 1
"$DISPATCH_DIR/codex-quota.sh" --guard && host_guard || exit 1
codex_args "$R" "$E"
ev launch "$R" reader "wt=$W"
[ "$FW" = - ] || codex_note_absent "$W"
ADD=(); for d in ${DISPATCH_RUN_ROOTS[@]+"${DISPATCH_RUN_ROOTS[@]}"}; do ADD+=(--add-dir "$d"); done
codex exec -C "$R" -p "$DISPATCH_CODEX_READER_PROFILE" --add-dir "$W" ${X:+--add-dir "$X"} ${ADD[@]+"${ADD[@]}"} "${ARGS[@]}" "$(cat "$R/PROMPT.md")" < /dev/null > "$R/codex.log" 2>&1; rc=$?
codex_finish "$R" "$FW" gate
