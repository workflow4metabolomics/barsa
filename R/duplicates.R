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

  ## Flatten the reference DB once: for each reference compound, keep its
  ## peaks together (in list order) with the compound name. Each assigned
  ## pair is then compared against the whole flattened table with a single
  ## vectorised comparison, and the per-compound matches are aggregated with
  ## a grouped `any()`, so no per-row `rbind` is needed.
  bdd_names <- names(bdd_standards)
  bdd_flat <- do.call(rbind, lapply(seq_along(bdd_standards), function(i) {
    metabolite_bdd <- bdd_standards[[i]]
    data.frame(ppm.dim1 = metabolite_bdd[, 1],
               ppm.dim2 = metabolite_bdd[, 2],
               metabolite_index = rep(i, nrow(metabolite_bdd)),
               stringsAsFactors = FALSE)
  }))

  n_pairs <- nrow(assigned_peak_pairs)
  ## one block of rows (ppm1, ppm2, nom_metabolite) per assigned pair, and
  ## one source row per hit for `metabolites_all_unicite`
  common_met_ppm_blocks <- vector("list", n_pairs)
  hit_pairs <- vector("list", n_pairs)

  ## Loop over all annotated pairs to search duplicates
  for (j in seq_len(n_pairs)) {
    ppm1_j <- assigned_peak_pairs[j, 1]
    ppm2_j <- assigned_peak_pairs[j, 2]

    metabolites_in_all <- (bdd_flat$ppm.dim1 >= (ppm1_j - ppm1_tol) &
                             bdd_flat$ppm.dim1 <= (ppm1_j + ppm1_tol) &
                             bdd_flat$ppm.dim2 >= (ppm2_j - ppm2_tol) &
                             bdd_flat$ppm.dim2 <= (ppm2_j + ppm2_tol))
    is_hit <- tapply(metabolites_in_all, bdd_flat$metabolite_index, any)
    hit_names <- bdd_names[as.integer(names(is_hit))[is_hit]]
    ## self exclusion of the assigned compound (same semantics as before)
    hit_names <- hit_names[hit_names != assigned_peak_pairs[j, 3]]

    if (length(hit_names) > 0) {
      common_met_ppm_blocks[[j]] <- data.frame(
        ppm1 = rep(ppm1_j, length(hit_names) + 1),
        ppm2 = rep(ppm2_j, length(hit_names) + 1),
        nom_metabolite = c(as.character(assigned_peak_pairs[j, 3]),
                           hit_names))
      hit_pairs[[j]] <- rep(j, length(hit_names))
    }
  }

  ## Build each output data frame with a single rbind/constructor call.
  kept_blocks <- common_met_ppm_blocks[!vapply(common_met_ppm_blocks,
                                               is.null, logical(1))]
  kept_hits <- unlist(hit_pairs)

  if (length(kept_blocks) == 0) {
    common_met_ppm_all_list <- data.frame()
  } else {
    common_met_ppm_all_list <- do.call(rbind, kept_blocks)
    ## when the assigned-metabolite column is a factor, reproduce the factor
    ## column the original rbind chain produced: the pair's factor levels
    ## first, then the new compound names in order of appearance
    assigned_metabolite <- assigned_peak_pairs[, 3]
    if (is.factor(assigned_metabolite)) {
      new_levels <- setdiff(as.character(unique(
        common_met_ppm_all_list$nom_metabolite)),
        as.character(levels(assigned_metabolite)))
      common_met_ppm_all_list$nom_metabolite <- factor(
        common_met_ppm_all_list$nom_metabolite,
        levels = c(as.character(levels(assigned_metabolite)), new_levels))
    }
    common_met_ppm_all_list <- unique.data.frame(common_met_ppm_all_list)
    rownames(common_met_ppm_all_list) <- NULL
  }

  if (length(kept_hits) == 0) {
    metabolites_all_unicite <- data.frame()
  } else {
    metabolites_all_unicite <- do.call(rbind,
                                        lapply(kept_hits, function(j) {
                                          assigned_peak_pairs[j, 1:4]
                                        }))
  }

  ## Ouputs
  list(common_met_ppm_all_list, metabolites_all_unicite)
}
