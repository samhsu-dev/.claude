---
paths:
  - "**/*.py"
---

# Python Debugging

The debugging procedure is skill `debug`.

## Tools

- Remove every `breakpoint()`, `traceback.print_exc()` and debugging `print()` call before commit.
- Run `uv run pytest --pdb` to open the debugger at a failing test.

## Logging

- Create one logger per module: `logger = logging.getLogger(__name__)`.
- Configure handlers and levels once, in the entry point's `main()`, through `logging.config.dictConfig`; a library module adds no handler.

## Runtime Checks

- Check a condition the program depends on at run time with `if not <condition>: raise <Error>(...)`, never with `assert`; `python -O` removes `assert` statements.
