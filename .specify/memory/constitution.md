# barsa Constitution
<!-- R package for Bi-dimensionAl nmR Spectra Annotation -->

## Core Principles

### I. Library-First
Every feature starts as a standalone library; Libraries must be self-contained, independently testable, documented; Clear purpose required - no organizational-only libraries
<!-- This project focuses on developing reusable R functions for NMR spectra annotation. All functionality should be packaged as modular, well-documented R packages that can be used independently. -->

### II. Test-First (NON-NEGOTIABLE)
TDD mandatory: Tests written → User approved → Tests fail → Then implement; Red-Green-Refactor cycle strictly enforced
<!-- All code must have comprehensive unit tests using testthat. Tests must be written before implementation to ensure correctness and prevent regressions. -->

### III. Data Integrity & Scientific Rigor
Scientific data processing must maintain precision and reproducibility; All algorithms must be clearly documented with mathematical foundations; Version control of data processing pipelines
<!-- NMR data analysis requires strict adherence to scientific principles. All algorithms must be reproducible and well-documented with clear mathematical descriptions. -->

### IV. Integration Testing
Focus areas requiring integration tests: New library contract tests, Contract changes, Inter-service communication, Shared schemas
<!-- Integration tests must validate the interaction between different parts of the NMR annotation pipeline and ensure compatibility with standard NMR data formats. -->

### V. Simplicity & Usability
Start simple, YAGNI principles; Code should be readable and accessible to domain scientists; Clear documentation with practical examples
<!-- R package should prioritize usability for chemists and biochemists who may not be expert programmers. Functions should be intuitive with clear documentation and examples. -->

## Additional Constraints
<!-- Technical and scientific constraints for the NMR annotation package -->

All functions must support standard NMR data formats (CSV, TXT, and RDS); 
Functions should handle missing data gracefully with informative error messages;
Package must pass R CMD CHECK without warnings or errors;
Code follows tidyverse style guide for consistency;

## Development Workflow
<!-- Development processes and quality gates for the barsa package -->

All contributions must go through pull requests for code review;
Code must pass all automated tests (testthat, lintr, spell-check);
Documentation must be generated with roxygen2 and updated with each release;
Each pull request must include updated tests covering new functionality;
Release management follows semantic versioning with major versions for breaking changes;

## Governance
<!-- Constitution supersedes all other practices; Amendments require documentation, approval, migration plan -->

All PRs/reviews must verify compliance with scientific rigor and code quality standards;
Complexity must be justified by clear scientific benefit;
Version control of data processing pipelines ensures reproducibility;
Changes to core algorithms require peer review from domain experts;
Use .Rbuildignore for excluding temporary files from builds;

**Version**: 1.0.0 | **Ratified**: 2026-10-28 | **Last Amended**: 2026-10-28
<!-- Initial constitution for the barsa R package -->
