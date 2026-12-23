# Validation candidate 0.9.3.9018: not submitted to CRAN

Local validation was executed on Windows 11 x64 with R 4.6.2 (2026-10-29 ucrt), Rtools45 and an isolated library. The evidence is archived in the external 12E validation report: testthat, numerical parity, optional-engine and Python/Stan probes, curated examples and case studies, vignette parsing, `R CMD build`/`R CMD check` (core and full `--as-cran` protocol) and win-builder submission.

The core `R CMD check --no-manual --ignore-vignettes` on the candidate returned `Status: OK` (0 ERRORs, 0 WARNINGs, 0 NOTEs). Full `--as-cran` and win-builder results are recorded in that external report; this file does not claim CRAN acceptance. No CRAN submission has been made. Scientific release remains blocked pending F06 (coverage), F15 (per-engine certification) and explicit scope approval. Historical reports are preserved in `audit/12B5/historical-cran-comments.md` and `audit/12B6F/`.
