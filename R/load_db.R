#' Title Load of one DB to use to annotate one 2D NMR spectrum from a complex
#' matrix
#'
#' @param nmr_sequence character string
#'
#' @returns a list containing B data frames (for B compounds in the DB) with n_b
#' lines (number of theoritical pairs of peaks) and 6 columns
#' @export
#'
#' @examples
#' \dontrun{
#' bdd_cosy <- load_db("BdDReference_COSY.rda")
#' }
#'
load_db <- function(data_base = NULL) {

  # Load PeakForest or User-supplied library of reference compounds
  if(!is.null(data_base)) {
    if(!file.exists(data_base)) {
      stop("Database of reference compounds doesn't exist !")
    }
    load(data_base)
  }

  # Checking the two first columns of data frames
  columns_check <- lapply(data_base, function(df) {
    sum(unlist(sum(colnames(df) %in% c("ppm.dim1", "ppm.dim2")) == 2))
  })
  if (columns_check != length(data_base)) {
    stop("grid, name, spectra and nb_protons must be elements of pure library
         list.")
  }
}
