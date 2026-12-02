---
paths:
  - "**/*.py"
---

# Value Placement

## Decision Order

Place each named value in the home of the first matching row; a value has one home.

1. A caller of the package's public API or an operator sets the value per run without editing code: a run-setting (Run-Settings).
2. The value is bulk data whose entries change without a change to the code that reads them: a data file (Data Files).
3. The algorithm, a protocol or the domain fixes one correct value: a constant (Constants).

## Constants

- Write a constant as an `UPPER_CASE` module-level name in the module whose logic reads it: thresholds, buffer sizes, header names, byte lengths and fixed domain sets.
- Put a comment on each constant that names what fixes its value: the protocol, standard, algorithm step or measurement.
- Define a constant that several modules read in one owner module; the other modules import it from there.
- Keep a constant in code; never move it into a `*Config` field, a TOML file or a JSON file.

## Run-Settings

- Hold the run-settings of one entry point in one `@dataclass(frozen=True, slots=True)` named `<Concern>Config`.
- Give each field a default, except a field whose value every run supplies (a target, an endpoint); a field promoted from a constant defaults to that constant.
- Document each field in the class docstring `Attributes:` section with its meaning, unit and allowed range.
- Raise `ValueError` naming the field from `__post_init__` for a value outside its range and for a field combination the code cannot run.
- Give each field a reader in the code; a field that no code reads is removed.
- Construct the config once at the entry point from CLI arguments, environment variables or TOML, and pass it as an argument down the call chain.
- Read argv, environment variables and configuration files only at the entry point.
- Hold no run-setting in a module-level global or a `dict`.

## Data Files

- Store the data of Decision Order row 2 (word lists, lookup tables) in TOML or JSON files under `_resources/` (`rules/code/organization.md` Package Data), never in Python source.
- Load each data file in one function, validate it there into typed structures, and pass the typed structures to the code that uses them.

## Promotion

- Promote a constant to a run-setting only when an existing run requires another value without a code change.
- Turn a field that no run overrides back into a constant.
