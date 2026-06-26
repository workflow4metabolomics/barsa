#' Peak pairs comparison
#'
#' Comparison of peak pairs from one 2D NMR spectrum and peak pairs from
#' reference compounds included in a database. Search is performed in an interval
#' centered around peaks of pairs. The interval boundaries are calculated based
#' on the tolerance allowed by the user.
#' This function is included in the annotation_rmn2d_one.R function.
#'
#' @param matrice_complexe data.frame with pairs of ppm to annotate
#' @param bdd_standards R object containing a list of peak list of
#' reference compounds
#' @param nom_sequence character string to indicate which 2D NMR experience to
#' use for annotation. Value is in "JRES", "COSY", "TOCSY", "HMBC", "HSQC"
#' @param ppm1_tol tolerance allowed on x-axis for ppm matching
#' @param ppm2_tol tolerance allowed on y-axis for ppm matching
#'
#' @returns data.frame with n rows (number of assigned pairs of peaks) and
#' 5 columns (ppm1, ppm2, theoricalLength, Metabolite, score)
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

  # Initialization
  annotations <- data.frame()
  assigned_peak_pairs <- data.frame()

  ## Loop over metabolites in the reference DB
  for (i in seq_along(bdd_standards)) {
    ## Informations on current metabolite
    current_metabolite <- bdd_standards[[i]]
    ppm1_m <- current_metabolite[, 1]
    ppm2_m <- current_metabolite[, 2]
    nb_peaks_metabolite <- length(ppm1_m)
    metabolite_name <- names(bdd_standards[i])

    ## Initialisation
    presence_score <- 0
    annotated_ppm_ref <- data.frame()
    annotated_ppm_list <- data.frame()
    annotated_peak_length <- 0

    ## Loop over pairs of ppm for the matrix to annotate
    for (p in seq_along(matrice_complexe[, 1])) {
      ppm_annotation_f1 <- as.numeric(matrice_complexe[p, 3])
      ppm_annotation_f2 <- as.numeric(matrice_complexe[p, 2])
      e <- simpleMessage("end of file")
      tryCatch({
        if (!is.na(ppm_annotation_f1)) {
          annotations <- unique.data.frame(
                                           rbind(annotations,
                                                 matrice_complexe[p, ]))
        }

        # Matching between pair of complex matrix and
        # pairs of reference compound allowing left and right tolerances
        metabolite_in <- (ppm1_m >= (ppm_annotation_f2 - ppm1_tol) &
                            ppm1_m <= (ppm_annotation_f2 + ppm1_tol) &
                            ppm2_m >= (ppm_annotation_f1 - ppm2_tol) &
                            ppm2_m <= (ppm_annotation_f1 + ppm2_tol))
        which_metabolite_in <- which(metabolite_in)
        # At least one annotated pair
        if (length(which_metabolite_in) > 0) {
          for (a in seq_along(which_metabolite_in)) {
            annotated_ppm_list <- data.frame(ppm1 =
                                               ppm1_m[which_metabolite_in[a]],
                                             ppm2 =
                                               ppm2_m[which_metabolite_in[a]],
                                             theoricalLength =
                                               nb_peaks_metabolite)
            annotated_ppm_ref <- rbind(annotated_ppm_ref, annotated_ppm_list)
          }
        }
      }#, error = function(e) {
#        cat("End of file \n")
#      }
)
    }

    # At least one annotated pair
    if (nrow(annotated_ppm_ref) >= 1) {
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
      assigned_peak_pairs <- rbind(assigned_peak_pairs,
                                   cbind(annotated_ppm_ref,
                                         data.frame(Metabolite = metabolite_name,
                                                    score = presence_score)))
    }
  }
  ## TEST OF EXISTENCE OF ssigned_peak_pairs: is there one annotated pair?
  if (nrow(assigned_peak_pairs) == 0) {
    return(data.frame(
      ppm1 = numeric(),
      ppm2 = numeric(),
      theoricalLength = numeric(),
      Metabolite = character(),
      score = numeric()
    ))
  }

  assigned_peak_pairs[, 1:2] <- round(assigned_peak_pairs[, 1:2], 4)

  ## Ouputs
  assigned_peak_pairs
}
