---
paths:
  - "**/design.md"
  - "**/design-*.md"
---

# Python Design Documents

Extends global `docs/design.md`.

## Module Structure

- Record each module's package, visibility and public tier, chosen under `rules/code/organization.md` Visibility.

## Value Placement

- Record the home (constant, run-setting or data file) of each named value the design introduces, chosen under `rules/code/constants.md` Decision Order.

## Types and Interfaces

- Choose each type the design introduces under `rules/code/quality.md` Types.
- Shape each public interface and exception class under `rules/code/quality.md` API Design.
