## Dispatch

1. Select Simple, Routine or Full under Task Modes in `../SKILL.md`. Apply `rules/workflow/multi-agent.md` to direct work and use the resident holding the context for delegated work subject to the fresh context requirements below. Before adding a board row or launching a run, search every open board row and open question for a shared root cause, decided sentence, input or write set, and record that search in the request: each open row that shares one, or that no row does. Attach each symptom test to the row that implements its decided sentence. Merge rows sharing a root cause and acceptance goal into one independently deliverable row, preserving every acceptance item; order a row that needs another's result after it; record the choice with its reason. Open rows are taken in the order `integration.dispatch_order` states when it is configured.
2. Parallelize across independent tasks; run the stages of one task in one session.
3. Keep one agent loop. Start a separate run for one of:
   1. an initial independent review of each diff or a refutation, which requires fresh context. Resume a reviewer only for rechecks of that diff.
   2. a task with fixed inputs whose write set is disjoint from every running task's;
   3. context the main agent must not hold, whose result fits a one-screen summary.
4. Give a change that requires seeing several files at once (deduplication, conflict resolution, a cross-file rename, a corpus-wide edit) to one run.
5. Size tasks as independently checkable results. Reuse established context and evidence; keep the task and agent across a context compaction.
6. Launch a task beside others only when its board row records each check:
   1. Every user-decidable decision it implements is recorded.
   2. Its write set is prepared and approved before the session edits, and disjoint from every running task's write set, compared by file, where two edits of one shared file that touch disjoint sections count as disjoint; the comparison is repeated before the write set widens.
   3. Each consumed contract has merged into `integration.branch` or comes from a named revision permitted by `integration.candidate_base`. Merge the dependency first. If the candidate fails, restart dependent work from its corrected revision.
   4. Its result is checkable by the checks required for its task mode.
7. Hold a task that fails a check, or add it to the chain that owns its files. Launch a task that passes the checks of step 6 when its expected speed or quality gain exceeds its coordination cost and `integration.write_concurrency` and the configured token, compute and spending limits admit it; otherwise queue it.
   - Whenever a run ends or a branch merges, recheck each held row whose write set, dependency or hold cause that run or merge touches, against the current diffs, for a shared cause, a satisfied dependency, a smaller delivery and newly available disjoint work. A shared file whose two edits touch disjoint sections does not block; a hold whose cause is gone is released.
   - While a task waits, its read-only preparation (an inventory, a brief, a site list) runs ahead, or as `execution.prep` states when it is configured.
8. Apply `workflow/change-policy.md` Outcome and Scope before dispatch. A Simple request supplies inputs, allowed edits and a completion check in a short message. For Routine or Full, write the brief under Context Economy in `../SKILL.md` with the task inputs, the project root, the glossary path (`communication/terminology.md` Established Terms), the write set, the protected files (the files another running task writes, computed at launch), the rules by owner path and the return fields. Route a required command the run's sandbox or allowlist refuses to the executor authorized to run it. For each function, type or property whose signature or behavior the task changes, search its callers, implementers and overrides; put each file found in the brief's write set, or state in the brief the reason that file needs no edit.
9. Quote in the brief, with path and line, every decided document sentence the task implements, and cite each rule by its owner path.
   - Name a related decision by its ID and landing path:line. Read the decision log only to trace why a rule holds or to prepare a new decision, by the main agent or under skill `decisions`.
   - Check the implemented decisions against entries governing the same affected contract. Reuse established evidence; contradictory requirements for one input go to the user before dependent work starts.
   - Update owning text when its meaning changes. Independent specification review applies to Full; an unchanged approved specification is reused.
10. Write the run registry row before launch: handle, task, model and effort, branch, progress file, status and next action. A gate the main agent launches and awaits itself gets its row once, when it ends, with its result.
11. Launch through the host's agent tool or a tracked background command, and keep its handle for follow-up and completion notifications. Launch each run directly; wait for its completion notification.
12. Give a research run that lacks a tool the exported source material.
