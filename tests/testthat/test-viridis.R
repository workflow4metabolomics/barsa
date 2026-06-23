test_that("begin et end doivent être dans [0,1]", {
  expect_error(viridis(5, begin = -0.1), "begin and end must be in \\[0,1\\]")
  expect_error(viridis(5, begin = 1.1), "begin and end must be in \\[0,1\\]")
  expect_error(viridis(5, end = -0.1), "begin and end must be in \\[0,1\\]")
  expect_error(viridis(5, end = 1.1), "begin and end must be in \\[0,1\\]")
})

test_that("direction doit valoir 1 ou -1", {
  expect_error(viridis(5, direction = 0), "direction must be 1 or -1")
  expect_error(viridis(5, direction = 2), "direction must be 1 or -1")
  expect_error(viridis(5, direction = -2), "direction must be 1 or -1")
})

test_that("la fonction retourne n couleurs hexadécimales", {
  cols <- viridis(10)

  expect_length(cols, 10)
  expect_true(all(grepl("^#[0-9A-Fa-f]{8}$", cols)))
})

test_that("alpha est appliqué correctement", {
  cols <- viridis(3, alpha = 0.5)

  expect_true(all(substr(cols, 8, 9) == "80"))
})

test_that("direction = -1 inverse begin et end", {
  cols_forward <- viridis(5, begin = 0.2, end = 0.8, direction = 1)
  cols_reverse <- viridis(5, begin = 0.8, end = 0.2, direction = -1)

  expect_equal(cols_forward, cols_reverse)
})

test_that("les alias d'options produisent les mêmes résultats", {
  expect_equal(viridis(5, option = "A"), viridis(5, option = "magma"))
  expect_equal(viridis(5, option = "B"), viridis(5, option = "inferno"))
  expect_equal(viridis(5, option = "C"), viridis(5, option = "plasma"))
  expect_equal(viridis(5, option = "D"), viridis(5, option = "viridis"))
  expect_equal(viridis(5, option = "E"), viridis(5, option = "cividis"))
})

test_that("une option inconnue déclenche un warning et utilise viridis", {
  expect_warning(
    cols <- viridis(5, option = "unknown"),
    "Option 'unknown' does not exist"
  )

  expect_equal(cols, viridis(5, option = "D"))
})

test_that("begin et end modifient bien la plage utilisée", {
  cols_full <- viridis(5, begin = 0, end = 1)
  cols_partial <- viridis(5, begin = 0.2, end = 0.8)

  expect_length(cols_partial, 5)
  expect_false(identical(cols_full, cols_partial))
})

test_that("n = 1 retourne une seule couleur", {
  cols <- viridis(1)

  expect_length(cols, 1)
  expect_match(cols, "^#[0-9A-Fa-f]{8}$")
})
