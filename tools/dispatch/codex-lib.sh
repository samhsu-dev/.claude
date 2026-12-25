# Shared steps of the codex-*.sh launchers, sourced by them. Service tier and sandbox come from the project's Codex
# profiles (~/.codex/<profile>.config.toml); the launch sets the model (CODEX_MODEL) and the effort.
# A run writes JSONL events (codex exec --json) to <dir>/codex.log and its final message to <dir>/final.txt; a
# <dir>/result.schema.json, when present, constrains that final message (--output-schema).
. "$(dirname "${BASH_SOURCE[0]}")/config.sh"
dispatch_config DISPATCH_RULE_PACK DISPATCH_EVENTS DISPATCH_ROUTE_CHECK DISPATCH_BRIEF_CHECK DISPATCH_PROTECTED_FILES \
  DISPATCH_BUILD_TOOL DISPATCH_IMPL_KINDS DISPATCH_WRITE_KINDS DISPATCH_CODEX_READER_PROFILE DISPATCH_CODEX_IMPL_PROFILE \
  DISPATCH_RETRY_DELAYS DISPATCH_DATA_VOLUME DISPATCH_MIN_FREE_GB DISPATCH_MIN_FREE_GB_REMOTE DISPATCH_LOAD_PER_CORE \
  DISPATCH_IMPL_MAX DISPATCH_WORKTREE_PATTERN
CODEX_RULES=$DISPATCH_RULE_PACK
CODEX_ABSENT=()  # the rule files a worktree lacked before the run (codex_note_absent)
. "$DISPATCH_EVENTS"

# codex_args <dir> <effort>: the exec options every launch shares. It first checks KIND, CODEX_MODEL and the effort
# against the routing table (DISPATCH_ROUTE_CHECK), which also reads the write set of <dir>/PROMPT.md, and ends the
# launcher on a mismatch. An empty CODEX_MODEL or effort ends it too, also under ROUTE_OVERRIDE: the launch names both.
# For an implementation kind the brief check (DISPATCH_BRIEF_CHECK) also gets the launcher's task worktree (W), if it
# has one.
codex_args() {
  [ -n "${CODEX_MODEL:-}" ] && [ -n "${2:-}" ] || { echo "LAUNCH REFUSED (execution.route): set CODEX_MODEL and pass the effort the route of KIND=${KIND:-<unset>} gives; ${DISPATCH_ROUTE_CHECK[*]} print --full lists them" >&2; exit 1; }
  "${DISPATCH_ROUTE_CHECK[@]}" codex "$2" "$1" || exit 1
  # An implementation kind compiles, tests and commits from its first turn and its brief carries the acceptance of
  # its part (integration.part_brief); both hold for a first launch and for a continuation.
  if dispatch_matches "${KIND:-}" "${DISPATCH_IMPL_KINDS[@]}"; then
    case "${0##*/}" in codex-impl.sh|codex-continue.sh) ;; *) echo "LAUNCH REFUSED (integration.part_brief): KIND=$KIND starts with codex-impl.sh or continues with codex-continue.sh; ${0##*/} cannot run $DISPATCH_BUILD_TOOL or commit" >&2; exit 1;; esac
    local own=(); [ "${W:--}" = - ] || own=("$W")
    "${DISPATCH_BRIEF_CHECK[@]}" "$1" ${own[@]+"${own[@]}"} >&2 || exit 1
  fi
  rm -f "$1/receipt.tsv"  # the receipt of an earlier run in this directory names no verdict of this one
  ARGS=(--json --skip-git-repo-check -o "$1/final.txt" -c model_reasoning_effort="\"$2\"" -m "$CODEX_MODEL")
  [ -f "$1/result.schema.json" ] && ARGS+=(--output-schema "$1/result.schema.json")
}

# codex_roots <dir>...: the directories as the value of sandbox_workspace_write.writable_roots.
codex_roots() {
  local out="" p
  for p in "$@"; do out="$out,\"$p\""; done
  printf '[%s]' "${out#,}"
}

# codex_env_args: pass each variable of DISPATCH_BUILD_ENV_VARS, as DISPATCH_BUILD_ENV set it, into the Codex shell.
codex_env_args() {
  local v
  for v in ${DISPATCH_BUILD_ENV_VARS[@]+"${DISPATCH_BUILD_ENV_VARS[@]}"}; do
    ARGS+=(-c "shell_environment_policy.set.$v=\"${!v}\"")
  done
}

# codex_pack_check <worktree>: before the run pack (DISPATCH_RULE_PACK pack), require <worktree> to be the root of a Git
# checkout of the project and to hold the glossary glossary.path names (values of the main checkout; default
# docs/glossary.md), so the pack never points a run at a project or glossary that does not exist.
codex_pack_check() {
  local W top main vf gp
  W=$(cd "$1" 2>/dev/null && pwd -P) && top=$(git -C "$W" rev-parse --show-toplevel 2>/dev/null) && [ "$(cd "$top" && pwd -P)" = "$W" ] || {
    echo "LAUNCH REFUSED (run pack): $1 is no root of a Git checkout; pass the project checkout or a task worktree as <worktree>" >&2; return 1; }
  main=$(dirname "$(git -C "$W" rev-parse --path-format=absolute --git-common-dir)")
  vf=$main/.codex/rules/project/glossary.md; [ -f "$vf" ] || vf=$main/.claude/rules/project/glossary.md
  gp=$(sed -n 's/^- glossary\.path: *\([^ ]*\).*/\1/p' "$vf" 2>/dev/null | head -n 1)
  [ -f "$W/${gp:-docs/glossary.md}" ] || {
    echo "LAUNCH REFUSED (run pack): $W has no glossary ${gp:-docs/glossary.md} (glossary.path); pass a checkout of the project that holds it" >&2; return 1; }
}

# codex_sid <log>: the session id of a run log.
# A log written before the JSONL launchers names it in a `session id:` line.
codex_sid() { { grep -m1 -o '"thread_id":"[0-9a-f-]*"' "$1" | cut -d'"' -f4; grep -m1 -o 'session id: [0-9a-f-]*' "$1" | cut -d' ' -f3; } | head -n 1; }

# codex_capacity_retry <profile> <log> <message> [option...]: while the last run (exit status in rc) stopped on
# "model is at capacity", resume its session after each delay of DISPATCH_RETRY_DELAYS (seconds) with <message>.
codex_capacity_retry() {
  local profile=$1 log=$2 msg=$3 w sid; shift 3
  for w in $DISPATCH_RETRY_DELAYS; do
    [ "$rc" -ne 0 ] && tail -n 8 "$log" | grep -q "model is at capacity" || return 0
    sid=$(codex_sid "$log"); [ -n "$sid" ] || return 0
    echo "capacity stop; resuming $sid after ${w}s"; sleep $w
    codex -p "$profile" exec resume "$sid" "$@" "$msg" < /dev/null >> "$log" 2>&1; rc=$?
  done
}

# codex_note_absent <worktree>: before the run, record in CODEX_ABSENT the rule files <worktree> does not hold.
# codex_finish removes only those: a rule file that was there before this launch belongs to someone else.
codex_note_absent() {
  local f
  CODEX_ABSENT=()
  for f in AGENTS.md rules.json; do
    [ -e "$1/$f" ] || [ -L "$1/$f" ] || CODEX_ABSENT+=("$1/$f")
  done
}

# codex_finish <rundir> <worktree|-> [gate]: report the run, remove the rule files this launch brought into the worktree,
# with "gate" check that the run read every always-active rule file, then write the run receipt <rundir>/receipt.tsv and
# the return event. The receipt is the only completion record a verdict is accepted from: it names the session handle,
# the revision of the worktree (or of CANDIDATE_WT, the checked worktree of a run given "-"), the verdict line (first
# line of final.txt), the exit status and the rules gate; it is written last, by rename.
codex_finish() {
  local R=$1 W=$2 g=- f rev=- verdict
  echo "codex exit=$rc"
  if [ "${3:-}" = gate ]; then python3 "$CODEX_RULES" gate "$R"; g=$?; echo "rules-gate=$g"; fi
  if [ "$W" != - ]; then
    for f in ${CODEX_ABSENT[@]+"${CODEX_ABSENT[@]}"}; do [ -e "$f" ] && { rm "$f"; echo "removed stray $f"; }; done
    git -C "$W" log --oneline -5; git -C "$W" status --short | head -5
  fi
  if [ "$W" != - ]; then rev=$(git -C "$W" rev-parse HEAD 2>/dev/null || echo -)
  elif [ -n "${CANDIDATE_WT:-}" ]; then rev=$(git -C "$CANDIDATE_WT" rev-parse HEAD 2>/dev/null || echo -); fi
  verdict=$(head -n 1 "$R/final.txt" 2>/dev/null | tr '\t' ' ')
  printf 'handle\t%s\nrevision\t%s\nworktree\t%s\nverdict\t%s\nrc\t%s\nrules_gate\t%s\nfinished\t%s\n' \
    "$(codex_sid "$R/codex.log")" "$rev" "$( [ "$W" != - ] && echo "$W" || echo "${CANDIDATE_WT:--}")" "$verdict" "$rc" "$g" \
    "$(date +%FT%T%z)" > "$R/receipt.tsv.tmp" && mv "$R/receipt.tsv.tmp" "$R/receipt.tsv"
  mark_revoked_login "$R"
  ev return "$R" "rc=$rc" "rules-gate=$g" "rev=$rev" "$(printf '%s' "$verdict" | head -c 40 | iconv -c -f UTF-8 -t UTF-8)"
  tail -c 2500 "$R/final.txt"
  [ "$g" = - ] || [ "$g" -eq 0 ] || { echo "RULES GATE FAILED: the run did not read every required rule file; see $R/rules-missing.txt" >&2; return 1; }
}

# mark_revoked_login <rundir>: a run that ended because the provider revoked the sign-in of its host leaves
# ~/.codex/login-revoked there. pick_run_host skips the host while that file is newer than ~/.codex/auth.json; a new
# sign-in rewrites auth.json, so the host is used again without another step. `codex login status` reports a revoked
# sign-in as valid.
mark_revoked_login() {
  [ -n "${RUN_HOST:-}" ] && [ "$RUN_HOST" != local ] || return 0
  grep -q '^{"type":"turn.failed".*refresh token was revoked' "$1/codex.log" 2>/dev/null || return 0
  ssh -o BatchMode=yes -o ConnectTimeout="$DISPATCH_SSH_TIMEOUT" "$RUN_HOST" 'touch ~/.codex/login-revoked' </dev/null
  echo "CODEX SIGN-IN REVOKED on $RUN_HOST: sign in again there; launches skip the host until then" >&2
}

# host_guard: check this machine only for the work it does in the launch, and print the load so the launch log records
# it. A run with RUN_HOST=local builds and tests here: it needs DISPATCH_MIN_FREE_GB free on DISPATCH_DATA_VOLUME and a
# 1-minute load below LOAD_MAX. A run on a remote host builds and tests there (pick_run_host checks that host's memory
# and disk): here it needs only DISPATCH_MIN_FREE_GB_REMOTE for its run directory and pulled commits, and the local load
# does not limit it.
host_guard() {
  local free; free=$(df -g "$DISPATCH_DATA_VOLUME" | awk 'NR==2{print $4}')
  echo "host: free=${free}G load=$(sysctl -n vm.loadavg)"
  local need=$DISPATCH_MIN_FREE_GB; { [ -n "${RUN_HOST:-}" ] && [ "$RUN_HOST" != local ]; } && need=$DISPATCH_MIN_FREE_GB_REMOTE
  [ "${free:-0}" -ge "$need" ] || { echo "LAUNCH REFUSED: ${free}G free on $DISPATCH_DATA_VOLUME (minimum ${need}G); free space first" >&2; return 1; }
  # Past twice the core count a local build slows every run, time-limit tests fail and swap growth takes the free disk.
  local load1 cores max; load1=$(sysctl -n vm.loadavg | awk '{print int($2)}'); cores=$(sysctl -n hw.ncpu)
  max=${LOAD_MAX:-$((cores * DISPATCH_LOAD_PER_CORE))}
  { [ -n "${RUN_HOST:-}" ] && [ "$RUN_HOST" != local ]; } || [ "$load1" -lt "$max" ] || { echo "LAUNCH REFUSED: 1-minute load $load1 on $cores cores (maximum $max); wait for a running run to end" >&2; return 1; }
  # Implementation runs are limited by count as well: a launch of an implementation kind counts the other live launchers that hold a task worktree and refuses at IMPL_MAX.
  if dispatch_matches "${KIND:-}" "${DISPATCH_IMPL_KINDS[@]}"; then
    local live limit=${IMPL_MAX:-$DISPATCH_IMPL_MAX}; live=$(impl_live_count $$)
    echo "implementation runs alive: $live (maximum $limit)"
    [ "$live" -lt "$limit" ] || { echo "LAUNCH REFUSED: $live implementation runs alive (maximum $limit); wait for one to end" >&2; return 1; }
  fi
}

# pick_run_host: an implementation session runs on a remote host unless the launch says RUN_HOST=local, or the project
# configures no remote launcher (DISPATCH_REMOTE). Unset or "auto" sets RUN_HOST to the host with resources that runs
# the most Codex sessions below HOST_SESSIONS (default DISPATCH_HOST_SESSIONS) per host and no gate; among equal counts
# the least loaded host wins. Sessions fill one host before the next, so the other hosts stay free for gates. A launch
# with no such host is refused, never moved to this machine.
# DISPATCH_HOST_SCAN is the host list command: it sets HOSTS_FREE and HOSTS_BUSY (the hosts with resources, least loaded
# first), HOSTS_SEEN (the scan in words) and SSHO (the ssh options).
pick_run_host() {
  if [ ${#DISPATCH_REMOTE[@]} -eq 0 ]; then
    case "${RUN_HOST:-auto}" in auto|local) RUN_HOST=local; return 0;; esac
    echo "LAUNCH REFUSED: RUN_HOST=$RUN_HOST and DISPATCH_CONFIG names no remote launcher (DISPATCH_REMOTE)" >&2; return 1
  fi
  dispatch_require DISPATCH_HOST_SCAN DISPATCH_HOST_SESSIONS DISPATCH_GATE_PATTERN DISPATCH_SSH_TIMEOUT \
    DISPATCH_LAUNCH_CHECK_SECONDS DISPATCH_LOCAL_HOME DISPATCH_REMOTE_HOME
  case "${RUN_HOST:-auto}" in auto) ;; *) return 0;; esac
  eval "$DISPATCH_HOST_SCAN"
  local h n best="" bestn=-1 max=${HOST_SESSIONS:-$DISPATCH_HOST_SESSIONS}
  for h in $HOSTS_FREE $HOSTS_BUSY; do
    # codex-remote-run.sh starts one `codex exec -C <rundir> ` process per session; a launcher shell or wrapper that
    # carries the same text in its command line would count twice, so the count is of distinct run directories.
    # [c]: the pattern does not match the remote shell that runs pgrep. A host that runs a gate
    # (DISPATCH_GATE_PATTERN) answers "gate" and is skipped, and so is one whose sign-in is revoked (mark_revoked_login).
    n=$(ssh "${SSHO[@]}" "$h" '[ ~/.codex/login-revoked -nt ~/.codex/auth.json ] && echo revoked && exit; pgrep -f "'"$DISPATCH_GATE_PATTERN"'" >/dev/null && echo gate || { pgrep -fa "[c]odex exec -C " | sed -n "s/.*[c]odex exec -C \([^ ]*\) .*/\1/p" | sort -u | grep -c .; true; }' </dev/null 2>/dev/null)
    case "$n" in ''|*[!0-9]*) continue;; esac
    # execution.hosts: at most HOST_SESSIONS sessions per host; most sessions first, then lowest load.
    [ "$n" -lt "$max" ] && [ "$n" -gt "$bestn" ] && { best=$h; bestn=$n; }
  done
  [ -n "$best" ] || { echo "LAUNCH REFUSED: no remote host has resources and fewer than $max Codex sessions (${HOSTS_SEEN:-none answered}); RUN_HOST=local runs on this machine" >&2; return 1; }
  RUN_HOST=$best; echo "run host: $RUN_HOST ($bestn Codex sessions there; scan: $HOSTS_SEEN)"
}

# check_remote_session <host> <rundir>: after the launch, the session must be alive on that host.
check_remote_session() {
  ssh -o BatchMode=yes -o ConnectTimeout="$DISPATCH_SSH_TIMEOUT" "$1" "pgrep -f '[c]odex exec -C $2 '" </dev/null >/dev/null 2>&1 ||
    { echo "LAUNCH CHECK FAILED: no session for $2 on $1" >&2; ev note "$2" "launch-check-failed host=$1"; return 1; }
  echo "launch check: session alive on $1"
}

# impl_live_count <own pid>: the live codex-impl.sh and codex-continue.sh launchers that name a task worktree
# (DISPATCH_WORKTREE_PATTERN), without the calling launcher and the subshells it forks (a command substitution has the
# launcher's command line).
impl_live_count() {
  ps -axo pid=,ppid=,command= | awk -v self="$1" -v wt="$DISPATCH_WORKTREE_PATTERN( |\$)" '$1 != self && $2 != self && $3 ~ /bash$/ && /\/codex-(impl|continue)\.sh / && $0 ~ wt {n++} END {print n+0}'
}

# protected_list <outdir> <worktree>: write <outdir>/protected-files.txt, the files the OTHER task worktrees change.
# The launcher computes it, so a brief never carries a hand-made list that includes the run's own files.
protected_list() {
  # A file another running task also changes is no reason to hold a run: both edit it and the later one merges the integration head.
  # The list of those files is kept for the report only; protected-files.txt stays empty.
  "${DISPATCH_PROTECTED_FILES[@]}" | awk -F'\t' -v own="$(basename "$2")" '$1!=own{print $2}' | sort -u > "$1/shared-files.txt"
  : > "$1/protected-files.txt"
  echo "protected files: 0 (files other running tasks also change: $(wc -l < "$1/shared-files.txt" | tr -d ' '), listed in shared-files.txt, editable)"
}
