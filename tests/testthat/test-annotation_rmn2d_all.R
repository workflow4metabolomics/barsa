test_that("annotation_rmn2d_all retourne seulement les séquences demandées et combination", {
  testthat::local_mocked_bindings(
    get_reference_database = function(sequence, bdd) data.frame(ref = sequence),

    annotation_rmn2d_one = function(data_matrix, database_standards, sequence_name,
                                 ppm1_tol, ppm2_tol, score_threshold, unicity) {
      list(
        assigned_peak = data.frame(
          Metabolite = c("Alanine", "Glucose"),
          score = c(0.8, 0.4)
        )
      )
    },
    .package = "barsa"
  )

  res <- annotation_rmn2d_all(
    cosy = TRUE,
    data_cosy = data.frame(),
    hmbc = TRUE,
    data_hmbc = data.frame(),
    score_threshold = 0,
    unicity = "NO"
  )

  expect_named(res, c("COSY", "HMBC", "combination"))
  expect_s3_class(res$COSY$assigned_peak, "data.frame")
  expect_s3_class(res$HMBC$assigned_peak, "data.frame")
  expect_s3_class(res$combination, "data.frame")
})

test_that("combination contient les scores par sequence et averageScore", {
  testthat::local_mocked_bindings(
    get_reference_database = function(sequence, bdd) data.frame(ref = sequence),

    annotation_rmn2d_one = function(data_matrix, database_standards, sequence_name,
                                 ppm1_tol, ppm2_tol, score_threshold, unicity) {
      if (sequence_name == "COSY") {
        assigned <- data.frame(
          Metabolite = c("Alanine", "Glucose"),
          score = c(0.8, 0.4)
        )
      } else if (sequence_name == "HMBC") {
        assigned <- data.frame(
          Metabolite = c("Alanine", "Citrate"),
          score = c(0.6, 0.9)
        )
      }

      list(assigned_peak = assigned)
    },
    .package = "barsa"
  )

  res <- annotation_rmn2d_all(
    cosy = TRUE,
    data_cosy = data.frame(),
    hmbc = TRUE,
    data_hmbc = data.frame(),
    score_threshold = 0,
    unicity = "NO"
  )

  expect_named(
    res$combination,
    c("Metabolite", "score_COSY", "score_HMBC", "averageScore")
  )

  expect_equal(sort(res$combination$Metabolite), c("alanine", "citrate", "glucose"))

  alanine <- res$combination[res$combination$Metabolite == "alanine", ]
  expect_equal(alanine$averageScore, 0.7)
})

test_that("score_threshold filtre sur averageScore strictement superieur", {
  testthat::local_mocked_bindings(
    get_reference_database = function(sequence, bdd) data.frame(ref = sequence),

    annotation_rmn2d_one = function(data_matrix, database_standards, sequence_name,
                                 ppm1_tol, ppm2_tol, score_threshold, unicity) {
      if (sequence_name == "COSY") {
        assigned <- data.frame(
          Metabolite = c("Alanine", "Glucose"),
          score = c(0.8, 0.4)
        )
      } else {
        assigned <- data.frame(
          Metabolite = c("Alanine", "Citrate"),
          score = c(0.6, 0.9)
        )
      }

      list(assigned_peak = assigned)
    },
    .package = "barsa"
  )

  res <- annotation_rmn2d_all(
    cosy = TRUE,
    data_cosy = data.frame(),
    hmbc = TRUE,
    data_hmbc = data.frame(),
    score_threshold = 0.7,
    unicity = "NO"
  )

  expect_equal(res$combination$Metabolite, "citrate")
  expect_equal(res$combination$averageScore, 0.9)
})

test_that("avec une seule sequence, combination est vide", {
  testthat::local_mocked_bindings(
    get_reference_database = function(sequence, bdd) data.frame(ref = sequence),

    annotation_rmn2d_one = function(data_matrix, database_standards, sequence_name,
                                 ppm1_tol, ppm2_tol, score_threshold, unicity) {
      list(
        assigned_peak = data.frame(
          Metabolite = c("Alanine"),
          score = c(0.8)
        )
      )
    },
    .package = "barsa"
  )

  res <- annotation_rmn2d_all(
    cosy = TRUE,
    data_cosy = data.frame(),
    score_threshold = 0,
    unicity = "NO"
  )

  expect_named(res, c("COSY", "combination"))
  expect_equal(nrow(res$combination), 0)
})

test_that("annotation_rmn2d_all gère une seule séquence HSQC", {
  testthat::local_mocked_bindings(
    get_reference_database = function(sequence, bdd) data.frame(ref = sequence),
    annotation_rmn2d_one = function(data_matrix, database_standards, sequence_name,
                                    ppm1_tol, ppm2_tol, score_threshold, unicity) {
      list(assigned_peak = data.frame(Metabolite = "Alanine", score = 0.8))
    },
    .package = "barsa"
  )

  res <- annotation_rmn2d_all(
    hsqc = TRUE,
    data_hsqc = data.frame(),
    score_threshold = 0,
    unicity = "NO"
  )

  expect_named(res, c("HSQC", "combination"))
  expect_equal(res$HSQC$assigned_peak$Metabolite, "Alanine")
  expect_equal(nrow(res$combination), 0)
})

test_that("annotation_rmn2d_all gère une seule séquence JRES", {
  testthat::local_mocked_bindings(
    get_reference_database = function(sequence, bdd) data.frame(ref = sequence),
    annotation_rmn2d_one = function(data_matrix, database_standards, sequence_name,
                                    ppm1_tol, ppm2_tol, score_threshold, unicity) {
      list(assigned_peak = data.frame(Metabolite = "Citrate", score = 0.9))
    },
    .package = "barsa"
  )

  res <- annotation_rmn2d_all(
    jres = TRUE,
    data_jres = data.frame(),
    score_threshold = 0,
    unicity = "NO"
  )

  expect_named(res, c("JRES", "combination"))
  expect_equal(res$JRES$assigned_peak$Metabolite, "Citrate")
  expect_equal(nrow(res$combination), 0)
})

test_that("annotation_rmn2d_all gère une seule séquence TOCSY", {
  testthat::local_mocked_bindings(
    get_reference_database = function(sequence, bdd) data.frame(ref = sequence),
    annotation_rmn2d_one = function(data_matrix, database_standards, sequence_name,
                                    ppm1_tol, ppm2_tol, score_threshold, unicity) {
      list(assigned_peak = data.frame(Metabolite = "Glucose", score = 0.7))
    },
    .package = "barsa"
  )

  res <- annotation_rmn2d_all(
    tocsy = TRUE,
    data_tocsy = data.frame(),
    score_threshold = 0,
    unicity = "NO"
  )

  expect_named(res, c("TOCSY", "combination"))
  expect_equal(res$TOCSY$assigned_peak$Metabolite, "Glucose")
  expect_equal(nrow(res$combination), 0)
})

test_that("annotation_rmn2d_all valide ses arguments", {
  expect_error(annotation_rmn2d_all(cosy = 2),
               "`cosy`, `hmbc`, `hsqc`, `jres` and `tocsy` must be logical values")
  expect_error(annotation_rmn2d_all(tol_ppm1 = -1),
               "`tol_ppm1` must be a single positive numeric value")
  expect_error(annotation_rmn2d_all(tol_ppm2_jres = "x"),
               "`tol_ppm2_jres` must be a single positive numeric value")
  expect_error(annotation_rmn2d_all(tol_ppm2_c = 0),
               "`tol_ppm2_c` must be a single positive numeric value")
  expect_error(annotation_rmn2d_all(score_threshold = c(0.5, 0.6)),
               "`score_threshold` must be a single numeric value")
  expect_error(annotation_rmn2d_all(unicity = "MAYBE"),
               "`unicity` must be a single character string")
})

test_that("annotation_rmn2d_all exige la matrice lorsqu'une séquence est activée", {
  expect_error(annotation_rmn2d_all(cosy = TRUE, data_cosy = NULL),
               "`data_cosy` must be provided when `cosy = TRUE`")
})

