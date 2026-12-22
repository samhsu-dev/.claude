## Model Routing

| Run | Model and effort |
|---|---|
| Main agent | Session model |
| Chain session | `execution.implementer.<difficulty>` of the chain's hardest task |
| Reviewer | Review in `review.md` |
| Research, analysis | `execution.background` at `max_effort` when `execution.background.agent` names the run kind; otherwise `execution.code_agent` |
| Refutation, count run, new reader | For core design and refutation, filter all routes and fallbacks by project role restrictions first. Default to `execution.background` at `high_effort` when `execution.background.agent` names the run kind; otherwise `execution.code_agent` |
| Design question | `execution.design.algorithmic` for an algorithm design question; `execution.design.software` for an interface or module design question |

- A run whose kind has an `execution.route.<kind>` value takes its backend, model and effort from that value under Run Backends in `run-backends.md`, in place of its row above.
- After each launch or resume, compare the run's transcript model with the routed value; relaunch a run whose model differs.
