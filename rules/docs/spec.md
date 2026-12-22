---
paths:
  - "**/spec.md"
  - "**/spec-*.md"
---

# Algorithm Specification Standards

---

## Scope

- One `spec.md` per documentation module (a directory under `docs/`) that meets any one condition of When Required; When Not Required is the exception.
- Same directory as paired `design.md`.
- Content boundaries and links follow `rules/docs/documentation.md` Ownership.

## Required Sections

Per algorithm:

| Section | Content |
|---------|---------|
| **Problem** | Input, output, correctness condition. One paragraph. |
| **Steps** | Numbered pseudocode. Language-independent. |
| **Invariants** | Loop invariants, maintained properties. One per line. |
| **Termination** | Why the algorithm halts. Variant function or bound. |
| **Complexity** | Time and space, Big-O with variables defined, for the algorithm and for each operation inside its loops; each such operation names the algorithm it uses, which is the known standard algorithm for that operation or states the reason against it. |

## Content Rules

- Pseudocode uses glossary terms, not implementation names.
- One algorithm per heading. Multiple algorithms grouped by concern.
- Pseudocode is unambiguous.
- Edge cases and degenerate inputs documented after main steps.
- Link the glossary entries of entities used in steps and `model.md` for their state rules.

## When Required

- Module implements iterative/recursive algorithms.
- Correctness depends on invariants not obvious from code.
- Algorithm choice is a design decision.

## When Not Required

- Logic is straightforward dispatch or delegation.
- Algorithm is a standard library call (sort, search).
