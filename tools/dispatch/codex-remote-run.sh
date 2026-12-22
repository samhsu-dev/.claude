#!/bin/bash
# Runs on a remote host, started by the remote launcher: one `codex exec` in the run directory with the options the local
# launcher built (codex-args.bin, NUL-separated). The builds of this run happen on this host.
# usage: codex-remote-run.sh <rundir>
. "$(dirname "${BASH_SOURCE[0]}")/config.sh"
dispatch_config DISPATCH_CODEX_IMPL_PROFILE
R=${1:?usage: codex-remote-run.sh <rundir>}
cd "$R" || exit 2
[ -z "${DISPATCH_REMOTE_LINK:-}" ] || { dispatch_require DISPATCH_REMOTE_LINK_TARGET; ln -sfn "$DISPATCH_REMOTE_LINK_TARGET" "$DISPATCH_REMOTE_LINK"; }
export PATH="${DISPATCH_REMOTE_PATH:+$DISPATCH_REMOTE_PATH:}$PATH"
[ ${#DISPATCH_REMOTE_EXPORTS[@]} -eq 0 ] || export "${DISPATCH_REMOTE_EXPORTS[@]}"
mapfile -d '' A < "$R/codex-args.bin"
exec codex exec -C "$R" -p "$DISPATCH_CODEX_IMPL_PROFILE" "${A[@]}" "$(cat "$R/PROMPT.md")" < /dev/null
