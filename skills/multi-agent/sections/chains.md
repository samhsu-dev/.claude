## Chains

- Keep the residents of Context Economy in `../SKILL.md`: one for simple work and bookkeeping, one chain per related set of files, contracts or mechanisms, one fresh reviewer per independent diff, resumed only for rechecks of that diff. Queue tasks within each resident sequentially; every request names its current input revision and permitted write set.
- After a merge, resume the chain session for the chain's next task; its brief carries the integration diff since its last commit.
- Before compaction or a context replacement, a session writes to its progress record the current revision, task, constraints, decisions, affected contracts, completed checks, open failures and next action; afterwards it reloads that record and verifies it against the repository before continuing. A resident's context is replaced only under Context Economy in `../SKILL.md`.
