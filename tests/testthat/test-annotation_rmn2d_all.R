test_that("mean_rm_na calcule une moyenne sans NA arrondie à 4 décimales", {
  expect_equal(mean_rm_na(c(1, 2, NA, 4)), 2.3333)
  expect_equal(mean_rm_na(c(0.123456, NA)), 0.1235)
})

test_that("annotation_rmn2d_all retourne les sorties attendues sans expérience", {
  res <- annotation_rmn2d_all()

  expect_type(res, "list")
  expect_named(res, c("COSY", "HMBC", "HSQC", "JRES", "TOCSY", "combination"))
  expect_s3_class(res$COSY, "data.frame")
  expect_s3_class(res$combination, "data.frame")
  expect_equal(nrow(res$combination), 0)
})

test_that("annotation_rmn2d_all fonctionne avec une seule expérience COSY", {
  skip_if_not(exists("BdDReference_COSY"), "BdDReference_COSY indisponible")

  matrice_cosy <- data.frame(
    id = 1,
    ppm2 = BdDReference_COSY[[1]][1, 1],
    ppm1 = BdDReference_COSY[[1]][1, 2]
  )

  res <- annotation_rmn2d_all(
    cosy = 1,
    matrice_cosy = matrice_cosy,
    seuil_score = 0,
    unicite = "NO"
  )

  expect_type(res, "list")
  expect_s3_class(res$COSY$assigned_peak, "data.frame")
  expect_s3_class(res$combination, "data.frame")

  # Avec une seule expérience, la combinaison reste vide dans la fonction actuelle
  expect_equal(nrow(res$combination), 0)
})

test_that("annotation_rmn2d_all fonctionne avec HMBC seul", {
  skip_if_not(exists("BdDReference_HMBC"), "BdDReference_HMBC indisponible")

  matrice_hmbc <- data.frame(
    id = 1,
    ppm2 = BdDReference_HMBC[[1]][1, 1],
    ppm1 = BdDReference_HMBC[[1]][1, 2]
  )

  res <- annotation_rmn2d_all(
    hmbc = 1,
    matrice_hmbc = matrice_hmbc,
    seuil_score = 0,
    unicite = "NO"
  )

  expect_type(res$HMBC, "list")
  expect_s3_class(res$HMBC$assigned_peak, "data.frame")
})

test_that("annotation_rmn2d_all fonctionne avec HSQC seul", {
  skip_if_not(exists("BdDReference_HSQC"), "BdDReference_HSQC indisponible")

  matrice_hsqc <- data.frame(
    id = 1,
    ppm2 = BdDReference_HSQC[[1]][1, 1],
    ppm1 = BdDReference_HSQC[[1]][1, 2]
  )

  res <- annotation_rmn2d_all(
    hsqc = 1,
    matrice_hmbc = matrice_hsqc,
    seuil_score = 0,
    unicite = "NO"
  )

  expect_type(res$HSQC, "list")
  expect_s3_class(res$HSQC$assigned_peak, "data.frame")
})

test_that("annotation_rmn2d_all fonctionne avec JRES seul", {
  skip_if_not(exists("BdDReference_JRES"), "BdDReference_JRES indisponible")

  matrice_jres <- data.frame(
    id = 1,
    ppm2 = BdDReference_JRES[[1]][1, 1],
    ppm1 = BdDReference_JRES[[1]][1, 2]
  )

  res <- annotation_rmn2d_all(
    jres = 1,
    matrice_jres = matrice_jres,
    seuil_score = 0,
    unicite = "NO"
  )

  expect_type(res$JRES, "list")
  expect_s3_class(res$JRES$assigned_peak, "data.frame")
})

test_that("annotation_rmn2d_all calcule une combinaison avec deux expériences", {
  skip_if_not(exists("BdDReference_COSY"), "BdDReference_COSY indisponible")
  skip_if_not(exists("BdDReference_TOCSY"), "BdDReference_TOCSY indisponible")

  matrice_cosy <- data.frame(
    id = 1,
    ppm2 = BdDReference_COSY[[1]][1, 1],
    ppm1 = BdDReference_COSY[[1]][1, 2]
  )

  matrice_tocsy <- data.frame(
    id = 1,
    ppm2 = BdDReference_TOCSY[[1]][1, 1],
    ppm1 = BdDReference_TOCSY[[1]][1, 2]
  )

  res <- annotation_rmn2d_all(
    cosy = 1,
    matrice_cosy = matrice_cosy,
    tocsy = 1,
    matrice_tocsy = matrice_tocsy,
    seuil_score = 0,
    unicite = "NO"
  )

  expect_s3_class(res$combination, "data.frame")
  expect_true(all(c("Metabolite", "averageScore") %in% names(res$combination)))
})

test_that("annotation_rmn2d_all applique le seuil_score sur averageScore", {
  skip_if_not(exists("BdDReference_COSY"), "BdDReference_COSY indisponible")
  skip_if_not(exists("BdDReference_TOCSY"), "BdDReference_TOCSY indisponible")

  matrice_cosy <- data.frame(
    id = 1,
    ppm2 = BdDReference_COSY[[1]][1, 1],
    ppm1 = BdDReference_COSY[[1]][1, 2]
  )

  matrice_tocsy <- data.frame(
    id = 1,
    ppm2 = BdDReference_TOCSY[[1]][1, 1],
    ppm1 = BdDReference_TOCSY[[1]][1, 2]
  )

  res <- annotation_rmn2d_all(
    cosy = 1,
    matrice_cosy = matrice_cosy,
    tocsy = 1,
    matrice_tocsy = matrice_tocsy,
    seuil_score = 1,
    unicite = "NO"
  )

  expect_s3_class(res$combination, "data.frame")
  expect_true(nrow(res$combination) == 0 || all(res$combination$averageScore > 1))
})

test_that("annotation_rmn2d_all retourne uniquement les expériences demandées comme listes annotées", {
  skip_if_not(exists("BdDReference_COSY"), "BdDReference_COSY indisponible")

  matrice_cosy <- data.frame(
    id = 1,
    ppm2 = BdDReference_COSY[[1]][1, 1],
    ppm1 = BdDReference_COSY[[1]][1, 2]
  )

  res <- annotation_rmn2d_all(
    cosy = 1,
    matrice_cosy = matrice_cosy,
    hmbc = 0,
    hsqc = 0,
    jres = 0,
    tocsy = 0
  )

  expect_type(res$COSY, "list")
  expect_s3_class(res$HMBC, "data.frame")
  expect_s3_class(res$HSQC, "data.frame")
  expect_s3_class(res$JRES, "data.frame")
  expect_s3_class(res$TOCSY, "data.frame")
})
