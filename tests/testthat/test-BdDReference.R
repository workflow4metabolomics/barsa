test_that("BdDReference datasets have valid structure", {
  expected_objects <- c(
    "BdDReference_COSY",
    "BdDReference_HMBC",
    "BdDReference_HSQC",
    "BdDReference_JRES",
    "BdDReference_TOCSY"
  )

  required_columns <- c("ppm.dim1", "ppm.dim2")

  for (obj in expected_objects) {
    data(list = obj, package = "barsa")
    bdd <- get(obj)

    expect_true(is.list(bdd))
    expect_true(length(bdd) > 0)

    for (metabolite in names(bdd)) {
      expect_true(is.data.frame(bdd[[metabolite]]))

      missing_cols <- setdiff(required_columns, names(bdd[[metabolite]]))

      if (length(missing_cols) > 0) {
        stop(
          "Missing required columns in ", obj, " - ", metabolite, ": ",
          paste(missing_cols, collapse = ", "),
          call. = FALSE
        )
      }

      expect_equal(length(missing_cols), 0)
    }
  }
})
