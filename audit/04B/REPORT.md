# CCAflow 04B | 0.5.0.9002

Contribuições relativas, comunalidade conjunta por projeção e redundância cruzada direta. Correção dos campos legados nos novos ajustes; objetos serializados anteriores permanecem inalterados.

## Scientific contract
Shares normalize squared structural loadings, cross-loadings or standardized coefficients within each block and dimension. These are relative descriptive magnitudes, not a partition of independent variance. Communality is the R-squared of projection onto the selected own-score span; directional redundancy is projection onto the opposite-score span. Marginal redundancy is the directly calculated squared cross-loading. Cumulative increments depend on the specified component order and numerical rank tolerance. Undefined constant-variable results are NA. Previously saved fits may contain old fields; use this function to recompute them. New core, kernel, deep and zoo fits use corrected legacy fields. No uncertainty is implied.

## Validation
- 8 independent Python checks passed; no R parity claim.
- Three testthat blocks supplied, not executed.
- 03E remains partial. 04D general conditional importance is not implemented.
- R and Rscript unavailable; full Scientific Package Builder not executed.
- No release certification.

## Windows 11
Extract snapshot, install R >=4.2, testthat and optional dependencies. Run `Rscript validate_windows.R <CCAflow directory>`. Then run R CMD build and R CMD check on the built archive.
