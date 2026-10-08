## Funtion to calculate mean value without missing values
mean_rm_na <- function(x) {
  round(mean(x, na.rm = TRUE), 4)
}

#' 2D NMR multiple annotations
#'
#' Annotation of complex 2D NMR sprectra from one or several 2D experiences
#' based on databases of reference compounds.
#'
#' @param cosy logical indicating if COSY experience should be used to annotate.
#' Default is FALSE
#' @param matrice_cosy data frame with pairs of peaks for COSY experience for
#' complex matrix if COSY is used for annotation
#' @param hmbc logical indicating if HMBC experience should be used to annotate.
#' Default is FALSE
#' @param matrice_hmbc data frame with pairs of peaks for HMBC experience for
#' complex matrix if HMBC is used for annotation
#' @param hsqc logical indicating if HSQC experience should be used to annotate.
#' Default is FALSE
#' @param matrice_hsqc data frame with pairs of peaks for HSQC experience for
#' complex matrix if HSQC is used for annotation
#' @param jres logical indicating if JRES experience should be used to annotate.
#' Default is FALSE
#' @param matrice_jres data frame with pairs of peaks for JRES experience for
#' complex matrix if JRES is used for annotation
#' @param tocsy logical indicating if TOCSY experience should be used to
#' annotate. Default is FALSE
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
#'    cosy = TRUE,
#'    matrice_cosy = matrice_cosy,
#'    hmbc = TRUE,
#'    matrice_hmbc = matrice_hmbc,
#'    hsqc = TRUE,
#'    matrice_hsqc = matrice_hsqc,
#'    jres = TRUE,
#'    matrice_jres = matrice_jres,
#'    tocsy = TRUE,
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
annotation_rmn2d_all <- function(cosy = FALSE, matrice_cosy = NULL,
                                 hmbc = FALSE, matrice_hmbc = NULL,
                                 hsqc = FALSE, matrice_hsqc = NULL,
                                 jres = FALSE, matrice_jres = NULL,
                                 tocsy = FALSE, matrice_tocsy = NULL,
                                 tol_ppm1 = 0.01,
                                 tol_ppm2_jres = 0.002,
                                 tol_ppm2_c = 0.5,
                                 seuil_score = 0,
                                 unicite = "NO") {
  ## Argument validation
  booleans <- list(cosy = cosy, hmbc = hmbc, hsqc = hsqc,
                   jres = jres, tocsy = tocsy)
  if (!all(vapply(booleans, is.logical, logical(1))) ||
      !all(lengths(booleans) == 1)) {
    stop("`cosy`, `hmbc`, `hsqc`, `jres` and `tocsy` must be logical values")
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
    if (isTRUE(booleans[[nm]]) && is.null(matrice_args[[nm]])) {
      stop("`matrice_", nm, "` must be provided when `", nm, " = TRUE`")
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
  if (cosy) {
    BdDReference_COSY <- get_reference_database("cosy",  BdDReference_COSY)
    annotation_cosy <- annotation_rmn2d_one(matrice_complexe = matrice_cosy,
                                         bdd_standards = BdDReference_COSY,
                                         nom_sequence = "COSY",
                                         ppm1_tol = tol_ppm1,
                                         ppm2_tol = tol_ppm1,
                                         seuil_score = seuil_several_2d,
                                         unicite = unicite)
    data_cosy <- data.frame(Metabolite = tolower(annotation_cosy$
                                                  assigned_peak$Metabolite),
                            score_COSY = annotation_cosy$assigned_peak$score)
    # Keep only one line per metabolite (when several pairs assigned to this)
    data_cosy <- unique.data.frame(data_cosy)
  }

  if (hmbc) {
    BdDReference_HMBC <- get_reference_database("hmbc",  BdDReference_HMBC)
    annotation_hmbc <- annotation_rmn2d_one(matrice_complexe = matrice_hmbc,
                                         bdd_standards = BdDReference_HMBC,
                                         nom_sequence = "HMBC",
                                         ppm1_tol = tol_ppm1,
                                         ppm2_tol = tol_ppm2_c,
                                         seuil_score = seuil_several_2d,
                                         unicite = unicite)
    data_hmbc <- data.frame(Metabolite = tolower(annotation_hmbc$assigned_peak$
                                                  Metabolite),
                            score_HMBC = annotation_hmbc$assigned_peak$score)
    # Keep only one line per metabolite (when several pairs assigned to this)
    data_hmbc <- unique.data.frame(data_hmbc)
  }

  if (hsqc) {
    BdDReference_HSQC <- get_reference_database("hsqc",  BdDReference_HSQC)
    annotation_hsqc <- annotation_rmn2d_one(matrice_complexe = matrice_hsqc,
                                         bdd_standards = BdDReference_HSQC,
                                         nom_sequence = "HSQC",
                                         ppm1_tol = tol_ppm1,
                                         ppm2_tol = tol_ppm2_c,
                                         seuil_score = seuil_several_2d,
                                         unicite = unicite)
    data_hsqc <- data.frame(Metabolite =
                              tolower(
                                annotation_hsqc$assigned_peak$Metabolite),
                            score_HSQC = annotation_hsqc$assigned_peak$score)
    # Keep only one line per metabolite (when several pairs assigned to this)
    data_hsqc <- unique.data.frame(data_hsqc)
  }

  if (jres) {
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
                              tolower(
                                annotation_jres$assigned_peak$Metabolite),
                            score_JRES = annotation_jres$assigned_peak$score)
    data_jres <- unique.data.frame(data_jres)
  }

  if (tocsy) {
    BdDReference_TOCSY <- get_reference_database("tocsy",  BdDReference_TOCSY)
    annotation_tocsy <- annotation_rmn2d_one(matrice_complexe = matrice_tocsy,
                                          bdd_standards = BdDReference_TOCSY,
                                          nom_sequence = "TOCSY",
                                          ppm1_tol = tol_ppm1,
                                          ppm2_tol = tol_ppm1,
                                          seuil_score = seuil_several_2d,
                                          unicite = unicite)
    data_tocsy <- data.frame(Metabolite =
                               tolower(
                                 annotation_tocsy$assigned_peak$Metabolite),
                             score_TOCSY = annotation_tocsy$assigned_peak$score)
    # Keep only one line per metabolite (when several pairs assigned to this)
    data_tocsy <- unique.data.frame(data_tocsy)
  }

  ## CONCATENATION OF ANNOTATIONS WITH ALL EXPERIENCES
  exp_combi_avg_score_seuil <- data.frame()

  data_2d <- list(data_cosy, data_hmbc, data_hsqc, data_jres, data_tocsy)
  which_sequence_na <- which(vapply(data_2d, is.data.frame, logical(1)))
  data_2d <- data_2d[which_sequence_na]

  ## ONLY ONE REQUESTED EXPERIENCE
  if (length(data_2d) >= 2) {
    ## CONCATENATION OF SCORES PER SEQUENCE (chained merges via Reduce)
    exp_combination <- Reduce(
      function(a, b) merge.data.frame(a, b, by = "Metabolite",
                                      all.x = TRUE, all.y = TRUE),
      data_2d
    )

    ## AVERAGE SCORE (ignoring missing values)
    avg_score <- apply(exp_combination[, -1], 1, FUN = mean_rm_na)
    exp_combi_avg_score <- cbind.data.frame(exp_combination,
                                            averageScore = avg_score)
    ## REMOVE METABOLITES WITH MEAN SCORE < THRESHOLD
    exp_combi_avg_score_seuil <- exp_combi_avg_score[
      exp_combi_avg_score$averageScore > seuil_score, ]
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
