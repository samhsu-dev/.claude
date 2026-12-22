---
name: multi-agent
description: Coordinate delegated runs as the main agent. Use before dispatching, briefing or resuming a run, choosing a review, merging a branch, after a module's documents are revised, at consolidation, or after compaction.
---

Coordinate delegated work as the main agent. Hard limits: `rules/workflow/multi-agent.md`. Parameters `integration` and `execution` come from the project rule files `integration.md` and `execution.md` under `rules/project/`, and `algorithm.core_principles` from `decisions.md`; read those three files before the first dispatch.

## Roles

| Role | Scope |
|---|---|
| Main agent | Manages: sets outcomes and priorities, dispatches, decides, accepts results, integrates and talks with the user. Delegates execution and record upkeep. |
| Resident agent | Holds one standing responsibility in a reused context (simple work, bookkeeping, one module's chain or rechecks of one diff) and takes its queued tasks in order. |
| Chain session | Carries related routine or full-process tasks in a reused context and assigned worktree. |
| Reviewer | Checks a finished diff against the decided documents and program output. Read-only. |
| Refutation | Tries to refute a user-decidable draft in a fresh context. Read-only. |
| New reader | Reads a module's revised documents as a reader new to the repository. Read-only. |

## Task Modes

| Mode | Applies when | Required work |
|---|---|---|
| Simple | Inputs and expected result are explicit; no design choice or shared behavior changes | Resident agent executes, checks the result and reports briefly |
| Routine | Established contracts or bounded local design determine the result; no complex core change | Reuse the owning chain context; implement, run affected checks and let the main agent inspect the diff |
| Full | Complex work changes core semantics, architecture, termination or security contracts, or resolves a substantive conflict in those contracts | Affected design stages, implementation and independent review; refutation only for unresolved user-decidable core choices |

- Select the mode from the current unit's uncertainty and consequences, by the Applies-when column alone.
- Escalate the part that meets a higher mode's criteria; retain completed work and continue independent items.
- A branch carries one independently deliverable behavior, also when one context carries several branches.
- Only Full runs a separate design, refutation or independent review run; a Simple or Routine task passes the affected Pipeline phases of skill `chain-session` in its own session. The design check a project `execution.design.check` value requires runs in every mode.

## Context Economy

- Keep one resident agent per standing responsibility outside independent review and refutation while its context stays useful. For resident work, resolve a task's module and role from its board write set and the resident registry `execution.resident` names, and resume that resident; start a new agent when no resident covers them, when the resident cannot be resumed, or when the handoff costs less than the stale context, and record the replacement in that registry.
- A brief states the purpose, the outcome as an independently deliverable result, acceptance checks, the tool and write boundaries, the effort level, dependencies, input revision and the change since that agent's last task. It references readable content by path and section and inlines only the decided sentences and changes needed to interpret the task.
- A result returns outcome, commit, checks and open items. Detail stays in the run directory; another agent receives its path.
- A resident that restarts or is replaced under the conditions above leaves a handoff file in its run directory.
- A read-only run whose result is an edit of the files it read continues in the same session under a write profile; a new session takes the edit only for independence (review, refutation, new reader), an exhausted context, or parallel write sets one session cannot carry. Reproduce a defect row on the current integration head inside that row's preparation session and record the input and result before the first edit; close the row, or add regression coverage, when it no longer reproduces.
- The implementing session fixes a reviewed diff; the reviewer stays read-only. A read-only audit of documents applies its own findings, continued under a write profile one document area at a time after the running writers of that area; a finding that changes the meaning of a decided sentence goes to the main agent before the edit.
- Run an audit of code or documents as a subagent run that reads each assigned file from its first line to its last, in slices when the files exceed one context, and lists each file and line range read in a coverage file of its run directory. A text search is no audit; it only finds the callers of a symbol the run has read.

## Read before

Read a section in full before its event, not from memory; the files are under `${CLAUDE_SKILL_DIR}/sections/`.

| Heading | File | Read before |
|---|---|---|
| Main Agent | `sections/main-agent.md` | accepting a result, answering a resident or reporting to the user |
| Dispatch | `sections/dispatch.md` | launching or briefing a run |
| Dispatch Order | `sections/dispatch-order.md` | choosing the next open row |
| Boundary Questions | `sections/boundary-questions.md` | answering a chain session or adding files to a write set |
| Chains | `sections/chains.md` | resuming a chain or before compaction |
| Review | `sections/review.md` | choosing a review or a fix round |
| Branch Lifecycle | `sections/branch-lifecycle.md` | merging, archiving or removing a branch or worktree |
| Records | `sections/records.md` | editing a record, and after compaction |
| Consolidation | `sections/consolidation.md` | consolidating the board |
| Model Routing | `sections/model-routing.md` | choosing a run's model and effort |
| Run Backends | `sections/run-backends.md` | launching a run on a backend |
| Run Isolation | `sections/run-isolation.md` | creating a run directory or packing rules |
| Reader Review | `sections/reader-review.md` | reviewing revised documents |
