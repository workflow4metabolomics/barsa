#' 2D NMR databases
#'
#' Description of reference Databases used for annotation of 2D NMR spectra.
#'
#' @format A list of reference databases. Each element is a data frame with the
#' following variables:
#' \describe{
#'   \item{ppm1}{Chemical shift in the first dimension.}
#'   \item{ppm2}{Chemical shift in the second dimension.}
#'   \item{i}{Signal intensity or NMR correlation. Optional.}
#'   \item{annotation}{Annotation of correlation or signal, for example the
#'   corresponding atom or correlation label.}
#'   \item{type}{Type of correlation or signal. Optional.}
#'   \item{source}{Information source, when available. Optional.}
#' }
#'
#' @details
#' The package includes reference databases for COSY, HMBC, HSQC, JRES and TOCSY
#' experiments.
#' \describe{
#'   \item{\code{BdDReference_COSY}}{Reference database for COSY experiments.}
#'   \item{\code{BdDReference_HMBC}}{Reference database for HMBC experiments.}
#'   \item{\code{BdDReference_HSQC}}{Reference database for HSQC experiments.}
#'   \item{\code{BdDReference_JRES}}{Reference database for JRES experiments.}
#'   \item{\code{BdDReference_TOCSY}}{Reference database for TOCSY experiments.}
#' }
#'
#' @docType data
#' @keywords datasets
#' @name BdDReference
#' @rdname BdDReference
"BdDReference_COSY"
#' @rdname BdDReference
"BdDReference_HMBC"
#' @rdname BdDReference
"BdDReference_HSQC"
#' @rdname BdDReference
"BdDReference_JRES"
#' @rdname BdDReference
"BdDReference_TOCSY"
