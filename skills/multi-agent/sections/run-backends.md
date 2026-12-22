## Run Backends

A routed value names its backend and model. `execution.backends` lists the backends a project uses and the share of the project's budget each one takes. Each backend draws on its own quota; before a batch of launches, read the quota of each backend it uses.

- `execution.route.<kind>` lists the alternatives a run of that kind may take, in order of preference. Each alternative names a backend (with the Claude agent type for a Claude subagent), the models it allows and the efforts it allows.
- A run takes the first alternative whose backend is below its budget share, and is above `execution.quota_floor` when that value is configured. It takes a later alternative only when every earlier alternative's backend is near its share (within 2 percentage points of it) or under that floor. Exception: a Codex run the provider refuses continues on a Claude agent of its kind, with the refusal as the route override and no question to the user.
- A launch that matches no alternative of its kind is refused unless it states its reason as the project's route override; the main agent reports that reason to the user.

| Backend | Launch | Writes | Quota check | Completion |
|---|---|---|---|---|
| Claude subagent | From Claude Code: host agent tool with `model` set to the routed model, `run_in_background: true`; the brief is the prompt. From another host: tracked background command `claude -p --model <model> --permission-mode acceptEdits --add-dir <dir>... --output-format json < brief.md > out.json` | Own worktree and run directory; leaves the index to the main agent when the brief says so | Host usage display | Host completion notification; resume by message to the same agent |
| Codex | Tracked background command: `codex exec -m <model> -c model_reasoning_effort=<effort> -s workspace-write [-c sandbox_workspace_write.network_access=true] --add-dir <run dir> -C <worktree> -o last.md - < brief.md > log.txt 2>&1`; read-only runs use `-s read-only` or a project reader profile whose only writable directory is the run directory | Worktree files; where its sandbox cannot write the Git index of a linked worktree, the main agent stages and commits | `codex` status display | Command exit; result in `result.md`, else `last.md` |
| Antigravity | Tracked background command: `agy -p "$(cat brief.md)" --model <model> --add-dir <dir>... [--sandbox] --output-format json --print-timeout <seconds>s > out.json 2> err.txt`; the JSON `response` field is the result, `usage` its token count | Read-only by default: the brief forbids writes and the main agent saves the printed result; a write run needs `--dangerously-skip-permissions` and the user's approval for that backend | `agy -p "/usage" --output-format json`: per model group a 5-hour and a weekly bucket with `remaining_fraction` | Command exit; `status` field `SUCCESS` |

- A project launcher value replaces the launch line of a backend above; this table states the general case.
- A backend's own CLI may offer models of another provider; those draw on that backend's quota, not on the provider's.
- The brief, rules and result format are identical across backends; only the launch line differs.
