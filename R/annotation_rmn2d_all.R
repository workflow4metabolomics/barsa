## Funtion to calculate mean value without missing values
mean_rm_na <- function(x) {
  round(mean(x, na.rm = TRUE), 4)
}

#' 2D NMR multiple annotations
#'
#' Annotation of complex 2D NMR sprectra from one or several 2D experiences
#' based on databases of reference compounds.
#'
#' @param cosy boolean indicating if COSY experience should be used to annotate
#' @param matrice_cosy data frame with pairs of peaks for COSY experience for
#' complex matrix if COSY is used for annotation
#' @param hmbc boolean indicating if HMBC experience should be used to annotate
#' @param matrice_hmbc data frame with pairs of peaks for HMBC experience for
#' complex matrix if HMBC is used for annotation
#' @param hsqc boolean indicating if HSQC experience should be used to annotate
#' @param matrice_hsqc data frame with pairs of peaks for HSQC experience for
#' complex matrix if HSQC is used for annotation
#' @param jres boolean indicating if JRES experience should be used to annotate
#' @param matrice_jres data frame with pairs of peaks for JRES experience for
#' complex matrix if JRES is used for annotation
#' @param tocsy boolean indicating if TOCSY experience should be used to
#' annotate
#' @param matrice_tocsy data frame with pairs of peaks for TOCSY experience for
#' complex matrix if TOCSY is used for annotation
#' @param tol_ppm1 tolerance allowed on x-axis for ppm matching
#' @param tol_ppm2_jres tolerance allowed on y-axis for ppm matching for JRES
#' experience
#' @param tol_ppm2_c tolerance allowed on y-axis for ppm matching for 13C
#' experience
#' @param seuil_score threshold on presence score_ Deletion of metabolites with
#' presence score lower then this threshold
#' @param unicite boolean indicating if duplicates pairs shold be remove
#'
#' @return A list containing:
#'   \itemize{
#'     \item \code{COSY} - list coming from annotation_rmn2d_one.R, if COSY requested
#'     \item \code{HMBC} - list coming from annotation_rmn2d_one.R, if HMBC requested
#'     \item \code{HSQC} - list coming from annotation_rmn2d_one.R, if HSQC requested
#'     \item \code{JRES} - list coming from annotation_rmn2d_one.R, if JRES requested
#'     \item \code{TOCSY} - list coming from annotation_rmn2d_one.R, if TOCSY requested
#'     \item \code{combination} - data frame with annotated pairs, with
#'     averaged presence score greater than the threshold, including individual
#'     presence score (computed from each NMR experience)
#'   }
#'
#' @export
#'
#' @examples
#' \dontrun{
#' annotation_all <- annotation_rmn2d_all(
#'    cosy = 1,
#'    matrice_cosy = matrice_cosy,
#'    hmbc = 1,
#'    matrice_hmbc = matrice_hmbc,
#'    hsqc = 1,
#'    matrice_hsqc = matrice_hsqc,
#'    jres = 1,
#'    matrice_jres = matrice_jres,
#'    tocsy = 1,
#'    matrice_tocsy = matrice_tocsy,
#'    tol_ppm1 = 0.01,
#'    tol_ppm2_jres = 0.002,
#'    tol_ppm2_c = 0.5,
#'    seuil_score = 0,
#'    unicite = "NO")
#' # Access to results
#' annotations <- annotation_all[[1]]
#' comination <- annotation_all$combination
#' }
annotation_rmn2d_all <- function(cosy = 0, matrice_cosy = NULL,
                                 hmbc = 0, matrice_hmbc = NULL,
                                 hsqc = 0, matrice_hsqc = NULL,
                                 jres = 0, matrice_jres = NULL,
                                 tocsy = 0, matrice_tocsy = NULL,
                                 tol_ppm1 = 0.01,
                                 tol_ppm2_jres = 0.002,
                                 tol_ppm2_c = 0.5,
                                 seuil_score = 0,
                                 unicite = "NO") {
  ## Argument validation
  booleans <- list(cosy = cosy, hmbc = hmbc, hsqc = hsqc,
                   jres = jres, tocsy = tocsy)
  if (!all(unlist(booleans) %in% c(0, 1, TRUE, FALSE))) {
    stop("`cosy`, `hmbc`, `hsqc`, `jres` and `tocsy` must be logical or 0/1 values")
  }
  if (!is.numeric(tol_ppm1) || length(tol_ppm1) != 1 || tol_ppm1 <= 0) {
    stop("`tol_ppm1` must be a single positive numeric value")
  }
  if (!is.numeric(tol_ppm2_jres) || length(tol_ppm2_jres) != 1 ||
      tol_ppm2_jres <= 0) {
    stop("`tol_ppm2_jres` must be a single positive numeric value")
  }
  if (!is.numeric(tol_ppm2_c) || length(tol_ppm2_c) != 1 || tol_ppm2_c <= 0) {
    stop("`tol_ppm2_c` must be a single positive numeric value")
  }
  if (!is.numeric(seuil_score) || length(seuil_score) != 1) {
    stop("`seuil_score` must be a single numeric value")
  }
  if (!is.character(unicite) || length(unicite) != 1 ||
      !(unicite %in% c("NO", "YES"))) {
    stop("`unicite` must be a single character string, one of \"NO\" or \"YES\"")
  }

  matrice_args <- list(cosy = matrice_cosy, hmbc = matrice_hmbc,
                       hsqc = matrice_hsqc, jres = matrice_jres,
                       tocsy = matrice_tocsy)
  for (nm in names(booleans)) {
    if (isTRUE(booleans[[nm]] == 1) && is.null(matrice_args[[nm]])) {
      stop("`matrice_", nm, "` must be provided when `", nm, " = 1`")
    }
  }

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
  seuil_several_2d <- seuil_score

  ## Annotation of complex matrix based on requested experience(s)
  if (cosy == 1) {
    BdDReference_COSY <- get_reference_database("cosy",  BdDReference_COSY)
    annotation_cosy <- annotation_rmn2d_one(matrice_complexe = matrice_cosy,
                                         bdd_standards = BdDReference_COSY,
                                         nom_sequence = "COSY",
                                         ppm1_tol = tol_ppm1,
                                         ppm2_tol = tol_ppm1,
                                         seuil_score = seuil_several_2d,
                                         unicite = unicite)
    data_cosy <- data.frame(Metabolite = str_to_lower(annotation_cosy$
                                                        assigned_peak$Metabolite),
                            score_COSY = annotation_cosy$assigned_peak$score)
    # Keep only one line per metabolite (when several pairs assigned to this)
    data_cosy <- unique.data.frame(data_cosy)
  }

  if (hmbc == 1) {
    BdDReference_HMBC <- get_reference_database("hmbc",  BdDReference_HMBC)
    annotation_hmbc <- annotation_rmn2d_one(matrice_complexe = matrice_hmbc,
                                         bdd_standards = BdDReference_HMBC,
                                         nom_sequence = "HMBC",
                                         ppm1_tol = tol_ppm1,
                                         ppm2_tol = tol_ppm2_c,
                                         seuil_score = seuil_several_2d,
                                         unicite = unicite)
    data_hmbc <- data.frame(Metabolite = str_to_lower(annotation_hmbc$assigned_peak$
                                                        Metabolite),
                            score_HMBC = annotation_hmbc$assigned_peak$score)
    # Keep only one line per metabolite (when several pairs assigned to this)
    data_hmbc <- unique.data.frame(data_hmbc)
  }

  if (hsqc == 1) {
    BdDReference_HSQC <- get_reference_database("hsqc",  BdDReference_HSQC)
    annotation_hsqc <- annotation_rmn2d_one(matrice_complexe = matrice_hsqc,
                                         bdd_standards = BdDReference_HSQC,
                                         nom_sequence = "HSQC",
                                         ppm1_tol = tol_ppm1,
                                         ppm2_tol = tol_ppm2_c,
                                         seuil_score = seuil_several_2d,
                                         unicite = unicite)
    data_hsqc <- data.frame(Metabolite =
                              str_to_lower(
                                           annotation_hsqc$assigned_peak$Metabolite),
                            score_HSQC = annotation_hsqc$assigned_peak$score)
    # Keep only one line per metabolite (when several pairs assigned to this)
    data_hsqc <- unique.data.frame(data_hsqc)
  }

  if (jres == 1) {
    BdDReference_JRES <- get_reference_database("jres",  BdDReference_JRES)
    annotation_jres <- annotation_rmn2d_one(matrice_complexe = matrice_jres,
                                         bdd_standards = BdDReference_JRES,
                                         nom_sequence = "JRES",
                                         ppm1_tol = tol_ppm1,
                                         ppm2_tol = tol_ppm2_jres,
                                         seuil_score = seuil_several_2d,
                                         unicite = unicite)
    # Keep only one line per metabolite (when several pairs assigned to this)
    data_jres <- data.frame(Metabolite =
                              str_to_lower(
                                           annotation_jres$assigned_peak$Metabolite),
                            score_JRES = annotation_jres$assigned_peak$score)
    data_jres <- unique.data.frame(data_jres)
  }

  if (tocsy == 1) {
    BdDReference_TOCSY <- get_reference_database("tocsy",  BdDReference_TOCSY)
    annotation_tocsy <- annotation_rmn2d_one(matrice_complexe = matrice_tocsy,
                                          bdd_standards = BdDReference_TOCSY,
                                          nom_sequence = "TOCSY",
                                          ppm1_tol = tol_ppm1,
                                          ppm2_tol = tol_ppm1,
                                          seuil_score = seuil_several_2d,
                                          unicite = unicite)
    data_tocsy <- data.frame(Metabolite =
                               str_to_lower(
                                            annotation_tocsy$assigned_peak$Metabolite),
                             score_TOCSY = annotation_tocsy$assigned_peak$score)
    # Keep only one line per metabolite (when several pairs assigned to this)
    data_tocsy <- unique.data.frame(data_tocsy)
  }

  ## CONCATENATION OF ANNOTATIONS WITH ALL EXPERIENCES
  exp_combi_avg_score_seuil <- data.frame()

  data_2d <- list(data_cosy, data_hmbc, data_hsqc, data_jres, data_tocsy)
  which_sequence_na <- which((data_2d !=  "NA"))
  data_2d <- data_2d[which_sequence_na]
  exp_combination <- data.frame(data_2d[1])
  exp_combi_avg_score <- exp_combination

  ## ONLY ONE REQUESTED EXPERIENCE
  if (length(data_2d) >=  2) {
    ## CONCATENATION SCORE PAR SEQUENCE
    for (l in 2:length(data_2d)) {
      exp_combination <- merge.data.frame(exp_combination, data_2d[l],
                                          by = "Metabolite",
                                          all.x = TRUE,
                                          all.y = TRUE)
    }


    ## SCORE MOYEN (sans prise en compte valeurs manquantes)
    avg_score <- apply(exp_combination[, -1], 1, FUN = mean_rm_na)
    exp_combi_avg_score <- cbind.data.frame(exp_combination,
                                            averageScore = avg_score)
    ## SUPPRESSION METABOLITE AVEC SCORE MOYEN < SEUIL
    exp_combi_avg_score_seuil <- exp_combi_avg_score[
                                                     exp_combi_avg_score$
                                                       averageScore > seuil_score, ]
  }

  result <- list(COSY = annotation_cosy,
                HMBC = annotation_hmbc,
                HSQC = annotation_hsqc,
                JRES = annotation_jres,
                TOCSY = annotation_tocsy,
                combination = exp_combi_avg_score_seuil)
  result <- result[c(which_sequence_na, 6)]
  result
}
