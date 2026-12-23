# CCAflow 03D | 0.4.0.9004

Decomposição sequencial ortogonal e CCA entre/dentro de unidades. Efeitos categóricos na ordem indicada; ponderação por linha, sem inferência de delineamento.

## API
- `cca_decompose_effects()`
- `cca_multilevel()`
- `cca_fit_effect()`

## Validation
- Independent mathematical references: 8 checks passed (Python, not R execution).
- R testthat tests supplied; R/Rscript unavailable, no R build/check performed.
- No existing estimator code changed.
- Scientific Package Builder full executable skill unavailable; prior 14-gate protocol used.
- No generic design inference is authorized for the new experimental fits.
- 03E remains partial, with complex inference and covariance structures pending.
- See source, tests, Rd and gate ledger.

## Windows 11
Extract the source tar.gz. Install R >= 4.2 and testthat, and optionally lme4 and ggplot2. Run `Rscript validate_windows.R <extracted CCAflow directory>` from the directory containing the script. Then run R CMD build and R CMD check on the actual built archive. No certification is implied by this snapshot.
