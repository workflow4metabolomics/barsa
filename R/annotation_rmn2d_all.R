## Function to calculate mean value without missing values
mean_na_rm <- function(x) {
  round(mean(x, na.rm = TRUE), 4)
}

#' 2D NMR multiple annotations
#'
#' Annotation of complex 2D NMR sprectra from one or several 2D experiences
#' based on databases of reference compounds.
#'
#' @param cosy logical indicating if COSY experience should be used to annotate.
#' Default is FALSE
#' @param data_cosy data frame with pairs of peaks for COSY experience for
#' complex matrix if COSY is used for annotation
#' @param hmbc logical indicating if HMBC experience should be used to annotate.
#' Default is FALSE
#' @param data_hmbc data frame with pairs of peaks for HMBC experience for
#' complex matrix if HMBC is used for annotation
#' @param hsqc logical indicating if HSQC experience should be used to annotate.
#' Default is FALSE
#' @param data_hsqc data frame with pairs of peaks for HSQC experience for
#' complex matrix if HSQC is used for annotation
#' @param jres logical indicating if JRES experience should be used to annotate.
#' Default is FALSE
#' @param data_jres data frame with pairs of peaks for JRES experience for
#' complex matrix if JRES is used for annotation
#' @param tocsy logical indicating if TOCSY experience should be used to
#' annotate. Default is FALSE
#' @param data_tocsy data frame with pairs of peaks for TOCSY experience for
#' complex matrix if TOCSY is used for annotation
#' @param tol_ppm1 tolerance allowed on x-axis for ppm matching
#' @param tol_ppm2_jres tolerance allowed on y-axis for ppm matching for JRES
#' experience
#' @param tol_ppm2_c tolerance allowed on y-axis for ppm matching for 13C
#' experience
#' @param score_threshold threshold on presence score_ Deletion of metabolites with
#' presence score lower then this threshold
#' @param unicity boolean indicating if duplicates pairs shold be remove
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
#'    data_cosy = data_cosy,
#'    hmbc = TRUE,
#'    data_hmbc = data_hmbc,
#'    hsqc = TRUE,
#'    data_hsqc = data_hsqc,
#'    jres = TRUE,
#'    data_jres = data_jres,
#'    tocsy = TRUE,
#'    data_tocsy = data_tocsy,
#'    tol_ppm1 = 0.01,
#'    tol_ppm2_jres = 0.002,
#'    tol_ppm2_c = 0.5,
#'    score_threshold = 0,
#'    unicity = "NO")
#' # Access to results
#' annotations <- annotation_all[[1]]
#' combination <- annotation_all$combination
#' }
annotation_rmn2d_all <- function(cosy = FALSE, data_cosy = NULL,
                                 hmbc = FALSE, data_hmbc = NULL,
                                 hsqc = FALSE, data_hsqc = NULL,
                                 jres = FALSE, data_jres = NULL,
                                 tocsy = FALSE, data_tocsy = NULL,
                                 tol_ppm1 = 0.01,
                                 tol_ppm2_jres = 0.002,
                                 tol_ppm2_c = 0.5,
                                 score_threshold = 0,
                                 unicity = "NO") {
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
  if (!is.numeric(score_threshold) || length(score_threshold) != 1) {
    stop("`score_threshold` must be a single numeric value")
  }
  if (!is.character(unicity) || length(unicity) != 1 ||
      !(unicity %in% c("NO", "YES"))) {
    stop("`unicity` must be a single character string, one of \"NO\" or \"YES\"")
  }

  data_args <- list(cosy = data_cosy, hmbc = data_hmbc,
                       hsqc = data_hsqc, jres = data_jres,
                       tocsy = data_tocsy)
  for (nm in names(booleans)) {
    if (isTRUE(booleans[[nm]]) && is.null(data_args[[nm]])) {
      stop("`data_", nm, "` must be provided when `", nm, " = TRUE`")
    }
  }

  ## Initialization
  options(max.print = 999999999)
  annotation_cosy <- data.frame()
  annotation_hmbc <- data.frame()
  annotation_hsqc <- data.frame()
  annotation_jres <- data.frame()
  annotation_tocsy <- data.frame()

  ## Sequence name validation (done once, out of the experience blocks)
  seq_cosy  <- validate_sequence_name("COSY")
  seq_hmbc  <- validate_sequence_name("HMBC")
  seq_hsqc  <- validate_sequence_name("HSQC")
  seq_jres  <- validate_sequence_name("JRES")
  seq_tocsy <- validate_sequence_name("TOCSY")

  cosy_annotations <- NULL
  hmbc_annotations <- NULL
  hsqc_annotations <- NULL
  jres_annotations <- NULL
  tocsy_annotations <- NULL

  ## Threshold is only applied if several experiences used for annotation
  threshold_combined <- score_threshold

  ## Annotation of complex matrix based on requested experience(s)
  if (cosy) {
    BdDReference_COSY <- get_reference_database("cosy",  BdDReference_COSY)
    annotation_cosy <- annotation_rmn2d_one(data_matrix = data_cosy,
                                         database_standards = BdDReference_COSY,
                                         sequence_name = seq_cosy,
                                         ppm1_tol = tol_ppm1,
                                         ppm2_tol = tol_ppm1,
                                         score_threshold = threshold_combined,
                                         unicity = unicity)
    cosy_annotations <- data.frame(Metabolite = tolower(annotation_cosy$
                                                  assigned_peak$Metabolite),
                            score_COSY = annotation_cosy$assigned_peak$score)
    # Keep only one line per metabolite (when several pairs assigned to this)
    cosy_annotations <- unique.data.frame(cosy_annotations)
  }

  if (hmbc) {
    BdDReference_HMBC <- get_reference_database("hmbc",  BdDReference_HMBC)
    annotation_hmbc <- annotation_rmn2d_one(data_matrix = data_hmbc,
                                         database_standards = BdDReference_HMBC,
                                         sequence_name = seq_hmbc,
                                         ppm1_tol = tol_ppm1,
                                         ppm2_tol = tol_ppm2_c,
                                         score_threshold = threshold_combined,
                                         unicity = unicity)
    hmbc_annotations <- data.frame(Metabolite = tolower(annotation_hmbc$assigned_peak$
                                                  Metabolite),
                            score_HMBC = annotation_hmbc$assigned_peak$score)
    # Keep only one line per metabolite (when several pairs assigned to this)
    hmbc_annotations <- unique.data.frame(hmbc_annotations)
  }

  if (hsqc) {
    BdDReference_HSQC <- get_reference_database("hsqc",  BdDReference_HSQC)
    annotation_hsqc <- annotation_rmn2d_one(data_matrix = data_hsqc,
                                         database_standards = BdDReference_HSQC,
                                         sequence_name = seq_hsqc,
                                         ppm1_tol = tol_ppm1,
                                         ppm2_tol = tol_ppm2_c,
                                         score_threshold = threshold_combined,
                                         unicity = unicity)
    hsqc_annotations <- data.frame(Metabolite =
                              tolower(
                                annotation_hsqc$assigned_peak$Metabolite),
                            score_HSQC = annotation_hsqc$assigned_peak$score)
    # Keep only one line per metabolite (when several pairs assigned to this)
    hsqc_annotations <- unique.data.frame(hsqc_annotations)
  }

  if (jres) {
    BdDReference_JRES <- get_reference_database("jres",  BdDReference_JRES)
    annotation_jres <- annotation_rmn2d_one(data_matrix = data_jres,
                                         database_standards = BdDReference_JRES,
                                         sequence_name = seq_jres,
                                         ppm1_tol = tol_ppm1,
                                         ppm2_tol = tol_ppm2_jres,
                                         score_threshold = threshold_combined,
                                         unicity = unicity)
    # Keep only one line per metabolite (when several pairs assigned to this)
    jres_annotations <- data.frame(Metabolite =
                              tolower(
                                annotation_jres$assigned_peak$Metabolite),
                            score_JRES = annotation_jres$assigned_peak$score)
    jres_annotations <- unique.data.frame(jres_annotations)
  }

  if (tocsy) {
    BdDReference_TOCSY <- get_reference_database("tocsy",  BdDReference_TOCSY)
    annotation_tocsy <- annotation_rmn2d_one(data_matrix = data_tocsy,
                                          database_standards = BdDReference_TOCSY,
                                          sequence_name = seq_tocsy,
                                          ppm1_tol = tol_ppm1,
                                          ppm2_tol = tol_ppm1,
                                          score_threshold = threshold_combined,
                                          unicity = unicity)
    tocsy_annotations <- data.frame(Metabolite =
                               tolower(
                                 annotation_tocsy$assigned_peak$Metabolite),
                             score_TOCSY = annotation_tocsy$assigned_peak$score)
    # Keep only one line per metabolite (when several pairs assigned to this)
    tocsy_annotations <- unique.data.frame(tocsy_annotations)
  }

  ## CONCATENATION OF ANNOTATIONS WITH ALL EXPERIENCES
  thresholded_avg_score <- data.frame()

  sequence_names <- c("COSY", "HMBC", "HSQC", "JRES", "TOCSY")
  data_2d <- list(cosy_annotations, hmbc_annotations, hsqc_annotations,
                  jres_annotations, tocsy_annotations)
  names(data_2d) <- sequence_names
  which_sequence_na <- which(
    vapply(data_2d, function(df) is.data.frame(df) && nrow(df) > 0, logical(1))
  )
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
    avg_score <- apply(exp_combination[, -1], 1, FUN = mean_na_rm)
    avg_score_combination <- cbind.data.frame(exp_combination,
                                            averageScore = avg_score)
    ## REMOVE METABOLITES WITH MEAN SCORE < THRESHOLD
    thresholded_avg_score <- avg_score_combination[
      avg_score_combination$averageScore > score_threshold, ]
  }

  result <- list(COSY = annotation_cosy,
                HMBC = annotation_hmbc,
                HSQC = annotation_hsqc,
                JRES = annotation_jres,
                TOCSY = annotation_tocsy,
                combination = thresholded_avg_score)
  result <- result[c(sequence_names[which_sequence_na], "combination")]
  result
}
