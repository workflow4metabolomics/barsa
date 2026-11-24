#' Peak pairs comparison
#'
#' Comparison of peak pairs from one 2D NMR spectrum and peak pairs from
#' reference compounds included in a database. Search is performed in an interval
#' centered around peaks of pairs. The interval boundaries are calculated based
#' on the tolerance allowed by the user.
#' This function is included in the annotation_rmn2d_one.R function.
#'
#' @param matrice_complexe data.frame with pairs of ppm to annotate; must
#' contain the required columns `F2.ppm` (x-axis) and `F1.ppm` (y-axis)
#' @param bdd_standards R object containing a list of peak list of
#' reference compounds
#' @param nom_sequence character string to indicate which 2D NMR experience to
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
#'    matrice_cosy,
#'    bdd_standards = BdDReference_COSY,
#'    nom_sequence = "COSY",
#'    ppm1_tol = 0.01,
#'    ppm2_tol = 0.01
#')
#'
#' # Access annotated pairs of peaks
#' assigned_peak_pairs
#' }
annotation <- function(matrice_complexe, bdd_standards, nom_sequence,
                       ppm1_tol = 0.01, ppm2_tol = 0.01) {

  ## Input checks
  if (!"F2.ppm" %in% colnames(matrice_complexe)) {
    stop("Column 'F2.ppm' is missing from matrice_complexe", call. = FALSE)
  }
  if (!"F1.ppm" %in% colnames(matrice_complexe)) {
    stop("Column 'F1.ppm' is missing from matrice_complexe", call. = FALSE)
  }
  if (!inherits(bdd_standards, "list")) {
    stop("'bdd_standards' must be a list", call. = FALSE)
  }
  if (is.null(names(bdd_standards))) {
    stop("'bdd_standards' must be a named list", call. = FALSE)
  }

  ## Initialization
  assigned_peak_pairs_list <- list()

  ## Loop over metabolites in the reference DB
  for (i in seq_along(bdd_standards)) {
    ## Informations on current metabolite
    current_metabolite <- bdd_standards[[i]]
    ppm1_m <- current_metabolite[, 1]
    ppm2_m <- current_metabolite[, 2]
    nb_peaks_metabolite <- length(ppm1_m)
    metabolite_name <- names(bdd_standards[i])

    ## Matched reference pairs for this metabolite
    annotated_ppm <- list()

    ## Loop over pairs of ppm for the matrix to annotate
    for (p in seq_len(nrow(matrice_complexe))) {
      ppm_annotation_f1 <- as.numeric(matrice_complexe[["F1.ppm"]][p])
      ppm_annotation_f2 <- as.numeric(matrice_complexe[["F2.ppm"]][p])

      ## Skip rows with no ppm on the F1 (dimension 2) axis
      if (is.na(ppm_annotation_f1)) {
        next
      }

      ## Matching between pair of complex matrix and
      ## pairs of reference compound allowing left and right tolerances
      metabolite_in <- (ppm1_m >= (ppm_annotation_f2 - ppm1_tol) &
                          ppm1_m <= (ppm_annotation_f2 + ppm1_tol) &
                          ppm2_m >= (ppm_annotation_f1 - ppm2_tol) &
                          ppm2_m <= (ppm_annotation_f1 + ppm2_tol))
      which_metabolite_in <- which(metabolite_in)
      ## At least one annotated pair
      for (a in seq_along(which_metabolite_in)) {
        annotated_ppm[[length(annotated_ppm) + 1]] <- c(
          ppm1 = ppm1_m[which_metabolite_in[a]],
          ppm2 = ppm2_m[which_metabolite_in[a]]
        )
      }
    }

    ## At least one annotated pair
    if (length(annotated_ppm) >= 1) {
      ## Build the matched reference pairs with a single data.frame() call
      annotated_ppm_ref <- data.frame(
        ppm1 = vapply(annotated_ppm, `[[`, numeric(1), "ppm1"),
        ppm2 = vapply(annotated_ppm, `[[`, numeric(1), "ppm2")
      )

      ## Number of annotated pairs
      n_matched <- nrow(annotated_ppm_ref)

      ## Duplicates: pairs assigned to several metabolites
      if (sum(duplicated(annotated_ppm_ref)) > 0) {
        n_matched <- nrow(annotated_ppm_ref) -
          sum(duplicated(annotated_ppm_ref))
        annotated_ppm_ref <- annotated_ppm_ref[!duplicated(annotated_ppm_ref), ]
      }

      ## Probability score = # of assigned pairs / # of expected pairs
      presence_score <- round(n_matched / nb_peaks_metabolite, 4)

      ## Concatenation of annotated pairs
      assigned_peak_pairs_list[[length(assigned_peak_pairs_list) + 1]] <- cbind(
        annotated_ppm_ref,
        data.frame(Metabolite = metabolite_name, score = presence_score)
      )
    }
  }

  ## TEST OF EXISTENCE OF assigned_peak_pairs: is there one annotated pair?
  if (length(assigned_peak_pairs_list) == 0) {
    return(data.frame(
      ppm1 = numeric(),
      ppm2 = numeric(),
      Metabolite = character(),
      score = numeric()
    ))
  }

  assigned_peak_pairs <- do.call(rbind, assigned_peak_pairs_list)
  assigned_peak_pairs[, 1:2] <- round(assigned_peak_pairs[, 1:2], 4)

  ## Outputs
  assigned_peak_pairs
}
