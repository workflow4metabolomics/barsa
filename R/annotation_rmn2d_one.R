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

  ## Number of pairs ppm to annotate
  peak_list_length <- length(matrice_complexe[, 1])

  ## Number of reference compounds included in the DB
  nb_metabolites_bdd <- length(bdd_standards)
  matrix_annotation <- data.frame()
  all_metabolites_list <- data.frame()
  seuil_score <- seuil

  ## Loop over metabolites in the reference DB
  for (i in 1:nb_metabolites_bdd) {
    ## Informations on current metabolite
    current_metabolite <- bdd_standards[[i]]
    ppm1_m <- current_metabolite[, 1]
    ppm2_m <- current_metabolite[, 2]
    nb_peaks_metabolite <- length(ppm1_m)
    metabolite_name <- names(bdd_standards[i])

    ## Initialisation
#    k <- 0
    presence_score <- 0
    annotated_ppm_ref <- data.frame()
    annotated_ppm_list <- data.frame()
    annotated_peak_length <- 0
    metabolites <- data.frame()
    metabolites_list <- data.frame()

    ## Loop over pairs of ppm for the matrix to annotate
    for (p in 1:peak_list_length) {
      ppm_annotation_f1 <- as.numeric(matrice_complexe[p, 3])
      ppm_annotation_f2 <- as.numeric(matrice_complexe[p, 2])
      e <- simpleMessage("end of file")
      tryCatch({
        if (!is.na(ppm_annotation_f1)) {
          matrix_annotation <- unique.data.frame(
                                                 rbind.data.frame(
                                                                  matrix_annotation,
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
          for (a in 1:length(which_metabolite_in)) {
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
#      annotated_duplicates <- duplicated(annotated_ppm_ref)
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
      all_metabolites_list <- rbind.data.frame(all_metabolites_list,
                                               metabolites_list)
    }
  }
  all_metabolites_list[, 1:2] <- round(all_metabolites_list[, 1:2], 4)

  # Initialisation
  common_ppm <- data.frame()
  common_ppm_list <- data.frame()
  metabolite_add <- data.frame()
  metabolite_add_list <- data.frame()
  common_metabolites_list <- data.frame()
  common_metabolites_ppm_list <- data.frame()
  common_met_ppm_all_list1 <- data.frame()
  common_met_ppm_all_list <- data.frame()
  liste_totale_2d_unicite <- all_metabolites_list[, 1:4]
  all_metabolites_list <- all_metabolites_list[,  - 3]
  metabolites_all_unicite <- data.frame()

  ## Loop over all annotated pairs
  for (j in 1:length(all_metabolites_list$ppm1)) {
    ## Loop over reference compouns in the DB
    for (i in 1:nb_metabolites_bdd) {
      ppm_metabolite_bdd <- bdd_standards[[i]]
      ppm1_m <- ppm_metabolite_bdd[, 1]
      ppm2_m <- ppm_metabolite_bdd[, 2]
      # Number of pairs
      nb_peaks_metabolite <- length(ppm1_m)
      metabolite_name <- names(bdd_standards[i])

      metabolites_in_all <- (ppm1_m >= (all_metabolites_list[j, 1] - ppm1_tol) &
                               ppm1_m <= (all_metabolites_list[j, 1] +
                                            ppm1_tol) &
                               ppm2_m >= (all_metabolites_list[j, 2] -
                                            ppm2_tol) &
                               ppm2_m <= (all_metabolites_list[j, 2] +
                                            ppm2_tol))
      which_metabolites_in_all <- which(metabolites_in_all)

      if (metabolite_name != all_metabolites_list[j, 3] &
          length(which_metabolites_in_all) > 0) {
        metabolites_all_unicite <- rbind.data.frame(metabolites_all_unicite,
                                                    liste_totale_2d_unicite[j, ])
        common_ppm <- data.frame(ppm1 = all_metabolites_list[j, 1],
                                 ppm2 = all_metabolites_list[j, 2])
        common_ppm_list <- rbind.data.frame(common_ppm_list, common_ppm)
        common_ppm_list <- unique(common_ppm_list)
        metabolite_add <- data.frame(nom_metabolite = metabolite_name)
        metabolite_add_list <- rbind.data.frame(metabolite_add_list,
                                                metabolite_add)
        common_metabolites_list <- rbind.data.frame(data.frame(
          nom_metabolite = all_metabolites_list[j, 3]), metabolite_add_list)
        common_metabolites_ppm_list <- cbind.data.frame(common_ppm,
                                                        common_metabolites_list)
        common_met_ppm_all_list1 <- rbind.data.frame(
          common_met_ppm_all_list1, common_metabolites_ppm_list)
        common_met_ppm_all_list1 <- unique.data.frame(
          common_met_ppm_all_list1)
      }
    }
    common_met_ppm_all_list <- rbind.data.frame(
      common_met_ppm_all_list, common_met_ppm_all_list1)
    print(common_met_ppm_all_list)
    common_met_ppm_all_list <- unique.data.frame(
      common_met_ppm_all_list)
    print(common_met_ppm_all_list)

    #initialisation des data.frame
    common_ppm <- data.frame()
    metabolite_add <- data.frame()
    metabolite_add_list <- data.frame()
#    metabolite_ref <- data.frame()
    common_metabolites_list <- data.frame()
    common_metabolites_ppm_list <- data.frame()
    common_met_ppm_all_list1 <- data.frame()
  }

  unicity_all_list <- liste_totale_2d_unicite
  if (nrow(liste_totale_2d_unicite) != 0 & nrow(metabolites_all_unicite) != 0)
#    unicity_all_list <- setdiff(liste_totale_2d_unicite,
#                                metabolites_all_unicite)
    unicity_all_list <- unicity_all_list[!(liste_totale_2d_unicite[, 1] %in%
                                             metabolites_all_unicite[, 1] &
                                           liste_totale_2d_unicite[, 2] %in%
                                             metabolites_all_unicite[, 2]), ]

    unicity_nb_pairs_cor <- data.frame()
#  for (g in 1:nrow(unicity_all_list)) {
  for (g in seq_along(unicity_all_list[[1]])) {
    metabolite_unicity <- (unicity_all_list$Metabolite == unicity_all_list$Metabolite[g])
    which_metabolite_unicity <- which(metabolite_unicity)
    nb_occurence <- length(which_metabolite_unicity)
    unicity_nb_pairs_cor <- rbind.data.frame(unicity_nb_pairs_cor, nb_occurence)
  }
  names(unicity_nb_pairs_cor) <- "annotated_pairs_count"
  unicity_all_list <- data.frame(unicity_all_list, unicity_nb_pairs_cor)

  unicity_all_list <- data.frame(unicity_all_list,
                                       score_unicite =
                                         unicity_all_list[, 5] /
                                         unicity_all_list[, 3])
  unicity_all_list <- unicity_all_list[, -3]
  unicity_all_list <- unicity_all_list[, -4]

  unicity_all_list <- unicity_all_list[unicity_all_list$score_unicite >
                                         seuil_score, ]

  liste_totale_metabo <- data.frame()
  if (nrow(common_ppm_list) != 0) {
    for (o in 1:length(common_ppm_list[, 1])) {
      tf6 <- (common_met_ppm_all_list$ppm1 == common_ppm_list[o, 1] &
                common_met_ppm_all_list$ppm2 == common_ppm_list[o, 2])
      w6 <- which(tf6)

      for (s in 1:length(w6)) {
        metabolite_add <- data.frame(nom_metabolite =
                                       common_met_ppm_all_list[w6[s], 3])
        common_metabolites_list <- paste(common_metabolites_list,
                                         metabolite_add[1, ], sep = " ")
      }
      liste_metabo_ppm <- cbind.data.frame(ppm1 = common_ppm_list[o, 1],
                                           ppm2 = common_ppm_list[o, 2],
                                           common_metabolites_list)
      liste_totale_metabo <- rbind.data.frame(liste_totale_metabo,
                                              liste_metabo_ppm)
      common_metabolites_list <- data.frame()
    }
  }

  # Representation graphique
  if (nom_sequence == "HSQC" | nom_sequence == "HMBC") {
    atome <- "13C"
    indice_positif <- 1
    indice_negatif <- -10
  }else{
    atome <- "1H"
    indice_positif <- 0.5
    indice_negatif <- -0.5
  }

  matrice_complexe <- matrix_annotation
  ppm1 <- as.numeric(matrice_complexe[, 2])
  ppm2 <- as.numeric(matrice_complexe[, 3])

  if (unicite == "NO") {
    liste_totale_2d_a_utiliser <- all_metabolites_list
    d1_ppm <- all_metabolites_list$ppm1
    d2_ppm <- all_metabolites_list$ppm2
  } else{
    liste_totale_2d_a_utiliser <- unicity_all_list
    d1_ppm <- liste_totale_2d_a_utiliser$ppm1
    d2_ppm <- liste_totale_2d_a_utiliser$ppm2
  }

  if (nrow(liste_totale_2d_a_utiliser) > 0) {
    ## Taches de correlations
    # Matrice biologique + Annotations
    max_x <- max(round(max(as.numeric(matrice_complexe[, 2]))) + 0.5,
                 round(max(as.numeric(matrice_complexe[, 2]))))
    max_y <- max(round(max(as.numeric(matrice_complexe[, 3]))) + indice_positif,
                 round(max(as.numeric(matrice_complexe[, 3]))))
    probability_score <- as.factor(round(liste_totale_2d_a_utiliser[, 4], 2))
    lgr <- length(unique(probability_score))
    sp <- ggplot(matrice_complexe, aes(x = ppm1, y = ppm2))
    sp <- sp + geom_point(size = 2) +
      scale_x_reverse(breaks = seq(max_x, 0,  -0.5)) +
      scale_y_reverse(breaks = seq(max_y, 0, indice_negatif)) +
      xlab("1H chemical shift (ppm)") +
      ylab(paste(atome, " chemical shift (ppm)")) +
      ggtitle(nom_sequence) +
      geom_text(data = liste_totale_2d_a_utiliser,
                aes(d1_ppm, d2_ppm,
                    label = str_to_lower(substr(liste_totale_2d_a_utiliser[, 3],
                                                1, 3)), col = probability_score),
                size = 6, hjust = 0, nudge_x = 0.02, vjust = 0, nudge_y = 0.2) +
      scale_colour_manual(values = viridis(lgr))
    print(sp)
  }

  # List containing results
  # Pairs of x- and y-axis pmm / metabolite / score
  # Data frame with pairs of ppms assigned to several metabolites
  if (unicite == "NO") {
    list(liste_resultat = all_metabolites_list,
         listing_ppm_commun = liste_totale_metabo)
  } else {
    list(liste_resultat_unicite = unicity_all_list,
         listing_ppm_commun_affichage = liste_totale_metabo)
  }
}
