#' Multiple assignments
#'
#' Search for pairs of peaks corresponding to multiple reference compounds in
#' the database. Search is performed in an interval centered around peaks of
#' pairs. The interval boundaries are calculated based on the tolerance allowed
#' by the user.
#'
#' @param assigned_peak_pairs data.frame with n rows (number of assigned pairs
#' of peaks) and 4 columns (ppm1, ppm2, Metabolite, score)
#' @param database_standards R object containing a list of peak list of
#' reference compounds
#' @param ppm1_tol tolerance allowed on x-axis for ppm matching
#' @param ppm2_tol tolerance allowed on y-axis for ppm matching
#'
#' @return A list containing:
#'   \itemize{
#'     \item \code{common_peaks} - data.frame with repetition of
#'     each multiple-assigned pair with name of annotated compound, 3 columns
#'     \item \code{metabolites_all} - data.frame with one row per
#'     multiple-assigned pair and 3 columns
#'   }
#'
#' @export
#'
#' @examples
#' \dontrun{
#' duplicate_pairs <- duplicates(
#'    assigned_peak_pairs,
#'    database_standards = BdDReference_COSY,
#'    ppm1_tol = 0.01,
#'    ppm2_tol = 0.01
#' )
#' # Access to duplicated pairs
#' common_peaks_list <- duplicate_pairs$common_peaks
#' metabolites_all <- duplicate_pairs$metabolites_all
#' }
duplicates <- function(assigned_peak_pairs, database_standards,
                       ppm1_tol = 0.01, ppm2_tol = 0.01) {

  ## Argument validation
  if (!is.data.frame(assigned_peak_pairs)) {
    stop("`assigned_peak_pairs` must be a data.frame")
  }
  if (!all(c("ppm1", "ppm2", "Metabolite", "score") %in%
           colnames(assigned_peak_pairs))) {
    stop("`assigned_peak_pairs` must contain the columns: ppm1, ppm2, Metabolite, score")
  }
  if (!is.list(database_standards)) {
    stop("`database_standards` must be a list of peak lists of reference compounds")
  }
  if (!is.numeric(ppm1_tol) || length(ppm1_tol) != 1 || ppm1_tol <= 0) {
    stop("`ppm1_tol` must be a single positive numeric value")
  }
  if (!is.numeric(ppm2_tol) || length(ppm2_tol) != 1 || ppm2_tol <= 0) {
    stop("`ppm2_tol` must be a single positive numeric value")
  }

  # Initialisation: pre-allocated lists to avoid growing data.frames with rbind
  n_pairs <- nrow(assigned_peak_pairs)
  n_met <- length(database_standards)
  common_list <- vector("list", n_pairs)
  metabolites_list <- vector("list", n_pairs)

  ## Loop over all annotated pairs to search duplicates
  for (j in seq_len(n_pairs)) {
    pair_ppm1 <- assigned_peak_pairs[j, 1]
    pair_ppm2 <- assigned_peak_pairs[j, 2]
    assigned_metabolite <- assigned_peak_pairs[j, 3]

    ## Loop over reference compounds in the DB
    competing <- character(0)
    for (i in seq_len(n_met)) {
      ppm_database <- database_standards[[i]]
      ppm1_m <- ppm_database[, 1]
      ppm2_m <- ppm_database[, 2]
      metabolite_name <- names(database_standards[i])

      metabolites_in_all <- (ppm1_m >= (pair_ppm1 - ppm1_tol) &
        ppm1_m <= (pair_ppm1 + ppm1_tol) &
        ppm2_m >= (pair_ppm2 - ppm2_tol) &
        ppm2_m <= (pair_ppm2 + ppm2_tol))

      if (metabolite_name != assigned_metabolite &&
            any(metabolites_in_all)) {
        competing <- c(competing, metabolite_name)
      }
    }

    ## Only keep pairs assigned to several compounds
    if (length(competing) > 0) {
      metabolites_list[[j]] <- assigned_peak_pairs[
        rep(j, length(competing)), 1:4, drop = FALSE
      ]
      common_list[[j]] <- data.frame(
        ppm1 = pair_ppm1,
        ppm2 = pair_ppm2,
        metabolite_name = c(assigned_metabolite, competing)
      )
    }
  }

  common_peaks_list <- unique.data.frame(do.call(rbind, common_list))
  metabolites_all <- do.call(rbind, metabolites_list)

  ## Handle the case where nothing matched
  if (is.null(common_peaks_list)) {
    common_peaks_list <- data.frame(
      ppm1 = numeric(),
      ppm2 = numeric(),
      metabolite_name = character()
    )
  }
  if (is.null(metabolites_all)) {
    metabolites_all <- assigned_peak_pairs[0, 1:4, drop = FALSE]
  }

  ## Ouputs
  list(common_peaks = common_peaks_list, metabolites_all = metabolites_all)
}
