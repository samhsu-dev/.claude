---
paths:
  - "**/*.py"
---

# Python File Naming and Organization

Extends global `code/organization.md`.

## Package Naming

- Name a package directory in lowercase without an underscore between words; a multi-word package becomes nested subpackages: `http/client.py`, not `http_client/`. An internal package takes the one leading underscore of Visibility.

## Package Layout

- Lay out a single-project repository as `uv init` lays out its project type, with `pyproject.toml`, `.python-version`, `README.md` and `uv.lock` at the repository root.

| Project type | Layout | Scaffold |
|--------------|--------|----------|
| Script application: run in place, never installed | `main.py` at the repository root | `uv init` |
| Installable application: console script in `[project.scripts]` | `src/<import_name>/` | `uv init --package` |
| Library: imported by other projects | `src/<import_name>/` with `py.typed` | `uv init --lib` |

- Place tests under `rules/code/testing.md` Layout.

## Multi-Project Repository

- Make the Python projects of one repository one uv workspace when they resolve to one set of dependency versions and one `requires-python` range: the root `pyproject.toml` declares `[tool.uv.workspace]` with `members` globs, and the root holds the one `uv.lock` and `.venv`.
- Place each member at `packages/<dist-name>/` with its own `pyproject.toml` and `src/<import_name>/`, created by `uv init --lib packages/<dist-name>`.
- Declare a dependency on another member in `[tool.uv.sources]` as `<dist-name> = { workspace = true }`.
- Run a command for one member with `--package <dist-name>`: `uv run --package <dist-name>`, `uv sync --package <dist-name>`.
- Make projects that require conflicting dependency versions or disjoint `requires-python` ranges independent projects linked by `{ path = "..." }` sources, with no `[tool.uv.workspace]` table.

## Visibility

- Keep a name internal until a consumer outside the package uses it.
- Spell visibility as the table shows; never use `__name` name mangling.

| Construct | Public | Internal |
|-----------|--------|----------|
| Package | a tier subpackage of Public Tiers | `_package/` |
| Module | re-exported in `__init__.py`, or a tier submodule of Public Tiers | `_module.py` |
| Class | in `__all__` | `_ClassName` |
| Function | in `__all__` | `_func_name` |
| Method | no prefix | `_method` |
| Constant | in `__all__` | `_CONSTANT` |

- List every public name in the `__all__` of the package `__init__.py` or of its tier submodule; a name absent from every `__all__` is internal.

### Public Tiers

A package exposes these tiers; consumers import only from the first three.

1. Top level: the package `__all__` exports the functions, classes, `*Config`, `*Result` and `*Error` types that the task named in the package README needs. User documentation covers this tier.
2. Role submodules: one public submodule per caller role beyond that task (extending, recovering), named for the role, holding the `typing.Protocol` classes the role implements and the functions the role calls.
3. Testing: a public `testing` submodule holding the test doubles and record builders that consumers' tests use.
4. Internal: every other module and name, `_`-prefixed.

- Import no `_`-prefixed module or name of a dependency; add the missing piece as a public name of the dependency, in the tier of the role that calls it. ruff `PLC2701` checks it in `src/` (`rules/code/quality.md` Toolchain); a test imports the internals of the package it tests.

## Module Design

- Give every package one `__init__.py` with an explicit `__all__`.
- Write only re-exports, `__all__` and `__version__` in `__init__.py`.
- Define the package's exceptions in `_exceptions.py`.
- Define the data types that two or more modules of the package use in `_types.py`.

## Entry Points

- Expose a command-line entry as `main()` in `cli.py`, registered in `[project.scripts]`.
- Write one statement in `__main__.py`, `sys.exit(main())`, with no `__name__` guard.

## Package Data

- Place resource files in `_resources/` and templates in `_resources/templates/`.
- Read package data through `importlib.resources`, never through paths derived from `__file__`.
- Include `_resources/` in the distribution through the build configuration.
