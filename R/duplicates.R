#' Multiple assignments
#'
#' Search for pairs of peaks corresponding to multiple reference compounds in
#' the database. Search is performed in an interval centered around peaks of
#' pairs. The interval boundaries are calculated based on the tolerance allowed
#' by the user.
#'
#' @param assigned_peak_pairs data.frame with n rows (number of assigned pairs
#' of peaks) and 4 columns (ppm1, ppm2, Metabolite, score)
#' @param bdd_standards R object containing a list of peak list of
#' reference compounds
#' @param ppm1_tol tolerance allowed on x-axis for ppm matching
#' @param ppm2_tol tolerance allowed on y-axis for ppm matching
#'
#' @return A list containing:
#'   \itemize{
#'     \item \code{common_met_ppm_all_list} - data.frame with repetition of
#'     each multiple-assigned pair with name of annotated compound, 3 columns
#'     \item \code{metabolites_all_unicite} - data.frame with one row per
#'     multiple-assigned pair and 3 columns
#'   }
#'
#' @export
#'
#' @examples
#' \dontrun{
#' duplicates_pairs <- duplicates(
#'    assigned_peak_pairs,
#'    bdd_standards = BdDReference_COSY,
#'    ppm1_tol = 0.01,
#'    ppm2_tol = 0.01
#')
#' # Access to duplicated pairs
#' common_met_ppm_all_list <- duplicates_pairs[[1]]
#' metabolites_all_unicite <- duplicates_pairs[[2]]
#' }
duplicates <- function(assigned_peak_pairs, bdd_standards,
                       ppm1_tol = 0.01, ppm2_tol = 0.01) {

  ## Argument validation
  if (!is.data.frame(assigned_peak_pairs)) {
    stop("`assigned_peak_pairs` must be a data.frame")
  }
  if (!all(c("ppm1", "ppm2", "Metabolite", "score") %in%
           colnames(assigned_peak_pairs))) {
    stop("`assigned_peak_pairs` must contain the columns: ppm1, ppm2, Metabolite, score")
  }
  if (!is.list(bdd_standards)) {
    stop("`bdd_standards` must be a list of peak lists of reference compounds")
  }
  if (!is.numeric(ppm1_tol) || length(ppm1_tol) != 1 || ppm1_tol <= 0) {
    stop("`ppm1_tol` must be a single positive numeric value")
  }
  if (!is.numeric(ppm2_tol) || length(ppm2_tol) != 1 || ppm2_tol <= 0) {
    stop("`ppm2_tol` must be a single positive numeric value")
  }

  # Initialisation
  common_ppm <- data.frame()
  common_ppm_list <- data.frame()
  metabolite_add <- data.frame()
  metabolite_add_list <- data.frame()
  common_metabolites <- data.frame()
  common_metabolites_ppm_list <- data.frame()
  common_met_ppm_all_list1 <- data.frame()
  common_met_ppm_all_list <- data.frame()
  metabolites_all_unicite <- data.frame()

  ## Loop over all annotated pairs to search duplicates
  for (j in seq_along(assigned_peak_pairs$ppm1)) {
    ## Loop over reference compouns in the DB
    for (i in seq_along(bdd_standards)) {
      ppm_metabolite_bdd <- bdd_standards[[i]]
      ppm1_m <- ppm_metabolite_bdd[, 1]
      ppm2_m <- ppm_metabolite_bdd[, 2]
      metabolite_name <- names(bdd_standards[i])

      metabolites_in_all <- (ppm1_m >= (assigned_peak_pairs[j, 1] - ppm1_tol) &
                               ppm1_m <= (assigned_peak_pairs[j, 1] +
                                            ppm1_tol) &
                               ppm2_m >= (assigned_peak_pairs[j, 2] -
                                            ppm2_tol) &
                               ppm2_m <= (assigned_peak_pairs[j, 2] +
                                            ppm2_tol))
      which_metabolites_in_all <- which(metabolites_in_all)

      if (metabolite_name != assigned_peak_pairs[j, 3] &&
            length(which_metabolites_in_all) > 0) {
        metabolites_all_unicite <- rbind(metabolites_all_unicite,
                                         assigned_peak_pairs[j, 1:4])
        common_ppm <- data.frame(ppm1 = assigned_peak_pairs[j, 1],
                                 ppm2 = assigned_peak_pairs[j, 2])
        common_ppm_list <- rbind.data.frame(common_ppm_list, common_ppm)
        common_ppm_list <- unique(common_ppm_list)
        metabolite_add <- data.frame(nom_metabolite = metabolite_name)
        metabolite_add_list <- rbind.data.frame(metabolite_add_list,
                                                metabolite_add)
        common_metabolites <- rbind(data.frame(nom_metabolite =
                                                 assigned_peak_pairs[j, 3]),
                                    metabolite_add_list)
        common_metabolites_ppm_list <- cbind.data.frame(common_ppm,
                                                        common_metabolites)
        common_met_ppm_all_list1 <- rbind(common_met_ppm_all_list1,
                                          common_metabolites_ppm_list)
        common_met_ppm_all_list1 <- unique.data.frame(common_met_ppm_all_list1)
      }
    }
    common_met_ppm_all_list <- rbind.data.frame(common_met_ppm_all_list,
                                                common_met_ppm_all_list1)
    common_met_ppm_all_list <- unique.data.frame(common_met_ppm_all_list)

    #initialisation des data.frame
    common_ppm <- data.frame()
    metabolite_add <- data.frame()
    metabolite_add_list <- data.frame()
    common_metabolites <- data.frame()
    common_metabolites_ppm_list <- data.frame()
    common_met_ppm_all_list1 <- data.frame()
  }

  ## Ouputs
  list(common_met_ppm_all_list, metabolites_all_unicite)
}
