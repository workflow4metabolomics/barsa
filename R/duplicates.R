#' Title
#'
#' @param assigned_peak_pairs
#' @param bdd_standards
#' @param ppm1_tol
#' @param ppm2_tol
#'
#' @returns
#' @export
#'
#' @examples
duplicates <- function(assigned_peak_pairs, bdd_standards,
                       ppm1_tol = 0.01, ppm2_tol = 0.01) {

  # Initialisation
  common_ppm <- data.frame()
  common_ppm_list <- data.frame()
  metabolite_add <- data.frame()
  metabolite_add_list <- data.frame()
  common_metabolites <- data.frame()
  common_metabolites_ppm_list <- data.frame()
  common_met_ppm_all_list1 <- data.frame()
  common_met_ppm_all_list <- data.frame()
  assigned_peak_pairs <- assigned_peak_pairs[,  - 3]
  metabolites_all_unicite <- data.frame()

  ## Loop over all annotated pairs to search duplicates
  for (j in seq_along(assigned_peak_pairs$ppm1)) {
    ## Loop over reference compouns in the DB
    for (i in seq_along(bdd_standards)) {
      ppm_metabolite_bdd <- bdd_standards[[i]]
      ppm1_m <- ppm_metabolite_bdd[, 1]
      ppm2_m <- ppm_metabolite_bdd[, 2]
      # Number of pairs
#      nb_peaks_metabolite <- length(ppm1_m)
      metabolite_name <- names(bdd_standards[i])

      metabolites_in_all <- (ppm1_m >= (assigned_peak_pairs[j, 1] - ppm1_tol) &
                               ppm1_m <= (assigned_peak_pairs[j, 1] +
                                            ppm1_tol) &
                               ppm2_m >= (assigned_peak_pairs[j, 2] -
                                            ppm2_tol) &
                               ppm2_m <= (assigned_peak_pairs[j, 2] +
                                            ppm2_tol))
      which_metabolites_in_all <- which(metabolites_in_all)

      if (metabolite_name != assigned_peak_pairs[j, 3] &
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
  list(common_met_ppm_all_list, metabolites_all_unicite, common_ppm_list)
}
