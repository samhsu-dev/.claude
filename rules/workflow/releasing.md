---
paths:
  - "**/pyproject.toml"
  - "uv.lock"
  - ".github/workflows/*.yml"
---

# Python Release Rules

- Record the project's distribution names, artifact inventory, tag names, credential mechanism and identity policy in the project's `docs/releasing.md`.

## Distribution Types

| Type | Contents | Artifacts |
|------|----------|-----------|
| Pure-Python | Python code only | sdist and one `py3-none-any` wheel |
| Binary-carrying | Platform-specific executables or shared objects | Platform-tagged wheels only |
| Multi-distribution workspace | Several distributions from one uv workspace | The artifacts of each member |

## All Distributions

- Set `requires-python = ">=3.10"` in every distribution's `pyproject.toml`, with mypy `python_version` and ruff `target-version` at the same floor; raise the floor only on explicit user instruction.
- Upload a version to PyPI or TestPyPI once; a rebuilt artifact takes a new version.
- Pass the quality gate (formatter, linter, type checker, tests) before the version-bump commit.
- Land the version bump, the lock-file update and the dependent pin updates in one commit.
- Pass `twine check` on every artifact before upload.
- Upload to TestPyPI, install and import from TestPyPI, then upload the same files to PyPI.

## Pure-Python Distributions

- Build an sdist and one `py3-none-any` wheel with `uv build`.
- Bump the version on every released change.

## Binary-Carrying Distributions

- Build one platform-tagged wheel per target platform, and no sdist and no `any` wheel.
- Use the `py3-none` tag prefix when the package holds no code specific to a Python version.
- Tag the wheel of a statically linked Linux binary `manylinux_<x>_<y>_<arch>.musllinux_<x>_<y>_<arch>`: one wheel per architecture, with one `Tag:` line per tag in its WHEEL file.
- Set the distribution version to the carried binary's version; a repack without a binary change appends one version segment.
- Build wheels with fixed 1980 timestamps and fixed permissions, and compare the hashes of two builds of one tree; a hash difference stops the release.
- Ship the carried binary's third-party licenses in `.dist-info/licenses/` with one `License-File:` header per file; a duplicate file name across license sources fails the build.

## Multi-Distribution Workspaces

- Create a distribution only for content that is optional for the main distribution, platform-binary content that needs wheel tags separate from the Python code, or an independent product; add other Python code to the existing distribution's import package.
- Give each product one install name. An internal companion's description states that it is not installed directly; the companion has no README, no docs directory and no public Python API.
- Connect the main distribution and its companion through an entry-point group and an exactly pinned extra: `main[extra]` resolves to `companion==X.Y.Z`. The companion has no dependencies, and only that extra depends on it.
- Bump each member's version only on changes to that member.
- Change the exact pin in the commit that changes the companion's version; `uv lock` fails when a member's version and its pin differ.

## Release Procedure

1. Pass the quality gate.
2. Bump versions under the type rules above, update dependent pins, run `uv lock` and commit.
3. Tag the release commit `<distribution>-v<version>`, one tag per released distribution.
4. Push the commit and its tags; CI builds, checks, uploads to TestPyPI, verifies the install and uploads to PyPI after approval.

- When CI cannot run, build every artifact, rebuild and compare hashes, run `twine check` on every artifact, upload to TestPyPI, verify install and import, then upload the same artifacts to PyPI.

## Tag-Driven CI

- Release one distribution per tag `<distribution>-v<version>`.
- Parse the tag in the workflow, fail when the tag version differs from the distribution's `pyproject.toml` version, and run `uv lock --check`.
- Build a pure-Python distribution with `uv build` (`--package <distribution>` in a workspace) and a binary-carrying distribution with the project's wheel-build script.
- Upload through the TestPyPI environment, an install-and-import test from TestPyPI, and the PyPI environment with required reviewers; the PyPI upload waits for manual approval.
- Store upload credentials as CI environment secrets, and record the mechanism (API token or trusted publishing) in the project's `docs/releasing.md`.
- Upload the first release of a name new to the index with an account-scoped token; after registration, scope the token to the released projects.
