---
paths:
  - "**/*.py"
---

# Python Code Quality

Python-specific rules and toolchain. Extends global `code/quality.md`. PEP 8 / PEP 20 / PEP 257 / PEP 484.

---

## Naming

- PEP 8 naming: `CapWords` classes and type variables, `lowercase_with_underscores` functions, methods and variables, exception names ending in `Error`. ruff `N` checks it.
- Acronyms in `CapWords`: all letters capitalized (`HTTPServerError`, not `HttpServerError`).

## Formatting

- Layout is the `uv run ruff format` output: 88-character lines, double quotes, 4-space indentation. ruff `E501` checks the lines the formatter cannot wrap.

## Imports

- Relative imports for internal modules.
- ruff rule set `I` (isort-compatible) for sorting. Groups: stdlib, third-party, local -- blank line between each.
- No wildcard imports.
- `__all__` and `__version__` after module docstring, before imports (except `from __future__`).

## Error Handling

- `raise ... from exc` to chain. `raise ... from None` to suppress.
- `try` blocks cover minimum code.

## Python Idioms

- `is` / `is not` for `None` (PEP 8).
- `if not seq:` for empty check.
- `.startswith()` / `.endswith()`. Not slicing.
- `isinstance()`. Not `type() is`.
- `def` for named functions. No lambda assignment.

## Performance Idioms

- `set` / `dict` for membership tests.
- Generator expressions for single-pass. List comprehensions for reuse.
- `''.join(parts)` in loops. Not `+=`.
- `tuple` / `frozenset` for fixed data.

## Resource Management

- Context managers for resource lifecycle. No `__del__`.
- `@functools.cache` / `@functools.lru_cache` for pure-function memoization.

## Type Hints

- `from __future__ import annotations` in every module.
- `X | None`. Not `Optional[X]`. `list[str]`. Not `List[str]`.
- `Sequence`, `Mapping`, `Callable` from `collections.abc` in signatures.
- `__init__` returns `-> None`.
- `TypeVar` string matches variable: `T = TypeVar('T')`.
- No `TYPE_CHECKING`. Circular dependencies fixed at module structure level.

## No Weak Types

- `TypedDict` / dataclass / `BaseModel` for structured data.
- External API boundaries: cast or validate `Any` to concrete types.

## Docstrings

- `"""Triple double quotes"""`.
- Google style: summary, `Args:`, `Returns:`, `Raises:`.
- One-line: imperative mood, period, no signature repetition.
- Multi-line: summary, blank line, elaboration. Closing `"""` on own line.
- Classes: summary, `Attributes:` (public), constraints.
- 72 characters per line.

## API Design

Python form of global `code/quality.md` API Design.

- The public surface has four tiers.
  - The top-level `__all__` exports what a typical caller needs for the package's main task and the settings such a caller changes; user documentation covers this tier only.
  - Extension protocols, and the primitives an extender composes, live in one public submodule named for that role.
  - Test doubles and record writers for callers' tests live in a public `testing` submodule.
  - Everything else is internal (`_`-prefixed module or name).
- A setting a caller changes without knowing the algorithm's internals is a field of a frozen `*Config` dataclass, with a default and a docstring in plain words; internal tuning is a module constant. `__post_init__` raises `ValueError` for a combination of fields that cannot hold together, and no field is silently ignored.
- Names predict behavior.
  - Classes are nouns naming what an object is, and methods are verbs.
  - `is_` and `has_` return `bool`.
  - A `@property` or noun-named method performs no I/O and changes no state; a method that consumes or writes external state names that effect in its verb.
  - Alternative constructors are `from_<source>` classmethods.
- A method lives on the type whose data and concept it uses; a type carries no method outside its concept.
- Packages that share concepts share their vocabulary.
  - One role takes one suffix: `*Config`, `*Result`, `*Error`.
  - A protocol is named for its role, with no `Base` or `I` prefix.
  - One value has one parameter name and one position across functions.
- Result and record types are `@dataclass(frozen=True, slots=True)` with `tuple`, `frozenset` or `Mapping` fields; none hands out a `list` or `dict` for the caller to mutate.
- A choice-valued parameter is an `Enum`. No `bool`, `str` or optional parameter turns a function into a different operation; such a function splits into two.
- Extension points are `typing.Protocol` classes. A caller replaces a collaborator (transport, clock, session) by passing it to a constructor, never by patching a module.
- Exceptions have one package base `<Package>Error`. Subclasses group by the caller's next action (retry, correct the input, abort), and each subclass implies an action its siblings do not. Each is raised with `from exc`, and the `Raises:` section lists it.
- An interface carries no patch shape: no parameter added for one caller's case, no `*_v2` or parallel function beside an older one, no compatibility shim. A need the current shape does not fit redesigns that shape and moves every call site; docstrings and documents describe the shape as it is.
- A consumer never imports a dependency's `_`-prefixed module or name; the missing public piece is added to the dependency. Lint enforces it with ruff `PLC2701` (`import-private-name`, preview).
- The package design document states these conventions once, and every public name conforms.

---

## Quality Workflow

### Before editing
- `uv run ruff check <target>` -- check existing violations.

### After editing
- `uv run ruff format <target>`.
- `uv run ruff check <target>` -- zero violations.
- `uv run mypy --strict <target>`.
- `uv run pytest` -- all pass.

---

## Toolchain

| Tool | Command | Purpose |
|------|---------|---------|
| ruff | `uv run ruff format` | Formatter (black-compatible) |
| ruff | `uv run ruff check` | Linter + import sorter (rule sets `E`, `W`, `F`, `I`, `N`, `UP`, `B`, `C4`, `SIM`) |
| mypy | `uv run mypy --strict` | Type checker |
| pytest | `uv run pytest` | Test runner |
| pytest-cov | `uv run pytest --cov` | Branch coverage report |
| uv | `uv run`, `uv add`, `uv sync` | Package manager |
