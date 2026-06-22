rm(list=ls())

# emplacement
getwd()

library (devtools)

# create_package('.') # creation package avec repertoires necessaires

usethis::use_git() # creation .git pas creation automatique

devtools::load_all() # chargement fonctionnalites package

devtools::document()

use_gpl3_license()

# Needed libraries
use_package("checkmate") # importation du package
use_package("dplyr")
use_package("ggplot2")
use_package("stringr")
use_package("tidyr")
use_package("testthat")
use_package("viridis")

# Data
  ## COSY
# matrice_cosy <- read_csv_file("inst/extdata/urine_synthese_cosy.csv",
#                               sep = ";", dec = '.', header = TRUE)
# usethis::use_data(matrice_cosy, internal = FALSE, overwrite = TRUE)

  ## HMBC
# matrice_hmbc <- read.table("data/urine_synthese_hmbc.csv", sep = ";", dec = '.',
#                           header = TRUE)
# usethis::use_data(matrice_hmbc, internal = FALSE, overwrite = TRUE)

  ## HSQC
# matrice_hsqc <- read.table("data/urine_synthese_hsqc.csv", sep = ";", dec = '.',
#                          header = TRUE)
# usethis::use_data(matrice_hsqc, internal = FALSE, overwrite = TRUE)

  ## JRES
# matrice_jres <- read.table("data/urine_synthese_jres.csv", sep = ";", dec = '.',
#                           header = TRUE)
# usethis::use_data(matrice_jres, internal = FALSE, overwrite = TRUE)

  ## TOCSY
# matrice_tocsy <- read.table("data/urine_synthese_tocsy.csv", sep = ";", dec = '.',
#                            header = TRUE)
# usethis::use_data(matrice_tocsy, internal = FALSE, overwrite = TRUE)

# usethis::use_version("patch") # numero versions code 0.0.1

## REFERENCE DATABASES
  ## COSY
# db_cosy <- get_reference_database("COSY", bdd_standards = NULL, bdd_cosy)
# load("data/bdd_reference_cosy.rda")
# usethis::use_data(bdd_reference_cosy, internal = FALSE, overwrite = TRUE)
  ## DUPLICATES !!!
# BdDReference_COSY <- BdDReference_COSY[-c(2, 28)]

  ## HMBC
# load("data/bdd_reference_hmbc.rda")
# usethis::use_data(bdd_reference_hmbc, internal = FALSE, overwrite = TRUE)
# BdDReference_HMBC <- BdDReference_HMBC[-c(20)]

  ## HSQC
# load("data/bdd_reference_hsqc.rda")
# usethis::use_data(bdd_reference_hsqc, internal = FALSE, overwrite = TRUE)
# BdDReference_HSQC <- BdDReference_HSQC[-c(22, 15)]

  ## JRES
# load("data/bdd_reference_jres.rda")
# usethis::use_data(bdd_reference_jres, internal = FALSE, overwrite = TRUE)
# BdDReference_JRES <- BdDReference_JRES[-c(37:41)]

  ## TOCSY
# load("data/bdd_reference_tocsy.rda")
# usethis::use_data(bdd_reference_tocsy, internal = FALSE, overwrite = TRUE)
# BdDReference_TOCSY <- BdDReference_TOCSY[-c(38)]

# usethis::use_cecill() n'existe pas
cosy = 1
matrice_cosy = matrice_cosy
hmbc = 1
matrice_hmbc <- matrice_hmbc
hsqc = 1
matrice_hsqc <- matrice_hsqc
jres = 1
matrice_jres <- matrice_jres
tocsy = 1
matrice_tocsy = matrice_tocsy

ppm1_tol = 0.01
ppm2_tol = 0.01
tol_ppm2_jres = 0.002
tol_ppm2_c = 0.5
seuil_score = 0
unicite = "NO"

matrice_complexe = matrice_cosy
bdd_standards = BdDReference_COSY
nom_sequence = "COSY"

annotation_cosy <- annotation_rmn_2d(matrice_complexe = read_csv_file("inst/extdata/urine_synthese_cosy.csv",
                                                                       sep = ";", dec = '.', header = TRUE),
                                     bdd_standards = get_reference_database("cosy",  BdDReference_COSY),
                                     nom_sequence = "COSY",
                                     ppm1_tol = 0.01,
                                     ppm2_tol = 0.01,
                                     seuil_score = 0,
                                     unicite = "NO")
annotation_cosy

annotation_hmbc <- annotation_rmn_2d(matrice_complexe = matrice_hmbc,
                                     bdd_standards = BdDReference_HMBC,
                                     nom_sequence = "HMBC",
                                     ppm1_tol = 0.01,
                                     ppm2_tol = 0.5,
                                     seuil_score = 0,
                                     unicite = "NO")
annotation_hmbc[[3]]

annotation_hsqc <- annotation_rmn_2d(matrice_complexe = matrice_hsqc,
                                     bdd_standards = BdDReference_HSQC,
                                     nom_sequence = "HSQC",
                                     ppm1_tol = 0.01,
                                     ppm2_tol = 0.5,
                                     seuil_score = 0,
                                     unicite = "NO")
annotation_hsqc[[3]]

annotation_jres <- annotation_rmn_2d(matrice_complexe = matrice_jres,
                                     bdd_standards = BdDReference_JRES,
                                     nom_sequence = "JRES",
                                     ppm1_tol = 0.01,
                                     ppm2_tol = 0.002,
                                     seuil_score = 0,
                                     unicite = "NO")
annotation_jres[[3]]

annotation_tocsy <- annotation_rmn_2d(matrice_complexe = matrice_tocsy,
                                     bdd_standards = BdDReference_TOCSY,
                                     nom_sequence = "TOCSY",
                                     ppm1_tol = 0.01,
                                     ppm2_tol = 0.01,
                                     seuil_score = 0,
                                     unicite = "NO")
annotation_tocsy[[3]]

matrice_cosy <- read_csv_file("inst/extdata/urine_synthese_cosy.csv",
                              sep = ";", dec = '.', header = TRUE)
matrice_hmbc <- read_csv_file("inst/extdata/urine_synthese_hmbc.csv",
                              sep = ";", dec = '.', header = TRUE)
matrice_hsqc <- read_csv_file("inst/extdata/urine_synthese_hsqc.csv",
                              sep = ";", dec = '.', header = TRUE)
matrice_jres <- read_csv_file("inst/extdata/urine_synthese_jres.csv",
                              sep = ";", dec = '.', header = TRUE)
matrice_tocsy <- read_csv_file("inst/extdata/urine_synthese_tocsy.csv",
                              sep = ";", dec = '.', header = TRUE)

annotation_all <- annotation_rmn2d_all(cosy = 1, matrice_cosy = matrice_cosy,
                                       hmbc = 1, matrice_hmbc = matrice_hmbc,
                                       hsqc = 1, matrice_hsqc = matrice_hsqc,
                                       jres = 1, matrice_jres = matrice_jres,
                                       tocsy = 1, matrice_tocsy = matrice_tocsy,
                                       tol_ppm1 = 0.01,
                                       tol_ppm2_jres = 0.002,
                                       tol_ppm2_c = 0.5,
                                       seuil_score = 0,
                                       unicite = "NO")
annotation_all$COSY[[3]]
annotation_all$HMBC[[3]]
annotation_all$HSQC[[3]]
annotation_all$JRES[[3]]
annotation_all$TOCSY[[3]]


# TESTS
usethis::use_test("fonction_name")

## VIGNETTE
usethis::use_vignette("barsa")
build_vignettes()

devtools::document() # creation documentation + chargement package
check()
