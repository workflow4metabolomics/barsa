## Funtion to calculate mean value without missing values
mean.rmNa <- function(x) {
  mean(x, na.rm = TRUE)
}

#' Annotation of complex 2D NMR sprectra from one or several 2D experiences
#'
#' @param cosy boolean indicating if COSY experience should be used to annotate
#' @param file_cosy data frame with pairs of COSY experience for complex matrix
#' if COSY is used for annotation
#' @param hmbc boolean indicating if HMBC experience should be used to annotate
#' @param file_hmbc data frame with pairs of HMBC experience for complex matrix
#' if HMBC is used for annotation
#' @param hsqc boolean indicating if HSQC experience should be used to annotate
#' @param file_hsqc data frame with pairs of HSQC experience for complex matrix
#' if HSQC is used for annotation
#' @param jres boolean indicating if JRES experience should be used to annotate
#' @param file_jres data frame with pairs of JRES experience for complex matrix
#' if JRES is used for annotation
#' @param tocsy boolean indicating if TOCSY experience should be used to annotate
#' @param file_tocsy data frame with pairs of TOCSY experience for complex matrix
#' if TOCSY is used for annotation
#' @param tol_ppm1 tolerance allowed on x-axis for ppm matching
#' @param tol_ppm2_jres tolerance allowed on y-axis for ppm matching for JRES
#' experience
#' @param tol_ppm2_c tolerance allowed on y-axis for ppm matching for 13C
#' experience
#' @param seuil threshold on presence score. Deletion of metabolites with
#' presence score lower then this threshold
#' @param unicite boolean indicating if duplicates pairs shold be remove
#'
#' @returns
#' @export
#'
#' @examples
annotation_rmn2d_all <- function(cosy = 0, matrice_cosy = NULL,
                                 hmbc = 0, matrice_hmbc = NULL,
                                 hsqc = 0, matrice_hsqc = NULL,
                                 jres = 0, matrice_jres = NULL,
                                 tocsy = 0, matrice_tocsy = NULL,
                                 tol_ppm1 = 0.01,
                                 tol_ppm2_jres = 0.002,
                                 tol_ppm2_c = 0.5,
                                 seuil = 0,
                                 unicite = "NO") {
  ## Initialization
  options(max.print = 999999999)
  annotation_cosy <- data.frame()
  annotation_hmbc <- data.frame()
  annotation_hsqc <- data.frame()
  annotation_jres <- data.frame()
  annotation_tocsy <- data.frame()

  data_cosy <- "NA"
  data_hmbc <- "NA"
  data_hsqc <- "NA"
  data_jres <- "NA"
  data_tocsy <- "NA"

  ## Threshold is only applied if several experiences used for annotation
  seuil_sevral_2d <- seuil

  ## Annotation of complex matrix based on requested experience(s)
  if (cosy == 1) {
    annotation_cosy <- annotation_rmn_2d(matrice_complexe = matrice_cosy,
                                         bdd_standards = BdDReference_COSY,
                                         nom_sequence = "COSY",
                                         ppm1_tol = tol_ppm1,
                                         ppm2_tol = tol_ppm1,
                                         seuil = seuil_sevral_2d,
                                         unicite = unicite)
    data_cosy <- data.frame(Metabolite = str_to_lower(
      annotation_cosy$liste_resultat$Metabolite),
      score.COSY = annotation_cosy$liste_resultat$score)
    data_cosy <- unique.data.frame(data_cosy)
  }

  if (hmbc == 1) {
    annotation_hmbc <- annotation_rmn_2d(matrice_complexe = matrice_hmbc,
                                         bdd_standards = BdDReference_HMBC,
                                         nom_sequence = "HMBC",
                                         ppm1_tol = tol_ppm1,
                                         ppm2_tol = tol_ppm2_c,
                                         seuil = seuil_sevral_2d,
                                         unicite = unicite)
    data_hmbc <- data.frame(Metabolite = str_to_lower(annotation_hmbc$liste_resultat$Metabolite), score.HMBC = annotation_hmbc$liste_resultat$score)
    data_hmbc <- unique.data.frame(data_hmbc)
  }

  if (hsqc == 1) {
    annotation_hsqc <- annotation_rmn_2d(matrice_complexe = matrice_hsqc,
                                         bdd_standards = BdDReference_HSQC,
                                         nom_sequence = "HSQC",
                                         ppm1_tol = tol_ppm1,
                                         ppm2_tol = tol_ppm2_c,
                                         seuil = seuil_sevral_2d,
                                         unicite = unicite)
    data_hsqc <- data.frame(Metabolite =
                              str_to_lower(
                                annotation_hsqc$liste_resultat$Metabolite),
                            score.HSQC = annotation_hsqc$liste_resultat$score)
    data_hsqc <- unique.data.frame(data_hsqc)
  }

  if (jres == 1) {
    annotation_jres <- annotation_rmn_2d(matrice_complexe = matrice_jres,
                                         bdd_standards = BdDReference_JRES,
                                         nom_sequence = "JRES",
                                         ppm1_tol = tol_ppm1,
                                         ppm2_tol = tol_ppm2_jres,
                                         seuil = seuil_sevral_2d,
                                         unicite = unicite)
    data_jres <- data.frame(Metabolite =
                              str_to_lower(
                                annotation_jres$liste_resultat$Metabolite),
                            score.JRES = annotation_jres$liste_resultat$score)
    data_jres <- unique.data.frame(data_jres)
  }

  if (tocsy == 1) {
    annotation_tocsy <- annotation_rmn_2d(matrice_complexe = matrice_tocsy,
                                          bdd_standards = BdDReference_TOCSY,
                                          nom_sequence = "TOCSY",
                                          ppm1_tol = tol_ppm1,
                                          ppm2_tol = tol_ppm1,
                                          seuil = seuil_sevral_2d,
                                          unicite = unicite)
    data_tocsy <- data.frame(Metabolite =
                               str_to_lower(
                                 annotation_tocsy$liste_resultat$Metabolite),
                             score.TOCSY = annotation_tocsy$liste_resultat$score)
    data_tocsy <- unique.data.frame(data_tocsy)
  }

  exp_combination_average_score_seuil <- data.frame()
  exp_combination_average_score_seuil_filtre <- data.frame()

  ## CONCATENATION OF ANNOTATIONS WITH ALL EXPERIENCES
  data_2d <- list(data_cosy, data_hmbc, data_hsqc, data_jres, data_tocsy)
  which_sequence_na <- which((data_2d !=  "NA"))
  data_2d <- data_2d[which_sequence_na]
  exp_combination <- data.frame(data_2d[1])
  exp_combination_average_score <- exp_combination

    ## Si une seule sequence et seuil sur score  =  filtre applique dans la fonction annotationRmn2D
  if (length(data_2d) >=  2) {
    ## CONCATENATION SCORE PAR SEQUENCE
    for (l in 2:length(data_2d))
        exp_combination <- merge.data.frame(exp_combination, data_2d[l], by = "Metabolite", all.x = TRUE, all.y = TRUE)

    ## SCORE MOYEN (sans prise en compte valeurs manquantes)
    meanScore <- apply(exp_combination[, -1], 1, FUN = mean.rmNa)
    exp_combination_average_score <- cbind.data.frame(exp_combination, averageScore = meanScore)
        ## SUPPRESSION METABOLITE AVEC SCORE MOYEN < SEUIL
    exp_combination_average_score_seuil_filtre <- exp_combination_average_score[exp_combination_average_score$averageScore > seuil, ]
  }

  return(list(COSY = annotation_cosy, HMBC = annotation_hmbc, HSQC = annotation_hsqc, JRES = annotation_jres, TOCSY = annotation_tocsy,
              combination = exp_combination_average_score_seuil_filtre))
}
