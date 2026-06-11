#' Annotation of 2D NMR spectrum from complex biological matrix
#' based on DB of reference compounds
#'
#' @param matrice_complexe data.frame with pairs of ppm to annotate
#' @param bdd_standards R object containing a list of peak list of
#' reference compounds
#' @param nom_sequence 2D NMR to use for annotation "JRES", "COSY", "TOCSY",
#' "HMBC", "HSQC"
#' @param ppm1_tol tolerance allowed on x-axis for ppm matching
#' @param ppm2_tol tolerance allowed on y-axis for ppm matching
#' @param seuil threshold on score
#' @param unicite boolean for removal of ppm assigned to several metabolites
#'
#' @returns list with Annotated ppm and Duplicates
#' @export
#'
#' @examples
annotation_rmn_2d <- function(matrice_complexe, bdd_standards, nom_sequence,
                              ppm1_tol = 0.01, ppm2_tol = 0.01,
                              seuil = 0, unicite = "NO") {

  ## Initialization
  annotations <- data.frame()
  assigned_peak_pairs <- data.frame()
  seuil_score <- seuil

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
    metabolites <- data.frame()
    metabolites_list <- data.frame()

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
      }, error = function(e) {
        cat("End of file \n")
      })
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
      presence_score <- round(annotated_peak_length / nb_peaks_metabolite, 4)
    }

    ## Conservation metabolites dont score > seuil
    if (presence_score > seuil_score) {
      metabolites <- data.frame(Metabolite = metabolite_name,
                                score = presence_score)
      metabolites_list <- cbind.data.frame(annotated_ppm_ref, metabolites)
      assigned_peak_pairs <- rbind.data.frame(assigned_peak_pairs,
                                              metabolites_list)
    }
  }
  assigned_peak_pairs[, 1:2] <- round(assigned_peak_pairs[, 1:2], 4)

  # Initialisation
  common_ppm <- data.frame()
  common_ppm_list <- data.frame()
  metabolite_add <- data.frame()
  metabolite_add_list <- data.frame()
  common_metabolites <- data.frame()
  common_metabolites_ppm_list <- data.frame()
  common_met_ppm_all_list1 <- data.frame()
  common_met_ppm_all_list <- data.frame()
  liste_totale_2d_unicite <- assigned_peak_pairs[, 1:4]
  assigned_peak_pairs <- assigned_peak_pairs[,  - 3]
  metabolites_all_unicite <- data.frame()

  ## Loop over all annotated pairs to search duplicates
  for (j in seq_along(assigned_peak_pairs$ppm1)) {
    ## Loop over reference compouns in the DB
    for (i in 1:nb_metabolites_bdd) {
      ppm_metabolite_bdd <- bdd_standards[[i]]
      ppm1_m <- ppm_metabolite_bdd[, 1]
      ppm2_m <- ppm_metabolite_bdd[, 2]
      # Number of pairs
      nb_peaks_metabolite <- length(ppm1_m)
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
                                         liste_totale_2d_unicite[j, ])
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

  unicity_all <- liste_totale_2d_unicite
  if (nrow(liste_totale_2d_unicite) != 0 & nrow(metabolites_all_unicite) != 0)
    unicity_all <- unicity_all[!(liste_totale_2d_unicite[, 1] %in%
                                   metabolites_all_unicite[, 1] &
                                   liste_totale_2d_unicite[, 2] %in%
                                     metabolites_all_unicite[, 2]), ]

  unicity_nb_pairs_cor <- data.frame()
  for (g in seq_along(unicity_all[[1]])) {
    metabolite_unicity <- (unicity_all$Metabolite == unicity_all$Metabolite[g])
    which_metabolite_unicity <- which(metabolite_unicity)
    nb_occurence <- length(which_metabolite_unicity)
    unicity_nb_pairs_cor <- rbind.data.frame(unicity_nb_pairs_cor, nb_occurence)
  }
  names(unicity_nb_pairs_cor) <- "annotated_pairs_count"
  unicity_all <- data.frame(unicity_all, unicity_nb_pairs_cor)

  unicity_all <- data.frame(unicity_all, score_unicite = unicity_all[, 5] /
                              unicity_all[, 3])

  unicity_all <- unicity_all[unicity_all$score_unicite > seuil_score, ]

  liste_totale_metabo <- data.frame()
  if (nrow(common_ppm_list) != 0) {
    for (o in seq_along(common_ppm_list[, 1])) {
      tf6 <- (common_met_ppm_all_list$ppm1 == common_ppm_list[o, 1] &
                common_met_ppm_all_list$ppm2 == common_ppm_list[o, 2])
      w6 <- which(tf6)

      for (s in seq_along(w6)) {
        metabolite_add <- data.frame(nom_metabolite =
                                       common_met_ppm_all_list[w6[s], 3])
        common_metabolites <- paste(common_metabolites,
                                    metabolite_add[1, ], sep = " ")
      }
      liste_metabo_ppm <- cbind.data.frame(ppm1 = common_ppm_list[o, 1],
                                           ppm2 = common_ppm_list[o, 2],
                                           common_metabolites)
      liste_totale_metabo <- rbind.data.frame(liste_totale_metabo,
                                              liste_metabo_ppm)
      common_metabolites <- data.frame()
    }
  }

  # Representation graphique
  if (nom_sequence == "HSQC" | nom_sequence == "HMBC") {
    atome <- "13C"
    indice_positif <- 1
    indice_negatif <- -10
  }else {
    atome <- "1H"
    indice_positif <- 0.5
    indice_negatif <- -0.5
  }

  matrice_complexe <- annotations
  ppm1 <- as.numeric(matrice_complexe[, 2])
  ppm2 <- as.numeric(matrice_complexe[, 3])

  if (unicite == "NO") {
    data_to_use <- assigned_peak_pairs
    d1_ppm <- assigned_peak_pairs$ppm1
    d2_ppm <- assigned_peak_pairs$ppm2
  } else {
    data_to_use <- unicity_all
    d1_ppm <- data_to_use$ppm1
    d2_ppm <- data_to_use$ppm2
  }

  if (nrow(data_to_use) > 0) {
    ## Taches de correlations
    # Matrice biologique + Annotations
    max_x <- max(round(max(as.numeric(matrice_complexe[, 2]))) + 0.5,
                 round(max(as.numeric(matrice_complexe[, 2]))))
    max_y <- max(round(max(as.numeric(matrice_complexe[, 3]))) + indice_positif,
                 round(max(as.numeric(matrice_complexe[, 3]))))
    prob_score <- as.factor(round(data_to_use[, 4], 2))
    lgr <- length(unique(prob_score))
    sp <- ggplot(matrice_complexe, aes(x = ppm1, y = ppm2))
    sp <- sp + geom_point(size = 2) +
      scale_x_reverse(breaks = seq(max_x, 0,  -0.5)) +
      scale_y_reverse(breaks = seq(max_y, 0, indice_negatif)) +
      xlab("1H chemical shift (ppm)") +
      ylab(paste(atome, " chemical shift (ppm)")) +
      ggtitle(nom_sequence) +
      geom_text(data = data_to_use,
                aes(d1_ppm, d2_ppm,
                    label = str_to_lower(substr(data_to_use[, 3],
                                                1, 3)), col = prob_score),
                size = 6, hjust = 0, nudge_x = 0.02, vjust = 0, nudge_y = 0.2) +
      scale_colour_manual(values = viridis(lgr))
    print(sp)
  }

  # List containing results
  # Pairs of x- and y-axis pmm / metabolite / score
  # Data frame with pairs of ppms assigned to several metabolites
  if (unicite == "NO") {
    list(liste_resultat = assigned_peak_pairs,
         listing_ppm_commun = liste_totale_metabo)
  } else {
    list(liste_resultat_unicite = unicity_all,
         listing_ppm_commun_affichage = liste_totale_metabo)
  }
}
