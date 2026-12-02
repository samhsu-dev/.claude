---
paths:
  - "**/README.md"
---

# Python README Badges

Replaces the global `docs/readme.md` Badges bullet for Python packages.

## Badge Set

- Show the badges of the table, left to right in table order, each only while its Backing-State Gate condition holds.

| # | Badge | shields.io source | Link target |
|---|-------|-------------------|-------------|
| 1 | PyPI version | `pypi/v/<dist>` | `https://pypi.org/project/<dist>/` |
| 2 | Python versions | `pypi/pyversions/<dist>` | PyPI project page |
| 3 | Coverage | `endpoint?url=<coverage-badge.json>` | coverage report |
| 4 | CI build | `github/actions/workflow/status/<org>/<repo>/<wf>.yml` | Actions page |
| 5 | License | `github/license/<org>/<repo>` | `./LICENSE` |

- Add a DOI badge after License when a released paper or dataset has a DOI: `badge/DOI-<doi>-blue`, linking to the Zenodo or publisher record.
- Show no other badge: no download count, code-style, logo, "PRs welcome", "made with" or hand-set version badge.

## Placement

- Put the badges in one row directly below the title and above the description, with one blank line above and below the row. Replaces the global `docs/readme.md` placement after the description.

## Backing-State Gate

- Show a badge only after its backing service returns a status; remove a badge that renders `invalid`, `unknown` or `no status`.
- Show the PyPI and Python badges after the distribution is published to PyPI, and never for a package classified `Private :: Do Not Upload`.
- Take the coverage value from `coverage.json` (`pytest --cov-report=json`, field `totals.percent_covered`); a CI workflow on `main` writes it into a shields `endpoint` JSON file kept in the repository. Use no third-party coverage service.
- Show the Coverage and CI badges after that workflow has run on `main`.
- Show only the License badge before the first publication.

## Values

- `<dist>` is `[project].name` in the package `pyproject.toml`.
- `<org>/<repo>` is the GitHub slug from `git remote get-url origin`.
- `<wf>` is the workflow file name under `.github/workflows/`.

## Format

- Write each badge as `[![<alt>](<shields-url>)](<target-url>)` with a shields.io image URL.
- Set `<alt>` to the metric name: `PyPI`, `Python`, `codecov`, `CI`, `License`.
