#' Title Peak list of complex matrix acquired using the COSY pulse sequence
#' \name{matrice_cosy}
#' @format
#' Data frame with 123 lines and 4 variables
#' \describe{
#'   \item{Peak}{entier, unique id}
#'   \item{F2.ppm}{numeric, chemical shift on the first dimension x-axis}
#'   \item{F1.ppm}{numeric, chemical shift on the second dimension y-axis}
#'   \item{Intensity}{numeric, absolute intensity}
#' }
#' @source Data generated from a sample of synthetic urine, spiked with 33
#' metabolites of known concentration, acquired on a 600 MHz NMR spectrometer
#' using the COSY pulse sequence
#' @docType data
#' @keywords datasets
#'
#'
#' Title Peak list of complex matrix acquired using the HMBC pulse sequence
#' \name{matrice_hmbc}
#' @format
#' Data frame with 112 lines and 4 variables
#' \describe{
#'   \item{Peak}{entier, unique id}
#'   \item{F2.ppm}{numeric, chemical shift on the first dimension x-axis}
#'   \item{F1.ppm}{numeric, chemical shift on the second dimension y-axis}
#'   \item{Intensity}{numeric, absolute intensity}
#' }
#' @source Data generated from a sample of synthetic urine, spiked with 33
#' metabolites of known concentration, acquired on a 600 MHz NMR spectrometer
#' using the HMBC pulse sequence
#' @docType data
#' @keywords datasets
#'
#'
#' Title Peak list of complex matrix acquired using the HSQC pulse sequence
#' \name{matrice_hsqc}
#' @format
#' Data frame with 46 lines and 4 variables
#' \describe{
#'   \item{Peak}{entier, unique id}
#'   \item{F2.ppm}{numeric, chemical shift on the first dimension x-axis}
#'   \item{F1.ppm}{numeric, chemical shift on the second dimension y-axis}
#'   \item{Intensity}{numeric, absolute intensity}
#' }
#' @source Data generated from a sample of synthetic urine, spiked with 33
#' metabolites of known concentration, acquired on a 600 MHz NMR spectrometer
#' using the HSQC pulse sequence
#' @docType data
#' @keywords datasets
#'
#'
#' Title Peak list of complex matrix acquired using the JRES pulse sequence
#' \name{matrice_jres}
#' @format
#' Data frame with 181 lines and 4 variables
#' \describe{
#'   \item{Peak}{entier, unique id}
#'   \item{F2.ppm}{numeric, chemical shift on the first dimension x-axis}
#'   \item{F1.ppm}{numeric, chemical shift on the second dimension y-axis}
#'   \item{Intensity}{numeric, absolute intensity}
#' }
#' @source Data generated from a sample of synthetic urine, spiked with 33
#' metabolites of known concentration, acquired on a 600 MHz NMR spectrometer
#' using the JRES pulse sequence
#' @docType data
#' @keywords datasets
#'
#'
#' Title Peak list of complex matrix acquired using the TOCSY pulse sequence
#' \name{matrice_tocsy}
#' @format
#' Data frame with 123 lines and 3 variables
#' \describe{
#'   \item{Peak}{entier, unique id}
#'   \item{F2.ppm}{numeric, chemical shift on the first dimension x-axis}
#'   \item{F1.ppm}{numeric, chemical shift on the second dimension y-axis}
#'   \item{Intensity}{numeric, absolute intensity}
#' }
#' @source Data generated from a sample of synthetic urine, spiked with 33
#' metabolites of known concentration, acquired on a 600 MHz NMR spectrometer
#' using the TOCSY pulse sequence
#' @docType data
#' @keywords datasets
#'
#'
#' Title Database of reference compounds acquired using the COSY pulse sequence
#' \name{bdd_cosy}
#' @format
#' List of 90 data frames with x lines and 6 variables
#' For each element of the list:
#' \describe{
#'   \item{ppm.dim1}{numeric, chemical shift on the first dimension x-axis}
#'   \item{ppm.dim2}{numeric, chemical shift on the second dimension y-axis}
#'   \item{i}{numeric, intensity}
#'   \item{annotation}{character, position of hydrogen atoms}
#'   \item{type}{numeric, type}
#'   \item{source}{numeric, source}
#' }
#' @source The 2D NMR spectra of 90 reference compounds were extracted from the
#' PeakForest database (https://peakforest.org/) to build the data base.
#' @docType data
#' @keywords datasets
#'
#'
#' Title Database of reference compounds acquired using the HMBC pulse sequence
#' \name{bdd_hmbc}
#' @format
#' List of 97 data frames with x lines and 6 variables
#' For each element of the list:
#' \describe{
#'   \item{ppm.dim1}{numeric, chemical shift on the first dimension x-axis}
#'   \item{ppm.dim2}{numeric, chemical shift on the second dimension y-axis}
#'   \item{i}{numeric, intensity}
#'   \item{annotation}{character, position of hydrogen atoms}
#'   \item{type}{numeric, type}
#'   \item{source}{numeric, source}
#' }
#' @source The 2D NMR spectra of 97 reference compounds were extracted from the
#' PeakForest database (https://peakforest.org/) to build the data base.
#' @docType data
#' @keywords datasets
#'
#'
#' Title Database of reference compounds acquired using the HSQC pulse sequence
#' \name{bdd_hsqc}
#' @format
#' List of 109 data frames with x lines and 6 variables
#' For each element of the list:
#' \describe{
#'   \item{ppm.dim1}{numeric, chemical shift on the first dimension x-axis}
#'   \item{ppm.dim2}{numeric, chemical shift on the second dimension y-axis}
#'   \item{i}{numeric, intensity}
#'   \item{annotation}{character, position of hydrogen atoms}
#'   \item{type}{numeric, type}
#'   \item{source}{numeric, source}
#' }
#' @source The 2D NMR spectra of 109 reference compounds were extracted from the
#' PeakForest database (https://peakforest.org/) to build the data base.
#' @docType data
#' @keywords datasets
#'
#'
#' Title Database of reference compounds acquired using the JRES pulse sequence
#' \name{bdd_jres}
#' @format
#' List of 102 data frames with x lines and 6 variables
#' For each element of the list:
#' \describe{
#'   \item{ppm.dim1}{numeric, chemical shift on the first dimension x-axis}
#'   \item{ppm.dim2}{numeric, chemical shift on the second dimension y-axis}
#'   \item{i}{numeric, intensity}
#'   \item{annotation}{character, position of hydrogen atoms}
#'   \item{type}{numeric, type}
#'   \item{source}{numeric, source}
#' }
#' @source The 2D NMR spectra of 102 reference compounds were extracted from the
#' PeakForest database (https://peakforest.org/) to build the data base.
#' @docType data
#' @keywords datasets
#'
#'
#' Title Database of reference compounds acquired using the TOCSY pulse sequence
#' \name{bdd_tocsy}
#' @format
#' List of 94 data frames with x lines and 6 variables
#' For each element of the list:
#' \describe{
#'   \item{ppm.dim1}{numeric, chemical shift on the first dimension x-axis}
#'   \item{ppm.dim2}{numeric, chemical shift on the second dimension y-axis}
#'   \item{i}{numeric, intensity}
#'   \item{annotation}{character, position of hydrogen atoms}
#'   \item{type}{numeric, type}
#'   \item{source}{numeric, source}
#' }
#' @source The 2D NMR spectra of 94 reference compounds were extracted from the
#' PeakForest database (https://peakforest.org/) to build the data base.
#' @docType data
#' @keywords datasets
#'
#'
#' @references Paulhe, N., Canlet, C., Damont, A. et al. (2022). PeakForest:
#' a multi-platform digital infrastructure for interoperable metabolite spectral
#' data and metadata management. \emph{Metabolomics}, \strong{18}(10).
#' \url{https://doi.org/10.1007/s11306-022-01899-3}
