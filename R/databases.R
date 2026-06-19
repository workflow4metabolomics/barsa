#' Bases de données de référence RMN 2D
#'
#' Bases de données de références utilisées pour l'identification de
#' métabolites à partir de différentes séquences RMN 2D.
#'
#' @format Chaque objet est une liste. Chaque élément de la liste correspond
#' à un métabolite ou composé de référence et contient un `data.frame` avec
#' les variables suivantes :
#' \describe{
#'   \item{ppm.dim1}{Déplacement chimique, en ppm, dans la première dimension.}
#'   \item{ppm.dim2}{Déplacement chimique, en ppm, dans la deuxième dimension.}
#'   \item{i}{Intensité du signal ou de la corrélation RMN.}
#'   \item{annotation}{Annotation de la corrélation ou du signal, par exemple les noyaux ou protons impliqués.}
#'   \item{type}{Type de corrélation ou de signal.}
#'   \item{source}{Source de l'information, lorsque disponible.}
#' }
#'
#' @details
#' Les objets documentés correspondent à cinq séquences RMN 2D différentes :
#' \describe{
#'   \item{`BdDReference_COSY`}{Base de référence pour les corrélations COSY.}
#'   \item{`BdDReference_HMBC`}{Base de référence pour les corrélations HMBC.}
#'   \item{`BdDReference_HSQC`}{Base de référence pour les corrélations HSQC.}
#'   \item{`BdDReference_JRES`}{Base de référence pour les données JRES.}
#'   \item{`BdDReference_TOCSY`}{Base de référence pour les corrélations TOCSY.}
#' }
#'
#' Les noms des éléments de chaque liste correspondent aux noms des
#' métabolites ou composés de référence.
#'
#' @source Données internes de référence du package.
#'
#' @examples
#' data(BdDReference_COSY)
#' length(BdDReference_COSY)
#' names(BdDReference_COSY)[1:5]
#' head(BdDReference_COSY[[1]])
#'
#' @docType data
#' @keywords datasets
#' @name BdDReference
NULL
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
