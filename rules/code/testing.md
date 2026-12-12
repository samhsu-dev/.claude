---
paths:
  - "**/tests/**/*.py"
  - "**/test_*.py"
  - "**/conftest.py"
---

# Python Testing

Extends global `code/testing.md`.

## Layout

- Put tests in `tests/` at the repository root, outside `src/`; test `src/<import_name>/<sub>/_<module>.py` in `tests/<sub>/test_<module>.py`, with the leading `_` dropped. Global `code/testing.md` Layout owns the mirroring.
- Put fixtures that the whole suite uses in `tests/conftest.py`, and fixtures of one subdirectory in `tests/<subdir>/conftest.py`.

## Discovery and Naming

- Name test files `test_*.py` and test functions `test_<component>_<condition>_<expected>`.
- Write a test as a plain function that takes fixtures, at module level or in a `Test`-prefixed class that groups the behavior families of one component and has no `__init__` and no class attribute holding state. Replaces global `code/testing.md` Structure on classes.
- Write no `unittest.TestCase` and no unittest assertion method.

## Partitions and Boundaries

- Write the equivalence partitions and boundary values of one function as the rows of one `@pytest.mark.parametrize`: one row per partition and per boundary value, each commented with its partition.

```python
@pytest.mark.parametrize("month,valid", [
    (0, False),   # below minimum
    (1, True),    # minimum boundary
    (6, True),    # valid partition
    (12, True),   # maximum boundary
    (13, False),  # above maximum
])
def test_validate_month(month: int, valid: bool) -> None:
    if valid:
        assert validate_month(month) == month
    else:
        with pytest.raises(ValueError):
            validate_month(month)
```

- Write fixture variants with `@pytest.fixture(params=[...])`.

## Fixtures

- Give a fixture function scope; give it module scope for setup that one file shares and session scope for read-only resources; use no class scope.
- Write teardown after the `yield` of the fixture.
- Return a new object from each fixture call (global `code/testing.md` Maintenance).
- Create files under `tmp_path`, set environment variables with `monkeypatch.setenv`, and capture stdout and stderr with `capsys`.
- Never import a `conftest.py`; its fixtures apply to its directory and every directory below.

## Test Doubles

- Pass a test double to the constructor or function that takes the collaborator; take it from the dependency's public `testing` submodule when that submodule provides one.
- Build a test double with `unittest.mock.create_autospec(Target, instance=True)`, never with a bare `Mock`.
- Patch with `mock.patch` or `monkeypatch.setattr` only a standard-library or third-party name that the code under test reads, at the module where the code looks it up (`pkg.consumer.name`).

## Assertions

- Assert with plain `assert`.
- Check an exception with `pytest.raises(Type)` and an assertion on a field of `excinfo.value`.
- Compare floats with `pytest.approx()`.

## Execution

- Replaces global `code/testing.md` Execution unit-only default and Types separate execution: run every test with `uv run pytest`.
- Stop at the first failure with `uv run pytest -x --tb=short`, run one directory with `uv run pytest tests/<subdir>/`, and select tests by keyword with `uv run pytest -k "<keyword>"`.
- Measure branch coverage with `uv run pytest --cov`; the run fails below `fail_under`.

## Configuration

- Configure pytest and coverage in `pyproject.toml` with these tables:

```toml
[tool.pytest.ini_options]
testpaths = ["tests"]
addopts = ["--import-mode=importlib"]

[tool.coverage.run]
branch = true
source_pkgs = ["<import_name>"]

[tool.coverage.report]
show_missing = true
fail_under = 90
```
