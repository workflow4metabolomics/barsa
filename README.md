# barsa

**Bi-dimensionAl nmR Spectra Annotation**

barsa is an R package for the annotation of 2D NMR peak lists acquired from
COSY and/or HMBC and/or HSQC and/or JRES and/or TOCSY NMR pulse sequences,
based on 2D NMR peak lists of reference compounds. The package compares
experimental peak pairs extracted from these experiments against reference
databases of known metabolites, supporting the automatic annotation of a single
NMR experiment with `annotation_rmn2d_one()` or the combination of evidence
from multiple experiments with `annotation_rmn2d_all()` to improve metabolite
identification confidence. The 5 supported NMR pulse sequences are: cosy,
hmbc, hsqc, jres, tocsy.

## Installation

```r
remotes::install_github("mtremblayfr/barsa")
```

## Example

Annotate the COSY peak list of a synthetic urine sample against the COSY
reference database:

```r
library(barsa)

# Read of peak list to annotate
matrice_cosy <- system.file(
  "extdata",
  "urine_synthese_cosy.csv",
  package = "barsa",
  mustWork = TRUE
)
matrice_cosy <- read_csv_file(matrice_cosy)

# Load of the reference database for the COSY sequence
bdd_cosy <- get_reference_database("cosy")

# Annotation
annotation_cosy <- annotation_rmn2d_one(
  matrice_complexe = matrice_cosy,
  bdd_standards = bdd_cosy,
  nom_sequence = "COSY",
  ppm1_tol = 0.01,
  ppm2_tol = 0.01,
  seuil_score = 0,
  unicite = "NO"
)
```

## Run the tests

```sh
Rscript -e 'devtools::test()'
```
