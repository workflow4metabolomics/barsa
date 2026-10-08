test_that("duplicates returns a list with two data.frames", {
  assigned_peak_pairs <- data.frame(
    ppm1 = c(1.00),
    ppm2 = c(2.00),
    Metabolite = c("Met_A"),
    score = c(0.95)
  )

  database_standards <- list(
    Met_A = data.frame(ppm.dim1 = 1.00, ppm.dim2 = 2.00),
    Met_B = data.frame(ppm.dim1 = 1.00, ppm.dim2 = 2.00)
  )

  res <- duplicates(
    assigned_peak_pairs,
    database_standards,
    ppm1_tol = 0.01,
    ppm2_tol = 0.01
  )

  expect_true(is.list(res))
  expect_equal(length(res), 2)
  expect_true(is.data.frame(res$common_peaks))
  expect_true(is.data.frame(res$metabolites_all))
})

test_that("duplicates detects peak pairs assigned to another metabolite", {
  assigned_peak_pairs <- data.frame(
    ppm1 = c(1.00),
    ppm2 = c(2.00),
    Metabolite = c("Met_A"),
    score = c(0.95)
  )

  database_standards <- list(
    Met_A = data.frame(ppm.dim1 = 1.00, ppm.dim2 = 2.00),
    Met_B = data.frame(ppm.dim1 = 1.005, ppm.dim2 = 2.005)
  )

  res <- duplicates(
    assigned_peak_pairs,
    database_standards,
    ppm1_tol = 0.01,
    ppm2_tol = 0.01
  )

  common_peaks_list <- res$common_peaks
  metabolites_all <- res$metabolites_all

  expect_true(nrow(common_peaks_list) > 0)
  expect_true(nrow(metabolites_all) > 0)

  expect_true("Met_A" %in% common_peaks_list$metabolite_name)
  expect_true("Met_B" %in% common_peaks_list$metabolite_name)
})

test_that("duplicates does not report the same assigned metabolite as duplicate", {
  assigned_peak_pairs <- data.frame(
    ppm1 = c(1.00),
    ppm2 = c(2.00),
    Metabolite = c("Met_A"),
    score = c(0.95)
  )

  database_standards <- list(
    Met_A = data.frame(ppm.dim1 = 1.00, ppm.dim2 = 2.00)
  )

  res <- duplicates(
    assigned_peak_pairs,
    database_standards,
    ppm1_tol = 0.01,
    ppm2_tol = 0.01
  )

  expect_equal(nrow(res$common_peaks), 0)
  expect_equal(nrow(res$metabolites_all), 0)
})

test_that("duplicates respects ppm tolerances", {
  assigned_peak_pairs <- data.frame(
    ppm1 = c(1.00),
    ppm2 = c(2.00),
    Metabolite = c("Met_A"),
    score = c(0.95)
  )

  database_standards <- list(
    Met_A = data.frame(ppm.dim1 = 1.00, ppm.dim2 = 2.00),
    Met_B = data.frame(ppm.dim1 = 1.05, ppm.dim2 = 2.05)
  )

  res <- duplicates(
    assigned_peak_pairs,
    database_standards,
    ppm1_tol = 0.01,
    ppm2_tol = 0.01
  )

  expect_equal(nrow(res$common_peaks), 0)
  expect_equal(nrow(res$metabolites_all), 0)
})

test_that("duplicates works with several assigned peak pairs", {
  assigned_peak_pairs <- data.frame(
    ppm1 = c(1.00, 3.00),
    ppm2 = c(2.00, 4.00),
    Metabolite = c("Met_A", "Met_C"),
    score = c(0.95, 0.80)
  )

  database_standards <- list(
    Met_A = data.frame(ppm.dim1 = 1.00, ppm.dim2 = 2.00),
    Met_B = data.frame(ppm.dim1 = 1.005, ppm.dim2 = 2.005),
    Met_C = data.frame(ppm.dim1 = 3.00, ppm.dim2 = 4.00),
    Met_D = data.frame(ppm.dim1 = 3.005, ppm.dim2 = 4.005)
  )

  res <- duplicates(
    assigned_peak_pairs,
    database_standards,
    ppm1_tol = 0.01,
    ppm2_tol = 0.01
  )

  common_peaks_list <- res$common_peaks

  expect_true("Met_B" %in% common_peaks_list$metabolite_name)
  expect_true("Met_D" %in% common_peaks_list$metabolite_name)
})

test_that("duplicates validates its arguments", {
  assigned_peak_pairs <- data.frame(
    ppm1 = c(1.00, 3.00),
    ppm2 = c(2.00, 4.00),
    Metabolite = c("Met_A", "Met_C"),
    score = c(0.95, 0.80)
  )

  database_standards <- list(
    Met_A = data.frame(ppm.dim1 = 1.00, ppm.dim2 = 2.00)
  )

  expect_error(duplicates(1, database_standards),
               "`assigned_peak_pairs` must be a data.frame")
  expect_error(
    duplicates(data.frame(a = 1, b = 2), database_standards),
    "`assigned_peak_pairs` must contain the columns"
  )
  expect_error(duplicates(assigned_peak_pairs, 1),
               "`database_standards` must be a list")
  expect_error(duplicates(assigned_peak_pairs, database_standards, ppm1_tol = -1),
               "`ppm1_tol` must be a single positive numeric value")
  expect_error(duplicates(assigned_peak_pairs, database_standards, ppm2_tol = "x"),
               "`ppm2_tol` must be a single positive numeric value")
})
