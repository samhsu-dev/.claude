# Design Decisions

Triage, the agent's authority and recording: skill `decisions`.

## Authority

- Apply this section to each choice and each revision; the agent decides a choice within its task when no condition below gives it to the user.
- Before changing algorithm semantics, a core principle or an evaluation, read the project `decisions.md` values.
- The user decides changes to `algorithm.core_principles`.
- The user decides a known limitation when every available option contradicts a complete reference output. Present the reference output and each conflicting result and options as a limitation question. For an unauthorized regression under `workflow/change-policy.md`, ask a tradeoff question with the accepted constraint and measured change.
- A gap where a paper or tool handles a case the design misses follows the project value `integration.questions`; the agent records the gap in the Open Gaps of the owning `design.md` and asks no separate question.
- The user decides a revision of a user decision, except the revisions skill `decisions` Authority lists.
- Regressions of accepted behavior, quality or resource constraints follow `workflow/change-policy.md`.
