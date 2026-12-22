---
name: render-doc
description: Render a Markdown document as a self-contained editorial HTML page. Use when the user asks to convert a doc to HTML, produce a readable or printable version, or reduce the LLM-generated look of a written page.
allowed-tools: Read, Write, Edit, Glob
argument-hint: [path/to/doc.md]
---

Render `$1` as a self-contained HTML page in the editorial design system below.

## Step 1 — Read the source

1. Read the full Markdown file, every line, in place of an excerpt or a search.
2. Record the document's own repeated shapes: a claim-and-citation pair, a verdict line, a metrics table, a step sequence. These become semantic blocks, not styled paragraphs.
3. Resolve the output path: same directory, same basename, `.html` extension, unless the user names one.

## Step 2 — Fix the shell

Write one file with `<!doctype html>`, a `<title>` matching the document title, `<meta charset>` and `<meta name="viewport">`, and one `<style>` element holding the whole stylesheet.

Inline `${CLAUDE_SKILL_DIR}/assets/document.css` into that `<style>` element. Read it and paste it. Self-containment: `rules/docs/html.md` Self-Containment.

Wrap the body content in `<article class="page">`.

## Step 3 — Map Markdown onto semantic blocks

Write plain declarative sentences, the imperative for what the reader must do, numbered sections, and admonition boxes for what must not be missed.

| Source shape | Rendered as |
|---|---|
| `#` title | Plain `h1` first in `.masthead`, followed by the `.org` mark, lab name and `.doctype` label |
| Provenance, scope, inputs, method | `dl.meta`, a definition-list table of labelled facts |
| What the reader must know before reading | `.admonition` titled `Read this first`, directly under the meta table |
| Section list | `nav.toc` with numbered entries. Fixed left of the text column at widths of 1280px or more, inline below 1280px |
| `##` section | `h2` with `<span class="n">` section number |
| `###` subsection carrying an identifier | `h3` with `<span class="n">` number and a trailing `.code-tag` for the identifier and row count |
| A quoted source set against a quoted response | `figure.exhibit`, numbered `Exhibit N` in the `figcaption` beside the row identifier, one `.voice` block per speaker |
| A verdict, judgment, or check on a preceding claim | `.admonition` with `result-confirmed`, `result-refuted`, or `result-narrowed`, the outcome named in the title |
| Table | `.table-block` with a numbered `.caption`, `table` inside `.scroll`, numeric cells `.num`, key column `.k` |
| Closing caveat | `p.closing` |

A prose cross-reference keeps its target; a relative one such as "above" or "below" becomes that target's section number. Every table and exhibit carries a number and is referenced by it.

Every block in the table above already exists in the stylesheet. A source shape the table lacks maps onto an existing block; a new rule enters `assets/document.css` only for a shape that two or more documents repeat.

## Step 3a — Source links and syntax highlighting

1. A repository path in the source becomes `<a class="src" href="vscode://file/<absolute-path>">` so the reader opens it in the editor. Link only paths that exist on disk. A path in a worktree other than the repository's main checkout stays plain text, and the meta table states why.
2. Tag inline and block code with `class="language-js|ts|py|sh"`, one language name per element, where the language is known.
3. After writing the page, run `node ${CLAUDE_SKILL_DIR}/scripts/highlight.mjs <output.html>`. It rewrites tagged code into `.tok-*` spans at render time.

## Step 4 — Strip the generated-text tells

Rewrite, never delete content.

| Tell | Replacement |
|---|---|
| `Example is X. Their side: ... Our side: ...` | The `figure.exhibit` block, with the row identifier as the caption and each side labelled |
| A paragraph opening with a fixed word such as `Double-check.` or `Note.` | An `.admonition` whose `.title` carries the fixed word as its label |
| A heading that restates the section it sits in | The distinguishing half only |
| Bold runs used to mark importance | Position and heading level |
| Emoji, icons, decorative dividers | Removed |

Quotations, numbers, identifiers and paths carry over under `rules/docs/html.md` Derived Pages; a cross-reference keeps its target under Step 3.

## Step 5 — Verify

1. Read `~/.claude/rules/docs/html.md` and check the output against every constraint and every prohibition it lists.
2. Run `grep -n 'https\?://' <output>`; each match is an in-document link, and a font, script or stylesheet host is a failure.
3. Read the file end to end against the source. Every heading, table row, quotation, and link is present.
4. Confirm the palette, the two families, and the measure are the stylesheet's own. A per-document override means Step 2 was not followed.

## Design system

The stylesheet in `assets/` holds the palette, the typefaces and the constants `rules/docs/html.md` requires.

## Rules

- One source file, one output file: render the whole source into one page.
- Take every block's content from the source; remove a block with no source material in place of padding it.
- Change `assets/document.css` only for a change that serves every document.
