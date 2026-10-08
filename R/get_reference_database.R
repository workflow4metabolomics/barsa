#' Get a reference database for 2D NMR annotation
#'
#' Selects and formats the internal reference database associated with a 2D NMR
#' experiment.
#'
#' @description
#' The package contains internal reference databases used for metabolite
#' annotation of 2D NMR spectra. These databases are not intended to be accessed
#' directly by users. They are used internally through this function and by the
#' annotation functions of the package.
#'
#' @param sequence Character string indicating the 2D NMR experiment. Accepted
#' values are \code{"cosy"}, \code{"hmbc"}, \code{"hsqc"}, \code{"jres"} and
#' \code{"tocsy"}.
#' @param database_standards Optional reference database supplied by the user. If
#' \code{NULL}, the internal reference database corresponding to \code{sequence}
#' is used.
#'
#' @details
#' The internal reference databases included in the package are:
#' \describe{
#'   \item{\code{BdDReference_COSY}}{Reference database for COSY experiments.}
#'   \item{\code{BdDReference_HMBC}}{Reference database for HMBC experiments.}
#'   \item{\code{BdDReference_HSQC}}{Reference database for HSQC experiments.}
#'   \item{\code{BdDReference_JRES}}{Reference database for JRES experiments.}
#'   \item{\code{BdDReference_TOCSY}}{Reference database for TOCSY experiments.}
#' }
#'
#' These databases are supports for the package annotation workflow. Users should
#' preferably call higher-level annotation functions rather than manipulating the
#' database objects directly.
#'
#' @return
#' A formatted reference database corresponding to the requested 2D NMR
#' experiment.
#'
#' @seealso \code{\link{annotation_rmn2d_one}}, \code{\link{annotation_rmn2d_all}}
#'
#' @export
#' @examples
#' \dontrun{
#' # Load of the COSY DB included in the package
#' db <- get_reference_database("cosy")
#'
#' # User-supplied database
#' db <- get_reference_database(
#' sequence = "cosy",
#' database_standards = my_database
#' )
#' }
#'
#' @keywords internal
#'
get_reference_database <- function(sequence, database_standards = NULL) {
  if (!is.character(sequence) || length(sequence) != 1) {
    stop("`sequence` must be a single character string, e.g. \"cosy\"")
  }
  if (!is.null(database_standards) && !is.list(database_standards)) {
    stop("`database_standards` must be NULL or a list of peak lists of reference compounds")
  }

  if (!is.null(database_standards)) {
    return(database_standards)
  }

  sequence <- toupper(sequence)

  switch(
    sequence,
    COSY = BdDReference_COSY,
    HMBC = BdDReference_HMBC,
    HSQC = BdDReference_HSQC,
    JRES = BdDReference_JRES,
    TOCSY = BdDReference_TOCSY,
    stop(
      "Unsupported NMR sequence: ", sequence,
      ". Expected one of: COSY, HMBC, HSQC, JRES, TOCSY.",
      call. = FALSE
    )
  )
}
