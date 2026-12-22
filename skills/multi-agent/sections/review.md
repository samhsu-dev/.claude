## Review

Before each review round, classify the pending diff under Task Modes in `../SKILL.md`.

Require an independent review of Full changes in both implementation and verification. Apply project review triggers within Full. Perform verification acceptance separately in every mode.

| Task mode | Check |
|---|---|
| Simple | Resident verifies the requested result; main agent checks the returned evidence |
| Routine | Implementer checks affected behavior; main agent inspects the diff and evidence; an unresolved correctness or security risk escalates that part to Full |
| Full | One independent review against accepted contracts and behavioral evidence; fixes within unchanged contracts take reproduction, applicable gate and main-agent diff checks |

- Every mode retains required repository and integration checks. Rerun affected checks after changes or new failures.
- Run a review at `execution.review.<difficulty>` of its board row, and the first full review of a change to a semantic sentence of an `algorithm.core_principles` entry at the last entry of `execution.review.levels`.
- When a later review or run finds an S1 finding that an earlier review of the same module missed, raise that module's review effort one entry of `execution.review.levels` for its next tasks, up to the last entry, and record the raised level in the ledger.
- Use the Review Checklist of skill `chain-session` for findings and `integration.merge_bar` for the acceptance verdict; without that value the verdict follows the merge criterion below. The reviewer brief names both and lists only the task's real inputs as acceptance criteria.
- Accept a review or acceptance verdict only from the completed run's result for the candidate revision and the gate evidence that result cites.
- For each FIX-FIRST finding record the affected task goal and demonstrated effect on the board row before assigning a repair. Route findings that do not block the merge under the scope rule below.
- The fix round resumes the implementing session and hands it the review report's path. The re-check resumes the same review session over the fix diff only; a new review session starts only when that session cannot be resumed. A question of the fixer about a finding goes to the review session that holds it.
- While a replacement is pending, block any S1 or S2 defect the diff introduces in the implementation being replaced. For other findings, block a merge by `integration.merge_bar` when it is configured; otherwise block it for a regression against the integration head or for a failure of the branch to implement on ordinary inputs the decided sentence it claims, until a scoped repair or an independently correct split removes the cause.
- Merge an uncovered input whose result is no worse than the integration head's with the branch as one disabled test that reproduces and names the fault and one Open Gaps line in the owning design document. Enable a reproduction that passes and give it no gap line. Correct a wrong document or comment sentence in the branch with no further review round.
- For design checks, after two complete rounds on the same design, block only defects introduced by the change and record pre-existing findings separately.
- For acceptance, after two returns on the same result, classify each open item by the merge criterion above and skill `decisions` Authority, run one closing round on the blocking items the agent owns, and send only user-decidable questions to the user; when a project `integration` value stops repairs after two failed acceptance rounds, that value replaces the closing round. Split or stop the remaining result when an agent-owned blocking item survives the closing round; return a fix that needs a new dependency or module to the main agent as a scope question under Boundary Questions.
- Route a finding outside the write set and each finding the merge criterion does not block by `integration.scope_control` when it is configured, otherwise by the project's acceptance criteria: join a finding that shares an open task's cause to that task as an acceptance item with its reproducing input as a test of that task, and record an unrelated improvement as its own row.
