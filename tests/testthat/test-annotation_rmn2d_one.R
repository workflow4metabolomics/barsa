test_that("annotation_rmn2d_one retourne une liste avec les trois sorties attendues", {
  data_matrix <- data.frame(
    id = 1,
    ppm2 = 1.20,
    ppm1 = 3.40
  )

  database_standards <- list(
    Glucose = data.frame(ppm1 = 1.20, ppm2 = 3.40)
  )

  res <- annotation_rmn2d_one(
    data_matrix = data_matrix,
    database_standards = database_standards,
    sequence_name = "COSY"
  )

  expect_type(res, "list")
  expect_named(res, c("assigned_peak", "common_assigned_peak", "graph_annotations"))
  expect_s3_class(res$assigned_peak, "data.frame")
  expect_s3_class(res$common_assigned_peak, "data.frame")
  expect_s3_class(res$graph_annotations, "ggplot")
})

test_that("annotation_rmn2d_one retourne les pics annotés quand unicity = NO", {
  data_matrix <- data.frame(
    id = 1,
    ppm2 = 1.20,
    ppm1 = 3.40
  )

  database_standards <- list(
    Glucose = data.frame(ppm1 = 1.20, ppm2 = 3.40)
  )

  res <- annotation_rmn2d_one(
    data_matrix,
    database_standards,
    sequence_name = "COSY",
    unicity = "NO"
  )

  expect_equal(nrow(res$assigned_peak), 1)
  expect_equal(res$assigned_peak$ppm1, 1.20)
  expect_equal(res$assigned_peak$ppm2, 3.40)
  expect_equal(res$assigned_peak$Metabolite, "Glucose")
  expect_equal(res$assigned_peak$score, 1)
})

test_that("annotation_rmn2d_one filtre les résultats selon score_threshold", {
  data_matrix <- data.frame(
    id = 1,
    ppm2 = 1.20,
    ppm1 = 3.40
  )

  database_standards <- list(
    Glucose = data.frame(
      ppm1 = c(1.20, 2.10),
      ppm2 = c(3.40, 4.20)
    )
  )

  res <- annotation_rmn2d_one(
    data_matrix,
    database_standards,
    sequence_name = "COSY",
    score_threshold = 0.75,
    unicity = "NO"
  )

  expect_s3_class(res$assigned_peak, "data.frame")
  expect_equal(nrow(res$assigned_peak), 0)
})

test_that("annotation_rmn2d_one conserve les résultats si score >= score_threshold", {
  data_matrix <- data.frame(
    id = 1,
    ppm2 = 1.20,
    ppm1 = 3.40
  )

  database_standards <- list(
    Glucose = data.frame(
      ppm1 = c(1.20, 2.10),
      ppm2 = c(3.40, 4.20)
    )
  )

  res <- annotation_rmn2d_one(
    data_matrix,
    database_standards,
    sequence_name = "COSY",
    score_threshold = 0.5,
    unicity = "NO"
  )

  expect_equal(nrow(res$assigned_peak), 1)
  expect_equal(res$assigned_peak$score, 0.5)
})

test_that("annotation_rmn2d_one identifie les pics assignés à plusieurs métabolites", {
  data_matrix <- data.frame(
    id = 1,
    ppm2 = 1.20,
    ppm1 = 3.40
  )

  database_standards <- list(
    Glucose = data.frame(ppm1 = 1.20, ppm2 = 3.40),
    Lactate = data.frame(ppm1 = 1.20, ppm2 = 3.40)
  )

  res <- annotation_rmn2d_one(
    data_matrix,
    database_standards,
    sequence_name = "COSY",
    unicity = "NO"
  )

  expect_equal(nrow(res$assigned_peak), 2)
  common_unique <- unique(res$common_assigned_peak)

  expect_equal(nrow(common_unique), 1)
  expect_equal(common_unique$ppm1, 1.20)
  expect_equal(common_unique$ppm2, 3.40)
  expect_true(grepl("Glucose", common_unique$common_metabolites))
  expect_true(grepl("Lactate", common_unique$common_metabolites))
})

test_that("annotation_rmn2d_one avec unicity != NO retire les pics communs", {
  data_matrix <- data.frame(
    id = 1:2,
    ppm2 = c(1.20, 2.10),
    ppm1 = c(3.40, 4.20)
  )

  database_standards <- list(
    Glucose = data.frame(
      ppm1 = c(1.20, 2.10),
      ppm2 = c(3.40, 4.20)
    ),
    Lactate = data.frame(
      ppm1 = 1.20,
      ppm2 = 3.40
    )
  )

  res <- annotation_rmn2d_one(
    data_matrix,
    database_standards,
    sequence_name = "COSY",
    unicity = "YES"
  )

  expect_s3_class(res$assigned_peak, "data.frame")
  expect_false(any(
    res$assigned_peak$ppm1 == 1.20 &
      res$assigned_peak$ppm2 == 3.40
  ))
})

test_that("annotation_rmn2d_one retourne un data.frame vide si aucun pic n'est annoté", {
  data_matrix <- data.frame(
    id = 1,
    ppm2 = 9.99,
    ppm1 = 9.99
  )

  database_standards <- list(
    Glucose = data.frame(ppm1 = 1.20, ppm2 = 3.40)
  )

  res <- annotation_rmn2d_one(
    data_matrix,
    database_standards,
    sequence_name = "COSY"
  )

  expect_s3_class(res$assigned_peak, "data.frame")
  expect_equal(nrow(res$assigned_peak), 0)
  expect_s3_class(res$common_assigned_peak, "data.frame")
  expect_equal(nrow(res$common_assigned_peak), 0)
  expect_true(is.null(res$graph_annotations) || inherits(res$graph_annotations, "ggplot"))
  })

test_that("annotation_rmn2d_one transmet correctement les tolérances à annotation", {
  data_matrix <- data.frame(
    id = 1,
    ppm2 = 1.205,
    ppm1 = 3.405
  )

  database_standards <- list(
    Glucose = data.frame(ppm1 = 1.20, ppm2 = 3.40)
  )

  res_strict <- annotation_rmn2d_one(
    data_matrix,
    database_standards,
    sequence_name = "COSY",
    ppm1_tol = 0.001,
    ppm2_tol = 0.001
  )

  res_loose <- annotation_rmn2d_one(
    data_matrix,
    database_standards,
    sequence_name = "COSY",
    ppm1_tol = 0.01,
    ppm2_tol = 0.01
  )

  expect_equal(nrow(res_strict$assigned_peak), 0)
  expect_equal(nrow(res_loose$assigned_peak), 1)
})

test_that("annotation_rmn2d_one calcule annotated_pairs_count quand unicity != NO", {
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

  res <- annotation_rmn2d_one(
    data_matrix, database_standards, sequence_name = "COSY",
    unicity = "YES"
  )

  expect_identical(unique(res$assigned_peak$annotated_pairs_count), 2)
})

test_that("annotation_rmn2d_one valide ses arguments", {
  data_matrix <- data.frame(id = 1, ppm2 = 1.20, ppm1 = 3.40)
  database_standards <- list(Glucose = data.frame(ppm1 = 1.20, ppm2 = 3.40))

  expect_error(annotation_rmn2d_one(1, database_standards, "COSY"),
               "`data_matrix` must be a data.frame")
  expect_error(annotation_rmn2d_one(data_matrix, 1, "COSY"),
               "`database_standards` must be a list")
  expect_error(annotation_rmn2d_one(data_matrix, database_standards, "INVALID"),
               "`sequence_name` must be one of")
  expect_error(annotation_rmn2d_one(data_matrix, database_standards, "COSY",
                                    ppm1_tol = -1),
               "`ppm1_tol` must be a single positive numeric value")
  expect_error(annotation_rmn2d_one(data_matrix, database_standards, "COSY",
                                    ppm2_tol = "x"),
               "`ppm2_tol` must be a single positive numeric value")
  expect_error(annotation_rmn2d_one(data_matrix, database_standards, "COSY",
                                    score_threshold = "a"),
               "`score_threshold` must be a single numeric value")
  expect_error(annotation_rmn2d_one(data_matrix, database_standards, "COSY",
                                    unicity = "MAYBE"),
               "`unicity` must be a single character string")
})
