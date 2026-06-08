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
        metabolite_in <- (ppm1_m >= (ppm_annotation_f2 - ppm1_tol) &&
                            ppm1_m <= (ppm_annotation_f2 + ppm1_tol) &&
                            ppm2_m >= (ppm_annotation_f1 - ppm2_tol) &&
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
	  cat ("End of file \n");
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
      presence_score <- round(annotated_peak_length/nb_peaks_metabolite, 4)
    }

    ## Conservation metabolites dont score > seuil
    if (presence_score > seuil_score) {
      metabolites <- data.frame(Metabolite = metabolite_name, score = presence_score)
      metabolites_list <- cbind.data.frame(annotated_ppm_ref, metabolites)
      all_metabolites_list <- rbind.data.frame(all_metabolites_list, metabolites_list)
    }
  }

  # Initialisation
  commonPpm <- data.frame()
  commonPpmList <- data.frame()
  metaboliteAdd <- data.frame()
  metaboliteAddList <- data.frame()
  commonmetabolites_list <- data.frame()
  commonMetabolitesPpmList <- data.frame()
  commonMetabolitesPpmAllList1 <- data.frame()
  commonMetabolitesPpmAllList <- data.frame()
  listeTotale_2D_unicite <- all_metabolites_list[, 1:4]
  all_metabolites_list <- all_metabolites_list[,  - 3]
  metabolitesAllUnicite <- data.frame()

  ## Boucle sur tous couples annotes
  for (j in 1:length(all_metabolites_list$ppm1)) {
    ## Boucle sur metabolites dans BdD composes standards
    for (i in 1:nb_metabolites_bdd) {
      ppmMetaboliteBdD <- bdd_standards[[i]]
      ppm1_m <- ppmMetaboliteBdD[, 1]
      ppm2_m <- ppmMetaboliteBdD[, 2]
      # Nombre de couples metabolite
      nb_peaks_metabolite <- length(ppm1_m)
      metabolite_name <- names(bdd_standards[i])

      metabolitesInAll <- (ppm1_m >= (all_metabolites_list[j, 1] - ppm1_tol) & ppm1_m <= (all_metabolites_list[j, 1] + ppm1_tol) &
                            ppm2_m >= (all_metabolites_list[j, 2] - ppm2_tol) & ppm2_m <= (all_metabolites_list[j, 2] + ppm2_tol))
      WhichMetabolitesInAll <- which(metabolitesInAll)

      if (metabolite_name != all_metabolites_list[j, 3] & length(WhichMetabolitesInAll) > 0) {
        metabolitesAllUnicite <- rbind.data.frame(metabolitesAllUnicite, listeTotale_2D_unicite[j, ])
        commonPpm <- data.frame(ppm1 = all_metabolites_list[j, 1], ppm2 = all_metabolites_list[j, 2])
        commonPpmList <- rbind.data.frame(commonPpmList, commonPpm)
        commonPpmList <- unique(commonPpmList)
        metaboliteAdd <- data.frame(nom_metabolite = metabolite_name)
        metaboliteAddList <- rbind.data.frame(metaboliteAddList, metaboliteAdd)
        commonmetabolites_list <- rbind.data.frame(data.frame(nom_metabolite = all_metabolites_list[j, 3]), metaboliteAddList)
        commonMetabolitesPpmList <- cbind.data.frame(commonPpm, commonmetabolites_list)
        commonMetabolitesPpmAllList1 <- rbind.data.frame(commonMetabolitesPpmAllList1, commonMetabolitesPpmList)
        commonMetabolitesPpmAllList1 <- unique.data.frame(commonMetabolitesPpmAllList1)
      }
    }
    commonMetabolitesPpmAllList <- rbind.data.frame(commonMetabolitesPpmAllList, commonMetabolitesPpmAllList1)
    commonMetabolitesPpmAllList <- unique.data.frame(commonMetabolitesPpmAllList)

    #initialisation des data.frame
    commonPpm <- data.frame()
    metaboliteAdd <- data.frame()
    metaboliteAddList <- data.frame()
    metabolite_ref <- data.frame()
    commonmetabolites_list <- data.frame()
    commonMetabolitesPpmList <- data.frame()
    commonMetabolitesPpmAllList1 <- data.frame()
  }

  unicityAllList <- listeTotale_2D_unicite
  if (nrow(listeTotale_2D_unicite) != 0 & nrow(metabolitesAllUnicite) != 0)
    unicityAllList <- setdiff(listeTotale_2D_unicite, metabolitesAllUnicite)

  unicitynbCouplesRectif <- data.frame()
  for (g in 1:nrow(unicityAllList)) {
    metaboliteUnicity <- (unicityAllList$Metabolite == unicityAllList$Metabolite[g])
    WhichMetaboliteUnicity <- which(metaboliteUnicity)
    nb_occurence <- length(WhichMetaboliteUnicity)
    unicitynbCouplesRectif <- rbind.data.frame(unicitynbCouplesRectif, nb_occurence)
  }
  names(unicitynbCouplesRectif) <- "NbCouplesAnnotes"
  unicityAllList <- cbind.data.frame(unicityAllList, unicitynbCouplesRectif)

  unicityAllList <- cbind.data.frame(unicityAllList, score_unicite = unicityAllList$NbCouplesAnnotes/unicityAllList$theoricalLength)
  unicityAllList <- unicityAllList[, -3]
  unicityAllList <- unicityAllList[, -4]

  unicityAllList <- unicityAllList[unicityAllList$score_unicite > seuil_score, ]

  listeTotale_metabo <- data.frame()
  if (nrow(commonPpmList) != 0) {
    for (o in 1:length(commonPpmList[, 1])) {
      tf6 <- (commonMetabolitesPpmAllList$ppm1 == commonPpmList[o, 1] & commonMetabolitesPpmAllList$ppm2 == commonPpmList[o, 2])
      w6 <- which(tf6)

      for (s in 1:length(w6)) {
        metaboliteAdd <- data.frame(nom_metabolite = commonMetabolitesPpmAllList[w6[s], 3])
        commonmetabolites_list <- paste(commonmetabolites_list, metaboliteAdd[1, ], sep = " ")
      }
      liste_metabo_ppm <- cbind.data.frame(ppm1 = commonPpmList[o, 1], ppm2 = commonPpmList[o, 2], commonmetabolites_list)
      listeTotale_metabo <- rbind.data.frame(listeTotale_metabo, liste_metabo_ppm)
      commonmetabolites_list <- data.frame()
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
    listeTotale_2D_a_utiliser <- all_metabolites_list
    d1.ppm <- all_metabolites_list$ppm1
    d2.ppm <- all_metabolites_list$ppm2
  }else{
    listeTotale_2D_a_utiliser <- unicityAllList
    d1.ppm <- listeTotale_2D_a_utiliser$ppm1
    d2.ppm <- listeTotale_2D_a_utiliser$ppm2
  }

  if (nrow(listeTotale_2D_a_utiliser) > 0) {
    ## Taches de correlations
    # Matrice biologique + Annotations
    maxX <- max(round(max(as.numeric(matrice_complexe[, 2]))) + 0.5, round(max(as.numeric(matrice_complexe[, 2]))))
    maxY <- max(round(max(as.numeric(matrice_complexe[, 3]))) + indice_positif, round(max(as.numeric(matrice_complexe[, 3]))))
    probability.score <- as.factor(round(listeTotale_2D_a_utiliser[, 4], 2))
    lgr <- length(unique(probability.score))
    sp <- ggplot(matrice_complexe, aes(x = ppm1, y = ppm2))
    sp <- sp + geom_point(size = 2) + scale_x_reverse(breaks = seq(maxX, 0,  -0.5)) +
      scale_y_reverse(breaks = seq(maxY, 0, indice_negatif)) +
      xlab("1H chemical shift (ppm)") + ylab(paste(atome, " chemical shift (ppm)")) + ggtitle(nom_sequence) +
      geom_text(data = listeTotale_2D_a_utiliser, aes(d1.ppm, d2.ppm, label = str_to_lower(substr(listeTotale_2D_a_utiliser[, 3], 1, 3)), col = probability.score),
                size = 6, hjust = 0, nudge_x = 0.02, vjust = 0, nudge_y = 0.2) + scale_colour_manual(values = viridis(lgr))
    print(sp)
  }

  # List containing results
  # Pairs of x- and y-axis pmm / metabolite / score
  # Data frame with pairs of ppms assigned to several metabolites
  if (unicite == "NO") {
    list(liste_resultat = all_metabolites_list,
         listing_ppm_commun = listeTotale_metabo)
  }else {
    list(liste_resultat_unicite = unicityAllList,
         listing_ppm_commun_affichage = listeTotale_metabo)
  }
}
