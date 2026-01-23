getwd()# emplacement
library (devtools)

create_package('.') # creation package avec repertoires necessaires

usethis::use_git() # creation .git pas creation automatique

devtools::load_all() # chargement fonctionnalites package

# Needed libraries
usethis::use_package("checkmate") # importation du package
usethis::use_package("dplyr")
usethis::use_package("ggplot2")
usethis::use_package("openxlsx")
usethis::use_package("stringr")
usethis::use_package("tidyr")
usethis::use_package("testthat")

# Data
  ## COSY
matrice.cosy <- read.xlsx("C:/Users/mtremblayfr/Documents/E/Git/tools-metabolomics/tools/nmr_annotation2d/test-data/Template_urinesynthese.xlsx",
                          sheet = "COSY", startRow = 2, colNames = TRUE, rowNames = FALSE, cols = 1:3,
                          na.strings = "NA")
matrice.cosy <- matrice.cosy[matrice.cosy[, 1] != "x", ]
usethis::use_data(matrice.cosy, internal = TRUE)

  ## HMBC
matrice.hmbc <- read.xlsx("C:/Users/mtremblayfr/Documents/E/Git/tools-metabolomics/tools/nmr_annotation2d/test-data/Template_urinesynthese.xlsx",
                          sheet = "HMBC", startRow = 2, colNames = TRUE, rowNames = FALSE, cols = 1:3, na.strings = "NA")
matrice.hmbc <- matrice.hmbc[matrice.hmbc[, 1] != "x", ]
usethis::use_data(matrice.hmbc, internal = TRUE)

  ## HSQC
matrice.hsqc <- read.xlsx("C:/Users/mtremblayfr/Documents/E/Git/tools-metabolomics/tools/nmr_annotation2d/test-data/Template_urinesynthese.xlsx",
                          sheet = "HSQC", startRow = 2, colNames = TRUE, rowNames = FALSE, cols = 1:3, na.strings = "NA")
matrice.hsqc <- matrice.hsqc[matrice.hsqc[, 1] != "x", ]
usethis::use_data(matrice.hsqc, internal = TRUE)

  ## JRES
matrice.jres <- read.xlsx("C:/Users/mtremblayfr/Documents/E/Git/tools-metabolomics/tools/nmr_annotation2d/test-data/Template_urinesynthese.xlsx",
                          sheet = "JRES", startRow = 2, colNames = TRUE,
                          rowNames = FALSE, cols = 1:3, na.strings = "NA")
matrice.jres <- matrice.jres[matrice.jres[, 1] != "x", ]

  ## TOCSY
matrice.tocsy <- read.xlsx("C:/Users/mtremblayfr/Documents/E/Git/tools-metabolomics/tools/nmr_annotation2d/test-data/Template_urinesynthese.xlsx",
                           sheet = "TOCSY", startRow = 2, colNames = TRUE,
                           rowNames = FALSE, cols = 1:3, na.strings = "NA")
matrice.tocsy <- matrice.tocsy[matrice.tocsy[, 1] != "x", ]

usethis::use_version("patch") # numero versions code 0.0.1

# usethis::use_cecill() n'existe pas

# TESTS
usethis::use_test("fonction_name")


devtools::document() # creation documentation + chargement package
check()
