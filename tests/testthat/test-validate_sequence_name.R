test_that("validate_sequence_name accepte les valeurs valides", {
  expect_equal(validate_sequence_name("COSY"), "COSY")
  expect_equal(validate_sequence_name("JRES"), "JRES")
  expect_equal(validate_sequence_name("TOCSY"), "TOCSY")
  expect_equal(validate_sequence_name("HMBC"), "HMBC")
  expect_equal(validate_sequence_name("HSQC"), "HSQC")
})

test_that("validate_sequence_name signale les mauvaises entrées", {
  expect_error(validate_sequence_name(123),
               "must be NULL or a character vector")
  expect_error(validate_sequence_name(c("COSY", "HMBC")),
               "must be of length 1")
  expect_error(validate_sequence_name("jres"),
               "should be one of")
  expect_error(validate_sequence_name("INVALID"),
               "should be one of")
})
