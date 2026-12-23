# CCAflow 04D | 0.5.0.9004

Importância externa por permutação marginal ou dentro de estratos fornecidos e por exclusão com reajuste. Restrita a CCA clássica, ridge e shrinkage ordinárias; importância condicional geral permanece parcial.

## Scientific contract
Only ordinary metric-aware classic, ridge and shrinkage fits with verified training projection are supported. The metric is mean squared paired score correlation on independent external data, not canonical optimization objective. ID disjointness cannot prove independence or absence of leakage. Permutations keep fitted parameters fixed, use common draws across variables and optionally shuffle within supplied strata; this is not general conditional importance, a hypothesis test or a sampling confidence interval. Monte Carlo SE measures only perturbation simulation error. Dropout refits on training data with the variable removed, using the original refit settings and leading dimensions, without matching individual axes or retuning using validation data. Negative losses are retained. Failures are recorded; incomplete permutation summaries are NA. The assessment must not be used for confirmatory inference after selecting models on the same validation set.

## Validation
- 8 independent Python checks passed; no R parity claim.
- Three testthat blocks supplied, not executed.
- 03E remains partial. 04D general conditional importance is not implemented.
- R and Rscript unavailable; full Scientific Package Builder not executed.
- No release certification.

## Windows 11
Extract snapshot, install R >=4.2, testthat and optional dependencies. Run `Rscript validate_windows.R <CCAflow directory>`. Then run R CMD build and R CMD check on the built archive.
