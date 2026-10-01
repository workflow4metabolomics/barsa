test_that("read_csv_file reads a valid peak list csv file", {
  tmp <- tempfile(fileext = ".csv")

  writeLines(
    c(
      "Peak;F2.ppm;F1.ppm;Intensity",
      "1;3,45;4,12;1000",
      "2;2,10;7,25;850"
    ),
    tmp
  )

  res <- read_csv_file(tmp, sep = ";", dec = ",", header = TRUE)

  expect_s3_class(res, "data.frame")
  expect_equal(nrow(res), 2)
  expect_equal(ncol(res), 4)
  expect_equal(names(res), c("Peak", "F2.ppm", "F1.ppm", "Intensity"))
  expect_equal(res$Peak, c(1L, 2L))
  expect_equal(res$F2.ppm, c(3.45, 2.10))
  expect_equal(res$F1.ppm, c(4.12, 7.25))
  expect_equal(res$Intensity, c(1000L, 850L))
})

test_that("read_csv_file works with dot decimal separator", {
  tmp <- tempfile(fileext = ".csv")

  writeLines(
    c(
      "Peak;F2.ppm;F1.ppm",
      "1;3.45;4.12",
      "2;2.10;7.25"
    ),
    tmp
  )

  res <- read_csv_file(tmp, sep = ";", dec = ".", header = TRUE)

  expect_equal(res$F2.ppm, c(3.45, 2.10))
  expect_equal(res$F1.ppm, c(4.12, 7.25))
})

test_that("read_csv_file works without header", {
  tmp <- tempfile(fileext = ".csv")

  writeLines(
    c(
      "1;3,45;4,12",
      "2;2,10;7,25"
    ),
    tmp
  )

  res <- read_csv_file(tmp, sep = ";", dec = ",", header = FALSE)

  expect_s3_class(res, "data.frame")
  expect_equal(nrow(res), 2)
  expect_equal(ncol(res), 3)
  expect_equal(names(res), c("V1", "V2", "V3"))
})

test_that("read_csv_file throws an error if file does not exist", {
  expect_error(
    suppressWarnings(read_csv_file("file_that_does_not_exist.csv"),
    "cannot open|No such file|n'existe pas")
  )
})

test_that("read_csv_file rejects an invalid column separator", {
  tmp <- tempfile(fileext = ".csv")
  writeLines(c("A;B", "1;2"), tmp)

  expect_error(
    read_csv_file(tmp, sep = "x", dec = ",", header = TRUE),
    "Column separator"
  )
})

test_that("read_csv_file rejects an invalid decimal separator", {
  tmp <- tempfile(fileext = ".csv")
  writeLines(c("A;B", "1;2"), tmp)

  expect_error(
    read_csv_file(tmp, sep = ";", dec = "x", header = TRUE),
    "Decimal separator"
  )
})

test_that("read_csv_file rejects an invalid header value", {
  tmp <- tempfile(fileext = ".csv")
  writeLines(c("A;B", "1;2"), tmp)

  expect_error(
    read_csv_file(tmp, sep = ";", dec = ",", header = "yes"),
    "column header"
  )
})
