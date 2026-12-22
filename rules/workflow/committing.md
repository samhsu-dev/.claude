# Git Commit Standards

Procedure for splitting, staging and messages: `/commit`.

## Commit Message Format

Write Conventional Commits 1.0.0 headers in the imperative mood with at most 72 characters. The commit-msg hook checks header form and length for messages outside the `GENERATED` patterns in `tools/git-hooks/commitlint.config.mjs`.

- A commit message states what changed and why in plain words.
- A merge commit takes the same header form: its subject states the change the merged branch delivers, and its body lists the subjects of the merged commits. The commit-msg hook rejects Git's default merge subject (`Merge commit '<sha>' into HEAD`, `Merge branch '<name>'`).

## Staging

- Commit each concept when runnable and before starting the next task. For inseparable edits, commit the smallest runnable unit and disclose the coupling under skill `commit` Step 2. Record failing chain handoffs under a `wip:` subject with the failures documented.
- A repository commits what a new developer needs to build, test and understand the product: source, tests, build and quality configuration, reader documentation, product tools and repository metadata. Agent tool configuration and instructions, local working records (`rules/workflow/records.md`) and run artifacts stay out of commits: the global Git ignore file lists them and `hooks/git_guard.py` blocks staging them; an agent configuration repository re-includes its own files through its `.gitignore` whitelist.
- A committed file states its current content on its own: it leaves every name of, link to and dependency on a local record, the change history, decision IDs, commit hashes, dates that only a record needs, and "user decision", "agent decision", "revises" and "keeps every decision" markers to the local records.

## Attribution

- Write the author, committer and trailer fields and every pull request body with no AI attribution. For messages subject to linting, the commit-msg hook blocks matching attribution trailers and markers. `hooks/git_guard.py` blocks them in pull request bodies. The agent checks the author and committer fields itself before each commit, since the hooks read only the message and the pull request body.
- Leave out the `Signed-off-by` trailer.
