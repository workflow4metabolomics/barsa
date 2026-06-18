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
#' using the COSY pulse sequence
#' @name matrice_cosy
#' @docType data
#' @keywords datasets

NULL

#' @format
#' Data frame with 112 lines and 3 variables
#' \describe{
#'   \item{Peak}{entier, unique id}
#'   \item{F2.ppm}{numeric, chemical shift on the first dimension x-axis}
#'   \item{F1.ppm}{numeric, chemical shift on the second dimension y-axis}
#'   \item{Intensity}{numeric, absolute intensity}
#' }
#' @source Data generated from a sample of synthetic urine, spiked with 33
#' metabolites of known concentration, acquired on a 600 MHz NMR spectrometer
#' using the HMBC pulse sequence
#' @name matrice_hmbc
#' @docType data
#' @keywords datasets

NULL

#' @format
#' Data frame with 46 lines and 3 variables
#' \describe{
#'   \item{Peak}{entier, unique id}
#'   \item{F2.ppm}{numeric, chemical shift on the first dimension x-axis}
#'   \item{F1.ppm}{numeric, chemical shift on the second dimension y-axis}
#'   \item{Intensity}{numeric, absolute intensity}
#' }
#' @source Data generated from a sample of synthetic urine, spiked with 33
#' metabolites of known concentration, acquired on a 600 MHz NMR spectrometer
#' using the HSQC pulse sequence
#' @name matrice_hsqc
#' @docType data
#' @keywords datasets

NULL

#' @format
#' Data frame with 181 lines and 3 variables
#' \describe{
#'   \item{Peak}{entier, unique id}
#'   \item{F2.ppm}{numeric, chemical shift on the first dimension x-axis}
#'   \item{F1.ppm}{numeric, chemical shift on the second dimension y-axis}
#'   \item{Intensity}{numeric, absolute intensity}
#' }
#' @source Data generated from a sample of synthetic urine, spiked with 33
#' metabolites of known concentration, acquired on a 600 MHz NMR spectrometer
#' using the JRES pulse sequence
#' @name matrice_jres
#' @docType data
#' @keywords datasets

NULL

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
#' @name matrice_tocsy
#' @docType data
#' @keywords datasets

NULL

#' @format
#' List of 92 data frames with x lines and 6 variables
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
#' @name BdDReference_COSY
#' @docType data
#' @keywords datasets

NULL

#' @format
#' List of 98 data frames with x lines and 6 variables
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
#' @name BdDReference_HMBC
#' @docType data
#' @keywords datasets

NULL

#' @format
#' List of 111 data frames with x lines and 6 variables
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
#' @name BdDReference_HSQC
#' @docType data
#' @keywords datasets
#'

NULL

#' @format
#' List of 107 data frames with x lines and 6 variables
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
#' @name BdDReference_JRES
#' @docType data
#' @keywords datasets
#'
NULL

#' @format
#' List of 95 data frames with x lines and 6 variables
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
#' @name BdDReference_TOCSY
#' @docType data
#' @keywords datasets

NULL

#'#' @references Paulhe, N., Canlet, C., Damont, A. et al. (2022). PeakForest:
#' a multi-platform digital infrastructure for interoperable metabolite spectral
#' data and metadata management. \emph{Metabolomics}, \strong{18}(10).
#' \url{https://doi.org/10.1007/s11306-022-01899-3}

NULL
