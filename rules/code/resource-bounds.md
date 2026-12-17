---
paths:
  - "**/*.{py,ts,tsx,js,jsx,go,rs,java,cpp,c,cs,rb,swift,kt,php,sh}"
---

# Resource Bounds and Timeouts

---

## Where the Bound Lives

- Bound cost through input scope, file count, item count or granularity, never through a kill deadline.
- A deadline that kills a process producing all-or-nothing output is forbidden on a mandatory step.

## Liveness Backstops

- A hard-kill deadline is never a per-run configuration setting.
- One liveness backstop per unit of work. When an external or enclosing timeout bounds total runtime, inner steps set no fixed sub-deadline; the outer bound reaps a wedged process.

## Degradation

- Degradation of a mandatory step produces a cheaper-but-complete result. Skipping the step or continuing with empty output is failure, not degradation.
- A step is mandatory when the operation cannot finish without its output. Identify mandatory steps before adding a bound.

## Sub-Tool Limits

- Use a sub-tool's own per-unit limits (per-file timeout, per-item budget) that skip the slow unit and return partial results, in place of an external kill of the whole sub-tool that returns nothing.
- A mandatory step whose per-unit limit skips units counts as complete, reports each skipped unit as a warning, and lists every skipped unit in its summary record; it counts as failed only when no unit was processed. Keep partial output and report recoverable per-unit errors as warnings. Whole-tool failure is fatal. A mandatory operation still has to meet Degradation.
