#' Peak pairs comparison
#'
#' Comparison of peak pairs from one 2D NMR spectrum and peak pairs from
#' reference compounds included in a database. Search is performed in an interval
#' centered around peaks of pairs. The interval boundaries are calculated based
#' on the tolerance allowed by the user.
#' This function is included in the annotation_rmn2d_one.R function.
#'
#' @param data_matrix data.frame with pairs of ppm to annotate
#' @param database_standards R object containing a list of peak list of
#' reference compounds
#' @param sequence_name character string to indicate which 2D NMR experience to
#' use for annotation. Value is in "JRES", "COSY", "TOCSY", "HMBC", "HSQC"
#' @param ppm1_tol tolerance allowed on x-axis for ppm matching
#' @param ppm2_tol tolerance allowed on y-axis for ppm matching
#'
#' @returns data.frame with n rows (number of assigned pairs of peaks) and
#' 4 columns (ppm1, ppm2, Metabolite, score)
#'
#' @export
#'
#' @examples
#' \dontrun{
#' assigned_peak_pairs <- annotation(
#'    data_cosy,
#'    database_standards = BdDReference_COSY,
#'    sequence_name = "COSY",
#'    ppm1_tol = 0.01,
#'    ppm2_tol = 0.01
#')
#'
#' # Access annotated pairs of peaks
#' assigned_peak_pairs
#' }
annotation <- function(data_matrix, database_standards, sequence_name,
                       ppm1_tol = 0.01, ppm2_tol = 0.01) {

  ## Argument validation
  if (!is.data.frame(data_matrix)) {
    stop("`data_matrix` must be a data.frame")
  }
  if (ncol(data_matrix) < 3) {
    stop("`data_matrix` must have at least 3 columns (Peak, F2.ppm, F1.ppm)")
  }
  if (!is.list(database_standards)) {
    stop("`database_standards` must be a list of peak lists of reference compounds")
  }
  if (!is.character(sequence_name) || length(sequence_name) != 1) {
    stop("`sequence_name` must be a single character string, e.g. \"COSY\"")
  }
  if (!(sequence_name %in% c("JRES", "COSY", "TOCSY", "HMBC", "HSQC"))) {
    stop("`sequence_name` must be one of \"JRES\", \"COSY\", \"TOCSY\", \"HMBC\", \"HSQC\"")
  }
  sequence_name <- match.arg(sequence_name, c("JRES", "COSY", "TOCSY", "HMBC", "HSQC"))
  if (!is.numeric(ppm1_tol) || length(ppm1_tol) != 1 || ppm1_tol <= 0) {
    stop("`ppm1_tol` must be a single positive numeric value")
  }
  if (!is.numeric(ppm2_tol) || length(ppm2_tol) != 1 || ppm2_tol <= 0) {
    stop("`ppm2_tol` must be a single positive numeric value")
  }

  # Initialization
  assigned_peak_list <- vector("list", length(database_standards))
  seq_p <- seq_len(nrow(data_matrix))

  ## Loop over metabolites in the reference DB
  for (i in seq_along(database_standards)) {
    ## Informations on current metabolite
    current_metabolite <- database_standards[[i]]
    ppm1_m <- current_metabolite[, 1]
    ppm2_m <- current_metabolite[, 2]
    nb_peaks_metabolite <- length(ppm1_m)
    metabolite_name <- names(database_standards[i])

    ## Loop over pairs of ppm for the matrix to annotate.
    ## Results are collected in a pre-allocated list to avoid growing a data.frame
    ## with rbind on every match.
    annotated_ppm_list <- vector("list", length(seq_p))
    for (p in seq_p) {
      ppm_annotation_f1 <- as.numeric(data_matrix[p, 3])
      ppm_annotation_f2 <- as.numeric(data_matrix[p, 2])
      tryCatch({
        matched <- (ppm1_m >= (ppm_annotation_f2 - ppm1_tol) &
          ppm1_m <= (ppm_annotation_f2 + ppm1_tol) &
          ppm2_m >= (ppm_annotation_f1 - ppm2_tol) &
          ppm2_m <= (ppm_annotation_f1 + ppm2_tol))
        if (any(matched)) {
          annotated_ppm_list[[p]] <- data.frame(
            ppm1 = ppm1_m[matched],
            ppm2 = ppm2_m[matched]
          )
        }
      }, error = function(e) {
        message("Error processing peak pair for metabolite \"",
                metabolite_name, "\":\n", conditionMessage(e))
        ## do not abort the whole annotation on a single bad row
      })
    }

    annotated_ppm_ref <- do.call(rbind, annotated_ppm_list)

    # At least one annotated pair
    if (!is.null(annotated_ppm_ref)) {
      ## Number of annotated pairs
      annotated_peak_length <- nrow(annotated_ppm_ref)

      ## Duplicates: pairs assigned to several metabolites
      if (sum(duplicated(annotated_ppm_ref)) > 0) {
        annotated_peak_length <- nrow(annotated_ppm_ref) -
          sum(duplicated(annotated_ppm_ref))
        annotated_ppm_ref <- annotated_ppm_ref[-duplicated(annotated_ppm_ref), ]
      }

      ## Probability score = # of assigned pairs / # of expected pairs
      presence_score <- round(annotated_peak_length / nb_peaks_metabolite, 4)

      ## Concatenation of annotated pairs
      assigned_peak_list[[i]] <- cbind(annotated_ppm_ref,
                                       data.frame(Metabolite = metabolite_name,
                                                  score = presence_score))
    }
  }

  assigned_peak_pairs <- do.call(rbind, assigned_peak_list)

  ## TEST OF EXISTENCE OF ssigned_peak_pairs: is there one annotated pair?
  if (is.null(assigned_peak_pairs) || nrow(assigned_peak_pairs) == 0) {
    return(data.frame(
      ppm1 = numeric(),
      ppm2 = numeric(),
      Metabolite = character(),
      score = numeric()
    ))
  }

  assigned_peak_pairs[, 1:2] <- round(assigned_peak_pairs[, 1:2], 4)

  ## Ouputs
  assigned_peak_pairs
}
