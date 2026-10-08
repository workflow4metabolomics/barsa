#' 2D NMR single annotation
#'
#' Annotation of 2D NMR spectrum from complex biological matrix, based on
#' database of reference compounds. For a single NMR experience.
#' This function is included in the annotation_rmn2d_all.R function.
#'
#' @param data_matrix data.frame with pairs of ppm to annotate
#' @param database_standards R object containing a list of peak list of
#' reference compounds
#' @param sequence_name 2D NMR to use for annotation "JRES", "COSY", "TOCSY",
#' "HMBC", "HSQC"
#' @param ppm1_tol tolerance allowed on x-axis for ppm matching
#' @param ppm2_tol tolerance allowed on y-axis for ppm matching
#' @param score_threshold threshold on score
#' @param unicity boolean for removal of ppm assigned to several metabolites
#'
#' @return A list containing:
#'   \itemize{
#'     \item \code{assigned_peak} - data frame with rows = assigned pairs of
#'     peaks and 4 columns (\code{ppm1}, \code{ppm2}, \code{Metabolite},
#'     \code{score}), or 5 columns when \code{unicity != "NO"}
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
#'    data_matrix = data_cosy,
#'    database_standards = BdDReference_COSY,
#'    sequence_name = "COSY",
#'    ppm1_tol = 0.01,
#'    ppm2_tol = 0.01,
#'    score_threshold = 0,
#'    unicity = "NO"
#')
#' # Access to results
#' assigned_peak_pairs
#' }
annotation_rmn2d_one <- function(data_matrix, database_standards, sequence_name,
                              ppm1_tol = 0.01, ppm2_tol = 0.01,
                              score_threshold = 0, unicity = "NO") {

  ## Argument validation
  if (!is.data.frame(data_matrix)) {
    stop("`data_matrix` must be a data.frame")
  }
  if (ncol(data_matrix) < 3) {
    stop("`data_matrix` must have at least 3 columns (Peak, F2.ppm, F1.ppm)")
  }
  if (!is.list(database_standards)) {
    stop("`database_standards` must be a list of peak lists of reference compounds")
  }
  if (!is.character(sequence_name) || length(sequence_name) != 1) {
    stop("`sequence_name` must be a single character string, e.g. \"COSY\"")
  }
  if (!(sequence_name %in% c("JRES", "COSY", "TOCSY", "HMBC", "HSQC"))) {
    stop("`sequence_name` must be one of \"JRES\", \"COSY\", \"TOCSY\", \"HMBC\", \"HSQC\"")
  }
  sequence_name <- match.arg(sequence_name, c("JRES", "COSY", "TOCSY", "HMBC", "HSQC"))
  if (!is.numeric(ppm1_tol) || length(ppm1_tol) != 1 || ppm1_tol <= 0) {
    stop("`ppm1_tol` must be a single positive numeric value")
  }
  if (!is.numeric(ppm2_tol) || length(ppm2_tol) != 1 || ppm2_tol <= 0) {
    stop("`ppm2_tol` must be a single positive numeric value")
  }
  if (!is.numeric(score_threshold) || length(score_threshold) != 1) {
    stop("`score_threshold` must be a single numeric value")
  }
  if (!is.character(unicity) || length(unicity) != 1 ||
      !(unicity %in% c("NO", "YES"))) {
    stop("`unicity` must be a single character string, one of \"NO\" or \"YES\"")
  }

  ## ANNOTATION OF LIST OF PEAK PAIRS FROM DB
  assigned_peak_pairs <- annotation(data_matrix,
                                    database_standards,
                                    sequence_name,
                                    ppm1_tol,
                                    ppm2_tol)

  ## SEARCH OF PAIR DUPLICATES
  duplicate_pairs <- duplicates(assigned_peak_pairs,
                                 database_standards,
                                 ppm1_tol, ppm2_tol)
  common_peaks_list <- duplicate_pairs$common_peaks
  metabolites_all <- duplicate_pairs$metabolites_all

  if (nrow(metabolites_all) == 0) {
    common_ppm_list <- data.frame(ppm1 = numeric(), ppm2 = numeric())
  } else {
    common_ppm_list <- metabolites_all[, 1:2]
  }

  total_pairs_2d <- assigned_peak_pairs[, 1:4]
  unicity_all <- total_pairs_2d
  if (nrow(total_pairs_2d) != 0 && nrow(metabolites_all) != 0)
    unicity_all <- unicity_all[!(total_pairs_2d[, 1] %in%
                                   metabolites_all[, 1] &
                                   total_pairs_2d[, 2] %in%
                                     metabolites_all[, 2]), ]

  if (nrow(unicity_all) == 0) {
    unicity_all <- data.frame(
      ppm1 = numeric(),
      ppm2 = numeric(),
      Metabolite = character(),
      annotated_pairs_count = numeric(),
      score = numeric()
    )
  } else {
    ## Number of annotated pairs per metabolite, assigned to each corresponding
    ## row (vectorised instead of a per-row rbind loop)
    counts <- as.numeric(table(unicity_all$Metabolite)[unicity_all$Metabolite])
    unicity_all$annotated_pairs_count <- counts
  }

  ## Data creation with pairs and compound's's names assigned to several
  ## compounds
  common_pairs_metabolites <- data.frame()
  if (nrow(common_ppm_list) != 0) {
    common_pairs_metabolites <- do.call(rbind, lapply(
      seq_len(nrow(common_ppm_list)),
      function(o) {
        tf6 <- (common_peaks_list$ppm1 == common_ppm_list[o, 1] &
                  common_peaks_list$ppm2 == common_ppm_list[o, 2])
        data.frame(
          ppm1 = common_ppm_list[o, 1],
          ppm2 = common_ppm_list[o, 2],
          common_metabolites = paste(
            common_peaks_list$metabolite_name[tf6],
            collapse = " "
          )
        )
      }
    ))
  }

  # Final data to return
  if (unicity == "NO") {
    data_to_use <- assigned_peak_pairs
  } else {
    data_to_use <- unicity_all
  }
  ## Deletion of compounds with score lower than threshold
  data_to_use <- data_to_use[data_to_use$score >= score_threshold, ]


  # Graphical_display
  graph_annotations <- annotation_graph(raw_data = data_matrix,
                                        annotated_data = data_to_use,
                                        sequence_name)

  ## OUTPUTS
  # List containing results
  # Pairs of x- and y-axis pmm / metabolite / score
  # Data frame with pairs of ppms assigned to several metabolites
  list(assigned_peak = data_to_use,
       common_assigned_peak = common_pairs_metabolites,
       graph_annotations = graph_annotations)
}
