test_that("duplicates returns a list with two data.frames", {
  assigned_peak_pairs <- data.frame(
    ppm1 = c(1.00),
    ppm2 = c(2.00),
    Metabolite = c("Met_A"),
    score = c(0.95)
  )

  bdd_standards <- list(
    Met_A = data.frame(ppm.dim1 = 1.00, ppm.dim2 = 2.00),
    Met_B = data.frame(ppm.dim1 = 1.00, ppm.dim2 = 2.00)
  )

  res <- duplicates(
    assigned_peak_pairs,
    bdd_standards,
    ppm1_tol = 0.01,
    ppm2_tol = 0.01
  )

  expect_true(is.list(res))
  expect_equal(length(res), 2)
  expect_true(is.data.frame(res[[1]]))
  expect_true(is.data.frame(res[[2]]))
})

test_that("duplicates detects peak pairs assigned to another metabolite", {
  assigned_peak_pairs <- data.frame(
    ppm1 = c(1.00),
    ppm2 = c(2.00),
    Metabolite = c("Met_A"),
    score = c(0.95)
  )

  bdd_standards <- list(
    Met_A = data.frame(ppm.dim1 = 1.00, ppm.dim2 = 2.00),
    Met_B = data.frame(ppm.dim1 = 1.005, ppm.dim2 = 2.005)
  )

  res <- duplicates(
    assigned_peak_pairs,
    bdd_standards,
    ppm1_tol = 0.01,
    ppm2_tol = 0.01
  )

  common_met_ppm_all_list <- res[[1]]
  metabolites_all_unicite <- res[[2]]

  expect_true(nrow(common_met_ppm_all_list) > 0)
  expect_true(nrow(metabolites_all_unicite) > 0)

  expect_true("Met_A" %in% common_met_ppm_all_list$nom_metabolite)
  expect_true("Met_B" %in% common_met_ppm_all_list$nom_metabolite)
})

test_that("duplicates does not report the same assigned metabolite as duplicate", {
  assigned_peak_pairs <- data.frame(
    ppm1 = c(1.00),
    ppm2 = c(2.00),
    Metabolite = c("Met_A"),
    score = c(0.95)
  )

  bdd_standards <- list(
    Met_A = data.frame(ppm.dim1 = 1.00, ppm.dim2 = 2.00)
  )

  res <- duplicates(
    assigned_peak_pairs,
    bdd_standards,
    ppm1_tol = 0.01,
    ppm2_tol = 0.01
  )

  expect_equal(nrow(res[[1]]), 0)
  expect_equal(nrow(res[[2]]), 0)
})

test_that("duplicates respects ppm tolerances", {
  assigned_peak_pairs <- data.frame(
    ppm1 = c(1.00),
    ppm2 = c(2.00),
    Metabolite = c("Met_A"),
    score = c(0.95)
  )

  bdd_standards <- list(
    Met_A = data.frame(ppm.dim1 = 1.00, ppm.dim2 = 2.00),
    Met_B = data.frame(ppm.dim1 = 1.05, ppm.dim2 = 2.05)
  )

  res <- duplicates(
    assigned_peak_pairs,
    bdd_standards,
    ppm1_tol = 0.01,
    ppm2_tol = 0.01
  )

  expect_equal(nrow(res[[1]]), 0)
  expect_equal(nrow(res[[2]]), 0)
})

test_that("duplicates works with several assigned peak pairs", {
  assigned_peak_pairs <- data.frame(
    ppm1 = c(1.00, 3.00),
    ppm2 = c(2.00, 4.00),
    Metabolite = c("Met_A", "Met_C"),
    score = c(0.95, 0.80)
  )

  bdd_standards <- list(
    Met_A = data.frame(ppm.dim1 = 1.00, ppm.dim2 = 2.00),
    Met_B = data.frame(ppm.dim1 = 1.005, ppm.dim2 = 2.005),
    Met_C = data.frame(ppm.dim1 = 3.00, ppm.dim2 = 4.00),
    Met_D = data.frame(ppm.dim1 = 3.005, ppm.dim2 = 4.005)
  )

  res <- duplicates(
    assigned_peak_pairs,
    bdd_standards,
    ppm1_tol = 0.01,
    ppm2_tol = 0.01
  )

  common_met_ppm_all_list <- res[[1]]

  expect_true("Met_B" %in% common_met_ppm_all_list$nom_metabolite)
  expect_true("Met_D" %in% common_met_ppm_all_list$nom_metabolite)
})

test_that("duplicates traite 1000 paires sans rbind quadratique", {
  pairs <- data.frame(ppm1 = seq(1, 1000, length.out = 200), ppm2 = rep(2, 200),
                      Metabolite = "Met_A", score = 0.9)
  bdd <- lapply(1:5, function(i) data.frame(ppm.dim1 = 1.0, ppm.dim2 = 2.0))
  names(bdd) <- paste0("Met_", LETTERS[1:5])
  t <- system.time(res <- duplicates(pairs, bdd, 0.01, 0.01))
  expect_true(t[["elapsed"]] < 30)
})
