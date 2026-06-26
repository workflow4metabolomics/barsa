test_that("BdDReference internal databases have valid structure", {
  sequences <- c("COSY", "HMBC", "HSQC", "JRES", "TOCSY")

  required_columns <- c("ppm.dim1", "ppm.dim2")

  for (sequence in sequences) {
    bdd <- get_reference_database(sequence)

    expect_true(is.list(bdd))
    expect_true(length(bdd) > 0)

    for (metabolite in names(bdd)) {
      expect_true(is.data.frame(bdd[[metabolite]]))

      missing_cols <- setdiff(required_columns, names(bdd[[metabolite]]))

      expect_equal(
        missing_cols,
        character(0),
        info = paste("Missing required columns in", sequence, "-", metabolite)
      )
    }
  }
})
