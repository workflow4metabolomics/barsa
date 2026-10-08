#' Validate NMR sequence name
#'
#' Checks that `seq` is a single character string matching one of the supported
#' 2D NMR sequences and returns it in its canonical (exact-case) form.
#'
#' @param seq candidate sequence name
#'
#' @return A single character string, the validated sequence name in canonical
#' case ("JRES", "COSY", "TOCSY", "HMBC" or "HSQC").
#'
#' @keywords internal
validate_sequence_name <- function(seq) {
  if (!is.character(seq) || length(seq) != 1) {
    stop("`sequence_name` must be a single character string, e.g. \"COSY\"")
  }
  if (!(seq %in% c("JRES", "COSY", "TOCSY", "HMBC", "HSQC"))) {
    stop("`sequence_name` must be one of \"JRES\", \"COSY\", \"TOCSY\", \"HMBC\", \"HSQC\"")
  }
  match.arg(seq, c("JRES", "COSY", "TOCSY", "HMBC", "HSQC"))
}
