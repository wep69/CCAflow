# State of the art and gap addressed by CCAflow

Date of package-design review: 2026-08-14.

## Current ecosystem

The R package `CCA` extends classical CCA and includes regularized CCA. `RGCCA` provides a broad multiblock framework with regularized, sparse, generalized, and tensor GCCA methods, permutation or supervised cross-validation for selected hyperparameters, stability/bootstrap assessment, and prediction. `mixedCCA` implements semiparametric sparse CCA for continuous, binary, and truncated continuous variables using latent Gaussian-copula correlations. `multiCCA`, published on CRAN in 2026, provides multiple kernel CCA and multiple functional CCA for repeated-measures/functional multiblock data, along with tuning and diagnostic tools. Python CCA-Zoo provides reference implementations spanning classical, regularized, sparse, kernel/nonparametric, probabilistic, and deep CCA families, together with model-selection utilities.

Dynamic high-dimensional projections are separately developed in `tourr`, while `spinifex` adds manual tours and a layered rendering system that can consume tour paths.

## Integration gap

The methodological capabilities are distributed across packages with different object systems, tuning conventions, validation practices, output structures, and teaching philosophies. CCAflow addresses the integration problem by placing each engine in the same conceptual workflow:

**audit -> method choice -> fit -> inference -> interpretation -> stability -> validation -> visualization -> report**.

The intended novelty is therefore workflow integration, methodological safeguards, teaching, and publication support rather than claiming novelty for established individual estimators.

## Principles incorporated from modern CCA practice

- High-dimensional CCA requires regularization or structural assumptions.
- Sparse CCA improves interpretability but selected variables should be assessed for stability.
- Resistant CCA can reveal whether a small subset of observations drives the classical solution.
- Kernel and deep methods can model nonlinear dependence but increase the need for rigorous tuning and out-of-sample evaluation.
- Mixed-data methods should model the latent association structure rather than treating binary/zero-inflated measurements as ordinary Gaussian variables by default.
- Multiblock methods generalize the two-view objective and need explicit block-connection and regularization choices.
- Dynamic projection tours add interpretive information unavailable from a single static 2D view.

## Core references

See `inst/REFERENCES.bib`. Metadata and DOI information for the central package/method references were checked against CRAN, journal, PubMed/PMLR/JMLR, or publisher records during package design.


## Phase 01B update (2026-12-05)

# State-of-the-art update: CCAflow phase 01B (2026-12-05)

## Review scope and retrieval protocol
Targeted narrative review, not systematic or exhaustive. Searches in publisher pages, PubMed, JMLR, PMLR, CRAN and PyPI on 2026-12-05: classical CCA and redundancy; canonical loadings and variable importance; permutation inference and covariates; bootstrap and subspace stability; sparse CCA and rank aggregation; recent 2025–2026 CCA and repeated measurements; existing software identifiers. Evidence levels are recorded in `audit/01B/new_references.csv`. No full-text PDF assessment was performed; abstracts and available HTML passages were used. Original references were cross-checked at title/identifier level; full metadata audit remains open. This is not an assessment of novelty by systematic search or proof of superiority.

## Findings and implementation priorities
1. Classical CCA optimizes correlation between two linear scores under unit variance constraints. A regularized objective must not be relabeled as the empirical score correlation (Hotelling1936; Gonzalez2008CCA; Witten2009PMD). The existing truncated Wilks calculation (A13) needs full-root classical inference or explicit unavailability; verify rank, sample size and assumptions before testing.
2. Distinguish coefficient magnitude, own-block correlation, cross-block correlation and redundancy. StewartLove1968 motivates directional average explained variance. SherryHenson2005 motivates complementary interpretation. For classical standardized orthogonal scores, squared cross-loadings agree with squared own-loadings times squared canonical correlation; nonorthogonal scores need direct cross-loadings and projection-based R-squared for cumulative representation. Do not call squared standardized weights variance contributions in correlated predictors.
3. Winkler2020PermCCA documents invalid naive residual permutations and inflated later-root error rates. Implement its stepwise null-space handling and closed testing for eligible classical fits before extending to other estimators. Test unequal widths, nuisance regression and null roots. PhipsonSmyth2010 motivates nonzero Monte Carlo p-values under the relevant sampling scheme. A failed null fit is not an ordinary non-exceedance; define failure policy and report counts; no p-value when no admissible draws remain.
4. Helmer2024Stability motivates separate estimates of association, loading/weight stability and out-of-sample performance. All preprocessing and tuning must occur inside training splits. No universal sample-size ratio is assumed. For isolated roots, align signs jointly and optimize assignment. Near repeated roots, direction-specific intervals can be unidentified; report subspace distances and principal angles. Fisher2016BootstrapPCA is a related PCA reference, not direct evidence of CCA interval coverage. Validate CCA alignment and coverage independently.
5. Separate bootstrap selection frequencies from formal stability selection (Meinshausen2010Stability). The latter needs its own sampling design and error-control assumptions. Kolde2012Ranks motivates aggregation but correlated CCA criteria cannot be treated as independent rank lists. Default to descriptive tie-aware ranks, family-weight sensitivity, joint bootstrap ranks and empirical Top-k frequencies. Missing metrics are not zero importance. Weights, own-loadings and cross-loadings may be redundant by construction; avoid double counting.
6. Experimental association is level-specific: paired raw units, treatment means, adjusted means and residuals are distinct estimands. Hierarchical exchangeability (Winkler2015Blocks) and survey design (CruzCano2024SurveyCC) are relevant precedents, not a generic proof for split plots. Define design-specific nulls and valid sampling units. Refit models, preprocessing and tuning within resamples; do not resample adjusted means as independent by default. For longitudinal CCA see Sort2024FGCCA and Gorecki2026Repeated. Compare functional vs kernel estimands; retain unit IDs.
7. Specialized engines: PMD, RGCCA/SGCCA, mixed-data latent copula, kernel, tensor, probabilistic and deep methods must each expose their objective, supported projection and admissible diagnostics (Witten2009PMD; Tenenhaus2011RGCCA; Tenenhaus2014SGCCA; Yoon2020MixedCCA; Tenenhaus2015KGCCA; Gloaguen2022MGCCA; Girka2024TGCCA; BachJordan2005; Klami2013BCCA; Andrew2013DCCA; Chapman2021CCAZoo). No classical Wilks inference on penalized or nonlinear estimators by default. Bayesian credible intervals must not be conflated with bootstrap CIs.
8. DonnatTuzhilina2026 introduces an RRR approach for one high-dimensional and one low-dimensional block. Candidate for phase 09A after objective reproduction; not an existing implementation. Gorecki2026Repeated introduces multiple kernel and functional approaches to repeated measurements; candidate for 09D. No claims of uniqueness.
9. Visualization and clustering: existing tours (Wickham2011Tourr; Spyrison2020Spinifex) are precedents. Proposed 3D views use only estimable axes, distinguish centroid confidence from data dispersion, and document score scaling. Clustering and uncertainty of grouping remain proposed modules; compare levels of aggregation and resample the independent units. Additional dedicated clustering and bootstrap bibliography is required in phases 06–08.

## Scientific gap and acceptance
The proposed contribution is the integrated, design-aware combination of multiple interpretive criteria, joint uncertainty and transparent ranking, with comparative validation. Existing software already implements many individual capabilities. Publication claims require systematic gap verification, simulation and external benchmarks. `literature_requirements.csv` records 18 planned acceptance requirements. A separate mathematical audit (01C), capability contract (01D), and runtime validation are mandatory. All current implementation claims remain unchanged.

## Additional evidence leads, not promoted to implementation authority
* ASCA tutorial review (2026), https://doi.org/10.1002/cem.70151, supports design-aware decomposition as an analogy, not a proof of CCA inference. Full metadata and method extraction remain pending.
* Sugarcane/climate application (2025), https://www.mdpi.com/2077-0472/15/20/2162, illustrates the agricultural context and reporting of three interpretation measures. Do not inherit its terminology or assumptions uncritically. Data availability and article metadata require separate assessment.
* High-dimensional significance testing, https://pmc.ncbi.nlm.nih.gov/articles/PMC9857302/, is a candidate for 06C/09A; indexed excerpt only; full metadata and method audit pending.

## References
All citation keys above refer to `inst/REFERENCES.bib`. Additional leads are identified by URL only and are excluded from the verified bibliography until their metadata are checked. See the evidence tables for provenance and scope limitations.
