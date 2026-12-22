---
paths:
  - "**/*.{py,ts,tsx,js,jsx,go,rs,java,cpp,c,cs,rb,swift,kt,php}"
---

# Code Quality Standards

Language-specific naming, formatting, idioms, and complexity thresholds: see project `.claude/rules/code/quality.md`.

## Control Flow

- Use guard clauses and early returns. Maximum two indentation levels in a function body.
- In a loop, a guard condition uses `continue`; no nested `if` around the loop body.
- A boolean parameter that selects between two behaviors, each with its own callers, becomes two functions.
- No flag variables tracking state across a loop — extract to function or use early exit.

## Error Handling

- Catch and raise specific exception or error types; each catch names the types it handles.
- Handle an error at the layer that can recover or report the operation failure.
- Error context and logging: `code/logging.md` Error Records.
- Detect an error at the earliest point and raise or throw there, including a missing required internal value. Report a failure as an error that its type distinguishes from a result, in place of an empty value, fallback or degradation. Documented recoverable sub-tool output follows `resource-bounds.md`.
- Every catch re-raises, reports at its handling boundary, or raises another exception carrying the caught one as its cause.
- Report an error by exception or error type, in place of an error code return value; a function whose tool protocol requires structured success and error objects returns that protocol's objects.

## Code Structure

- Functions under 20 lines.
- Max 3 parameters per function. More → introduce a parameter object.
- A statement sequence that the function's doc or a design doc names as one step is its own function named for that step.
- Single-letter names only for loop indices, the parameter of a one-line lambda or comprehension, and type parameters.
- A type name is a singular noun phrase stating what the type is to its users (`rules/docs/glossary.md` Naming Steps: locus plus one role noun), never the plural of the values it carries: a holder of a build step's inputs is `StepInput`, not `StepFiles`.
- Call only own methods, parameter methods, locally created objects, direct attributes.
- Extract two identical logic blocks into one function.
- A function that reads one object's fields more than its own belongs with that concept. For a data-only type, put the function in the module that owns it; API Design governs data holders.
- A type holds only the members its concept lets a reader who knows the concept predict; a function the concept does not predict moves to the type or module whose concept does.
- A group of two or more arguments or fields passed together at two or more call sites becomes a type.

## No Stale Code

- Delete dead code and commented-out code.
- No compatibility stubs; a removed API is removed at every call site in the change that removes it.
- Remove artifacts with no surviving code, design, build or entry-point consumer.

## Code Smells — Detect and Eliminate

- No primitive obsession — raw strings/ints representing domain concepts → wrap in a type.
- No god objects: a class whose public methods or fields serve two responsibilities splits by responsibility. File splitting follows `code/organization.md`.
- No shotgun surgery — one change requires edits in many files → consolidate.
- No speculative generality — abstractions, parameters, or config for hypothetical futures → remove.
- No middle-man classes that only delegate → remove and call target directly.
- Give each number or string literal whose value does not show its meaning a name, as a constant or an enum member.
- No repeated conditional logic on the same discriminant → polymorphism or lookup table. Exception: an exhaustive `when` over a sealed data hierarchy in a pass that owns the behavior.

## Bug Prevention

- No command, query or path is built by concatenating an external string; it is passed as a separate argument or parameter.
- A range, slice or index whose bounds come from a parameter or external input is tested at minimum, minimum−1, maximum and maximum+1 (boundary value analysis, `testing.md`).
- Null/None: never assume a return value is non-null without a type guarantee or check.
- Every opened file, connection or lock has a guaranteed close path through the language's scoped resource mechanism.
- Mutation hazard: never mutate a collection while iterating. A function mutates an argument only when the parameter's declared type is a mutable collection and its name and doc comment state that the function fills it.
- String building: use structured formatting, and pass user-controlled input only through it.
- Comparison: use value equality for data, identity for singletons only.
- Integer overflow: validate arithmetic on external inputs before use.
- Race condition: shared mutable state requires explicit synchronization or is forbidden.
- Encoding: name the encoding on every I/O boundary, in place of the platform default.

## Resource Management

- Move object construction before a loop when every iteration can share the object and a measurement shows its allocation cost.
- Consult a mechanism's existing valid cache before expensive work.

## Documentation

### Comments

- English.
- Why, not what.

### Docstrings (Public API)

- Doc comments document public declarations; a private or `internal` declaration has no doc comment or a one-line comment.
- Content: summary; constraints; parameters; return value; exceptions.
- Each item once, at contract level, without implementation details or examples.
- Language-standard convention.

## Type Safety

- Type annotations on all parameters and return values.
- Concrete types, in place of escape types (`Any`, `any`, `Object`, `interface{}`).
- Strict type checking enabled.

## Input Contract & Invariants

- Each public function's allowed input set is stated in its design-doc Function Specification Input.
- Input checks are made only in public functions at a trust boundary; a violation raises/throws. Inside one trust boundary the check is not repeated: core logic accepts verified data only and never re-validates it.
- Invariants as executable checks, not comments.
- Single access path for optional/variant fields.
- Same violation → same exception type at same layer.

## No Patch-Style Code

- Every change integrates as if written from scratch, within the existing ownership, types and callers; fault location: `workflow/change-policy.md` Correctness and Verification.
- Replace each inline workaround marked `# HACK`, `# FIXME`, `# TODO` or `# WORKAROUND` by a fix at its cause before the change lands.
- A conditional branch expresses an input distinction the contract defines.
- No defensive copies inside code operating on boundary-verified data; validation placement: Input Contract & Invariants.

## Agent Maintainability

- Among implementations that satisfy accepted behavior, security and resource constraints, choose the one a reader new to the repository changes correctly from its owning documents and identifiers alone.
- Every concept a change adds or changes links to its owning document section, its identifier, its mechanism and a behavioral test. The report sent with the diff names those four links per concept; a missing link is a finding.
- A reviewer resolves each link from the repository alone. A link that needs the author's conversation to resolve is a finding.

## Tool Enforcement

- A rule that an established analyzer, formatter, linter, type checker or architecture test can check is enforced by that tool in the build or gate. The tool runs at zero new findings over a recorded baseline. Review and agent checks cover only what no configured tool checks.
- Before adding a review item or an agent check step, look for an established tool rule that covers it, starting with the language's standard analyzer rule sets. The run that proposes a tool rule runs it on the codebase and enables it in the same change when every finding is fixed or recorded in the baseline file in that change.
- When a review finds a defect class that a tool rule could catch, enabling that rule goes into the same change or into a recorded follow-up.
- A passing tool result is evidence: neither review nor an agent rereads code to recheck what a passing configured tool already checked.

## Post-Edit Verification

- During the self-check of skill `chain-session`, apply Code Structure, Code Smells, Bug Prevention, No Patch-Style Code and Agent Maintainability to your diff.

## API Design

- Sibling service interfaces are reviewed together.
- A call reads without its declaration. A literal whose meaning the call does not show (a bare `true`, `false`, `null` or number) is passed by name, or its parameter becomes an enum or an options type.
- A setting has a default that serves the common case, so a caller it does not concern never names it.
- A signature names what its function's job needs. A parameter, field or setting enters an interface in the change that adds its first reader; a value threaded through signatures that nothing reads is speculative generality.
- One concern has one mechanism. Before adding a parameter style, options type, dispatch, registry, result or error shape, find how sibling code handles the same concern and reuse it; a genuine difference is named in the design document. A mechanism such as an atomic update is owned by one abstraction that every call site uses; no call site wraps the mechanism itself.
- One service has one interface. A function or algorithm is reached through one entry; a second entry offering the same service merges into the owner the design names, and its callers move to that owner. The change that adds a new implementation removes the one it replaces.
- Components of one kind share one interface shape: construction, entry verbs, parameter order, input and result conventions, synchronous or asynchronous invocation, completion and cancellation ownership, and glossary vocabulary. Name and justify a component-specific difference in the design document.
- A data holder defines only methods that compute a value from its own fields; behavior that performs I/O or uses another type lives in functions of the module that owns the type.
- Application logic lives in named functions; no logic in initializers, property getters with side effects or reflection.

- Call core module APIs and other code the project controls directly, through no wrapping layer.
- Keep infrastructure dependencies outside core API contracts; boundaries own infrastructure adapters.
- Core API contracts expose domain operations and results; implementation data structures and intermediate steps are exposed only when a documented caller scenario requires them.
