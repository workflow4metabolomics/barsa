# barsa Quality-Audit Actions — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Execute the 15 approved quality-audit actions (Q1–Q15) on package `barsa` 0.1.0 — validation, performance, API consistency, docs, packaging hygiene — without changing the annotation results.

**Architecture:** A sequence of small, independently testable changes: refactor the annotation core (`annotation()`, `duplicates()`, `annotation_rmn2d_one()`) to remove quadratic `rbind` accumulation and to address columns by name; harden input validation on the three public entry points; unify threshold semantics; align and extend the `annotation_rmn2d_all()` signature; delete the locally re-implemented `viridis()`; fix docs, data, and packaging; add CI. Each task keeps `R CMD check` green and runs test-first.

**Tech Stack:** R package (testthat edition 3, roxygen2 7.3.3, ggplot2, stringr, viridisLite). CI via GitHub Actions (`r-lib/actions`).

**Spec:**
- `/workspace/quality-audit/FINDINGS.md` (findings + evidence)
- `/workspace/quality-audit/ACTIONS.md` (decisions: all 15 = Fix, user-approved 2026-11-24)

## Global Constraints

- Package contract: `Depends: R (>= 3.5)`, `Suggests: testthat (>= 3.0.0)`, edition 3 — keep compatible code and use only existing declared imports.
- Public API stays base R (no new hard dependencies beyond `Imports: ggplot2, grDevices, stringr, utils, viridisLite`).
- Annotation results must not change: all existing behavior tests (`tests/testthat/`) act as the regression net and must keep passing (modulo tests intentionally adapted for Q4/Q5 in their own tasks).
- New validation errors follow the existing English message style (`stop("...", call. = FALSE)`, cf. `read_csv_file`, `get_reference_database`); keep public parameter names as-is except the renames in Q5.
- Roxygen docs regenerate with `Rscript -e 'devtools::document(".")'`; never edit `NAMESPACE`/`man/*.Rd` by hand.
- Breaking changes go in `NEWS.md` (Q5).
- `Config/testthat/edition: 3` stays; run tests with `Rscript -e 'devtools::test()'`, full gate with `R CMD build` + `R CMD check --as-cran`.

## Review Focus

Inputs the spec implies but no task's tests exercise, most likely first:

1. `annotation_rmn2d_all()` called with no sequence enabled at all must now raise a clear error instead of returning an empty result (was: silent 0×0 `combination`).
2. `annotation_rmn2d_one()`/`annotation()` given a raw matrix whose columns are **named but not** `F2.ppm`/`F1.ppm` (e.g. a user CSV with `Peak;Intensity;F1.ppm;F2.ppm`) must raise a clear error, never silently return wrong matches.
3. `annotation_rmn2d_all()` with a flag set to `2` (or any non-0/1) must error, not silently produce an empty `combination`.
4. `annotation()` refactor must keep the `NA`-in-F1 row-skip behavior and the per-metabolite dedup/score semantics identical (pin with existing tests + one new boundary test).
5. Graphics after removing `viridis.R` must still render a ggplot with the same score-coloring (only the color source changes to `viridisLite::viridis`).

Each line is pinned to a test in the owning task below.

---

### Task 1: `annotation()` — dead code, named columns, no `rbind`

**Files:**
- Modify: `R/annotation.R` (whole file body)
- Test: `tests/testthat/test-annotation.R` (adapt fixtures + add)

**Interfaces:**
- Consumes: nothing changed from earlier tasks.
- Produces: `annotation(matrice_complexe, bdd_standards, nom_sequence, ppm1_tol = 0.01, ppm2_tol = 0.01)` → `data.frame(ppm1, ppm2, Metabolite, score)`; **input columns now required by name**: `F2.ppm` (x/`ppm_annotation_f2`) and `F1.ppm` (y/`ppm_annotation_f1`). Behavior otherwise identical.

- [ ] **Step 1: Rename the fixture columns in the two affected test files**

All synthetic input matrices use `data.frame(id = ..., ppm2 = ..., ppm1 = ...)`; change
to `data.frame(id = ..., F2.ppm = ..., F1.ppm = ...)` keeping the same numeric values in
the same columns (old `ppm2` value → `F2.ppm`, old `ppm1` value → `F1.ppm`).

This covers **both** `tests/testthat/test-annotation.R` AND the 8 input matrices in
`tests/testthat/test-annotation_rmn2d_one.R` (that file's `bdd_standards` fixtures keep
`ppm1`/`ppm2` names — the reference DB is read by position). Doing both here keeps the
full suite green after this commit (Task 3 no longer renames fixtures — see ledger R5).

Run `Rscript -e 'devtools::test(filter = "annotation")'` and
`Rscript -e 'devtools::test(filter = "annotation_rmn2d_one")'` — **do not fix the code
yet**; expect failures on the missing `F2.ppm` column.

- [ ] **Step 2: Write two failing tests**

In `tests/testthat/test-annotation.R` add:

```r
test_that("annotation exige les colonnes F2.ppm et F1.ppm", {
  m <- data.frame(id = 1, F2 = 1.2, F1 = 3.4)
  expect_error(
    annotation(m, list(Glucose = data.frame(a = 1.2, b = 3.4)), "COSY"),
    "F2.ppm"
  )
})

test_that("annotation exige une base de référence en liste", {
  expect_error(
    annotation(data.frame(id = 1, F2.ppm = 1.2, F1.ppm = 3.4),
               data.frame(a = 1.2, b = 3.4), "COSY"),
    "list"
  )
})
```

Run → both FAIL.

- [ ] **Step 3: Rewrite the body of `annotation()` in `R/annotation.R`**

- Delete dead code: `annotations` accumulation (old lines 39, 64–66), `e <- simpleMessage("end of file")` (old 61), empty `tryCatch` wrapper (old 62–89) and its commented handler.
- Read columns by name: `ppm_annotation_f1 <- matrice_complexe[["F1.ppm"]][p]` (y/dim2) and `ppm_annotation_f2 <- matrice_complexe[["F2.ppm"]][p]` (x/dim1); check both names exist up front with `stop("...F2.ppm...", call. = FALSE)` and `stop("...F1.ppm...", call. = FALSE)`.
- Keep the reference-DB read BY POSITION as today: `ppm1_m <- current_metabolite[, 1]`, `ppm2_m <- current_metabolite[, 2]` (bdd fixtures still use `ppm1`/`ppm2` names — unaffected).
- Validate `bdd_standards` is a named list: `stop("'bdd_standards' must be a list", call. = FALSE)`; `stop("... must be named ...")` if `is.null(names(bdd_standards))`.
- Remove per-row `rbind`: collect the matched reference pairs for each metabolite into a plain list of row vectors (or a list of 2-col data.frames), then build `annotated_ppm_ref` with a **single** `data.frame()`/`rbind` per metabolite; append each metabolite's result block to a `list()` and do one final `rbind` into `assigned_peak_pairs`. Keep exactly: tolerance matching with `>=`/`<=` on both dims, per-metabolite dedup before scoring, `presence_score <- round(n_matched/nb_peaks_metabolite, 4)`, `NA`-in-`F1.ppm` skip, `round(., 4)` on output dims, and the empty `data.frame(ppm1, ppm2, Metabolite, score)` return.
- Keep the roxygen skeleton; it needs only the `@param` wording for the raw matrix (mention required columns `F2.ppm`, `F1.ppm`).

- [ ] **Step 4: Run the full `test-annotation.R` suite**

Run: `Rscript -e 'devtools::test(filter = "annotation")'`
Expected: all tests PASS (both new tests + the adapted ones).

- [ ] **Step 5: Benchmark**

Create `dev/benchmark.R`:

```r
# Benchmark annotation() — before/after rbind refactor
source-less script: set.seed(1); m <- data.frame(id = 1:2000, F2.ppm = round(runif(2000, 0, 9), 3), F1.ppm = round(runif(2000, 0, 9), 3)); bdd <- barsa::get_reference_database("cosy"); print(system.time(barsa::annotation(m, bdd, "COSY", 0.01, 0.01)))
```

Run: `Rscript dev/benchmark.R`
Expected: completes; record wall time next to the pre-refactor reference (296 s). No numeric assertion — this is a manual benchmark instrument.

- [ ] **Step 6: Commit**

```bash
git add R/annotation.R tests/testthat/test-annotation.R dev/benchmark.R
git commit -m "refactor: remove dead code and rbind loops in annotation(); address columns by name"
```

---

### Task 2: `annotation_rmn2d_all()` — no global option side effect + input validation

**Files:**
- Modify: `R/annotation_rmn2d_all.R`
- Test: `tests/testthat/test-annotation_rmn2d_all.R`

**Interfaces:**
- Consumes: Task 1 (behavior net unchanged).
- Produces: `annotation_rmn2d_all()` raises clear errors instead of silent empty results; no longer mutates `getOption("max.print")`. Signature unchanged in this task.

- [ ] **Step 1: Write failing tests**

In `tests/testthat/test-annotation_rmn2d_all.R`:

```r
test_that("annotation_rmn2d_all ne modifie pas les options globales", {
  before <- getOption("max.print")
  suppressMessages(annotation_rmn2d_all(cosy = 1, matrice_cosy = data.frame(),
                                        unicite = "NO"))
  expect_identical(getOption("max.print"), before)
})

test_that("annotation_rmn2d_all exige au moins une séquence", {
  expect_error(annotation_rmn2d_all(), "sequence")
})

test_that("annotation_rmn2d_all refuse un flag hors 0/1", {
  expect_error(annotation_rmn2d_all(cosy = 2, matrice_cosy = data.frame()), "0|1")
})

test_that("annotation_rmn2d_all exige une matrice quand le flag est actif", {
  expect_error(annotation_rmn2d_all(cosy = 1, matrice_cosy = NULL), "matrice_cosy")
})
```

Run → expect FAIL (all 4).

- [ ] **Step 2: Implement**

In `R/annotation_rmn2d_all.R`:
- Delete line 83 `options(max.print = 999999999)`.
- Before the annotation loops, validate: each sequence flag is `0` or `1` (else `stop("...0 or 1...", call. = FALSE)`); if a flag is `1`, its `matrice_<seq>` must be a `data.frame` (else clear `stop("'matrice_cosy' must be provided when cosy = 1", call. = FALSE)` style message); at least one flag is `1` (else `stop("At least one sequence must be requested", call. = FALSE)`). Keep accepting zero-row data.frames (used by existing tests).

- [ ] **Step 3: Run tests**

Run: `Rscript -e 'devtools::test(filter = "all")'`
Expected: all PASS (new + existing 9).

- [ ] **Step 4: Commit**

```bash
git add R/annotation_rmn2d_all.R tests/testthat/test-annotation_rmn2d_all.R
git commit -m "fix: drop global max.print side effect; validate annotation_rmn2d_all inputs"
```

---

### Task 3: `annotation_rmn2d_one()` — input validation + no `rbind` in the unicity loop

**Files:**
- Modify: `R/annotation_rmn2d_one.R`
- Test: `tests/testthat/test-annotation_rmn2d_one.R`

**Interfaces:**
- Consumes: Task 1 (named columns `F2.ppm`/`F1.ppm` are now required by `annotation()`; pass-through unchanged), Task 2 (validation style).
- Produces: `annotation_rmn2d_one(matrice_complexe, bdd_standards, nom_sequence, ppm1_tol = 0.01, ppm2_tol = 0.01, seuil_score = 0, unicite = "NO")` validates `matrice_complexe` (data.frame), `bdd_standards` (list), `unicite` (one of `"NO"`/`"YES"`); unicity count loop no longer uses `rbind`.

- [ ] **Step 1: Fixture rename already done in Task 1** (ledger R5)
- [ ] **Step 2: Write the failing validation tests**

In `tests/testthat/test-annotation_rmn2d_one.R`:

```r
test_that("annotation_rmn2d_one exige une matrice data.frame", {
  expect_error(annotation_rmn2d_one("nope", list(), "COSY"), "matrice_complexe")
})

test_that("annotation_rmn2d_one refuse un unicite invalide", {
  m <- data.frame(id = 1, F2.ppm = 1.2, F1.ppm = 3.4)
  expect_error(annotation_rmn2d_one(m, list(Glucose = data.frame(a = 1.2, b = 3.4)), "COSY", unicite = "MAYBE"), "unicite")
})
```

Run → both FAIL (no input validation yet).

- [ ] **Step 3: Implement in `R/annotation_rmn2d_one.R`**

- Validate `matrice_complexe` is a `data.frame`, `bdd_standards` is a list, `unicite %in% c("NO", "YES")` — each with `stop(..., call. = FALSE)`.
- Replace the `for (g...)` + `rbind.data.frame` unicity-count loop (old lines 76–82) with a vectorized computation (per-row count via `vapply(seq_len(nrow(unicity_all)), ...)` or `table()` on `unicity_all$Metabolite`), producing the same `annotated_pairs_count` column in the same order. Keep the empty-`unicity_all` branch returning a 5-column empty `data.frame(ppm1, ppm2, Metabolite, annotated_pairs_count, score)`.

- [ ] **Step 4: Run tests**

Run: `Rscript -e 'devtools::test(filter = "annotation_rmn2d_one")'`
Expected: all PASS (new + existing 8).

- [ ] **Step 5: Commit**

```bash
git add R/annotation_rmn2d_one.R tests/testthat/test-annotation_rmn2d_one.R
git commit -m "refactor: validate annotation_rmn2d_one inputs; vectorize unicity count"
```

---

### Task 4: `duplicates()` — no `rbind` in the loops, same output

**Files:**
- Modify: `R/duplicates.R`
- Test: `tests/testthat/test-duplicates.R`

**Interfaces:**
- Consumes: nothing.
- Produces: `duplicates(assigned_peak_pairs, bdd_standards, ppm1_tol = 0.01, ppm2_tol = 0.01)` → `list(common_met_ppm_all_list, metabolites_all_unicite)` with identical semantics and output columns (`nom_metabolite`), built without per-row `rbind`.

- [ ] **Step 1: Write a performance-sanity test (failing)**

```r
test_that("duplicates traite 1000 paires sans rbind quadratique", {
  pairs <- data.frame(ppm1 = seq(1, 1000, length.out = 200), ppm2 = rep(2, 200),
                      Metabolite = "Met_A", score = 0.9)
  bdd <- lapply(1:5, function(i) data.frame(ppm.dim1 = 1.0, ppm.dim2 = 2.0))
  names(bdd) <- paste0("Met_", LETTERS[1:5])
  t <- system.time(res <- duplicates(pairs, bdd, 0.01, 0.01))
  expect_true(t[["elapsed"]] < 30)
})
```

Run → expected currently slow/failing (>30 s) or at least unstable; record result.

- [ ] **Step 2: Rewrite the loops in `R/duplicates.R`**

Remove `rbind`/`rbind.data.frame` from inside both loops (old lines 71–101). Strategy: for each assigned pair, compute the candidate matches per metabolite in a vectorized comparison, collect matching rows into a `list()` (no per-row `rbind`), and after the pair loop build each output data.frame with one `rbind`/constructor call; keep `unique.data.frame()` dedup and the `metabolite_name != assigned_peak_pairs[j, 3]` exclusion identical. Preserve the returned columns exactly.

- [ ] **Step 3: Run tests**

Run: `Rscript -e 'devtools::test(filter = "duplicates")'`
Expected: all PASS; the new perf test's elapsed drops well below 30 s.

- [ ] **Step 4: Commit**

```bash
git add R/duplicates.R tests/testthat/test-duplicates.R
git commit -m "refactor: remove quadratic rbind accumulation in duplicates()"
```

---

### Task 5: Unify threshold semantics on `>=` in `annotation_rmn2d_all()`

**Files:**
- Modify: `R/annotation_rmn2d_all.R` (the `averageScore` filter)
- Test: `tests/testthat/test-annotation_rmn2d_all.R`

**Interfaces:**
- Consumes: Task 2 (post-validation function).
- Produces: `exp_combi_avg_score_seuil <- exp_combi_avg_score[avg >= seuil_score]` — inclusive, matching `annotation_rmn2d_one()`.

- [ ] **Step 1: Adapt the existing threshold test to the new semantics**

Replace the test `seuil_score filtre sur averageScore strictement superieur` with one asserting the inclusive behavior: keep its mocked scores (Alanine 0.7 avg, Citrate 0.9); call with `seuil_score = 0.7` and additionally with `seuil_score = 0.9`, expecting `Metabolite == "alanine"` and `"citrate"` respectively. Run → FAIL against current `>` filter (the `=0.9` case returns empty, expected Citrate).

- [ ] **Step 2: Change the comparison**

In `R/annotation_rmn2d_all.R`: `averageScore > seuil_score` → `averageScore >= seuil_score`.

- [ ] **Step 3: Run tests**

Run: `Rscript -e 'devtools::test(filter = "all")'`
Expected: all PASS.

- [ ] **Step 4: Commit**

```bash
git add R/annotation_rmn2d_all.R tests/testthat/test-annotation_rmn2d_all.R
git commit -m "fix: apply threshold inclusively in annotation_rmn2d_all like annotation_rmn2d_one"
```

---

### Task 6: `annotation_rmn2d_all()` signature — rename tolerance params + wire user-provided databases

**Files:**
- Modify: `R/annotation_rmn2d_all.R` (signature + body + roxygen)
- Modify: `R/get_reference_database.R` (roxygen only)
- Modify: `tests/testthat/test-annotation_rmn2d_all.R`
- Modify: `vignettes/barsa_multiple_sequences.Rmd` (rename usages)
- Modify: `NEWS.md`
- Regenerate: `man/`, `NAMESPACE`

**Interfaces:**
- Consumes: Task 5.
- Produces:
  - New signature: `annotation_rmn2d_all(cosy = 0, matrice_cosy = NULL, bdd_cosy = NULL, hmbc = 0, matrice_hmbc = NULL, bdd_hmbc = NULL, hsqc = 0, matrice_hsqc = NULL, bdd_hsqc = NULL, jres = 0, matrice_jres = NULL, bdd_jres = NULL, tocsy = 0, matrice_tocsy = NULL, bdd_tocsy = NULL, ppm1_tol = 0.01, ppm2_tol_jres = 0.002, ppm2_tol_c = 0.5, seuil_score = 0, unicite = "NO")`
  - Renames: `tol_ppm1` → `ppm1_tol`, `tol_ppm2_jres` → `ppm2_tol_jres`, `tol_ppm2_c` → `ppm2_tol_c`.
  - New: per-sequence `bdd_<seq>` parameters; when non-`NULL` they are passed to `annotation_rmn2d_one()` as the reference database, else the internal one via `get_reference_database(seq)` (drop the always-internal second arg).
  - `get_reference_database()` drops `@keywords internal` (stays exported — it is used in vignette examples).

- [ ] **Step 1: Update the existing `annotation_rmn2d_all` tests to the new tolerance names**

All `tol_ppm1`/`tol_ppm2_jres`/`tol_ppm2_c` usages in `tests/testthat/test-annotation_rmn2d_all.R` → new names. Run → expect FAIL (unused argument errors).

- [ ] **Step 2: Write a failing test for user-provided databases**

```r
test_that("annotation_rmn2d_all utilise la base fournie par l'utilisateur", {
  my_db <- list(Glucose = data.frame(ppm.dim1 = 1.2, ppm.dim2 = 3.4))
  seen <- NULL
  testthat::local_mocked_bindings(
    annotation_rmn2d_one = function(matrice_complexe, bdd_standards, nom_sequence,
                                    ppm1_tol, ppm2_tol, seuil_score, unicite) {
      seen <<- bdd_standards
      list(assigned_peak = data.frame(Metabolite = "Glucose", score = 1))
    },
    .package = "barsa"
  )
  suppressMessages(annotation_rmn2d_all(cosy = 1, matrice_cosy = data.frame(),
                                        bdd_cosy = my_db, unicite = "NO"))
  expect_identical(seen, my_db)
})
```

Run → FAIL (bdd_cosy unused argument).

- [ ] **Step 3: Implement the signature change in `R/annotation_rmn2d_all.R`**

Apply the new signature; update each `get_reference_database("cosy", BdDReference_COSY)`-style call to `get_reference_database("cosy", bdd_cosy)` (same for hmbc/hsqc/jres/tocsy; `bdd_<seq> = NULL` default). Update the `stop`-style and roxygen `@param` docs; complete the `@return` (already documented). Update `@examples` to the new names.

- [ ] **Step 4: Regenerate docs**

Run: `Rscript -e 'devtools::document(".")'`
Expected: `man/annotation_rmn2d_all.Rd` and `man/get_reference_database.Rd` updated; `NAMESPACE` unchanged (no new exports).

- [ ] **Step 5: Update `vignettes/barsa_multiple_sequences.Rmd`**

Rename `tol_ppm1` → `ppm1_tol`, `tol_ppm2_c` → `ppm2_tol_c` in the multiple-annotation chunk and prose.

- [ ] **Step 6: Add a Breaking changes entry to `NEWS.md`**

```markdown
## barsa 0.1.0 (unreleased)

### Breaking changes
* `annotation_rmn2d_all()`: renamed `tol_ppm1` to `ppm1_tol`, `tol_ppm2_jres` to `ppm2_tol_jres`, `tol_ppm2_c` to `ppm2_tol_c`; added `bdd_cosy`, `bdd_hmbc`, `bdd_hsqc`, `bdd_jres`, `bdd_tocsy` to supply user reference databases.
```

- [ ] **Step 7: Run the full suite**

Run: `Rscript -e 'devtools::test()'`
Expected: all tests PASS.

- [ ] **Step 8: Commit**

```bash
git add R/annotation_rmn2d_all.R R/get_reference_database.R man tests vignettes NEWS.md
git commit -m "feat!: rename tolerance args and wire user databases into annotation_rmn2d_all"
```

---

### Task 7: `viridis()` removal — use `viridisLite::viridis()` + fix `annotation_graph()` indices and example

**Files:**
- Delete: `R/viridis.R`, `man/viridis.Rd`, `tests/testthat/test-viridis.R`
- Modify: `R/annotation_graph.R` (color call, magic indices, roxygen example)
- Test: `tests/testthat/test-annotation_graph.R`

**Interfaces:**
- Consumes: Task 1, Task 3 (`annotation()`/`annotation_rmn2d_one()` now produce `F2.ppm`/`F1.ppm`-named raw matrices upstream).
- Produces: `annotation_graph()` behavior identical; colors from `viridisLite::viridis(n)`; column lookup by name/fallback documented; `viridis` no longer defined/exported.

- [ ] **Step 1: Write the failing removal test**

In `tests/testthat/test-annotation_graph.R`:

```r
test_that("annotation_graph garde un rendu ggplot après la suppression de viridis()", {
  raw <- data.frame(Peak = 1:3, F2.ppm = c(3.45, 2.10, 1.25), F1.ppm = c(4.12, 7.25, 3.80))
  ann <- data.frame(d1 = c(3.45, 2.10), d2 = c(4.12, 7.25),
                    theoritical = c(15, 2), metabolite = c("xxGlucose", "xxLactate"), score = c(0.95, 0.75))
  p <- annotation_graph(raw, ann, "COSY")
  expect_s3_class(p, "ggplot")
  expect_s3_class(p$scales, "ScalesList")
})
```

Run → PASS even before the refactor; the meaningful check is that the graph still
builds (Step 3) and that no reference to a `viridis()` symbol remains (Step 4 grep).

- [ ] **Step 2: Delete files and fix `R/annotation_graph.R`**

- `git rm R/viridis.R man/viridis.Rd tests/testthat/test-viridis.R`
- Replace `scale_colour_manual(values = viridis(lgr))` with `scale_colour_manual(values = viridisLite::viridis(lgr))`.
- Replace the magic index fallbacks with explicit branch logic: the score column must be the column named `"score"` (error if absent), the label column one of `"Metabolite"`/`"metabolite"` (error if neither) — no numeric `else 4`/`else 5` fallbacks.
- Remove the broken `\dontrun` example (old lines 29–41 referencing `inst/"extdata"` and deleted files) and replace with a corrected minimal example using inline data.

- [ ] **Step 3: Run test-annotation_graph + full suite**

Run: `Rscript -e 'devtools::test()'`
Expected: all PASS; no reference to the deleted `viridis` function remains (grep `R/` for `\bviridis\(`).

- [ ] **Step 4: Commit**

```bash
git add -A R tests man
git commit -m "refactor: use viridisLite::viridis directly; remove local viridis() and magic column indices"
```

---

### Task 8: Remove the placeholder test file

**Files:**
- Delete: `tests/testthat/test-fonction_name.R`

**Interfaces:** none.

- [ ] **Step 1: Delete**

```bash
git rm tests/testthat/test-fonction_name.R
```

- [ ] **Step 2: Run the suite**

Run: `Rscript -e 'devtools::test()'`
Expected: all PASS.

- [ ] **Step 3: Commit**

```bash
git commit -m "test: remove placeholder test-fonction_name.R"
```

---

### Task 9: Packaging hygiene — `.Rbuildignore`/`.gitignore`

**Files:**
- Modify: `.Rbuildignore`
- Modify: `.gitignore`

**Interfaces:** none.

- [ ] **Step 1: Update `.Rbuildignore`**

Append:

```
^\.opencode$
^\.superpowers$
^docs$
^review$
^quality-audit$
```

Keep existing entries (`.Rproj`, `LICENSE.md`, `dev`, `doc`, `Meta`).

- [ ] **Step 2: Update `.gitignore`**

Append `*.Rcheck/` and `/barsa_*.tar.gz`.

- [ ] **Step 3: Verify the package tarball is clean**

Run: `R CMD build .` (in repo root, using the working copy), then `R CMD check --no-manual barsa_0.1.0.tar.gz`
Expected: no `.opencode` / `.superpowers` / `docs` / `review` / `quality-audit` NOTE; hidden-files NOTE gone (locale/qpdf warnings are environment-only).

- [ ] **Step 4: Commit**

```bash
git add .Rbuildignore .gitignore
git commit -m "chore: exclude workspace dirs from package build; ignore Rcheck artifacts"
```

---

### Task 10: Clean duplicate/unused data in `inst/extdata`

**Files:**
- Delete: `inst/extdata/annotated_data.RData`, `inst/extdata/raw_data.RData`, `inst/extdata/matrice_cosy.rda`, `inst/extdata/matrice_hmbc.rda`, `inst/extdata/matrice_hsqc.rda`, `inst/extdata/matrice_jres.rda`, `inst/extdata/matrice_tocsy.rda`, `inst/extdata/annotated_data.rda`, `inst/extdata/raw_data.rda`
- Modify: (none in code — Task 7 already fixed the only reference in `annotation_graph`'s example)

**Interfaces:** none (kept CSV files `sentinel_*`, `urine_synthese_*` are the ones vignettes use).

- [ ] **Step 1: Confirm no code/tests/vignettes load the deleted files**

Run: `grep -rn "matrice_cosy.rda\|raw_data.rda\|annotated_data.rda\|raw_data.RData\|annotated_data.RData" R tests vignettes --include="*.R" --include="*.Rmd"`
Expected: no matches.

- [ ] **Step 2: Delete the files**

```bash
git rm inst/extdata/annotated_data.RData inst/extdata/raw_data.RData \
  inst/extdata/matrice_cosy.rda inst/extdata/matrice_hmbc.rda inst/extdata/matrice_hsqc.rda \
  inst/extdata/matrice_jres.rda inst/extdata/matrice_tocsy.rda inst/extdata/annotated_data.rda inst/extdata/raw_data.rda
```

- [ ] **Step 3: Run the suite + rebuild vignettes**

Run: `Rscript -e 'devtools::test()'` and `R CMD build .` (vignettes rebuild during build)
Expected: PASS; vignettes still build and reference only existing files.

- [ ] **Step 4: Commit**

```bash
git commit -m "chore: remove duplicate and unused example datasets from inst/extdata"
```

---

### Task 11: README + vignette prose fixes

**Files:**
- Create: `README.md`
- Modify: `vignettes/barsa.Rmd`
- Modify: `vignettes/barsa_multiple_sequences.Rmd`

**Interfaces:** uses final API from Task 6 (tolerance names, `bdd_<seq>`).

- [ ] **Step 1: Create `README.md`**

Sections: what barsa does (1 paragraph from `DESCRIPTION`), installation (`remotes::install_github("mtremblayfr/barsa")`), a minimal single-sequence example (mirroring the vignette's COSY chunk using `read_csv_file` + `annotation_rmn2d_one`), the list of the 5 sequences, and "Run the tests: `Rscript -e 'devtools::test()'`".

- [ ] **Step 2: Fix `vignettes/barsa.Rmd` prose**

- Replace the `Figure x:` captions (lines 87, 99, 120, 132) with descriptive captions or natural sentences.
- Fix typos: `chemical shits` → `chemical shifts`, `false postive` → `false positive`, `Reaf of peak list` (line ~273) → `Read of peak list`, `data object`, `an data object` → `a data object`, plus other obvious typo/grammar fixes in the touched paragraphs.

- [ ] **Step 3: Fix `vignettes/barsa_multiple_sequences.Rmd`**

- Complete the placeholder in the intro: replace `xx quality control samples from the SENTINEL ANR project are used...` with a concrete sentence (the actual QC samples) or remove the placeholder.
- Complete the truncated final paragraph (lines ~354–358) by describing the distinction the sentence opens with, or trim it to a complete sentence.
- Apply the same typos as Task 11 Step 2 where they occur.

- [ ] **Step 4: Verify vignettes still build**

Run: `R CMD build .` (rebuilds vignettes)
Expected: no errors; completed vignettes render.

- [ ] **Step 5: Commit**

```bash
git add README.md vignettes
git commit -m "docs: add README; complete and fix vignettes prose"
```

---

### Task 12: GitHub Actions CI (R-CMD-check + coverage)

**Files:**
- Create: `.github/workflows/R-CMD-check.yaml`

**Interfaces:** none.

- [ ] **Step 1: Create the workflow**

`R-CMD-check` job (ubuntu/macOS/windows × latest/4.5/4.4 via `r-lib/actions@v2` `setup-r` + `setup-r-dependencies` with `needs: check` so Suggested packages install), running `R CMD build`/`check` with `--as-cran`; a second `coverage` job that runs `covr::package_coverage()` on ubuntu (install `covr`), prints `percent_coverage`, and uploads to Codecov with `actions/upload-artifact` (fail-soft: `continue-on-error: true` if no `CODECOV_TOKEN` secret). Standard boilerplate from <https://github.com/r-lib/actions/tree/v2/examples>.

- [ ] **Step 2: Validate YAML locally**

Run: `Rscript -e 'yaml::read_yaml(".github/workflows/R-CMD-check.yaml"); cat("ok\n")'` (or a YAML lint equivalent).
Expected: `ok` — structurally valid.

- [ ] **Step 3: Trigger check manually once (optional, needs push)**

If the branch is pushed, confirm the actions page shows a green check for both jobs. If un-pushed, note the workflow is untested until first push — acceptable.

- [ ] **Step 4: Commit**

```bash
git add .github/workflows/R-CMD-check.yaml
git commit -m "ci: add GitHub Actions R-CMD-check and coverage workflows"
```

---

### Task 13: Final gate + ledger update

**Files:**
- Update: `quality-audit/FINDINGS.md` (statuses), `quality-audit/ACTIONS.md` (statuses)

**Interfaces:** all prior tasks.

- [ ] **Step 1: Full check**

Run: `R CMD build .` then `R CMD check --as-cran --no-manual barsa_0.1.0.tar.gz`
Expected: 0 ERROR, 0 WARNING (env-only warnings about locale/qpdf excluded), only environment NOTES.

- [ ] **Step 2: Mark actions done**

Set `Status` to `done` for Q1–Q15 in `quality-audit/ACTIONS.md`; add `Status: fixed` to each finding section in `quality-audit/FINDINGS.md`.

- [ ] **Step 3: Commit**

```bash
git add quality-audit
git commit -m "docs: close quality-audit actions after full check"
```

---

## Review Focus — test pinning recap

| # | Input / condition | Owning task |
|---|---|---|
| 1 | `annotation_rmn2d_all()` with no sequence → clear error | Task 2 Step 1 |
| 2 | Raw matrix named columns other than `F2.ppm`/`F1.ppm` → clear error | Task 1 Step 2 |
| 3 | Flag not 0/1 → clear error | Task 2 Step 1 |
| 4 | NA-row skip + per-metabolite dedup/score unchanged after refactor | Task 1 Step 4 (existing tests) |
| 5 | ggplot still renders after `viridis.R` removal | Task 7 Step 1 |
