# CCAflow 03E | 0.4.0.9005

Estratos aninhados descritivos e médias marginais univariadas por interceptos aleatórios (lme4 opcional). Entrega parcial: inclinações aleatórias, covariâncias residuais complexas, inferência por estrato e propagação conjunta não implementadas.

## API
- `cca_decompose_strata()`
- `cca_mixed_means()`

## Validation
- Independent mathematical references: 6 checks passed (Python, not R execution).
- R testthat tests supplied; R/Rscript unavailable, no R build/check performed.
- No existing estimator code changed.
- Scientific Package Builder full executable skill unavailable; prior 14-gate protocol used.
- No generic design inference is authorized for the new experimental fits.
- 03E remains partial, with complex inference and covariance structures pending.
- See source, tests, Rd and gate ledger.

## Windows 11
Extract the source tar.gz. Install R >= 4.2 and testthat, and optionally lme4 and ggplot2. Run `Rscript validate_windows.R <extracted CCAflow directory>` from the directory containing the script. Then run R CMD build and R CMD check on the actual built archive. No certification is implied by this snapshot.
