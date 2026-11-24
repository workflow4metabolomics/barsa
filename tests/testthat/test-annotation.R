test_that("annotation retourne les pics appariés pour un métabolite", {
  matrice_complexe <- data.frame(
    id = 1,
    F2.ppm = 1.20,
    F1.ppm = 3.40
  )

  bdd_standards <- list(
    Glucose = data.frame(ppm1 = 1.20, ppm2 = 3.40)
  )

  res <- annotation(matrice_complexe, bdd_standards, nom_sequence = "COSY")

  expect_s3_class(res, "data.frame")
  expect_equal(nrow(res), 1)
  expect_equal(res$ppm1, 1.20)
  expect_equal(res$ppm2, 3.40)
  expect_equal(res$Metabolite, "Glucose")
  expect_equal(res$score, 1)
})

test_that("annotation respecte les tolérances ppm1_tol et ppm2_tol", {
  matrice_complexe <- data.frame(
    id = 1,
    F2.ppm = 1.205,
    F1.ppm = 3.405
  )

  bdd_standards <- list(
    Lactate = data.frame(ppm1 = 1.20, ppm2 = 3.40)
  )

  res <- annotation(
    matrice_complexe,
    bdd_standards,
    nom_sequence = "COSY",
    ppm1_tol = 0.01,
    ppm2_tol = 0.01
  )

  expect_equal(nrow(res), 1)
  expect_equal(res$Metabolite, "Lactate")
})

test_that("annotation ne retourne rien si les pics sont hors tolérance", {
  matrice_complexe <- data.frame(
    id = 1,
    F2.ppm = 1.50,
    F1.ppm = 3.90
  )

  bdd_standards <- list(
    Lactate = data.frame(ppm1 = 1.20, ppm2 = 3.40)
  )

  res <- annotation(
    matrice_complexe,
    bdd_standards,
    nom_sequence = "COSY",
    ppm1_tol = 0.01,
    ppm2_tol = 0.01
  )

  expect_s3_class(res, "data.frame")
  expect_equal(nrow(res), 0)
})

test_that("annotation calcule correctement le score de présence", {
  matrice_complexe <- data.frame(
    id = 1:2,
    F2.ppm = c(1.20, 2.10),
    F1.ppm = c(3.40, 4.20)
  )

  bdd_standards <- list(
    Glucose = data.frame(
      ppm1 = c(1.20, 2.10, 5.00, 6.00),
      ppm2 = c(3.40, 4.20, 7.00, 8.00)
    )
  )

  res <- annotation(matrice_complexe, bdd_standards, nom_sequence = "COSY")

  expect_equal(nrow(res), 2)
  expect_equal(unique(res$score), 0.5)
})

test_that("annotation supprime les doublons pour un même métabolite", {
  matrice_complexe <- data.frame(
    id = 1:2,
    F2.ppm = c(1.20, 1.20),
    F1.ppm = c(3.40, 3.40)
  )

  bdd_standards <- list(
    Glucose = data.frame(
      ppm1 = c(1.20, 2.00),
      ppm2 = c(3.40, 4.00)
    )
  )

  res <- annotation(matrice_complexe, bdd_standards, nom_sequence = "COSY")

  expect_equal(nrow(res), 1)
  expect_equal(res$ppm1, 1.20)
  expect_equal(res$ppm2, 3.40)
  expect_equal(res$score, 0.5)
})

test_that("annotation annote plusieurs métabolites", {
  matrice_complexe <- data.frame(
    id = 1:2,
    F2.ppm = c(1.20, 2.10),
    F1.ppm = c(3.40, 4.20)
  )

  bdd_standards <- list(
    Glucose = data.frame(ppm1 = 1.20, ppm2 = 3.40),
    Lactate = data.frame(ppm1 = 2.10, ppm2 = 4.20)
  )

  res <- annotation(matrice_complexe, bdd_standards, nom_sequence = "COSY")

  expect_equal(nrow(res), 2)
  expect_setequal(res$Metabolite, c("Glucose", "Lactate"))
  expect_true(all(res$score == 1))
})

test_that("annotation arrondit ppm1 et ppm2 à 4 décimales", {
  matrice_complexe <- data.frame(
    id = 1,
    F2.ppm = 1.234567,
    F1.ppm = 3.456789
  )

  bdd_standards <- list(
    Test = data.frame(ppm1 = 1.234567, ppm2 = 3.456789)
  )

  res <- annotation(matrice_complexe, bdd_standards, nom_sequence = "COSY")

  expect_equal(res$ppm1, 1.2346)
  expect_equal(res$ppm2, 3.4568)
})

test_that("annotation ignore les lignes avec ppm_annotation_f1 NA", {
  matrice_complexe <- data.frame(
    id = 1:2,
    F2.ppm = c(1.20, 2.10),
    F1.ppm = c(NA, 4.20)
  )

  bdd_standards <- list(
    Lactate = data.frame(ppm1 = 2.10, ppm2 = 4.20)
  )

  res <- annotation(matrice_complexe, bdd_standards, nom_sequence = "COSY")

  expect_equal(nrow(res), 1)
  expect_equal(res$ppm1, 2.10)
  expect_equal(res$ppm2, 4.20)
  expect_equal(res$Metabolite, "Lactate")
})

test_that("annotation retourne les colonnes attendues", {
  matrice_complexe <- data.frame(
    id = 1,
    F2.ppm = 1.20,
    F1.ppm = 3.40
  )

  bdd_standards <- list(
    Glucose = data.frame(ppm1 = 1.20, ppm2 = 3.40)
  )

  res <- annotation(matrice_complexe, bdd_standards, nom_sequence = "COSY")

  expect_named(
    res,
    c("ppm1", "ppm2", "Metabolite", "score")
  )
  expect_false("theoricalLength" %in% colnames(res))
})

test_that("annotation exige les colonnes F2.ppm et F1.ppm", {
  m <- data.frame(id = 1, F2 = 1.2, F1 = 3.4)
  expect_error(
    annotation(m, list(Glucose = data.frame(a = 1.2, b = 3.4)), "COSY"),
    "F2.ppm"
  )
})

test_that("annotation exige une base de référence en liste", {
  expect_error(
    annotation(data.frame(id = 1, F2.ppm = 1.2, F1.ppm = 3.4),
               data.frame(a = 1.2, b = 3.4), "COSY"),
    "list"
  )
})
