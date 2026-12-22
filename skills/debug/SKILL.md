---
name: debug
description: Investigate and fix a bug using the reproduce-first protocol. Use when the user reports a bug, test failure, or unexpected behavior.
allowed-tools:
  - Read
  - Write
  - Edit
  - Grep
  - Glob
argument-hint: "[error message, test name, or symptom description]"
---

Investigate and fix a bug under `rules/workflow/change-policy.md` Correctness and Verification.

## Step 1 — Understand the Failure

Gather information from `$ARGUMENTS` and conversation context:

1. Read the full exception chain and the full error output. Identify the origin, not just the surface message.
2. Check the exception type and its fields, not just the message string.
3. If a test fails, read the test first and classify the failure under `rules/code/testing.md` Failures before suspecting the implementation.

## Step 2 — Reproduce

Use the minimal failing test from the role assigned under skill `chain-session` Work Loop step 5. Write it yourself only when no test role is assigned.

- Place and name it under `rules/code/testing.md` §3 Layout and §5 Structure and the project testing rule.
- One assertion targeting the exact failure.

Run the test. Confirm it fails.

- If the test passes, record the input, the revision and the result, and dispose of the report under skill `multi-agent` Context Economy.

## Step 3 — Narrow Scope

Isolate whether the fault is in input, logic, or external dependency:

1. Check inputs at the function boundary — are they what the code expects?
2. Check assumptions with assertions or targeted logging at boundaries, not in the middle.
3. If an external call fails, verify the input matches the API contract (check `impl.md` if it exists).
4. If the cause is unclear, confirm it with a targeted assertion or log before changing code.

### Common Pitfalls

Check these first:

- Empty catch/except blocks swallowing exceptions.
- Missing error chaining (original cause lost when re-raising).
- Uninitialized state accessed before setup completes.
- Null/None returned from external calls assigned to non-nullable variables.
- Unchecked assertions on untrusted data.
- Concurrency errors swallowed by broad exception handlers.

## Step 4 — Fix

1. Apply the three cases in `rules/workflow/change-policy.md` Correctness and Verification. For missing implementation, stop after the disabled reproduction and board record. For implemented behavior, repair the cause and its other in-scope instances.
2. Run the reproduction test. Confirm it passes.
3. Run the tests skill `chain-session` Work Loop step 7 requires.

Report a repair outside the task's scope before making it: to the user in a direct session, and as a boundary question under skill `chain-session` Boundary Questions in a delegated run.

## Step 5 — Verify

1. Run project linter — no finding beyond its recorded baseline.
2. Compile the changed code with the build or test task the project's `integration.test_tiers` permits at this point — compiles clean.

## Step 6 — Preserve the Test

Keep the reproduction test under `rules/code/testing.md` Reproductions, in the layout and naming of `rules/code/testing.md` and the project testing rule.

## Step 7 — Commit

Commit the root-cause change and its reproduction test as one `fix(<scope>):` commit under skill `commit`, before returning to other work.

## Report

Output a summary:

```text
## Bug Fix

**Symptom**: <what was observed>
**Root cause**: <what was wrong and why>
**Fix**: <what changed>
**Test**: <test name and file>
**Verification** — Report actual test and build results, new linter findings against the recorded baseline and checks that could not run.
```

## Rules

- Failure handling and missing required values: `rules/code/quality.md` Error Handling.
