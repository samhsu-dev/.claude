#!/bin/bash
# Launch a read-only Antigravity run: search, log reading, investigation, gap plan or re-review. It writes nothing;
# the launcher saves its reply to <rundir>/final.txt.
# Usage: KIND=<kind> AGY_MODEL=<model> agy-reader.sh <rundir> [seconds]
#   rundir holds PROMPT.md; kind and model from the agy alternatives of execution.route.<kind> ; seconds is the time limit
#   (default DISPATCH_AGY_READ_SECONDS).
set -u
. "$(dirname "${BASH_SOURCE[0]}")/agy-lib.sh"
dispatch_require DISPATCH_AGY_READ_SECONDS
R=$(cd "$1" && pwd -P) || exit 1; T=${2:-$DISPATCH_AGY_READ_SECONDS}
[ -s "$R/PROMPT.md" ] || { echo "LAUNCH REFUSED: $R/PROMPT.md is missing or empty" >&2; exit 1; }
agy_route
"$DISPATCH_DIR/agy-quota.sh" --guard || exit 1
rm -f "$R/receipt.tsv"
ev launch "$R" agy-reader "kind=$KIND" "model=$AGY_MODEL"
cd "$R" && agy -p "$(agy_brief "$R")" --model "$AGY_MODEL" --add-dir "$PROJECT" --add-dir "$RUNS" \
  --output-format json --print-timeout "${T}s" < /dev/null > "$R/agy.json" 2> "$R/agy.err"; rc=$?
agy_finish "$R"
