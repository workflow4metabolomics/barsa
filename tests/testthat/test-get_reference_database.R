test_that("get_reference_database returns user-supplied database", {
  user_db <- list(
    Met_A = data.frame(
      ppm.dim1 = 1.00,
      ppm.dim2 = 2.00
    )
  )

  res <- get_reference_database(
    sequence = "COSY",
    database_standards = user_db
  )

  expect_identical(res, user_db)
})

test_that("get_reference_database accepts lower case sequence names", {
  res <- get_reference_database("cosy")

  expect_true(is.list(res))
  expect_true(length(res) > 0)
})

test_that("get_reference_database loads COSY reference database", {
  res <- get_reference_database("COSY")

  expect_true(is.list(res))
  expect_true(length(res) > 0)
})

test_that("get_reference_database loads all supported reference databases", {
  sequences <- c("COSY", "HMBC", "HSQC", "JRES", "TOCSY")

  for (seq_name in sequences) {
    res <- get_reference_database(seq_name)

    expect_true(is.list(res))
    expect_true(length(res) > 0)
  }
})

test_that("get_reference_database returns lists containing data.frames", {
  sequences <- c("COSY", "HMBC", "HSQC", "JRES", "TOCSY")

  for (seq_name in sequences) {
    res <- get_reference_database(seq_name)

    expect_true(all(vapply(res, is.data.frame, logical(1))))
  }
})

test_that("get_reference_database reference data frames contain required columns", {
  sequences <- c("COSY", "HMBC", "HSQC", "JRES", "TOCSY")
  required_columns <- c("ppm.dim1", "ppm.dim2")

  for (seq_name in sequences) {
    res <- get_reference_database(seq_name)

    for (metabolite in names(res)) {
      missing_cols <- setdiff(required_columns, names(res[[metabolite]]))

      if (length(missing_cols) > 0) {
        stop(
          "Missing required columns in ",
          seq_name,
          " - ",
          metabolite,
          ": ",
          paste(missing_cols, collapse = ", "),
          call. = FALSE
        )
      }

      expect_equal(length(missing_cols), 0)
    }
  }
})

test_that("get_reference_database throws an error for unsupported sequence", {
  expect_error(
    get_reference_database("NOPE"),
    "Unsupported NMR sequence"
  )
})

test_that("get_reference_database validates its arguments", {
  expect_error(get_reference_database(123),
               "`sequence` must be a single character string")
  expect_error(get_reference_database(c("cosy", "hmbc")),
               "`sequence` must be a single character string")
  expect_error(get_reference_database("cosy", database_standards = 1),
               "`database_standards` must be NULL or a list")
})
