test_that("annotation_graph returns a ggplot object for COSY data", {
  raw_data <- data.frame(
    Peak = c(1, 2, 3),
    F2.ppm = c(3.45, 2.10, 1.25),
    F1.ppm = c(4.12, 7.25, 3.80)
  )

  annotated_data <- data.frame(
    d1 = c(3.45, 2.10),
    d2 = c(4.12, 7.25),
    theoritical = c(15, 2),
    metabolite = c("xxGlucose", "xxLactate"),
    score = c(0.95, 0.75)
  )

  p <- annotation_graph(
    raw_data = raw_data,
    annotated_data = annotated_data,
    nom_sequence = "COSY"
  )

  expect_s3_class(p, "ggplot")
})

test_that("annotation_graph returns a ggplot object for HSQC data", {
  raw_data <- data.frame(
    Peak = c(1, 2),
    F2.ppm = c(3.45, 2.10),
    F1.ppm = c(45.2, 72.5)
  )

  annotated_data <- data.frame(
    d1 = c(3.45, 2.10),
    d2 = c(45.2, 72.5),
    theoritical = c(15, 2),
    metabolite = c("xxGlucose", "xxLactate"),
    score = c(0.90, 0.60)
  )

  p <- annotation_graph(
    raw_data = raw_data,
    annotated_data = annotated_data,
    nom_sequence = "HSQC"
  )

  expect_s3_class(p, "ggplot")
})

test_that("annotation_graph uses sequence name as plot title", {
  raw_data <- data.frame(
    Peak = c(1, 2),
    F2.ppm = c(3.45, 2.10),
    F1.ppm = c(4.12, 7.25)
  )

  annotated_data <- data.frame(
    d1 = c(3.45),
    d2 = c(4.12),
    theoritical = c(15),
    metabolite = c("xxGlucose"),
    score = c(0.95)
  )

  p <- annotation_graph(raw_data, annotated_data, "TOCSY")

  expect_equal(p$labels$title, "TOCSY")
})

test_that("annotation_graph uses 13C y-axis for HSQC and HMBC", {
  raw_data <- data.frame(
    Peak = c(1, 2),
    F2.ppm = c(3.45, 2.10),
    F1.ppm = c(45.2, 72.5)
  )

  annotated_data <- data.frame(
    d1 = c(3.45),
    d2 = c(45.2),
    theoritical = c(15),
    metabolite = c("xxGlucose"),
    score = c(0.95)
  )

  p_hsqc <- annotation_graph(raw_data, annotated_data, "HSQC")
  p_hmbc <- annotation_graph(raw_data, annotated_data, "HMBC")

  expect_equal(p_hsqc$labels$y, "13C  chemical shift (ppm)")
  expect_equal(p_hmbc$labels$y, "13C  chemical shift (ppm)")
})

test_that("annotation_graph uses 1H y-axis for COSY, JRES and TOCSY", {
  raw_data <- data.frame(
    Peak = c(1, 2),
    F2.ppm = c(3.45, 2.10),
    F1.ppm = c(4.12, 7.25)
  )

  annotated_data <- data.frame(
    d1 = c(3.45),
    d2 = c(4.12),
    theoritical = c(15),
    metabolite = c("xxGlucose"),
    score = c(0.95)
  )

  p_cosy <- annotation_graph(raw_data, annotated_data, "COSY")
  p_jres <- annotation_graph(raw_data, annotated_data, "JRES")
  p_tocsy <- annotation_graph(raw_data, annotated_data, "TOCSY")

  expect_equal(p_cosy$labels$y, "1H  chemical shift (ppm)")
  expect_equal(p_jres$labels$y, "1H  chemical shift (ppm)")
  expect_equal(p_tocsy$labels$y, "1H  chemical shift (ppm)")
})

test_that("annotation_graph garde un rendu ggplot après la suppression de viridis()", {
  raw <- data.frame(Peak = 1:3, F2.ppm = c(3.45, 2.10, 1.25), F1.ppm = c(4.12, 7.25, 3.80))
  ann <- data.frame(d1 = c(3.45, 2.10), d2 = c(4.12, 7.25),
                    theoritical = c(15, 2), metabolite = c("xxGlucose", "xxLactate"), score = c(0.95, 0.75))
  p <- annotation_graph(raw, ann, "COSY")
  expect_s3_class(p, "ggplot")
  expect_s3_class(p$scales, "ScalesList")
})

test_that("annotation_graph returns NULL when annotated_data is empty", {
  raw_data <- data.frame(
    Peak = c(1, 2),
    F2.ppm = c(3.45, 2.10),
    F1.ppm = c(4.12, 7.25)
  )

  annotated_data <- data.frame(
    d1 = numeric(),
    d2 = numeric(),
    theoritical = numeric(),
    metabolite = character(),
    score = numeric()
  )

  p <- annotation_graph(raw_data, annotated_data, "COSY")

  expect_null(p)
})
