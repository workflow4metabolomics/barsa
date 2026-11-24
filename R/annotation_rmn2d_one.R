#' 2D NMR single annotation
#'
#' Annotation of 2D NMR spectrum from complex biological matrix, based on
#' database of reference compounds. For a single NMR experience.
#' This function is included in the annotation_rmn2d_all.R function.
#'
#' @param matrice_complexe data.frame with pairs of ppm to annotate
#' @param bdd_standards R object containing a list of peak list of
#' reference compounds
#' @param nom_sequence 2D NMR to use for annotation "JRES", "COSY", "TOCSY",
#' "HMBC", "HSQC"
#' @param ppm1_tol tolerance allowed on x-axis for ppm matching
#' @param ppm2_tol tolerance allowed on y-axis for ppm matching
#' @param seuil_score threshold on score
#' @param unicite boolean for removal of ppm assigned to several metabolites
#'
#' @return A list containing:
#'   \itemize{
#'     \item \code{assigned_peak} - data frame with rows = assigned pairs of
#'     peaks and 4 columns (\code{ppm1}, \code{ppm2}, \code{Metabolite},
#'     \code{score}), or 5 columns when \code{unicite != "NO"}
#'     (adding \code{annotated_pairs_count})
#'     \item \code{common_assigned_peak} - data frame with rows = pairs of
#'     peaks assigned to multiple compounds
#'     \item \code{graph_annotations} - ggplot object containing annotated 2D NMR spectrum
#'   }
#'
#' @export
#'
#' @examples
#' \dontrun{
#' annotation_cosy <- annotation_rmn2d_one(
#'    matrice_complexe = matrice_cosy,
#'    bdd_standards = BdDReference_COSY,
#'    nom_sequence = "COSY",
#'    ppm1_tol = 0.01,
#'    ppm2_tol = 0.01,
#'    seuil_score = 0,
#'    unicite = "NO"
#')
#' # Access to results
#' assigned_peak_pairs
#' }
annotation_rmn2d_one <- function(matrice_complexe, bdd_standards, nom_sequence,
                              ppm1_tol = 0.01, ppm2_tol = 0.01,
                              seuil_score = 0, unicite = "NO") {

  ## Input validation
  if (!is.data.frame(matrice_complexe)) {
    stop("'matrice_complexe' must be a data.frame", call. = FALSE)
  }
  if (!inherits(bdd_standards, "list")) {
    stop("'bdd_standards' must be a list", call. = FALSE)
  }
  if (!unicite %in% c("NO", "YES")) {
    stop("'unicite' must be 'NO' or 'YES'", call. = FALSE)
  }

  ## ANNOTATION OF LIST OF PEAK PAIRS FROM DB
  assigned_peak_pairs <- annotation(matrice_complexe,
                                    bdd_standards,
                                    nom_sequence,
                                    ppm1_tol,
                                    ppm2_tol)

  ## SEARCH OF PAIR DUPLICATES
  duplicates_pairs <- duplicates(assigned_peak_pairs,
                                 bdd_standards,
                                 ppm1_tol, ppm2_tol)
  common_met_ppm_all_list <- duplicates_pairs[[1]]
  metabolites_all_unicite <- duplicates_pairs[[2]]

  if (nrow(metabolites_all_unicite) == 0) {
    common_ppm_list <- data.frame(ppm1 = numeric(), ppm2 = numeric())
  } else {
    common_ppm_list <- metabolites_all_unicite[, 1:2]
  }

  liste_totale_2d_unicite <- assigned_peak_pairs[, 1:4]
  unicity_all <- liste_totale_2d_unicite
  if (nrow(liste_totale_2d_unicite) != 0 && nrow(metabolites_all_unicite) != 0)
    unicity_all <- unicity_all[!(liste_totale_2d_unicite[, 1] %in%
                                   metabolites_all_unicite[, 1] &
                                   liste_totale_2d_unicite[, 2] %in%
                                     metabolites_all_unicite[, 2]), ]

  ## Count, for each annotated pair, how many pairs are assigned to the same
  ## metabolite (vectorized replacement of the previous for loop + rbind).
  ## Row order is preserved: one count per row of unicity_all, in order.
  unicity_nb_pairs_cor <- data.frame(
    annotated_pairs_count = vapply(seq_len(nrow(unicity_all)), function(g) {
      length(which(unicity_all$Metabolite == unicity_all$Metabolite[g]))
    }, integer(1))
  )
  if (nrow(unicity_all) == 0) {
    unicity_all <- data.frame(
      ppm1 = numeric(),
      ppm2 = numeric(),
      Metabolite = character(),
      annotated_pairs_count = numeric(),
      score = numeric()
    )
  } else {
    unicity_all <- data.frame(unicity_all, unicity_nb_pairs_cor)
  }

  ## Data creation with pairs and compound's's names assigned to several
  ## compounds
  common_pairs_metabolites <- data.frame()
  common_metabolites <- data.frame()
  if (nrow(common_ppm_list) != 0) {
    for (o in seq_along(common_ppm_list[, 1])) {
      tf6 <- (common_met_ppm_all_list$ppm1 == common_ppm_list[o, 1] &
                common_met_ppm_all_list$ppm2 == common_ppm_list[o, 2])
      w6 <- which(tf6)
      w6

      for (s in seq_along(w6)) {
        metabolite_add <- data.frame(nom_metabolite =
                                       common_met_ppm_all_list[w6[s], 3])
        common_metabolites <- paste(common_metabolites,
                                    metabolite_add[1, ], sep = " ")
      }
      liste_metabo_ppm <- cbind.data.frame(ppm1 = common_ppm_list[o, 1],
                                           ppm2 = common_ppm_list[o, 2],
                                           common_metabolites)
      common_pairs_metabolites <- rbind.data.frame(common_pairs_metabolites,
                                                   liste_metabo_ppm)
      common_metabolites <- data.frame()
    }
  }

  # Final data to return
  if (unicite == "NO") {
    data_to_use <- assigned_peak_pairs
  } else {
    data_to_use <- unicity_all
  }
  ## Deletion of compounds with score lower than threshold
  data_to_use <- data_to_use[data_to_use$score >= seuil_score, ]


  # Graphical_display
  graph_annotations <- annotation_graph(raw_data = matrice_complexe,
                                        annotated_data = data_to_use,
                                        nom_sequence)

  ## OUTPUTS
  # List containing results
  # Pairs of x- and y-axis pmm / metabolite / score
  # Data frame with pairs of ppms assigned to several metabolites
  list(assigned_peak = data_to_use,
       common_assigned_peak = common_pairs_metabolites,
       graph_annotations = graph_annotations)
}
