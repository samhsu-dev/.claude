---
paths:
  - "**/*.py"
---

# Python Code Quality

Extends global `code/quality.md`.

## Naming

- Name classes and type variables in `CapWords`, functions, methods and variables in `lowercase_with_underscores`, and exceptions with the suffix `Error`; ruff `N` checks it.
- Capitalize every letter of an acronym inside a `CapWords` name: `HTTPServerError`.

## Formatting

- Format with `uv run ruff format` (88-character lines, double quotes, 4-space indentation); ruff `E501` checks the lines the formatter cannot wrap.

## Imports

- Import a module of the same package by relative import.
- Sort imports into standard-library, third-party and local groups separated by one blank line; ruff `I` checks it.
- Write no wildcard import.
- Place `__all__` and `__version__` after the module docstring and before every import except `from __future__`.

## Python Idioms

- Compare with `None` by `is` or `is not`; ruff `E711` checks it.
- Test a collection for emptiness with `if not seq:`.
- Test a prefix or suffix with `.startswith()` or `.endswith()`, never by slicing.
- Test a type with `isinstance()`, never with `type() is`; ruff `E721` checks it.
- Define a named function with `def`, never by assigning a `lambda`; ruff `E731` checks it.
- Return a value from every branch of a function, or from none.

## Performance Idioms

- Test membership that repeats on a collection whose size grows with the input against a `set`, `frozenset` or `dict`.
- Iterate a sequence read once as a generator expression; build a list comprehension when the result is read more than once.
- Join strings built in a loop with `"".join(parts)`, never with `+=`.
- Hold fixed data in a `tuple` or `frozenset`.

## Resource Management

- Acquire and release a file, socket, lock, subprocess or temporary directory in a `with` block; define no `__del__`.
- Memoize a pure function with `@functools.cache` or `@functools.lru_cache`.

## Error Handling

- Raise inside an `except` block with `from exc`, or with `from None` to drop the cause; ruff `B904` checks it.
- Put in a `try` block only the statements that raise the exception its `except` handles.

## Type Hints

- Start every module with `from __future__ import annotations`.
- Write `X | None` and builtin generics (`list[str]`), never `Optional[X]` or `typing.List`; ruff `UP` checks it.
- Import `Sequence`, `Mapping` and `Callable` from `collections.abc`; ruff `UP035` checks it.
- Annotate `__init__` with `-> None`.
- Write code for the versions `requires-python` states only: no `sys.version_info` branch, backport import or older spelling for a version below its minimum.
- Name a `TypeVar` after its variable: `T = TypeVar("T")`; bound it (`bound=Base`) for a generic function over a type hierarchy.
- Annotate a method that returns its own instance with `typing.Self`.
- Declare `@overload` signatures when the return type depends on the argument type.
- Write no `if TYPE_CHECKING:` block; break an import cycle by moving the shared names into a module that both importers import.

## Types

- Carry structured data in the type the table names, never in a `dict[str, Any]` or a positional tuple.

| Data | Type |
|------|------|
| Mutable data holder | `@dataclass` |
| Immutable data holder, result, record, `*Config` | `@dataclass(frozen=True, slots=True)` with `tuple`, `frozenset` or `Mapping` fields |
| Data that needs runtime validation or a JSON schema | pydantic `BaseModel` |
| Dictionary shape of TOML or JSON input | `TypedDict` |
| Closed set of domain values | `Enum`; `str, Enum` when callers compare or store a member as text; never `StrEnum`, whose `str()` returns the value |
| Value an external interface fixes or an `@overload` selects | `Literal` |
| Structural subtype without shared state | `typing.Protocol`, with `@runtime_checkable` only where code checks it by `isinstance` |
| Type hierarchy with shared state | `ABC` with `@abstractmethod` |
| Distinct type without runtime cost | `NewType` |

- Validate each `Any` value from an external API, file or deserializer into a concrete type in the function that receives it.

## Docstrings

- Write docstrings in triple double quotes in Google style, with `Args:`, `Returns:` and `Raises:` sections.
- Write a one-line docstring as one imperative sentence ending in a period, without repeating the signature.
- Write a multi-line docstring as a summary line, a blank line and the body, with the closing `"""` on its own line.
- Give a class docstring a summary, an `Attributes:` section listing the public attributes, and their constraints.
- Wrap docstring lines at 72 characters.

## API Design

Extends global `code/quality.md` API Design. Public tiers: `rules/code/organization.md` Public Tiers. Settings: `rules/code/constants.md` Run-Settings.

### Construction and Methods

- Construct an object through its class constructor; a second construction source is a `from_<source>` classmethod, and a module-level factory function exists only when the returned class depends on an argument.
- Define a method on the class whose data and domain concept the method uses; a class defines no method outside its concept.
- Give a result or record type no method that performs I/O, and no attribute that returns a mutable `list` or `dict`.

### Names and Parameters

- Name a class with a noun for what an instance is, and a function or method with a verb for what it does.
- Name a predicate `is_<state>` or `has_<part>`; it returns `bool`.
- Return a stored or O(1)-computed value from a `@property`, with no I/O and no state change; a method that reads or writes files, sockets, processes or other external state names that effect in its verb.
- Name a settings type `<Concern>Config`, a returned record `<Concern>Result`, an exception `<Cause>Error`, and a protocol by its role, without a `Base` or `I` prefix.
- Give one value one parameter name and one position across the public functions of every package that uses the concept.
- Pass a choice among fixed alternatives as an `Enum` parameter; split a function whose `bool`, `str` or optional parameter selects another operation into one function per operation.
- Raise `ValueError` for an argument combination in which the function would ignore an argument.

### Extension

- Define an extension point as a `typing.Protocol`; a caller replaces a collaborator (transport, clock, session, store) by passing an implementation to the constructor or function that uses it, never by patching a module attribute.
- A class that consumers extend by subclassing lists in its design document every single-underscore attribute and method name it defines; a subclass assigns or defines none of them, and a test compares the list with the class.

### Errors

- Raise a builtin for caller misuse: `TypeError` or `ValueError` for a bad argument, `RuntimeError` for a call in the wrong state; no caller catches a misuse error.
- Derive every runtime-failure exception from one package base `<Package>Error(Exception)`; each direct subclass stands for one caller action its siblings do not (retry, correct the input, abort). Every package exception carries its step and reason as attributes beside the message.
- Translate a third-party exception into a package exception in the module that calls the third party.
- List every exception a public function raises in its `Raises:` section.

### Interface Changes

- Change an interface by redesigning its shape and moving every call site in the same change: no parameter for one caller's case, no `*_v2` or second function beside the existing one, no compatibility shim.
- State the package's public tiers, `*Config`, `*Result` and `*Error` types and the caller action of each error class once, in the package design document.

## Quality Workflow

### Before editing

- Run `uv run ruff check <target>` and record the existing violations.

### After editing

- Run `uv run ruff format <target>`.
- Run `uv run ruff check <target>`; it reports zero violations.
- Run `uv run mypy --strict <target>`; it reports zero errors.
- Run `uv run pytest`; every test passes.
- Run `uv run --isolated --python <minimum> pytest` with the minimum version of `requires-python`; every test passes.

## Toolchain

| Tool | Command | Configuration |
|------|---------|---------------|
| ruff | `uv run ruff format` | Formatter |
| ruff | `uv run ruff check` | Rule sets `E`, `W`, `F`, `I`, `N`, `UP`, `B`, `C4`, `SIM`, `D`, `T10`, `T20` and rules `PLC2701`, `PLR0913`, `PLR0915`, `RET503`, `S101`, `PT009`, `PT027`, with `preview = true`, `explicit-preview-rules = true`, pydocstyle `convention = "google"`, pylint `max-args = 5`, isort `required-imports = ["from __future__ import annotations"]` and `per-file-ignores` `"**/tests/**" = ["PLC2701", "D", "S101", "PLR0913"]`. `PLR0913` refuses a sixth parameter; a fourth or fifth parameter is accepted only as a part of one identifier or its payload |
| mypy | `uv run mypy --strict` | Type checker |
| pytest | `uv run pytest` | Test runner |
| pytest-cov | `uv run pytest --cov` | Branch coverage |
| uv | `uv run`, `uv add`, `uv sync` | Package manager |
