#' Loading a Database
#'
#' Loading a Database with pairs of peaks lists for reference compounds to use
#' for annotation. This Database can be supplied by users.
#'
#' @param sequence character string of th NMR pulse sequence.
#' Values in: `"COSY"`, `"HMBC"`, `"HSQC"`, `"JRES"` ou `"TOCSY"`
#' @param bdd_standards user-supplied database. If `NULL`,
#' inner database based on peakforest is used.
#'
#' @details
#' Databases included in the package coming from a request to the METABOHUB
#' PeakForest database are:
#' \itemize{
#' \item \code{BdDReference_COSY}
#' \item \code{BdDReference_HSQC}
#' \item \code{BdDReference_HMBC}
#' \item \code{BdDReference_TOCSY}
#' \item \code{BdDReference_JRES}
#' }
#'
#' @return A list of data frames with pairs of peaks for each reference compound
#'
#' @examples
#' \dontrun{
#' # Load of the COSY DB included in the package
#' bdd <- get_bdd_reference("COSY")
#'
#' # User-supplied database
#' bdd <- get_bdd_reference(
#' sequence = "COSY",
#' bdd_standards = my_database
#' )
#' }
#'
#' @importFrom utils data
#'
#' @keywords internal
#'
get_reference_database <- function(sequence, bdd_standards = NULL) {
  if (!is.null(bdd_standards)) {
    return(bdd_standards)
  }

  sequence <- toupper(sequence)

  valid_sequences <- c("COSY", "HMBC", "HSQC", "JRES", "TOCSY")

  if (!sequence %in% valid_sequences) {
    stop(
      "Unsupported NMR sequence: ", sequence,
      ". Expected one of: ",
      paste(valid_sequences, collapse = ", "),
      call. = FALSE
    )
  }

  nom_objet <- paste0("BdDReference_", sequence)

  env <- new.env(parent = emptyenv())
  utils::data(list = nom_objet, package = "barsa", envir = env)

  get(nom_objet, envir = env, inherits = FALSE)
}
