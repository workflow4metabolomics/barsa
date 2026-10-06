# AGENTS.md

R package `barsa` for annotating 2D NMR peak lists (COSY/HMBC/HSQC/JRES/TOCSY) against reference compound databases.

## Commands

- Run all tests (testthat edition 3): `Rscript -e 'devtools::test()'`
- Run tests, build docs, check package: `R CMD build . && R CMD check barsa_*.tar.gz` (or `devtools::check()` from R)
- Regenerate man pages + NAMESPACE (roxygen2, markdown enabled): `devtools::document()`. `NAMESPACE` is generated — do not hand-edit.
- Build vignettes: `devtools::build_vignettes()` (needs knitr/rmarkdown). Vignettes have their own `format` chunk and are heavy — don't run casually.
- `dev/config_attachment.yaml` drives attachment-related checks (document: yes).

## Architecture / boundaries

- `R/` one file per exported function; entrypoints:
  - `annotation_rmn_2d()` (`R/annotation_rmn2d_one.R`) — annotate a single 2D experiment.
  - `annotation_rmn2d_all()` (`R/annotation_rmn2d_all.R`) — multi-sequence workflow (cosy/hmbc/hsqc/jres/tocsy args).
  - `annotation()` (`R/annotation.R`) — low-level peak-pair comparison used by `annotation_rmn2d_one`.
  - `get_reference_database(sequence, bdd_standards=NULL)` — returns internal or user-supplied DB. Sequence values are lowercase (`"cosy"`, `"hmbc"`, ...).
  - `read_csv_file()` (`R/data_read.R`) — parse user peak-list CSV (default `sep=";"`, `dec="."`; requires F2.ppm / F1.ppm columns).
  - `duplicates()`, plus internal ggplot/color helpers (`viridis.R`).
- Internal reference databases live in `R/sysdata.rda` (lazy-loaded objects `BdDReference_COSY`, `..._HMBC`, etc.) — not user-facing; access via `get_reference_database()`.
- Sample data + test CSVs are in `inst/extdata/` (e.g. `urine_synthese_cosy.csv`, `matrice_*.rda`).

## Gotchas

- Match tolerances default `ppm1_tol = ppm2_tol = 0.01` in `annotation()`.
- CRLF/separator assumptions matter: `read_csv_file()` defaults `sep=";"`, `dec="."`.
- To add a new reference DB sequence, you must add it to `R/sysdata.rda` (requires rebuilding the package `.rda`), the NAMESPACE handling is generated automatically.
- Package imports `stringr`, `ggplot2`, `viridisLite`, `utils`, `grDevices`; no external data-table/tidyverse deps — keep new code dependency-light.
- Tests live in `tests/testthat/` (~1 file per exported function); uses `testthat (>= 3.0.0)` edition 3.

## R Coding Best Practices

- Follow the tidyverse style guide — snake_case for functions/objects, spaces around binary operators, two-space indentation, 80-character line width.
- Every public function needs a roxygen2 block with `@export`, a short description, all `@param`s, `@return`, and an `@examples` section (wrap in `\dontrun{}` when it depends on external data).
- Validate arguments at the top of each function; stop with a clear, specific message:
  ```r
  my_func <- function(seq, ppm_tol = 0.01) {
    if (!is.character(seq) || length(seq) != 1) {
      stop("`seq` must be a single character string, e.g. \"cosy\"")
    }
    if (!is.numeric(ppm_tol) || ppm_tol <= 0) {
      stop("`ppm_tol` must be a positive numeric value")
    }
  }
  ```
- Test files follow a per-function skeleton covering normal input, edge cases, and error conditions:
  ```r
  test_that("my_func validates arguments", {
    expect_error(my_func(123), "`seq` must be a single character string")
    expect_error(my_func("cosy", ppm_tol = -1), "`ppm_tol` must be a positive numeric")
  })
  test_that("my_func returns expected structure", {
    out <- my_func("cosy")
    expect_s3_class(out, "data.frame")
    expect_named(out, c("ppm1", "ppm2", "theoricalLength", "Metabolite", "score"))
  })
  ```
- Prefer base-R vectorised operations (`apply`, `mapply`, `Map`) over explicit loops; keep the package lightweight (no data.table/tidyverse imports beyond `DESCRIPTION`).
- Tests are isolated; use fixtures from `inst/extdata/` only when needed.

## W4M Coding Best Practices (Galaxy tool integration)

For tools to be hosted on the W4M (Workflow4Metabolomics) Galaxy instance, they must follow the IUC quality standards (contribution guide: https://workflow4metabolomics.org/how-contribute):

- Keep the tool source in a GitHub repository.
- Declare all runtime dependencies via Conda (toolshed/conda packages).
- Provide functional tests written for Planemo (`planemo test`).
- Publish the tool to the Galaxy Main ToolShed.
- Adhere to the agreed data-exchange formats between W4M tools.
- Tools must be actively maintained by their developers; otherwise they may be removed.

## CRAN Package Rules

- Must pass `R CMD check` with 0 errors/warnings/notes; run `R CMD check --as-cran` before submitting.
- Never hand-edit `NAMESPACE` or man pages — regenerate with `devtools::document()`.
- `DESCRIPTION` must be valid CRAN metadata (Authors@R, License, proper `Imports`/`Suggests`).
- Every exported function needs a generated man page; wrap external-data `@examples` in `\dontrun{}`.
- No network access, absolute paths, or hidden dependencies in examples/tests.
- All packages listed in `Imports`/`Suggests` must actually be used, and used ones must be declared.

## Git Workflow (branches)

- Branch model: `master` (stable) ← `develop` (integration) ← `features_<xx>` (feature work).
- Never commit directly to `master` or `develop`; feature branches are the only place for new work.
- Feature branch naming convention: `features_<num>_<title>`, where `<num>` is a free-running sequential number and `<title>` is a short descriptive slug (e.g., `features_1_annotate_hmbc`). Branched from `develop`.
- After a feature is reviewed and tests pass, merge its branch back into `develop`.
- Promote `develop` → `master` only when `develop` is stable and tests pass; tag releases on `master`.
- Keep feature branches short-lived; rebase/merge regularly to avoid large divergences.
- Run `R CMD check` (or `devtools::check()`) and the test suite before merging into `develop`.

## Code Coverage

- When new features are added, add the corresponding tests so that code coverage stays at 95% or above.
- Run `covr::package_coverage()` (or `covr::report()`) locally to verify coverage before merging.

## Requirement Clarification

- When the user makes a request, ask clarifying questions to explicitly understand each demand before implementing.
- Do not assume intent; confirm scope, thresholds, and constraints with the user first.

## Language Conventions

- Conversations with the user are held in French.
- All written artifacts (files, code, documentation) are in English.

## Release notes

- RoxygenNote 7.3.3, License GPL-3. Maintainer: Marie Tremblay-Franco.
