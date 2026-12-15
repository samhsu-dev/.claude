---
paths:
  - "**/*.{py,ts,tsx,js,jsx,go,rs,java,cpp,c,cs,rb,swift,kt,php}"
---

# File Naming and Organization

Language-specific casing, layout, and packaging: see project `.claude/rules/code/organization.md`.

## File Responsibility

- One responsibility per file. All types and functions in a file serve that responsibility.
- A file over 300 lines is checked for a second responsibility and splits along it. A single-responsibility file may stay whole above 300 lines; its change records in one sentence why the taxonomy and the abstraction give no smaller unit. Exception: a standalone tool script — a single-invocation script outside the shipped package (e.g. under `tools/`) — stays one file regardless of length.
- Splits follow responsibility boundaries, never line count alone. A split that leaves a fragment without a nameable responsibility is wrong.

## File Naming

- The file name states the single responsibility the file owns.
- Filename stems use lowercase letters, digits and underscores; extensions are excluded.
- A file name is a domain noun, never a pattern role such as `utils`, `helpers`, `common`, `shared`, `misc`, `manager` or `handler`, alone or as a suffix.
- Name a file that owns a responsibility broader than one class it contains after that responsibility.
- File and directory names use the grammatical number of their existing sibling names, and one name keeps one grammatical number across the repository.

## Directory Organization

- Sibling directories are parts of one kind: every child of a directory is the same kind of part of its parent, such as the components of a system, the topics of one domain or the stages of one process. A child of another kind moves under a new parent named for its kind, and the dependencies between those parents stay acyclic.
- The owning design document gives each directory a one-sentence purpose and a placement test: ordered questions that send a new file to exactly one directory, the last one placing it beside the existing file of the same construct or role.
- A directory name is a noun or noun phrase, never a verb.
- Directories group files by domain feature, not by architectural layer. Exception: framework-mandated layer files inside a feature directory.
- Put a shared function in the module that owns its theme, in place of a `utils/`, `helpers/`, `common/` or `misc/` directory.
- A directory names the domain concept its files serve, never a language mechanism or pattern role (`extension/`, `impl/`, `workers/`).
- A directory whose files serve several nameable domain concepts splits into one subdirectory per concept.
- Files that share a concern form one directory with one public entry point.

## Dependencies

- Package and module dependencies form an acyclic graph. A lower layer never imports a higher one; a type both need moves down to the layer that owns its concept.
- Domain-independent machinery carries no domain policy and lives in the lowest package or library that can own it. A domain rule reaches it as a parameter.

## Entry Points

- Executable entry-point files contain argument parsing and delegation only. Business logic lives in importable modules. Exception: a standalone tool script holds its own logic.
