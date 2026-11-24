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

test_that("seuil_score filtre sur averageScore strictement superieur", {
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

  res <- annotation_rmn2d_all(
    cosy = 1,
    matrice_cosy = data.frame(),
    hmbc = 1,
    matrice_hmbc = data.frame(),
    seuil_score = 0.7,
    unicite = "NO"
  )

  expect_equal(res$combination$Metabolite, "citrate")
  expect_equal(res$combination$averageScore, 0.9)
})

test_that("avec une seule séquence, combination reflète les scores (C1)", {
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
    seuil_score = 0,
    unicite = "NO"
  )

  expect_named(res, c("COSY", "combination"))
  expect_named(
    res$combination,
    c("Metabolite", "score_COSY", "averageScore")
  )
  expect_equal(sort(res$combination$Metabolite), c("alanine", "glucose"))
  expect_equal(res$combination$averageScore, c(0.8, 0.4))
  expect_equal(res$combination$score_COSY, c(0.8, 0.4))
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
  expect_named(res$combination, c("Metabolite", "score_HSQC", "averageScore"))
  expect_equal(res$combination$Metabolite, "alanine")
  expect_equal(res$combination$averageScore, 0.8)
  expect_equal(nrow(res$combination), 1)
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
  expect_named(res$combination, c("Metabolite", "score_JRES", "averageScore"))
  expect_equal(res$combination$Metabolite, "citrate")
  expect_equal(res$combination$averageScore, 0.9)
  expect_equal(nrow(res$combination), 1)
})

test_that("max.print est restauré après un appel à annotation_rmn2d_all", {
  testthat::local_mocked_bindings(
    get_reference_database = function(sequence, bdd) data.frame(ref = sequence),
    annotation_rmn2d_one = function(matrice_complexe, bdd_standards, nom_sequence,
                                    ppm1_tol, ppm2_tol, seuil_score, unicite) {
      list(assigned_peak = data.frame(Metabolite = "Alanine", score = 0.8))
    },
    .package = "barsa"
  )

  old <- getOption("max.print")
  on.exit(options(max.print = old), add = TRUE)
  options(max.print = 100)

  annotation_rmn2d_all(
    cosy = 1,
    matrice_cosy = data.frame(),
    seuil_score = 0,
    unicite = "NO"
  )

  expect_equal(getOption("max.print"), 100)
})

test_that("un métabolite nommé NA n'est pas filtré (C3)", {
  testthat::local_mocked_bindings(
    get_reference_database = function(sequence, bdd) data.frame(ref = sequence),
    annotation_rmn2d_one = function(matrice_complexe, bdd_standards, nom_sequence,
                                    ppm1_tol, ppm2_tol, seuil_score, unicite) {
      if (nom_sequence == "COSY") {
        assigned <- data.frame(
          Metabolite = c("NA", "Alanine"),
          score = c(0.8, 0.4)
        )
      } else {
        assigned <- data.frame(
          Metabolite = "Citrate",
          score = 0.9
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

  expect_true("na" %in% res$combination$Metabolite)
  expect_true("citrate" %in% res$combination$Metabolite)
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
  expect_named(res$combination, c("Metabolite", "score_TOCSY", "averageScore"))
  expect_equal(res$combination$Metabolite, "glucose")
  expect_equal(res$combination$averageScore, 0.7)
  expect_equal(nrow(res$combination), 1)
})

test_that("aucune séquence active renvoie une combination data.frame vide", {
  res <- annotation_rmn2d_all()

  expect_s3_class(res$combination, "data.frame")
  expect_equal(nrow(res$combination), 0)
  expect_equal(ncol(res$combination), 0)
})

test_that("une ligne à score NA est conservée avec son métabolite intact", {
  testthat::local_mocked_bindings(
    get_reference_database = function(sequence, bdd) data.frame(ref = sequence),
    annotation_rmn2d_one = function(matrice_complexe, bdd_standards, nom_sequence,
                                    ppm1_tol, ppm2_tol, seuil_score, unicite) {
      list(assigned_peak = data.frame(
        Metabolite = c("NA_met", "Alanine"),
        score = c(NA_real_, 0.4)
      ))
    },
    .package = "barsa"
  )

  res <- annotation_rmn2d_all(
    cosy = 1,
    matrice_cosy = data.frame(),
    seuil_score = 0,
    unicite = "NO"
  )

  expect_true("na_met" %in% res$combination$Metabolite)
  expect_equal(res$combination$Metabolite[res$combination$Metabolite == "na_met"],
               "na_met")
  expect_equal(res$combination$Metabolite[res$combination$Metabolite == "alanine"],
               "alanine")
})

