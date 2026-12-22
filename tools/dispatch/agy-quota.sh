#!/bin/bash
# Prints the Antigravity quota of the configured model group (DISPATCH_AGY_QUOTA_GROUP):
# "<group> 5h <percent left> weekly <percent left> resets <time>".
# With --guard, exits 1 when either bucket has less than FLOOR percent left (AGY_FLOOR, default DISPATCH_AGY_FLOOR): a
# launch then waits.
. "$(dirname "${BASH_SOURCE[0]}")/config.sh"
dispatch_config DISPATCH_AGY_FLOOR DISPATCH_AGY_QUOTA_GROUP
FLOOR=${AGY_FLOOR:-$DISPATCH_AGY_FLOOR}
out=$(agy -p "/usage" --output-format json 2>/dev/null) || { echo "antigravity quota unknown (agy failed)"; [ "${1:-}" = "--guard" ] && exit 1; exit 0; }
printf '%s' "$out" | python3 -c '
import json, sys
floor, guard, group = float(sys.argv[1]), sys.argv[2] == "--guard", sys.argv[3]
try:
    groups = json.load(sys.stdin)["command"]["data"]["groups"]
    b = {x["window"]: x for g in groups if g["name"].startswith(group) for x in g["buckets"]}
    h, w = b["5h"]["remaining_fraction"] * 100, b["weekly"]["remaining_fraction"] * 100
except (KeyError, ValueError, TypeError):
    print("antigravity quota unknown (unexpected /usage output)"); sys.exit(1 if guard else 0)
print("%s 5h %.1f weekly %.1f resets %s" % (group.lower(), h, w, b["weekly"].get("reset_time", "?")))
if guard and min(h, w) < floor:
    print(f"antigravity quota guard: {min(h, w):.1f} percent left < {floor:g}; launch refused (AGY_FLOOR overrides)"); sys.exit(1)
' "$FLOOR" "${1:-}" "$DISPATCH_AGY_QUOTA_GROUP"
