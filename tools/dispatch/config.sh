# Loads the project values of the dispatch scripts, sourced by each of them. DISPATCH_CONFIG names the project's
# configuration file, a file of shell assignments; no script has a default for a value it holds.
DISPATCH_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

# dispatch_require <name>...: end the script when the configuration lacks one of the named values.
dispatch_require() {
  local v
  for v in "$@"; do
    [ -n "${!v:-}" ] || { echo "LAUNCH REFUSED: DISPATCH_CONFIG=$DISPATCH_CONFIG lacks $v" >&2; exit 1; }
  done
}

# dispatch_config <name>...: source DISPATCH_CONFIG and require the named values. A value the configuration does not
# assign stays unset or empty: nothing of the caller's environment stands in for it.
dispatch_config() {
  [ -n "${DISPATCH_CONFIG:-}" ] || { echo "LAUNCH REFUSED: DISPATCH_CONFIG is unset; set it to the project's dispatch.env" >&2; exit 1; }
  [ -f "$DISPATCH_CONFIG" ] || { echo "LAUNCH REFUSED: DISPATCH_CONFIG=$DISPATCH_CONFIG is no file" >&2; exit 1; }
  export DISPATCH_CONFIG
  local v
  for v in $(compgen -v DISPATCH_); do
    case $v in DISPATCH_CONFIG|DISPATCH_DIR) ;; *) unset "$v";; esac
  done
  # the lists a project may leave out, empty when it does
  DISPATCH_BUILD_ENV_VARS=() DISPATCH_RUN_ROOTS=() DISPATCH_IMPL_ROOTS=()
  DISPATCH_REMOTE=() DISPATCH_REMOTE_SESSION_ENV=() DISPATCH_REMOTE_EXPORTS=()
  . "$DISPATCH_CONFIG"
  dispatch_require "$@"
}

# dispatch_matches <word> <glob>...: true when <word> matches one of the globs.
dispatch_matches() {
  local w=$1 p; shift
  for p in "$@"; do case $w in $p) return 0;; esac; done
  return 1
}
