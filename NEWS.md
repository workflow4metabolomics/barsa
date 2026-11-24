# barsa 0.1.0

## Breaking changes

* Renamed the public function `annotation_rmn_2d()` to `annotation_rmn2d_one()`
  to comply with the snake_case naming convention.
* Removed the `theoricalLength` column from the outputs of `annotation()` and
  `annotation_rmn2d_one()`. The outputs of `annotation()` now contain
  `ppm1`, `ppm2`, `Metabolite` and `score`.
* `annotation_rmn2d_all()`: renamed `tol_ppm1` to `ppm1_tol`, `tol_ppm2_jres` to `ppm2_tol_jres`, `tol_ppm2_c` to `ppm2_tol_c`; added `bdd_cosy`, `bdd_hmbc`, `bdd_hsqc`, `bdd_jres`, `bdd_tocsy` to supply user reference databases.
