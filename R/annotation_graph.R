#' Title Graphical representation of annotated peak pairs in the raw spectrum
#' The color of a dot depends on the presence score
#'
#' @param raw_data data.frame with pairs of ppm to annotate
#' @param annotated_data data.farme with annotated metabolites +/- compounds
#' with presence score lower than threshold and
#' pairs assigned to multiple compounds
#' @param nom_sequence 2D NMR to use for annotation
#'
#' @returns an object from the ggplot2 library
#'
#' @export
#'
#' @examples
#' \dontshow{
#' raw_data <- read.table(system.file("data",
#'                                    "urine_synthese_cosy.csv",
#'                                    package = "barsa"),
#'                        sep = ";",
#'                        dec = '.',
#'                        header = TRUE)
#' annotated_data <- read.table(system.file("ext-data",
#'                                          "cosy_assigned_peak_pairs.csv",
#'                                          package = "barsa"),
#'                              sep = ";",
#'                              dec = '.',
#'                              header = TRUE)
#' annotation_graph(raw_data,
#'                  annotated_data,
#'                  nom_sequence = "COSY")
#' }
#'
annotation_graph <- function(raw_data, annotated_data, nom_sequence) {
  d1_ppm <- annotated_data$ppm1
  d2_ppm <- annotated_data$ppm2
  if (nom_sequence == "HSQC" || nom_sequence == "HMBC") {
    atome <- "13C"
    indice_positif <- 1
    indice_negatif <- -10
  } else {
    atome <- "1H"
    indice_positif <- 0.5
    indice_negatif <- -0.5
  }

  ppm1 <- as.numeric(raw_data[, 2])
  ppm2 <- as.numeric(raw_data[, 3])

  nom_metabolite <- str_to_lower(substr(annotated_data$Metabolite, 3, 5))
  if (nrow(annotated_data) > 0) {
    ## Taches de correlations
    # Matrice biologique + Annotations
    max_x <- max(round(max(as.numeric(raw_data[, 2]))) + 0.5,
                 round(max(as.numeric(raw_data[, 2]))))
    max_y <- max(round(max(as.numeric(raw_data[, 3]))) + indice_positif,
                 round(max(as.numeric(raw_data[, 3]))))
    prob_score <- as.factor(round(annotated_data$score, 2))
    lgr <- length(unique(prob_score))
    sp <- ggplot(raw_data, aes(x = ppm1, y = ppm2))
    sp <- sp + geom_point(size = 2) +
      scale_x_reverse(breaks = seq(max_x, 0,  -0.5)) +
      scale_y_reverse(breaks = seq(max_y, 0, indice_negatif)) +
      xlab("1H chemical shift (ppm)") +
      ylab(paste(atome, " chemical shift (ppm)")) +
      ggtitle(nom_sequence) +
      geom_text(data = annotated_data,
                aes(d1_ppm, d2_ppm,
                    label = nom_metabolite, col = prob_score),
                size = 4, hjust = 0, nudge_x = 0.02, vjust = 0, nudge_y = 0.2) +
      scale_colour_manual(values = viridis(lgr))
    sp
  }
}
