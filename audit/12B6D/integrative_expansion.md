## From a scientific question to an analysis plan

The first decision is the target, not the software function. A study of paired soil properties and crop traits can ask whether combinations of the two blocks co-vary among plots, whether the association persists in independent plots, whether a treatment-level pattern remains after adjustment, or which measured variables are most represented by an estimated association. These are different targets. CCA is not in itself a causal model, an experimental treatment test, or a univariate prediction model. The following workflow separates those decisions before fitting any estimator.

| Target | Suitable starting point | Essential qualification |
|---|---|---|
| Association among observed paired units | Classical or regularized CCA | Training correlations are optimized in the sample |
| Between-treatment association | Treatment means or an estimable effect representation | Derived rows are not independent plot-level replicates |
| Association after adjustment | Partial CCA | Residualization does not establish exchangeability or causal identification |
| Temporal or functional association | Aligned series or fixed-grid curve representation | Keep the independent unit and alignment rule explicit |
| Common representation of several blocks | MAXVAR or a supported external multiblock method | Consensus objective is not a two-block correlation |
| Generalization | Fixed training fit and genuinely independent holdout | No test-set tuning or reorientation |
| Scientific inference | Supported null-invariance procedure or separately justified interval method | Check assumptions, target and calibration |

### A hand-calculated example

Consider population covariance matrices $S_{xx}=S_{yy}=I_2$ and $S_{xy}=\operatorname{diag}(0.8,0.3)$. The leading canonical directions are the first coordinate of each block, with population correlation 0.8. The next pair has correlation 0.3. These values follow from the singular values of $S_{xy}$; they do not require an R fit. With ridge penalties $\lambda_x=\lambda_y=1$, the whitened penalized matrix is $S_{xy}/2$, yielding objective values 0.4 and 0.15. The observed population correlations along the same coordinate directions are still 0.8 and 0.3. The direction, objective and empirical correlation are related but not interchangeable. In real data they must be computed and compared separately.

### Plan a defensible study

1. Establish a unique identifier and the physical unit in both blocks. Record the hierarchy of plants, plots, blocks, farms or times. Decide whether the target is an individual observation, a mean, an adjusted effect or a curve.
2. Write the data dictionary and preprocessing protocol. Use training estimates for centering, scaling, feature construction and selection. Retain exclusions and reasons.
3. Assess complete paired rows and numerical rank. Fix the representation, estimator candidates and tuning protocol. Keep the same validation units for competing methods.
4. Interpret observed score correlations, structural loadings and redundancy before choosing variables. Check coefficient-space availability. Avoid treating descriptive rankings as hypothesis tests.
5. Decide the resampling unit and estimand. Record failure denominators and near-axis identification issues. Use an independent holdout when the question is generalization.
6. Preserve the fit, settings, version metadata, attempted-fit ledger, figures and a written limitations statement. A planned analysis is not a completed computation.

## Three contrasting analytical routes

### Route A: classical association and a justified sequential null

The synthetic Gaussian generator below supplies independent paired rows with known population roots. The complete classical fit is used for the sequential test. Do not transfer this code to derived effects, clustered rows, autocorrelated series or residualized data without a valid null-invariance argument.

```{r}
d0 <- cca_simulation_case("sparse", n=120, seed=601)
f0 <- cca_classic(d0$X, d0$Y)
cca_canonical_metrics(f0)
p0 <- cca_permutation_sequential(f0, B=199, seed=602,
                                statistic="wilks", exchangeable=TRUE)
p0$p_closed
p0$ledger
```

The closure controls the sequential decision only within its methodological scope. A failure to reject is not proof that all remaining associations are zero. The small number of permutations is pedagogical; a final study needs a justified Monte Carlo budget. Report the smallest attainable p-value, attempted permutations and the hypothesis family.

### Route B: regularization, external association and fixed directions

Use an independent synthetic training and holdout sample with the same known Gaussian covariance. Fix the penalty and retained dimension in advance for this illustration. Assign disjoint identifiers because the generator uses the same default ID pattern. The source-level validation routine checks those identifiers and variable names, but the scientific independence of the samples is a design property, not a consequence of naming.

```{r}
tr <- cca_simulation_case("moderate", n=120, seed=603)
te <- cca_simulation_case("moderate", n=240, seed=604)
rownames(te$X) <- rownames(te$Y) <- paste0("holdout", seq_len(nrow(te$X)))
fr <- cca_ridge(tr$X, tr$Y, ncomp=1, lambda_x=.1, lambda_y=.1)
ev <- cca_external_validate(fr, te$X, te$Y,
                            rownames(te$X), rownames(te$Y), independent=TRUE)
ev$table
```

Compare training and signed held-out correlation, not the regularized optimization spectrum. A Fisher interval on independent bivariate-normal held-out scores can target the population correlation conditional on the fixed training directions. It is not an interval for the optimized population canonical root. A full example is supplied in `inst/extdata/holdout_inference_12B6B.R`. If a real holdout contains repeated plots or is selected after looking at results, the conditional inference needs a different justification.

### Route C: experimental association at a derived level

Use the blocked factorial generator to contrast plot-level and treatment-means association. The metadata deliberately identifies simulated blocks. Aggregation changes the number and meaning of observations, so a low-dimensional ridge fit can be used descriptively on the treatment rows. Do not use the number of plots as the sample size for inference on those mean scores.

```{r}
db <- cca_simulation_case("blocked_factorial", n=120, seed=605)
mb <- db$metadata
mb$row_id <- mb$id
mb$trt <- interaction(mb$A, mb$B)
pb <- cca_prepare_design(db$X, db$Y, mb$id, mb$id, metadata=mb,
                         roles=c(treatment="trt", block="block"))
fb <- cca_experimental(pb, "means", method="ridge", params=list(ncomp=1))
cca_canonical_metrics(fb)
```

The scientific report must label the treatment-level estimand. Plot-level, adjusted-means and within-block effect analyses answer other questions. Structured refitting, uncertainty propagation and randomization inference require matching design-specific procedures; the generic iid route remains restricted.

## Uncertainty, identification and honest reporting

Ordered classical roots are nonnegative. A zero root lies at a boundary, while repeated roots make individual directions nonunique. Global sign alignment and matching do not restore identifiability. A matched-axis interval and a native-order interval describe different summaries; a stable subspace can coexist with unstable axes. Report sample near-tie flags only as diagnostics, not as tests of population separation.

The independent reference study in 12B.6B used 100 independent Gaussian datasets per scenario and sample size and 199 resamples per configuration. For $n=240$, first-root coverage was 0%, 12%, 15% and 2% under the null for the percentile, basic and two subsampling configurations, respectively. For repeated roots the corresponding estimates were 39%, 77%, 73% and 61%. BCa frequently lacked an empirically resolvable adjusted quantile. These are observed pilot results for the reference implementation, not R validation or universal rankings of interval methods. In the same study, approximate Fisher intervals on independent held-out scores covered their distinct conditional targets in 93% to 97% of the replicates across configurations. With 100 replicates the Monte Carlo uncertainty is considerable. No method is certified here for general population-root confidence intervals.

Use the default 20 valid draws and 90% valid fraction as eligibility thresholds, not statistical guarantees. At least four outputs matter: number attempted, number valid, the estimand or alignment definition, and whether the bounds have verified coverage. A missing value or a suppressed interval is not evidence of no association. For multiplicity, complex nuisance adjustment or structured resampling, the currently supported scope must be checked rather than assumed.

## Reading and assessment pathway

The 39 thematic chapters develop individual aspects of the pipeline. Every thematic chapter now identifies three specific curated cases from the installed `examples/12B6C/case_catalog.csv`. These references lead to the actual manual context and topic script, including guarded and expected-rejection cases. The case runner is described in `examples/12B6C/README.md`; select a case or topic rather than copying a single call that depends on earlier setup. All case executions remain pending. The 12 quick references are in `documentation/cheatsheets`, the 40 conceptual diagrams accompany the numbered sources, and the 255 independent-reference atlas figures are indexed in `documentation/atlas/index.csv`. None of the conceptual diagrams is a plot of a newly executed R fit.

For a capstone exercise, choose a scientific question, complete a design and estimand checklist, execute one supported fit in a verified R environment, compare two training-only estimator configurations, and produce a reproducibility ledger and a paragraph distinguishing association, stability and inference. Mark outputs that cannot be estimated. Assessment should reward justified decisions and traceable failures, not the largest association or the smallest p-value.

