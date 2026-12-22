---
paths:
  - "**/docs/todo/**"
---

# Task Management Standards

## Task Format

```text
[state] <action verb> <object> <detail>
  Depends on: <task ids>
  Acceptance: <criteria>
  - [ ] <subtask>
  - [ ] Quality gate (see below)
```

States: `[ ]` todo, `[x]` done, `[~]` in progress, `[-]` skipped.

## Quality Gate

Every task ends with this checklist (do not repeat inline — reference this section):

- [ ] Lint and format (project linter)
- [ ] Type check (project type checker)
- [ ] Unit tests for new/changed public API
- [ ] Pass the assigned test tiers under skill `chain-session` Work Loop step 7.

## Scope Rules

- A task delivers one independent behavior and is committed as one concept (`rules/workflow/committing.md` Staging); one chain session carries one or more tasks in order.
- Task title: action verb + object + detail.
- Explicit dependencies.
- Reference interfaces from design docs; new design goes into the design docs before a task names it.

## File Organization

- Record location and file naming: `rules/workflow/records.md`.
- Tasks that share a module or a cause are adjacent in the file.
- A run lists each task-doc item in its report; the main agent writes it to `docs/todo/<module>.md` in the main checkout and updates task state there when it accepts the run.

## Templates

Feature:

```text
[ ] Implement <feature>
  Depends on: <task ids>
  Acceptance: <criteria>
  - [ ] <subtask>
  - [ ] Quality gate
```

Bug fix:

```text
[ ] Fix <description>
  Depends on: <task ids>
  Acceptance: <repro no longer fails>
  - [ ] Reproduction test, failing
  - [ ] Root cause
  - [ ] Fix
  - [ ] Quality gate
```

Refactor:

```text
[ ] Refactor <component>
  Depends on: <task ids>
  Acceptance: <no behavior change, tests pass>
  - [ ] Analyze
  - [ ] Implement
  - [ ] Update tests
  - [ ] Quality gate
```
