#!/bin/bash
# Launch a read-only Codex research run with live web search (research profile): it writes only in its run directory and the run roots.
# Usage: codex-research.sh <rundir> <worktree> [effort]   (rundir holds PROMPT.md; output in rundir)
. "$(dirname "${BASH_SOURCE[0]}")/config.sh"
dispatch_config DISPATCH_CODEX_RESEARCH_PROFILE
CODEX_PROFILE=$DISPATCH_CODEX_RESEARCH_PROFILE exec "$DISPATCH_DIR/codex-reader.sh" "$@"
