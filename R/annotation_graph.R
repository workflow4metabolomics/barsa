#' Graphical display of annotations
#'
#' Graphical representation of annotated peak pairs in the raw spectrum.
#' The color of a dot depends on the presence score.
#' This function is included in the annotation_rmn2d_one.R function.
#'
#' @param raw_data data.frame with pairs of ppm to annotate
#' @param annotated_data data.frame with annotated metabolites +/- compounds
#' with presence score lower than threshold and pairs assigned to multiple
#' compounds
#' @param nom_sequence characer string  to indicate which 2D NMR to use for
#' annotation
#'
#' @returns an object from the ggplot2 library
#'
#' @importFrom stringr str_to_lower
#' @importFrom ggplot2 ggplot
#' @importFrom ggplot2 aes
#' @importFrom ggplot2 geom_point
#' @importFrom ggplot2 scale_x_reverse
#' @importFrom ggplot2 scale_y_reverse
#' @importFrom ggplot2 xlab
#' @importFrom ggplot2 ylab
#' @importFrom ggplot2 ggtitle
#' @importFrom ggplot2 geom_text
#' @importFrom ggplot2 scale_colour_manual
#'
#' @examples
#' raw <- data.frame(Peak = 1:3,
#'                   F2.ppm = c(3.45, 2.10, 1.25),
#'                   F1.ppm = c(4.12, 7.25, 3.80))
#' ann <- data.frame(d1 = c(3.45, 2.10), d2 = c(4.12, 7.25),
#'                   theoritical = c(15, 2),
#'                   metabolite = c("xxGlucose", "xxLactate"),
#'                   score = c(0.95, 0.75))
#' barsa:::annotation_graph(raw, ann, "COSY")
#'
annotation_graph <- function(raw_data, annotated_data, nom_sequence) {
  d1_ppm <- annotated_data[, 1]
  d2_ppm <- annotated_data[, 2]
  if (!"F2.ppm" %in% colnames(raw_data)) {
    stop("'raw_data' must contain a column named 'F2.ppm'", call. = FALSE)
  }
  if (!"F1.ppm" %in% colnames(raw_data)) {
    stop("'raw_data' must contain a column named 'F1.ppm'", call. = FALSE)
  }
  if (!"score" %in% colnames(annotated_data)) {
    stop("'annotated_data' must contain a column named 'score'", call. = FALSE)
  }
  score_col <- "score"
  metabolite_col <- if ("Metabolite" %in% colnames(annotated_data)) {
    "Metabolite"
  } else if ("metabolite" %in% colnames(annotated_data)) {
    "metabolite"
  } else {
    stop("'annotated_data' must contain a column named 'Metabolite' or 'metabolite'",
         call. = FALSE)
  }
  if (nom_sequence == "HSQC" || nom_sequence == "HMBC") {
    atome <- "13C"
    indice_positif <- 1
    indice_negatif <- -10
  } else {
    atome <- "1H"
    indice_positif <- 0.5
    indice_negatif <- -0.5
  }

  ppm1 <- as.numeric(raw_data[["F2.ppm"]])
  ppm2 <- as.numeric(raw_data[["F1.ppm"]])

  nom_metabolite <- str_to_lower(substr(
    as.character(annotated_data[, metabolite_col]), 3, 5
  ))
  if (nrow(annotated_data) > 0) {
    ## Taches de correlations
    # Matrice biologique + Annotations
    max_x <- max(round(max(ppm1)) + 0.5,
                 round(max(ppm1)))
    max_y <- max(round(max(ppm2)) + indice_positif,
                 round(max(ppm2)))
    prob_score <- as.factor(round(as.numeric(annotated_data[, score_col]), 2))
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
      scale_colour_manual(values = viridisLite::viridis(lgr))
    sp
  }
}
