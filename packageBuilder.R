getwd()# emplacement
library (devtools)

create_package('.') # creation package avec repertoires necessaires

usethis::use_git() # creation .git pas creation automatique

devtools::load_all() # chargement fonctionnalites package

# Needed libraries
usethis::use_package("checkmate") # importation du package
usethis::use_package("dplyr")
usethis::use_package("ggplot2")
# usethis::use_package("openxlsx")
usethis::use_package("stringr")
usethis::use_package("tidyr")
usethis::use_package("testthat")

# Data
  ## COSY
matrice_cosy <- read.table("data/urine_synthese_cosy.csv", sep = ";", dec = '.',
                           header = TRUE)
usethis::use_data(matrice_cosy, internal = FALSE, overwrite = TRUE)

  ## HMBC
matrice_hmbc <- read.table("data/urine_synthese_hmbc.csv", sep = ";", dec = '.',
                          header = TRUE)
usethis::use_data(matrice_hmbc, internal = FALSE, overwrite = TRUE)

  ## HSQC
matrice_hsqc <- read.table("data/urine_synthese_hsqc.csv", sep = ";", dec = '.',
                          header = TRUE)
usethis::use_data(matrice_hsqc, internal = FALSE, overwrite = TRUE)

  ## JRES
matrice_jres <- read.table("data/urine_synthese_jres.csv", sep = ";", dec = '.',
                          header = TRUE)
usethis::use_data(matrice_jres, internal = FALSE, overwrite = TRUE)

  ## TOCSY
matrice_tocsy <- read.table("data/urine_synthese_tocsy.csv", sep = ";", dec = '.',
                           header = TRUE)
usethis::use_data(matrice_tocsy, internal = FALSE, overwrite = TRUE)

usethis::use_version("patch") # numero versions code 0.0.1

## REFERENCE DATABASES
  ## COSY
load("data/bdd_reference_cosy.rda")
# usethis::use_data(bdd_reference_cosy, internal = FALSE, overwrite = TRUE)
  ## DUPLICATES !!!
BdDReference_COSY <- BdDReference_COSY[-c(2, 28)]

  ## HMBC
load("data/bdd_reference_hmbc.rda")
# usethis::use_data(bdd_reference_hmbc, internal = FALSE, overwrite = TRUE)

  ## HSQC
load("data/bdd_reference_hsqc.rda")
# usethis::use_data(bdd_reference_hsqc, internal = FALSE, overwrite = TRUE)

  ## JRES
load("data/bdd_reference_jres.rda")
# usethis::use_data(bdd_reference_jres, internal = FALSE, overwrite = TRUE)

  ## TOCSY
load("data/bdd_reference_tocsy.rda")
# usethis::use_data(bdd_reference_tocsy, internal = FALSE, overwrite = TRUE)

# usethis::use_cecill() n'existe pas

annotationCOSY <- annotation_rmn_2d(matrice_cosy, BdDReference_COSY,
                                    "COSY")

matrice_complexe = matrice_cosy
bdd_standards = BdDReference_COSY
nom_sequence = "COSY"
ppm1_tol = 0.01
ppm2_tol = 0.01
seuil = 0
unicite = "NO"

# TESTS
usethis::use_test("fonction_name")

## VIGNETTE
usethis::use_vignette("barsa")
build_vignettes()

devtools::document() # creation documentation + chargement package
check()
