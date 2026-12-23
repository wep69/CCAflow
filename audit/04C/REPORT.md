# CCAflow 04C | 0.5.0.9003

Importância acumulada por pesos iguais, quadrado das correlações observadas ou pesos explícitos. Métricas descritivas, sem interpretação como variância aditiva.

## Scientific contract
Weights use observed paired score correlations, not regularized objective values. Weighted squared loadings and shares are averages, not joint variance explained. Projection-based communality and redundancy are reported separately. Near-repeated roots may make axis-specific weighted measures unstable; subspace measures are preferable. Missing criteria are not converted to zero. No bootstrap or inferential ranking is provided yet.

## Validation
- 7 independent Python checks passed; no R parity claim.
- Three testthat blocks supplied, not executed.
- 03E remains partial. 04D general conditional importance is not implemented.
- R and Rscript unavailable; full Scientific Package Builder not executed.
- No release certification.

## Windows 11
Extract snapshot, install R >=4.2, testthat and optional dependencies. Run `Rscript validate_windows.R <CCAflow directory>`. Then run R CMD build and R CMD check on the built archive.
