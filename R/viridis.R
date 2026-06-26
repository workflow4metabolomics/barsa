#' Definition colors for annotation plots
#'
#' Definition colors to use for the graphical representation of annotated peak
#' pairs. This functio is used in the annotation_graph.R function.
#'
#' @param n number of colours to generate
#' @param alpha transparency, a number from 0 to 1
#' @param begin corrected hue in from 0 to 1 at which the color map begins
#' @param end corrected hue in from 0 to 1 at which the color map ends
#' @param direction sets the order of colors in the scale. If 1, the default,
#' colors are ordered from darkest to lightest. If -1, the order of colors is
#' reversed
#' @param option character string for color map option. Default is viridis
#'
#' @details
#' Colors for map option are:
#' \describe{
#'   \item{`magma or A)`}{Reference Database for COSY correlation.}
#'   \item{`inferno or B`}{Reference Database for HMBC correlations.}
#'   \item{`plasma or C`}{Reference Database for HSQC correlations.}
#'   \item{`viridis or D`}{Reference Database for JRES data.}
#'   \item{`cividis or E`}{Reference Database for TOCSY correlations.}
#'   \item{`rocket or F`}{Reference Database for TOCSY correlations.}
#'   \item{`mako or G`}{Reference Database for TOCSY correlations.}
#'   \item{`turbo or H`}{Reference Database for TOCSY correlations.}
#' }
#'
#' @returns a vector of colors' codes.
#'
#' @examples
#' \dontrun{
#' viridis(n = 10)
#' }
#'
viridis <- function(n, alpha = 1, begin = 0, end = 1, direction = 1,
                    option = "D") {
  if (begin < 0 || begin > 1 || end < 0 || end > 1) {
    stop("begin and end must be in [0,1]")
  }
  if (abs(direction) != 1) {
    stop("direction must be 1 or -1")
  }
  if (direction == -1) {
    tmp <- begin
    begin <- end
    end <- tmp
  }
  option <- switch(EXPR = option, A = "A", magma = "A",
                   B = "B", inferno = "B",
                   C = "C", plasma = "C",
                   D = "D", viridis = "D",
                   E = "E", cividis = "E",
                   {
                     warning(paste0("Option '", option, "' does not exist.
                                    Defaulting to 'viridis'."))
                     "D"
                   })
  map <- viridisLite::viridis.map[viridisLite::viridis.map$opt == option, ]
  map_cols <- grDevices::rgb(map$R, map$G, map$B)
  fn_cols <- grDevices::colorRamp(map_cols, space = "Lab",
                                  interpolate = "spline")
  cols <- fn_cols(seq(begin, end, length.out = n)) / 255
  grDevices::rgb(cols[, 1], cols[, 2], cols[, 3], alpha = alpha)
}
