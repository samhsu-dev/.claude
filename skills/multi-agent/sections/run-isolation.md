## Run Isolation

- Run directories live in `integration.run_storage`. Each board task has one working directory there, named by its task ID, with one subdirectory per run; it moves to `integration.run_archive` when the row closes.
- A read-only run's working directory and sandbox are its own run directory. A write run works in its own worktree.
- `tools/codex_rules.py pack`, given the target project checkout, writes the rule-reading instructions into the run directory, routing each project value file under `<repository>/.codex/rules/project/` by its `paths:` frontmatter, and the project glossary path; `--lean` briefs a chain session and adds skill `chain-session` as a required read. Verify the configured glossary path before the run starts. Count findings after the log shows those reads; inspect the scoped reads, since `gate` checks only always-active path mentions.
- Each run persists its result and returns a summary of at most one screen with evidence, limits and next step. Hold dependent work on a failed or missing result; record the remaining work on the board before a batch closes.
