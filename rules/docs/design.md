---
paths:
  - "**/design.md"
  - "**/design-*.md"
---

# Design Documentation Standards

## 1. Required structure

Software structure only.

Sections in this order:

| Section | Content |
|--------|--------|
| **Design Overview** | Types/classes; relationships; abstract types; exceptions/errors; dependency roles. |
| **Class / Type Specifications** | Per type: Responsibility, state/fields, methods (Behavior / Input / Output / errors). |
| **Function Specifications** | Per function: **name(signature)** — Responsibility; Behavior; Input; Output; errors. Omit if none. |
| **Exception / Error Types** | Each type and when raised. |
| **Caller Examples** | Each new or changed service interface: one caller example covering construction, invocation and result access through the intended API. |
| **Open Gaps** | Undecided points, each stated as an open question, a performance risk of the mechanism included; and decided behaviors the code lacks or contradicts, each with the behavior, code symbol and deciding model or spec section (the deciding design section for dispatch-only code when both model and spec are optional and absent). Omit if none. |

Keep decided design text when no caller exists yet.

Content boundaries and links follow `rules/docs/documentation.md` Ownership.

**Overview format**:

- **Classes**: `ClassA`, `ClassB`, `ClassC`
- **Relationships**: `ClassA` extends `ClassB`, `ClassA` contains `ClassC`
- **Abstract**: `ClassE` (implemented by `ClassF`, `ClassG`)
- **Exceptions**: `ExceptionH` extends `ExceptionI`, raised by `ClassA`
- **Dependency roles**: Data holders: `ClassC`. Orchestrator: `ClassA`. Helpers: `ClassB`.

---

## 2. Design principles

### SOLID

- **S** — One reason to change per type.
- **O** — A new variant is added as a new type, not by editing existing branches; an extension point exists only once a second variant exists (`code/quality.md` speculative generality).
- **L** — Subtypes fulfill the supertype contract without caller awareness.
- **I** — No client depends on methods it does not use.
- **D** — Depend on abstractions, not concretes.

### Foundational

- Scope of abstractions and configuration: `code/quality.md` Code Smells.
- **DRY** — One authoritative representation per piece of knowledge; reuse of data and mechanisms: `code/quality.md` API Design.
- **Separation of Concerns** — One concern per module, each concern in exactly one module.
- Method access contracts: `code/quality.md` Code Structure.
- **Composition over Inheritance** — Contain and delegate. Inherit only for true is-a with shared state.
- Failure signaling: `code/quality.md` Error Handling.

### Naturalness and maintainability

- Domain wrappers and argument grouping: `code/quality.md`. A closed-value scalar uses an enum.
- **Type boundaries match concept boundaries** — One type, one concept. A type whose fields split by name prefix (`input_`, `output_`) is two concepts; split it when the groups have separate owners or invariants.
- **One unit, one abstraction level** — A body mixing collection logic, object construction, and error handling is a split point. Extract the business rule out of the orchestration.
- Granularity follows `code/organization.md` File Responsibility and `code/quality.md` Code Smells.
- **Contract lives in types** — Named fields; never optional positional args. Return types exhaust result meaning; type safety contracts: `code/quality.md`.

---

## 3. Architectural constraints

- Dependency direction: `code/organization.md` Dependencies.
- Data holders contain only primitives, strings, enums, other data holders and read-only collections of these, unless a field's owner requires a reference to a behavior type.
- A workflow of several steps has one orchestrator. A helper holds no state unless it owns that state's invariant, and receives inputs by argument.
- External API verification and recording: `rules/docs/impl.md`.
