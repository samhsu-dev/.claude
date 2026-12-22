#!/bin/bash
# Prints the Codex weekly quota as the latest Codex session records it: "used <percent> resets <time>".
# With --guard, exits 1 when the used percent has reached LIMIT (CODEX_LIMIT, default DISPATCH_CODEX_LIMIT) or no recent
# session records the quota: a Codex launch then waits.
. "$(dirname "${BASH_SOURCE[0]}")/config.sh"
dispatch_config DISPATCH_CODEX_LIMIT DISPATCH_CODEX_SESSION_DIR
LIMIT=${CODEX_LIMIT:-$DISPATCH_CODEX_LIMIT}
# A session that has just started holds no quota record yet, so the newest record among the 20 latest sessions is read.
used=; reset=
while IFS= read -r f; do
  read -r used reset <<< "$(grep -o '"used_percent":[0-9.]*,"window_minutes":10080,"resets_at":[0-9]*' "$f" 2>/dev/null | tail -1 \
    | sed -E 's/.*"used_percent":([0-9.]+).*"resets_at":([0-9]+)/\1 \2/')"
  [ -n "$used" ] && break
done < <(ls -t "$DISPATCH_CODEX_SESSION_DIR"/*/*/*/*.jsonl 2>/dev/null | head -20)
if [ -z "$used" ]; then
  echo "used unknown"
  [ "${1:-}" = "--guard" ] && { echo "codex quota guard: no recent session records the quota; launch refused"; exit 1; }
  exit 0
fi
echo "used $used resets $(date -r "$reset" '+%Y-%m-%d %H:%M')"
if [ "${1:-}" = "--guard" ] && awk -v u="$used" -v l="$LIMIT" 'BEGIN{exit !(u >= l)}'; then
  echo "codex quota guard: used $used >= $LIMIT; launch refused (CODEX_LIMIT overrides)"; exit 1
fi
exit 0
