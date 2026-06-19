# This file is part of the standard setup for testthat.
# It is recommended that you do not modify it.
#
# Where should you do additional test configuration?
# Learn more about the roles of various files in:
# * https://r-pkgs.org/testing-design.html#sec-tests-files-overview
# * https://testthat.r-lib.org/articles/special-files.html

library(testthat)
library(barsa)

test_check("barsa")

# Tests for the read_csv_file function
testthat::test_file("tests/testthat/test-read_csv_file.R")

# Test for the availibity of inner reference databases
testthat::test_file("tests/testthat/test-BdDReference.R")

# Tests for the read_csv_file function
testthat::test_file("tests/testthat/test-get_reference_database.R")

# Test for the annotation_graph function
testthat::test_file("tests/testthat/test-annotation_graph.R")

# Test for the duplicates function
testthat::test_file("tests/testthat/test-duplicates.R")

# Test for the annotation function
testthat::test_file("tests/testthat/test-BdDReference.R")

# Test for the annotation_graph function
testthat::test_file("tests/testthat/test-BdDReference.R")

# Test for the annotation_graph function
testthat::test_file("tests/testthat/test-BdDReference.R")

# Test for the annotation_graph function
testthat::test_file("tests/testthat/test-BdDReference.R")

