#!/bin/bash
# Launch a Codex implementation run in a task worktree (implementation profile): it edits the worktree, builds and commits
# on its own branch.
# Usage: KIND=<kind> CODEX_MODEL=<model> [RUN_HOST=auto|<remote host>|local] codex-impl.sh <rundir> <worktree> <effort>
# (rundir holds PROMPT.md; output in rundir; kind, model and effort from execution.route.*)
# The session runs on a remote host by default (pick_run_host of codex-lib.sh); only RUN_HOST=local, or a project without
# a remote launcher, runs it here.
# Writable: the run directory, the directory that holds the worktree, the repository's git directory, the run roots and the
# implementation roots of the configuration. Codex makes the gitdir of a writable root's own .git read-only, so the
# worktree itself is never a root; the prompt keeps the run in its worktree and forbids push, fetch, merge and rebase. The
# shell gets the variables of DISPATCH_BUILD_ENV_VARS, so no build reuses a daemon that another run's sandbox started.
set -u
. "$(dirname "${BASH_SOURCE[0]}")/codex-lib.sh"
R=$(cd "$1" && pwd -P) || exit 1; W=$(cd "$2" && pwd -P) || exit 1; E=${3:-}
G=$(cd "$W" && cd "$(git rev-parse --git-common-dir)" && pwd -P) || exit 1
pick_run_host || exit 1
"$DISPATCH_DIR/codex-quota.sh" --guard && host_guard || exit 1
[ -z "${DISPATCH_BUILD_ENV:-}" ] || . "$DISPATCH_BUILD_ENV"
codex_pack_check "$W" || exit 1
python3 "$CODEX_RULES" pack "$R" "$W" --lean || exit 1
codex_args "$R" "$E"
ARGS+=(-c "sandbox_workspace_write.writable_roots=$(codex_roots "${W%/*}" "$G" ${DISPATCH_RUN_ROOTS[@]+"${DISPATCH_RUN_ROOTS[@]}"} ${DISPATCH_IMPL_ROOTS[@]+"${DISPATCH_IMPL_ROOTS[@]}"})")
codex_env_args
protected_list "$R" "$W"
ev launch "$R" impl "wt=$W" "host=$RUN_HOST"
codex_note_absent "$W"
if [ "$RUN_HOST" != local ]; then
  # The session, its builds and its commits run on RUN_HOST (DISPATCH_REMOTE); the event stream is written here.
  from=$DISPATCH_LOCAL_HOME; to=$DISPATCH_REMOTE_HOME  # variables: bash 3.2 keeps the backslashes of an escaped replacement text
  RA=("${ARGS[@]//$from/$to}")
  for kv in ${DISPATCH_REMOTE_SESSION_ENV[@]+"${DISPATCH_REMOTE_SESSION_ENV[@]}"}; do
    RA+=(-c "shell_environment_policy.set.${kv%%=*}=\"${kv#*=}\"")
  done
  "${DISPATCH_REMOTE[@]}" push "$RUN_HOST" "$R" "$W" || exit 1
  "${DISPATCH_REMOTE[@]}" exec "$RUN_HOST" "$R" "${RA[@]}" > "$R/codex.log" 2>&1 & xp=$!
  sleep "$DISPATCH_LAUNCH_CHECK_SECONDS"; kill -0 "$xp" 2>/dev/null && check_remote_session "$RUN_HOST" "$R"
  wait "$xp"; rc=$?
  "${DISPATCH_REMOTE[@]}" pull "$RUN_HOST" "$R" "$W" || rc=1
else
cd "$R" && codex exec -C "$R" -p "$DISPATCH_CODEX_IMPL_PROFILE" "${ARGS[@]}" "$(cat "$R/PROMPT.md")" < /dev/null > "$R/codex.log" 2>&1; rc=$?
codex_capacity_retry "$DISPATCH_CODEX_IMPL_PROFILE" "$R/codex.log" "The previous turn stopped on a server error. Continue the task of PROMPT.md from where you stopped; your worktree changes and out.md are kept." "${ARGS[@]}"
fi
codex_finish "$R" "$W" gate
