---
paths:
  - "**/index.md"
---

# Index Document Standards

---

## Scope

- Maintain `index.md` for each documentation directory with at least three files or a split document. In `docs/llms/`, use `docs/llms.txt` as the sole index. Update the applicable index with each file addition, rename or removal.
- Contains only the file list with one-line descriptions.
- Start usage lookups at `llms.txt` under `rules/docs/llms.md`. For other lookups read the directory’s `index.md` first when present, then load files on demand.

## Structure

```markdown
# <Module Name> — <one-line role>

| File | Content |
|------|---------|
| concept.md | <what concepts it covers> |
| model.md | <what domain semantics it covers> |
| design.md | <what software structure it covers> |
| spec.md | <what algorithms it covers> |
| impl.md | <what external APIs it covers> |
```

- H1: module name + role. One line.
- One table. Columns: File (relative path), Content (one-line description).
- File column: a filename in this directory, or a subdirectory index path as specified in Multi-Level Navigation.
- Content column: under 80 characters.
- Rows ordered: concept → model → design → spec → impl.
- A committed navigation index lists committed docs only; indexes inside local record directories follow `rules/workflow/records.md`.

## Naming Convention

- Topic name: a noun or noun phrase of unabbreviated words.

## Content Rules

- No domain content: a Content cell names the topic, never its definition.
- The description says what topic the file covers; the file itself has the content.
- One flat table, with no hierarchy, subsections or grouping headers.
- Entries target only files in this directory or the subdirectory indexes specified in Multi-Level Navigation.

## Multi-Level Navigation

- Top-level `index.md` links to subdirectory `index.md` files, not to individual files within subdirectories.
- Entry format for subdirectories: `<dirname>/index.md` with a one-line description of the subdirectory scope.
- Three levels maximum, counted from the repository's own top-level `docs/index.md`; a submodule counts from its own. Index links form acyclic chains of at most three `index.md` files.

## Verification

- Every documentation file of the directory and every subdirectory `index.md` appears in the directory's `index.md`.
- Every entry in `index.md` points to an existing file.
