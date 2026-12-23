# CCAflow 01D: scientific and computational compatibility

Version 0.2.0.9004 (source snapshot). Based on 01C, preserving R code, namespace, Rd, tests and bibliography.

## Deliverables
- 28 method variants (18 two-block direct estimators including zoo, four structured wrappers, four RGCCA variants and two multiCCA modes).
- 24 procedure families, 672 combinations.
- Policy counts: {'CONDITIONAL': 113, 'BLOCKED': 247, 'NOT_APPLICABLE': 101, 'PLANNED': 211}. Current code path counts: {'EXPOSED': 188, 'LIMITED': 184, 'PLANNED': 168, 'NOT_APPLICABLE': 53, 'REJECTED': 79}.
- 20 prospective acceptance scenarios; none executed in R.

## Interpretation
Current code path means statically exposed, limited, rejected, not applicable or planned. Scientific policy is independent: CONDITIONAL (candidate only, checks required), BLOCKED (known unresolved issue), NOT_APPLICABLE (estimand is inappropriate), PLANNED (not implemented). No cell is certified for runtime use. Policies are conservative planning decisions, not changes to legacy behavior.

## Important boundaries
- Classical inference requires complete roots, appropriate sample/rank and assumptions. No transfer of Wilks/Bartlett to regularized, nonlinear or multiblock models.
- Legacy bootstrap, permutation, CV and projection paths are not certified; prior 01C findings remain open.
- Rank/copula and resistant preprocessing change coordinate semantics; kernel feature weights and deep embeddings must not be mislabelled.
- Structured refits use stored representations; full raw-workflow resampling is distinct.
- RGCCA and multiCCA adapters need separate contracts; supervised RGCCA CV is not generic unsupervised held-out canonical correlation.
- CCA-Zoo is reachable directly and via internal refit but omitted from public dispatcher. Mixed CCA adapter fits one pair and one type per block.
- No fabricated axes; scores 2D/3D require finite estimable axes; uncertainty geometry distinguishes sampling uncertainty from dispersion.

## Future implementation
01E consolidates roadmap and gates; 02D implements the runtime capability/refit contract. Later phases resolve mathematical and inferential restrictions. The proposed function is not yet exported.

## Limitations
Static code inspection only, based on R/core.R, R/000-utils.R, R/extended.R, R/kernel.R, R/sparse-robust.R, R/inference-diagnostics.R, R/validation.R and R/plots-tables.R, and findings M01–M19. No R/Rscript available; external package versions and engines were not executed. Scientific Package Builder integral not available. Matrix entries are policy proposals, not empirical evidence of compatibility. No new references or estimator modifications.
