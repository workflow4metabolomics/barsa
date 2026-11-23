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
  match.arg(seq, c("JRES", "COSY", "TOCSY", "HMBC", "HSQC"))
}
