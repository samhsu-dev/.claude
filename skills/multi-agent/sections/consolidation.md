## Consolidation

- Consolidate when requested or required by a configured project schedule or integration step. List rows that share a cause or write set, duplicates, stale statuses and ready branches; apply only authorized merges and record state changes.
- When consolidation is required, split a row that combines independently deliverable behavior; a branch past its lifetime follows Branch Lifecycle. Preserve each acceptance item and dependency with the part that owns it.
- For a blocking row, identify the contract, file or decided sentence each dependent consumes and the smallest independently correct delivery that provides it. Replace whole-row waits with that delivery when write sets are disjoint; the delivery merges first and the rest of the row follows; remove an edge only after its contract is delivered.
- Once per `execution.consolidation_interval`, recheck the whole board.
- A row that implements a decided sentence closes only into a row that implements the same sentence.
