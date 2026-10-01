# barsa 0.1.0

## Breaking changes

* Renamed the public function `annotation_rmn_2d()` to `annotation_rmn2d_one()`
  to comply with the snake_case naming convention.
* Removed the `theoricalLength` column from the outputs of `annotation()` and
  `annotation_rmn2d_one()`. The outputs of `annotation()` now contain
  `ppm1`, `ppm2`, `Metabolite` and `score`.
