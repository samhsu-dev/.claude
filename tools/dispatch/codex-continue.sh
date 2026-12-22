#!/bin/bash
# Continue an earlier Codex session with a new task, so the session's context is reused instead of rebuilt
# (implementation profile).
# Usage: KIND=<kind> CODEX_MODEL=<model> codex-continue.sh <session-rundir> <outdir> <worktree|-> <effort>
#   session-rundir: the run whose codex.log names the session; it stays writable, so the session keeps appending its progress file there.
#   outdir holds the new PROMPT.md and receives final.txt.
#   worktree: given → the session may write it, the repository's git directory and the configured roots (implementation);
#             "-" → it writes only outdir and the run roots (review, analysis); a review sets CANDIDATE_WT=<checked worktree>
#             so its receipt names the revision it checked.
# A continuation runs on this machine, and so do the builds of its shell. Where the project configures a remote launcher,
# an implementation continuation with a worktree is therefore refused unless RUN_HOST=local: commit the session's work as
# `wip:` and start a remote session with codex-impl.sh whose brief names the earlier progress file.
set -u
. "$(dirname "${BASH_SOURCE[0]}")/codex-lib.sh"
S=$(cd "$1" && pwd -P) || exit 1; O=$(cd "$2" && pwd -P) || exit 1; W=${3:--}; E=${4:-}
if dispatch_matches "${KIND:-}" "${DISPATCH_WRITE_KINDS[@]}" && [ ${#DISPATCH_REMOTE[@]} -gt 0 ]; then
  [ "$W" = - ] || [ "${RUN_HOST:-}" = local ] || {
    echo "LAUNCH REFUSED: a continuation builds on this machine; commit the work as wip: and start codex-impl.sh (remote by default) with a brief naming $S/progress.md, or set RUN_HOST=local" >&2; exit 1; }
fi
sid=$(codex_sid "$S/codex.log"); [ -n "$sid" ] || { echo "no session id in $S/codex.log"; exit 1; }
if [ "$W" = - ]; then ROOTS=$(codex_roots "$O" "$S" ${DISPATCH_RUN_ROOTS[@]+"${DISPATCH_RUN_ROOTS[@]}"})
else W=$(cd "$W" && pwd -P) || exit 1; G=$(cd "$W" && cd "$(git rev-parse --git-common-dir)" && pwd -P) || exit 1
  ROOTS=$(codex_roots "$O" "$S" "${W%/*}" "$G" ${DISPATCH_RUN_ROOTS[@]+"${DISPATCH_RUN_ROOTS[@]}"} ${DISPATCH_IMPL_ROOTS[@]+"${DISPATCH_IMPL_ROOTS[@]}"}); fi
"$DISPATCH_DIR/codex-quota.sh" --guard && host_guard || exit 1
[ -z "${DISPATCH_BUILD_ENV:-}" ] || . "$DISPATCH_BUILD_ENV"
codex_args "$O" "$E"
ARGS+=(-c "sandbox_workspace_write.writable_roots=$ROOTS")
codex_env_args
[ "$W" = - ] || protected_list "$O" "$W"
ev launch "$O" continue "from=$S" "wt=$W"
[ "$W" = - ] || codex_note_absent "$W"
printf '{"type":"thread.started","thread_id":"%s","continued_from":"%s"}\n' "$sid" "$S" > "$O/codex.log"
cd "$O" && codex -p "$DISPATCH_CODEX_IMPL_PROFILE" exec resume "$sid" "${ARGS[@]}" "$(cat "$O/PROMPT.md")" < /dev/null >> "$O/codex.log" 2>&1; rc=$?
codex_capacity_retry "$DISPATCH_CODEX_IMPL_PROFILE" "$O/codex.log" "The previous turn stopped on a server error. Continue the task of $O/PROMPT.md from where you stopped." "${ARGS[@]}"
codex_finish "$O" "$W"
