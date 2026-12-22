#!/bin/bash
# Continue an earlier read-only Antigravity conversation with a new question, so its context is reused.
# Usage: KIND=<kind> AGY_MODEL=<model> agy-continue.sh <earlier-rundir> <outdir> [seconds]
#   earlier-rundir: the run whose agy.json names the conversation; outdir holds the new PROMPT.md and receives final.txt.
set -u
. "$(dirname "${BASH_SOURCE[0]}")/agy-lib.sh"
dispatch_require DISPATCH_AGY_READ_SECONDS
S=$(cd "$1" && pwd -P) || exit 1; O=$(cd "$2" && pwd -P) || exit 1; T=${3:-$DISPATCH_AGY_READ_SECONDS}
[ -s "$O/PROMPT.md" ] || { echo "LAUNCH REFUSED: $O/PROMPT.md is missing or empty" >&2; exit 1; }
cid=$(agy_cid "$S/agy.json"); [ -n "$cid" ] || { echo "no conversation id in $S/agy.json" >&2; exit 1; }
agy_route
"$DISPATCH_DIR/agy-quota.sh" --guard || exit 1
rm -f "$O/receipt.tsv"
ev launch "$O" agy-continue "from=$S" "kind=$KIND" "model=$AGY_MODEL"
cd "$O" && agy --conversation "$cid" -p "$(agy_brief "$O")" --model "$AGY_MODEL" --add-dir "$PROJECT" --add-dir "$RUNS" \
  --output-format json --print-timeout "${T}s" < /dev/null > "$O/agy.json" 2> "$O/agy.err"; rc=$?
agy_finish "$O"
