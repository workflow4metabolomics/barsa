test_that("annotation_rmn2d_all retourne seulement les séquences demandées et combination", {
  testthat::local_mocked_bindings(
    get_reference_database = function(sequence, bdd) data.frame(ref = sequence),

    annotation_rmn2d_one = function(matrice_complexe, bdd_standards, nom_sequence,
                                 ppm1_tol, ppm2_tol, seuil_score, unicite) {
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
    cosy = 1,
    matrice_cosy = data.frame(),
    hmbc = 1,
    matrice_hmbc = data.frame(),
    seuil_score = 0,
    unicite = "NO"
  )

  expect_named(res, c("COSY", "HMBC", "combination"))
  expect_s3_class(res$COSY$assigned_peak, "data.frame")
  expect_s3_class(res$HMBC$assigned_peak, "data.frame")
  expect_s3_class(res$combination, "data.frame")
})

test_that("combination contient les scores par sequence et averageScore", {
  testthat::local_mocked_bindings(
    get_reference_database = function(sequence, bdd) data.frame(ref = sequence),

    annotation_rmn2d_one = function(matrice_complexe, bdd_standards, nom_sequence,
                                 ppm1_tol, ppm2_tol, seuil_score, unicite) {
      if (nom_sequence == "COSY") {
        assigned <- data.frame(
          Metabolite = c("Alanine", "Glucose"),
          score = c(0.8, 0.4)
        )
      } else if (nom_sequence == "HMBC") {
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
    cosy = 1,
    matrice_cosy = data.frame(),
    hmbc = 1,
    matrice_hmbc = data.frame(),
    seuil_score = 0,
    unicite = "NO"
  )

  expect_named(
    res$combination,
    c("Metabolite", "score_COSY", "score_HMBC", "averageScore")
  )

  expect_equal(sort(res$combination$Metabolite), c("alanine", "citrate", "glucose"))

  alanine <- res$combination[res$combination$Metabolite == "alanine", ]
  expect_equal(alanine$averageScore, 0.7)
})

test_that("seuil_score filtre sur averageScore de facon inclusive (superieur ou egal)", {
  testthat::local_mocked_bindings(
    get_reference_database = function(sequence, bdd) data.frame(ref = sequence),

    annotation_rmn2d_one = function(matrice_complexe, bdd_standards, nom_sequence,
                                 ppm1_tol, ppm2_tol, seuil_score, unicite) {
      if (nom_sequence == "COSY") {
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

  # Average scores with these mocks: alanine 0.7, glucose 0.4, citrate 0.9.
  # A score exactly equal to seuil_score must be KEPT (inclusive >= filter).

  res <- annotation_rmn2d_all(
    cosy = 1,
    matrice_cosy = data.frame(),
    hmbc = 1,
    matrice_hmbc = data.frame(),
    seuil_score = 0.7,
    unicite = "NO"
  )

  # alanine (averageScore 0.7, == seuil) is kept at the boundary
  expect_true("alanine" %in% res$combination$Metabolite)

  res <- annotation_rmn2d_all(
    cosy = 1,
    matrice_cosy = data.frame(),
    hmbc = 1,
    matrice_hmbc = data.frame(),
    seuil_score = 0.9,
    unicite = "NO"
  )

  # citrate (averageScore 0.9, == seuil) is kept; alanine (0.7 < 0.9) is dropped
  expect_equal(res$combination$Metabolite, "citrate")
  expect_equal(res$combination$averageScore, 0.9)
})

test_that("avec une seule sequence, combination est vide", {
  testthat::local_mocked_bindings(
    get_reference_database = function(sequence, bdd) data.frame(ref = sequence),

    annotation_rmn2d_one = function(matrice_complexe, bdd_standards, nom_sequence,
                                 ppm1_tol, ppm2_tol, seuil_score, unicite) {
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
    cosy = 1,
    matrice_cosy = data.frame(),
    seuil_score = 0,
    unicite = "NO"
  )

  expect_named(res, c("COSY", "combination"))
  expect_equal(nrow(res$combination), 0)
})

test_that("annotation_rmn2d_all gère une seule séquence HSQC", {
  testthat::local_mocked_bindings(
    get_reference_database = function(sequence, bdd) data.frame(ref = sequence),
    annotation_rmn2d_one = function(matrice_complexe, bdd_standards, nom_sequence,
                                    ppm1_tol, ppm2_tol, seuil_score, unicite) {
      list(assigned_peak = data.frame(Metabolite = "Alanine", score = 0.8))
    },
    .package = "barsa"
  )

  res <- annotation_rmn2d_all(
    hsqc = 1,
    matrice_hsqc = data.frame(),
    seuil_score = 0,
    unicite = "NO"
  )

  expect_named(res, c("HSQC", "combination"))
  expect_equal(res$HSQC$assigned_peak$Metabolite, "Alanine")
  expect_equal(nrow(res$combination), 0)
})

test_that("annotation_rmn2d_all gère une seule séquence JRES", {
  testthat::local_mocked_bindings(
    get_reference_database = function(sequence, bdd) data.frame(ref = sequence),
    annotation_rmn2d_one = function(matrice_complexe, bdd_standards, nom_sequence,
                                    ppm1_tol, ppm2_tol, seuil_score, unicite) {
      list(assigned_peak = data.frame(Metabolite = "Citrate", score = 0.9))
    },
    .package = "barsa"
  )

  res <- annotation_rmn2d_all(
    jres = 1,
    matrice_jres = data.frame(),
    seuil_score = 0,
    unicite = "NO"
  )

  expect_named(res, c("JRES", "combination"))
  expect_equal(res$JRES$assigned_peak$Metabolite, "Citrate")
  expect_equal(nrow(res$combination), 0)
})

test_that("annotation_rmn2d_all gère une seule séquence TOCSY", {
  testthat::local_mocked_bindings(
    get_reference_database = function(sequence, bdd) data.frame(ref = sequence),
    annotation_rmn2d_one = function(matrice_complexe, bdd_standards, nom_sequence,
                                    ppm1_tol, ppm2_tol, seuil_score, unicite) {
      list(assigned_peak = data.frame(Metabolite = "Glucose", score = 0.7))
    },
    .package = "barsa"
  )

  res <- annotation_rmn2d_all(
    tocsy = 1,
    matrice_tocsy = data.frame(),
    seuil_score = 0,
    unicite = "NO"
  )

  expect_named(res, c("TOCSY", "combination"))
  expect_equal(res$TOCSY$assigned_peak$Metabolite, "Glucose")
  expect_equal(nrow(res$combination), 0)
})

test_that("annotation_rmn2d_all ne modifie pas les options globales", {
  testthat::local_mocked_bindings(
    get_reference_database = function(sequence, bdd) data.frame(ref = sequence),

    annotation_rmn2d_one = function(matrice_complexe, bdd_standards, nom_sequence,
                                 ppm1_tol, ppm2_tol, seuil_score, unicite) {
      list(
        assigned_peak = data.frame(
          Metabolite = "Alanine",
          score = 0.8
        )
      )
    },
    .package = "barsa"
  )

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

  expect_error(annotation_rmn2d_all(cosy = 1, matrice_cosy = NULL), "matrice_cosy")
})

