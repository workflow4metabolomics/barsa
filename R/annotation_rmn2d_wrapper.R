#!/usr/local/public/bin/Rscript --vanilla --slave --no-site-file

## 201919016 2DNmrAnnotation_1.0.0.R
## Marie Tremblay-Franco
## MetaboHUB: The French Infrastructure for Metabolomics and Fluxomics
## www.metabohub.fr/en
## marie.tremblay-franco@toulouse.inra.fr

runExampleL <- FALSE

if(runExampleL) {
##------------------------------
## Example of arguments
##------------------------------
}


##------------------------------
## Options
##------------------------------
strAsFacL <- options()$stringsAsFactors
options(stringsAsFactors = FALSE)
options(digits = 8, scipen = 3)

##------------------------------
## Constants
##------------------------------
topEnvC <- environment()
flagC <- "\n"


##-------------------------
## Input parameters reading
##-------------------------

##------------------------------
## R libraries laoding
##------------------------------
# suppressPackageStartupMessages(library(batch))
suppressPackageStartupMessages(library(dplyr))
suppressPackageStartupMessages(library(ggplot2))
suppressPackageStartupMessages(library(openxlsx))
suppressPackageStartupMessages(library(stringr))
suppressPackageStartupMessages(library(tidyr))

## In-house function to escape the bach R library
parse_args <- function() {
  args <- commandArgs()
  start <- which(args == "--args")[1] + 1
  if (is.na(start)) {
    return(list())
  }
  seq_by2 <- seq(start, length(args), by = 2)
  result <- as.list(args[seq_by2 + 1])
  names(result) <- args[seq_by2]
  return(result)
}

if (!runExampleL)
  arg_ls <- parseCommandArgs(evaluate = FALSE)
logFile <- arg_ls[["logOut"]]
sink(logFile)

cat("\tPACKAGE INFO\n")
sessionInfo()

##------------------------------
## Functions
##------------------------------
source_local <- function(fname) {
	argv <- commandArgs(trailingOnly = FALSE)
	base_dir <- dirname(substring(argv[grep("--file = ", argv)], 8))
	source(paste(base_dir, fname, sep = "/"))
}
#Import the different functions
source_local("annotationRmn2D.R")
source_local("annotationRmn2DGlobale.R")
source_local("viridis.R")

## Input parameter values
fileToAnnotate <- arg_ls[[1]]

  # Chosen sequence(s)
cosy <- 0
hmbc <- 0
hsqc <- 0
jres <- 0
tocsy <- 0

if (arg_ls[[2]] == 'yes') {
  argv <- commandArgs(trailingOnly = FALSE)
  currentDir <- dirname(substring(argv[grep("--file = ", argv)], 8))
  cosy <- 1
  load(paste(currentDir, "BdDReference_COSY.RData", sep = "/"))
}
print(length(BdDReference_COSY))

if (arg_ls[[3]] == 'yes') {
  argv <- commandArgs(trailingOnly = FALSE)
  currentDir <- dirname(substring(argv[grep("--file = ", argv)], 8))
  jres <- 1
  load(paste(currentDir, "BdDReference_JRES.RData", sep = "/"))
}

if (arg_ls[[4]] == 'yes') {
  argv <- commandArgs(trailingOnly = FALSE)
  currentDir <- dirname(substring(argv[grep("--file = ", argv)], 8))
  hmbc <- 1
  load(paste(currentDir, "BdDReference_HMBC.RData", sep = "/"))
}

if (arg_ls[[5]] == 'yes') {
  argv <- commandArgs(trailingOnly = FALSE)
  currentDir <- dirname(substring(argv[grep("--file = ", argv)], 8))
  hsqc <- 1
  load(paste(currentDir, "BdDReference_HSQC.RData", sep = "/"))
}

if (arg_ls[[6]] == 'yes') {
  argv <- commandArgs(trailingOnly = FALSE)
  currentDir <- dirname(substring(argv[grep("--file = ", argv)], 8))
  tocsy <- 1
  load(paste(currentDir, "BdDReference_TOCSY.RData", sep = "/"))
}

if (arg_ls[[2]] == 'no' & arg_ls[[3]] == 'no' & arg_ls[[4]] == 'no' & arg_ls[[5]] == 'no' & arg_ls[[6]] == 'no')
  stop("No chosen sequence", call. = FALSE)

  # User database

  # Allowed chemical shifts
tolPpm1 <- arg_ls$tolppm1
tolPpm2HJRes <- arg_ls$tolppmJRES
tolPpm2C <- arg_ls$tolppm2
  # Threshold to remove metabolites (probability score < threshold)
seuil <- arg_ls$threshold
# Remove metabolites when multiple assignations?
unicite <- str_to_upper(arg_ls$unicity)

## Output paramater values
AnnotationGraph <- arg_ls[["AnnotationGraph"]]

print(arg_ls)

## ANNOTATION
st0 <- Sys.time()
pdf(AnnotationGraph, onefile = TRUE)
annotationMelange <- annotationRmn2DGlobale(fileToAnnotate, tolPpm1 = tolPpm1, tolPpm2HJRes = tolPpm2HJRes,
                                             tolPpm2C = tolPpm2C, cosy = cosy, hmbc = hmbc, hsqc = hsqc,
                                             jres = jres, tocsy = tocsy, seuil = seuil, unicite = unicite)
dev.off()

if (cosy == 1) {
  write.table(annotationMelange$COSY$liste_resultat, file = arg_ls[["annotationCOSY"]], quote = FALSE,
              row.names = FALSE, sep = "\t")
  if (nrow(annotationMelange$COSY$listing_ppm_commun) != 0)
      write.table(annotationMelange$COSY$listing_ppm_commun, file = arg_ls[["ppmCommunCOSY"]], quote = FALSE,
                  row.names = FALSE, sep = "\t")
}

if (hmbc == 1) {
  write.table(annotationMelange$HMBC$liste_resultat, file = arg_ls[["annotationHMBC"]], quote = FALSE,
              row.names = FALSE, sep = "\t")
  if (nrow(annotationMelange$HMBC$listing_ppm_commun) != 0)
    write.table(annotationMelange$HMBC$listing_ppm_commun, file = arg_ls[["ppmCommunHMBC"]], quote = FALSE,
                row.names = FALSE, sep = "\t")
}

if (hsqc == 1) {
  write.table(annotationMelange$HSQC$liste_resultat, file = arg_ls[["annotationHSQC"]], quote = FALSE,
              row.names = FALSE, sep = "\t")
  if (nrow(annotationMelange$HSQC$listing_ppm_commun) != 0)
    write.table(annotationMelange$HSQC$listing_ppm_commun, file = arg_ls[["ppmCommunHSQC"]], quote = FALSE,
                row.names = FALSE, sep = "\t")
}

if (jres == 1) {
  write.table(annotationMelange$JRES$liste_resultat, file = arg_ls[["annotationJRES"]], quote = FALSE,
              row.names = FALSE, sep = "\t")
  if (nrow(annotationMelange$JRES$listing_ppm_commun) != 0)
    write.table(annotationMelange$JRES$listing_ppm_commun, file = arg_ls[["ppmCommunJRES"]], quote = FALSE,
                row.names = FALSE, sep = "\t")
}

if (tocsy == 1) {
  write.table(annotationMelange$TOCSY$liste_resultat, file = arg_ls[["annotationTOCSY"]], quote = FALSE,
              row.names = FALSE, sep = "\t")
  if (nrow(annotationMelange$TOCSY$listing_ppm_commun) != 0)
    write.table(annotationMelange$TOCSY$listing_ppm_commun, file = arg_ls[["ppmCommunTOCSY"]], quote = FALSE,
                row.names = FALSE, sep = "\t")
}

## Combinaison de sequences
if (cosy + jres + hmbc + hsqc + tocsy > 1) {
  write.table(annotationMelange$combination, file = arg_ls[["annotationCombination"]], quote = FALSE,
              row.names = FALSE, sep = "\t")
}
st1 <- Sys.time()
print(st1 - st0)

## Ending
##--------
cat("\nEnd of '2D NMR annotation' Galaxy module call: ", as.character(Sys.time()), sep = "")
sink()
options(stringsAsFactors = strAsFacL)
rm(list = ls())
