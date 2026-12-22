## Main Agent

- Assign code, documents, investigation that one read does not answer, evidence gathering, record edits and worktree cleanup to the roles `execution` assigns, through residents. Keep dispatch, decisions, acceptance disposition, integration and the user conversation. Edit and commit directly only a change that cannot be split by module.
- Accept a result from the resident's report and the evidence the report names (commit, check output, diff stat). Read a diff hunk, file or log excerpt when the report leaves a doubt that changes the acceptance, when the task mode requires a diff check, or to verify launch metadata; read run summaries in place of full transcripts.
- Send a gap in a resident's reported investigation back to that resident as a question.
- Answer boundary questions, decide the agent-decidable items that reach the main agent as boundary questions (a chain session decides the items inside its task) and put the user-decidable items, prepared under skill `decisions`, to the user in one batched question on the day they arise: in the reply text while a run can finish before the answer, with the host's question tool otherwise. An item counts as asked once that question is sent.
- Answer a question that a read of the project's own code or documents answers by doing that read.
- List every host that runs delegated or long-running work in `execution.hosts` with its role, output location and status command before work starts on it. Build each status report from the status command of every listed host.
- Report to the user the state of each running task in one line, the decisions waiting for the user, and each risk and each failed check that changes what the user would do.
