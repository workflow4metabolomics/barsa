test_that("annotation retourne les pics appariés pour un métabolite", {
  data_matrix <- data.frame(
    id = 1,
    ppm2 = 1.20,
    ppm1 = 3.40
  )

  database_standards <- list(
    Glucose = data.frame(ppm1 = 1.20, ppm2 = 3.40)
  )

  res <- annotation(data_matrix, database_standards, sequence_name = "COSY")

  expect_s3_class(res, "data.frame")
  expect_equal(nrow(res), 1)
  expect_equal(res$ppm1, 1.20)
  expect_equal(res$ppm2, 3.40)
  expect_equal(res$Metabolite, "Glucose")
  expect_equal(res$score, 1)
})

test_that("annotation respecte les tolérances ppm1_tol et ppm2_tol", {
  data_matrix <- data.frame(
    id = 1,
    ppm2 = 1.205,
    ppm1 = 3.405
  )

  database_standards <- list(
    Lactate = data.frame(ppm1 = 1.20, ppm2 = 3.40)
  )

  res <- annotation(
    data_matrix,
    database_standards,
    sequence_name = "COSY",
    ppm1_tol = 0.01,
    ppm2_tol = 0.01
  )

  expect_equal(nrow(res), 1)
  expect_equal(res$Metabolite, "Lactate")
})

test_that("annotation ne retourne rien si les pics sont hors tolérance", {
  data_matrix <- data.frame(
    id = 1,
    ppm2 = 1.50,
    ppm1 = 3.90
  )

  database_standards <- list(
    Lactate = data.frame(ppm1 = 1.20, ppm2 = 3.40)
  )

  res <- annotation(
    data_matrix,
    database_standards,
    sequence_name = "COSY",
    ppm1_tol = 0.01,
    ppm2_tol = 0.01
  )

  expect_s3_class(res, "data.frame")
  expect_equal(nrow(res), 0)
})

test_that("annotation calcule correctement le score de présence", {
  data_matrix <- data.frame(
    id = 1:2,
    ppm2 = c(1.20, 2.10),
    ppm1 = c(3.40, 4.20)
  )

  database_standards <- list(
    Glucose = data.frame(
      ppm1 = c(1.20, 2.10, 5.00, 6.00),
      ppm2 = c(3.40, 4.20, 7.00, 8.00)
    )
  )

  res <- annotation(data_matrix, database_standards, sequence_name = "COSY")

  expect_equal(nrow(res), 2)
  expect_equal(unique(res$score), 0.5)
})

test_that("annotation supprime les doublons pour un même métabolite", {
  data_matrix <- data.frame(
    id = 1:2,
    ppm2 = c(1.20, 1.20),
    ppm1 = c(3.40, 3.40)
  )

  database_standards <- list(
    Glucose = data.frame(
      ppm1 = c(1.20, 2.00),
      ppm2 = c(3.40, 4.00)
    )
  )

  res <- annotation(data_matrix, database_standards, sequence_name = "COSY")

  expect_equal(nrow(res), 1)
  expect_equal(res$ppm1, 1.20)
  expect_equal(res$ppm2, 3.40)
  expect_equal(res$score, 0.5)
})

test_that("annotation annote plusieurs métabolites", {
  data_matrix <- data.frame(
    id = 1:2,
    ppm2 = c(1.20, 2.10),
    ppm1 = c(3.40, 4.20)
  )

  database_standards <- list(
    Glucose = data.frame(ppm1 = 1.20, ppm2 = 3.40),
    Lactate = data.frame(ppm1 = 2.10, ppm2 = 4.20)
  )

  res <- annotation(data_matrix, database_standards, sequence_name = "COSY")

  expect_equal(nrow(res), 2)
  expect_setequal(res$Metabolite, c("Glucose", "Lactate"))
  expect_true(all(res$score == 1))
})

test_that("annotation arrondit ppm1 et ppm2 à 4 décimales", {
  data_matrix <- data.frame(
    id = 1,
    ppm2 = 1.234567,
    ppm1 = 3.456789
  )

  database_standards <- list(
    Test = data.frame(ppm1 = 1.234567, ppm2 = 3.456789)
  )

  res <- annotation(data_matrix, database_standards, sequence_name = "COSY")

  expect_equal(res$ppm1, 1.2346)
  expect_equal(res$ppm2, 3.4568)
})

test_that("annotation ignore les lignes avec ppm_annotation_f1 NA", {
  data_matrix <- data.frame(
    id = 1:2,
    ppm2 = c(1.20, 2.10),
    ppm1 = c(NA, 4.20)
  )

  database_standards <- list(
    Lactate = data.frame(ppm1 = 2.10, ppm2 = 4.20)
  )

  res <- annotation(data_matrix, database_standards, sequence_name = "COSY")

  expect_equal(nrow(res), 1)
  expect_equal(res$ppm1, 2.10)
  expect_equal(res$ppm2, 4.20)
  expect_equal(res$Metabolite, "Lactate")
})

test_that("annotation retourne les colonnes attendues", {
  data_matrix <- data.frame(
    id = 1,
    ppm2 = 1.20,
    ppm1 = 3.40
  )

  database_standards <- list(
    Glucose = data.frame(ppm1 = 1.20, ppm2 = 3.40)
  )

  res <- annotation(data_matrix, database_standards, sequence_name = "COSY")

  expect_named(
    res,
    c("ppm1", "ppm2", "Metabolite", "score")
  )
  expect_false("theoricalLength" %in% colnames(res))
})

test_that("annotation tryCatch ne bloque pas l'annotation sur une ligne en erreur", {
  data_matrix <- data.frame(
    id = 1:2,
    ppm2 = c(1.20, 2.10),
    ppm1 = c(NA, 4.20)
  )

  database_standards <- list(
    Lactate = data.frame(ppm1 = 2.10, ppm2 = 4.20),
    Glucose = data.frame(ppm1 = 1.20, ppm2 = 3.40)
  )

  expect_message(
    res <- annotation(data_matrix, database_standards, sequence_name = "COSY"),
    "Error processing peak pair for metabolite"
  )

  expect_equal(nrow(res), 1)
  expect_equal(res$Metabolite, "Lactate")
})

test_that("annotation valide ses arguments", {
  data_matrix <- data.frame(id = 1, ppm2 = 1.20, ppm1 = 3.40)
  database_standards <- list(Glucose = data.frame(ppm1 = 1.20, ppm2 = 3.40))

  expect_error(annotation(1, database_standards, "COSY"),
               "`data_matrix` must be a data.frame")
  expect_error(annotation(data.frame(id = 1), database_standards, "COSY"),
               "`data_matrix` must have at least 3 columns")
  expect_error(annotation(data_matrix, 1, "COSY"),
               "`database_standards` must be a list")
  expect_error(annotation(data_matrix, database_standards, 123),
               "`sequence_name` must be a single character string")
  expect_error(annotation(data_matrix, database_standards, "INVALID"),
               "`sequence_name` must be one of")
  expect_error(annotation(data_matrix, database_standards, "COSY",
                          ppm1_tol = -1),
               "`ppm1_tol` must be a single positive numeric value")
  expect_error(annotation(data_matrix, database_standards, "COSY",
                          ppm2_tol = "a"),
               "`ppm2_tol` must be a single positive numeric value")
})
