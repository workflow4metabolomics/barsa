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
#' @param sequence_name characer string  to indicate which 2D NMR to use for
#' annotation
#'
#' @returns an object from the ggplot2 library
#'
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
#' \dontrun{
#' raw_data <- system.file("inst/extdata",
#'                         "raw_data.rda",
#'                         package = "barsa")
#' load(raw_data)
#' annotated_data <- system.file(inst/"extdata",
#'                               "annotated_data.rda",
#'                               package = "barsa")
#' load(annotated_data)
#' annotation_graph(raw_data,
#'                  annotated_data,
#'                  sequence_name = "COSY")
#' }
#'
annotation_graph <- function(raw_data, annotated_data, sequence_name) {
  d1_ppm <- annotated_data[, 1]
  d2_ppm <- annotated_data[, 2]
  score_col <- if ("score" %in% colnames(annotated_data)) "score" else 5
  metabolite_col <- if ("Metabolite" %in% colnames(annotated_data)) {
    "Metabolite"
  } else if ("metabolite" %in% colnames(annotated_data)) {
    "metabolite"
  } else {
    4
  }
  if (sequence_name == "HSQC" || sequence_name == "HMBC") {
    atom <- "13C"
    positive_offset <- 1
    negative_offset <- -10
  } else {
    atom <- "1H"
    positive_offset <- 0.5
    negative_offset <- -0.5
  }

  ppm1 <- as.numeric(raw_data[, 2])
  ppm2 <- as.numeric(raw_data[, 3])

  metabolite_name <- tolower(substr(
    as.character(annotated_data[, metabolite_col]), 3, 5
  ))
  if (nrow(annotated_data) > 0) {
    ## Correlation peaks
    # Biological matrix + Annotations
    max_x <- max(round(max(as.numeric(raw_data[, 2]))) + 0.5,
                 round(max(as.numeric(raw_data[, 2]))))
    max_y <- max(round(max(as.numeric(raw_data[, 3]))) + positive_offset,
                 round(max(as.numeric(raw_data[, 3]))))
    prob_score <- as.factor(round(as.numeric(annotated_data[, score_col]), 2))
    lgr <- length(unique(prob_score))
    sp <- ggplot(raw_data, aes(x = ppm1, y = ppm2))
    sp <- sp + geom_point(size = 2) +
      scale_x_reverse(breaks = seq(max_x, 0,  -0.5)) +
      scale_y_reverse(breaks = seq(max_y, 0, negative_offset)) +
      xlab("1H chemical shift (ppm)") +
      ylab(paste(atom, " chemical shift (ppm)")) +
      ggtitle(sequence_name) +
      geom_text(data = annotated_data,
                aes(d1_ppm, d2_ppm,
                    label = metabolite_name, col = prob_score),
                size = 4, hjust = 0, nudge_x = 0.02, vjust = 0, nudge_y = 0.2) +
      scale_colour_manual(values = viridis(lgr))
    sp
  }
}
