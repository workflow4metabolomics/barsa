test_that("validate_sequence_name accepts valid sequences", {
  expect_equal(validate_sequence_name("COSY"), "COSY")
  expect_equal(validate_sequence_name("JRES"), "JRES")
  expect_equal(validate_sequence_name("TOCSY"), "TOCSY")
  expect_equal(validate_sequence_name("HMBC"), "HMBC")
  expect_equal(validate_sequence_name("HSQC"), "HSQC")
})

test_that("validate_sequence_name rejects invalid input", {
  expect_error(validate_sequence_name(123),
               "must be a single character string")
  expect_error(validate_sequence_name(c("COSY", "HMBC")),
               "must be a single character string")
  expect_error(validate_sequence_name("jres"),
               "must be one of")
  expect_error(validate_sequence_name("INVALID"),
               "must be one of")
})
