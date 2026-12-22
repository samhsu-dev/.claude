## Dispatch Order

Dispatch open rows by layer, then by the configured precondition or chain order within a layer, then by the number of open rows a row blocks, then by cost from greatest to least, then by row ID. `execution.dispatch` supplies the project's preconditions and mechanism chains in order; without that value only the layer definitions apply.

1. Precondition: a defect that keeps results from being trusted or measured, such as an analysis that does not end on a project input or an unstable gate.
2. Mechanism chain: a step of a core mechanism replacement in progress. Each chain keeps one write run until the chain ends. Give the chain’s next step priority only over edits to overlapping sections under Dispatch.
3. Symptom: a crash, a missed finding or a false finding. Follow Branch Lifecycle for reproduction timing. Its fix is dispatched only when no chain is expected to remove or change the symptom and the code it changes is not code a chain deletes; otherwise the row waits and is rechecked when that chain step merges.
4. Cleanup, API work and later planned steps.

- A cost row belongs to the layer of the result its cost blocks.
- Record every blocker of a row as a dependency of that row.
- Merge a mechanism step under `integration.merge_bar` when it is configured, otherwise when every existing test passes and the comparison of Branch Lifecycle shows each difference owned by an open row.
- A dispatch that departs from this order records its reason on the board row.
