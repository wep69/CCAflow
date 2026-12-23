# CCAflow 0.9.3.9018 (12E, validação local)

- Corrige a documentação de `cca_selection_criteria()`: os operadores `%in%` estavam sem escape em `man/cca-05a.Rd`, fazendo `tools::Rd2ex()` truncar o exemplo e falhar o parse.
- Remove nomes incidentais do vetor `optimization$objective` de `cca_canonical_metrics()`, tornando-o consistente com `correlations` e com o contrato documentado.
- Corrige `cca_cluster_soft()` para funcionar com `mclust` 6.x sem anexar o pacote ao search path (o `Mclust()` da versão 6.1.4 procura `mclustBIC` em `parent.frame()`).
- Evita fórmulas nos widgets interativos (`cca_tour_animation()`, `cca_scores_3d()`, `cca_vectors_3d()` e `cca_uncertainty_plot()`), eliminando avisos de serialização `No method asJSON S3 class: formula` ao exportar HTML com `plotly` 4.12.1 e `jsonlite` 2.x.
- Reconhece também a mensagem localizada em português (`argumento extra 'connection' será ignorado`) ao suprimir o aviso inofensivo do `lm.fit` interno de `RGCCA::rgcca_cv()` em `cca_multiblock_cv()`.
- Corrige a documentação de `geometry-06e.Rd` para incluir `min_valid` e defaults numéricos válidos nas quatro funções, eliminando avisos de `codoc` e de literais inteiros.
- Declara variáveis globais usadas apenas em estéticas `ggplot2`, removendo o NOTE de bindings do `R CMD check`.
- Renomeia as 40 vinhetas numeradas de `NN-titulo.Rmd` para `vNN-titulo.Rmd` (e atualiza as referências internas), corrigindo os nomes inválidos em `inst/doc` apontados pelo `R CMD check --as-cran`; o conteúdo pedagógico não muda.
- Quebra linhas longas de exemplos e `\usage` em seis páginas `.Rd` (`alignment-06b`, `cca-05e`, `inference-validation`, `learning-10d`, `resampling-06a` e `geometry-06e`), eliminando os NOTEs de largura de linha do manual.
- Ajusta dois fixtures de teste para evitar condições de aviso legítimas que não eram o objeto do teste: `mixedCCA` com bloco 2×2 (aviso heurístico do `irlba`) passa a 3 variáveis por bloco; o teste de gráficos de esparsidade usa `penalty = 0.02`, que retém três componentes estimáveis neste fixture (0.05 continua coberto como caso de prefixo retido com aviso em outros testes).
- Corrige o exemplo de `cca_align()` em `man/alignment-06b.Rd` e no tópico 12B.6C: a chamada comparava um ajuste `classic` com um `ridge`, contrariando o contrato de mesmo estimador; passa a comparar dois ajustes `classic` em subconjuntos diferentes de `iris`.
- Atualiza `README.md`, `inst/documentation/RELEASE_STATUS.md`, `LOCAL_VALIDATION.md` e `cran-comments.md` para distinguir o candidato validado 0.9.3.9018 do snapshot congelado 0.9.3.9017 e manter explícitos os bloqueios científicos F06/F15 e a ausência de submissão ao CRAN.
- Nenhuma mudança de estimador, assinatura pública ou escopo científico. Correções mínimas para viabilizar a validação local e o envio ao win-builder.

# CCAflow 0.9.3.9017 (12B.6F)

- Freeze the source for local validation, reconcile the release-scope ledger, review source integrity and example locators, and correct current-facing version labels. No estimator, manual example or R test changed; no R certification.

# CCAflow 0.9.3.9016 (12B.6E)

- Match 28 bibliography records to external sources, supplement verified fields, cite four previously uncited records with scope caveats, update quick references and rebuild source-only documentation. R execution remains pending.

# CCAflow 0.9.3.9015 (12B.6D)

- Expand all 40 numbered English vignette sources with topic-specific foundations, interpretation, exercises and curated manual case references.
- Add a separate source-only HTML reading edition and a local R syntax-check protocol. No estimator, API, manual or inference policy changes; runtime remains pending.

# CCAflow 0.9.3.9014 (12B.6C)

- Curate 498 examples with source locators, teaching objectives, explicit execution conditions and expected outcomes.
- Correct scientific assumptions in selected inference, bootstrap, external assessment and optional engine examples.
- Add a topic-isolated execution ledger and preserve prior API and estimation code. R validation pending.

# CCAflow 0.9.3.9013 (12B.6B)

- Explicitly label exploratory bootstrap bounds, unverified nominal coverage and raw domain violations; retain matched-axis masking.
- Add independent Gaussian interval comparison and distinct conditional holdout correlation example. F06 remains partial.

# CCAflow 0.9.3.9012 (12B.6A)

- Bind environment probes to the source snapshot or an explicitly supplied expected version.
- Align positive bootstrap examples and plotting tests with unchanged validity thresholds; retain negative tests.
- Remove unreachable structured refit fallback; retain method-specific guard.
- Consolidate current README and archive its predecessor. R runtime validation remains pending.

# CCAflow 0.9.3.9011 (development, 12B.5)

- Reconcile package citation with DESCRIPTION and mark historical validation records.
- Harmonize guidance and source-only documentation with 12B.1–12B.4.
- No estimator or API changes; release remains blocked.

# CCAflow 0.9.3.9010 (12B.4, development)

- Inventory of declared R dependencies, explicit environment profiles and version diagnostics. CCA-Zoo requires an explicit interpreter when uninitialized and rejects incompatible API generations. No engine is certified by metadata alone.

# CCAflow 0.9.3.9009 (12B.3, development)

- Reconciled the capability registry for 29 estimators and 30 procedures, retaining the original procedure identifiers. Added MAXVAR and corrected the zoo dispatcher entry.
- Separated source exposure, method policy, claim scope, fit checks, caller assertions and package runtime verification. Bootstrap and posterior uncertainty are not certified.
- Updated capability-query regression fixtures. No public signatures or estimator algorithms changed. R execution and engine/environment validation remain pending.

# CCAflow 0.9.3.9008 (12B.2, development)

- Centralized affine coefficient verification using variable identities, preprocessing, and fitted score reconstruction. Derived representations are labelled; nonlinear and unverified engine coefficients are withheld in original-variable displays.
- Harmonized public structural associations on stored numeric inputs, including rank/copula fits; cached transformed coefficients and prediction recipes are preserved. Legacy coefficient tables, diagnostics, ranking and plots now carry interpretation scope.
- Standardized weight diagnostics use observed feature and score SDs; dual circles separate score blocks, biplot overlays disclose scaling, and tours use shared standardized coordinates or explicitly labelled loading surrogates.
- No change to the public function signatures. R execution, capability registry reconciliation, calibration and final release remain pending.

# CCAflow 0.9.3.9007 (12B.1, development)

- Legacy permutation p-values now require declared exchangeability or cyclic invariance. Component selection no longer treats suppressed p-values as zero selected dimensions.
- Legacy paired/cluster bootstrap and stability share refit and alignment ledgers, finite-draw thresholds, and weak-axis screens. Unsupported engines cannot silently replace the fitted engine.
- Plots and reports respect validity thresholds; bootstrap intervals remain exploratory, with explicit boundary/tied-root coverage warnings.
- No R runtime certification; the full weight-space audit is deferred to 12B.2.

# CCAflow 0.9.3.9006 (12A, development audit)

- Audited the public API, documentation usage, original findings, capability registry, release backlog and runtime blockers.
- Added explicit historical-validation and bootstrap-coverage warnings to the README. No estimator or API changes.
- R runtime and release certification remain pending.

# CCAflow 0.9.3.9005

* Offline standalone HTML for the 40 new English vignettes, their integrated figures, and a consolidated PDF. Source-only conversion, not knitr execution; six older vignettes preserved but not rendered here. No runtime certification.

# CCAflow 0.9.3.9004

* 40 individually editable SVG diagrams mapped to the 40 new vignettes; 40-page vector PDF. They explain the workflows and guardrails, not numerical outputs. Diagrams use a common visual template.

# CCAflow 0.9.3.9003

* 255 SVG figures from the archived independent Python draws (216 benchmark, 24 calibration, 15 learning), 255-page vector PDF, 12 quick-reference sheets and a 12-page PDF. These are not R plot renderings. Atlas coverage of other methods, experimental graphics and 3D plots remains pending.

# CCAflow 0.9.3.9002 (11B)

Forty English Rmd source vignettes: one integrative tutorial and 39 thematic drafts; six legacy vignettes preserved.

# CCAflow 0.9.3.9001 (11A)

Audit of all 166 exported functions and additional contrasting call sites across 32 help topics; examples not executed.

# CCAflow 0.9.2.9005 (10E)

Twelve case scripts, a failure-ledger runner and an optional interactive widget workflow; no R execution or real agronomic cohort.

# CCAflow 0.9.2.9004 (10D)

Learning curves over independent training sizes, Monte Carlo plots, and strict external holdout validation with fixed projections and paired disjoint IDs. Independent Python learning reference executed; no universal sample size recommendation, real external cohort or R runtime validation.

# CCAflow 0.9.2.9003 (10C)

Monte Carlo classical iid calibration runner with closed sequential tests, percentile root coverage, failure bounds and MCSE. Independent Python reference evaluates null, sparse, moderate and tied cases; boundary coverage failure is reported, not masked. Calibration of R, other designs and intervals remains pending.

# CCAflow 0.9.2.9002 (10B)

Controlled iid Gaussian benchmark runner for classical, ridge and joint shrinkage; signed holdout correlations, Monte Carlo summaries and full failure ledger. Independent Python simulation compares classical and two fixed ridge penalties. Broader scenario and engine benchmarks pending.

# CCAflow 0.9.2.9001 (10A)

Added 30 reproducible simulation families with paired identifiers, design metadata, explicit Gaussian roots and separate complete-data, conditional, marginal and lag-aligned truth. Representation-specific scenarios retain structured inputs. No calibration, method performance or R runtime is claimed.

# CCAflow 0.9.1.9005 (09E)

Added descriptive unregularized MAXVAR GCCA and observed multiblock score association tables; validated paired block shape and identifiers, recorded RGCCA effective dimensions per block. TGCCA and multiCCA external engines, regularized MAXVAR, inference and multiblock raw projection remain unvalidated or pending.

# CCAflow 0.9.1.9004 (09D)

Fixed-grid functional QR recipe, strict integer lags and explicit repeated-cell exclusions, tensor shape checks and raw structured projection; generic structured/mixed inference blocked. Mixed latent and observed proxy scores labelled separately. Irregular grids, raw-data design-specific resampling and external mixed engine validation remain pending.

# CCAflow 0.9.1.9003

- Separate kernel feature metrics, validate kernel parameters, distinguish model covariance roots from observed correlations, report EM likelihood decreases, repair singleton posterior loading shapes, store draw indices and divergence counts, enforce finite encoder shapes and signs at prediction, add Zoo dispatcher. Full Stan, Python and EM runtime validation pending; posterior axes are not identified.

# CCAflow 0.9.1.9002

- Fit resistant sparse directions from resistant scatter pseudo-data; scores remain raw affine projections. New empirical maps reproduce tied training ranks exactly; legacy maps retain the previous prediction behavior. MCD and alternative resistant kernel objective remain unvalidated.

# CCAflow 0.9.1.9001

- Correct deflation-to-input coefficient maps and distinguish direction support from effective coefficient support. Alternating elastic-net regressions now use correlated-design L2, instead of scalar cancellation. PMA unchanged; no optimality or sparse-selection calibration claimed.

# CCAflow 0.9.0 (08E)

- Validated projection frames, fixed-scale Plotly animation and staged self-contained HTML / static PDF, SVG, PNG export.

# CCAflow 0.9.0.9004 (08D)

- Bootstrap importance/rank distributions, failure-bound frequencies and rank probability heatmaps with explicit missingness.

# CCAflow 0.9.0.9003 (08C)

- Empirical 2D/3D uncertainty geometry, cloud and mesh rendering; no calibrated confidence or prediction coverage.

# CCAflow 0.9.0.9002 (08B)

- Plotly scores, association vectors and clustering including supplementary rows; ellipsoid rendering remains 08C.

# CCAflow 0.9.0.9001 (08A)

- Explicit single-block score axes, correlation vectors, orthogonality-gated circle and separate-scale paired panels.

# CCAflow 0.8.0.9005 (07E)

- Internal metrics on classified rows; coverage, ARI, pair Jaccard and coassociation stability. No automatic winner.

# CCAflow 0.8.0.9004 (07D)

- Gaussian mixtures and FANNY; pairwise coassociation, coverage-aware consensus and fixed-reference bootstrap for supported core fits. Experimental bootstrap remains pending.

# CCAflow 0.8.0.9003 (07C)

- PAM, DBSCAN, HDBSCAN and normalized spectral clustering; method ledger and noise coverage; no automatic winner.

# CCAflow 0.8.0.9002 (07B)

- Treatment-mean clustering for simple, weighted and adjusted means; supplementary projections for simple/weighted only. Adjusted replicate projection remains pending.

# CCAflow 0.8.0.9001

- Descriptive individual score clustering in X, Y or joint space; K-means and three hierarchical linkages; explicit scaling and membership IDs.

# CCAflow 0.7.0.9005

- Fixed-reference standardized score projections, empirical ellipsoids and aligned loading vectors; descriptive subspace angles and distance, no calibrated confidence or prediction regions.

# CCAflow 0.7.0.9004

- Bootstrap importance, pointwise percentile ranges, rank and selection frequencies, sign stability and consensus; weak axes and failed draws explicitly retained.

# CCAflow 0.7.0.9003

- Pointwise percentile/basic intervals with failure denominators; full classical no-nuisance sequential permutation and closure; Wilks truncation guard; cyclic shift restrictions. Complex designs, nuisance permutation, BCa and calibration pending.

# CCAflow 0.7.0.9002

- Optimal assignment, joint signs, principal angles, Procrustes geometry and weak-axis masking in new bootstrap API; legacy matching upgraded.

# CCAflow 0.7.0.9001

- Six paired sampling schemes and core refit ledger; complex experimental estimands remain blocked.

# CCAflow 0.6.0

- Phase 05E: Tabelas longas e amplas, heatmaps, bump charts, posições consensuais e contagens de seleção. Runtime validation pending.

# CCAflow 0.6.0.9004

- Phase 05D: Consenso por média, mediana, Borda, pesos e Pareto; concordância de Spearman, Kendall, Jaccard e W. Runtime validation pending.

# CCAflow 0.6.0.9003

- Phase 05C: Ranking individual por bloco e dimensão, direção explícita, empates e universo fixo. Runtime validation pending.

# CCAflow 0.6.0.9002

- Phase 05B: Sensibilidade a limiares, persistência contínua exata e em grade, curvas e heatmaps de classificação. Runtime validation pending.

# CCAflow 0.6.0.9001

- Phase 05A: Biblioteca de critérios de seleção por componente ou acumulada, seis operadores e consenso lógico com estados verdadeiros, falsos e desconhecidos. Runtime validation pending.

# CCAflow 0.5.0.9005

- Phase 04E: Importância descritiva de grupos e blocos e comparação entre métodos de CCA emparelhada, preservando os denominadores e os espaços de representação. Runtime validation pending.

# CCAflow 0.5.0.9004

- Phase 04D: Importância externa por permutação marginal ou dentro de estratos fornecidos e por exclusão com reajuste. Restrita a CCA clássica, ridge e shrinkage ordinárias; importância condicional geral permanece parcial. Runtime validation pending.

# CCAflow 0.5.0.9003

- Phase 04C: Importância acumulada por pesos iguais, quadrado das correlações observadas ou pesos explícitos. Métricas descritivas, sem interpretação como variância aditiva. Runtime validation pending.

# CCAflow 0.5.0.9002

- Phase 04B: Contribuições relativas, comunalidade conjunta por projeção e redundância cruzada direta. Correção dos campos legados nos novos ajustes; objetos serializados anteriores permanecem inalterados. Runtime validation pending.

# CCAflow 0.5.0.9001

- Phase 04A: Tabela de pesos, coeficientes brutos e padronizados, cargas diretas e cruzadas, quadrados e quatro geometrias gráficas. Sem inferência ou ranking nesta etapa. Runtime validation pending.

# CCAflow 0.4.0.9005

- Phase 03E: Estratos aninhados descritivos e médias marginais univariadas por interceptos aleatórios (lme4 opcional). Entrega parcial: inclinações aleatórias, covariâncias residuais complexas, inferência por estrato e propagação conjunta não implementadas. Runtime validation pending.

# CCAflow 0.4.0.9004

- Phase 03D: Decomposição sequencial ortogonal e CCA entre/dentro de unidades. Efeitos categóricos na ordem indicada; ponderação por linha, sem inferência de delineamento. Runtime validation pending.

# CCAflow 0.4.0.9003

- Phase 03C: see audit/03C/REPORT.md. Runtime validation pending.

# CCAflow 0.4.0.9002

- Phase 03B: see audit/03B/REPORT.md. Runtime validation pending.

# CCAflow 0.4.0.9001

- Phase 03A: see audit/03A/REPORT.md. Runtime validation pending.

# CCAflow 0.3.0

- Phase 02E: see audit/02E/REPORT.md for changes and validation limits.

# CCAflow 0.3.0.9004

- Phase 02D: see audit/02D/REPORT.md for changes and validation limits.

# CCAflow 0.3.0.9003

- Phase 02C: see audit/02C/REPORT.md for changes and validation limits.

# CCAflow 0.3.0.9002

* Phase 02B: Explicit paired observations, keyed metadata, train-only recipe and rank diagnostics. Runtime validation pending.

# CCAflow 0.3.0.9001

* Phase 02A: Additive S3 structural inspection and explicit schema migration. Runtime validation pending.

# CCAflow 0.2.0.9005

* Phase 01E: Consolidated roadmap, traceability, architecture and proposed object contracts; no estimator changes. Runtime validation pending.

# CCAflow 0.2.0.9004

* Phase 01D: static method/procedure compatibility registry, proposed capability contract and acceptance scenarios; no estimator or public API changes. See `audit/01D/REPORT.md`.

# CCAflow 0.2.0.9003

* Phase 01C: targeted mathematical audit; 19 findings and 24 independent numerical properties/counterexamples. No estimator or API changes; see `audit/01C/REPORT.md`. R runtime validation pending.

# CCAflow 0.2.0.9002

* Phase 01B: targeted literature review, 14 added bibliography entries, 18 traceable requirements and ecosystem comparison. No estimator or API changes. Runtime validation pending.

# CCAflow 0.2.0.9001

- Phase 01A: freeze and audit the supplied 0.2.0 source; preserve all estimators, exports, S3 methods, documentation and existing tests.
- Record original checksum discrepancies and regenerate a snapshot manifest. No runtime validation or numerical changes are claimed. See `audit/01A/REPORT.md`.

# CCAflow 0.2.0

- Added `cca_weight_diagnostics()` (with `print()` and `plot()` S3 methods) to compare standardized weights against canonical loadings and cross-loadings, quantify block VIF (with automatic ridge regularization when collinear or high-dimensional), and flag sign inversions and suppressor variables.
- Added seven bipolar weight-participation visualizations to `cca_plot()` (`"suppressor"`, `"bipolar_lollipop"`, `"weight_vs_loading"` / `"tornado"`, `"synoptic_heatmap"`, `"heliograph"`, `"bipolar_balance"`, and `"heliograph_panel"` via optional `patchwork`), plus optional label collision avoidance via `ggrepel`.
- Extended `cca_plot()` for `"coefficients"`, `"sparsity"`, and `cca_bootstrap` objects with `components`, `block = c("x", "y", "both")`, `style = c("dot", "lollipop")`, `polarity_color`, `sparsity_mode`, `highlight_zero`, `variable_labels`, `vif_cap`, `squish`, `order_by_component`, and `metric` arguments.
- Added `cca_table(fit, "participation")` and `cca_report(..., extra_figures = FALSE)` (`extra_figures = TRUE` exports `bipolar_lollipop`, `suppressor`, and `synoptic_heatmap`).
- Enforced explicit guardrails rejecting kernel models for original-variable weight diagnostics and rejecting `interactive = TRUE` for polar heliograph plots.

# CCAflow 0.1.1

Corrections reported by the audited tutorial study (see the study's
RELATORIO-AO-AUTOR.md). Each item is covered by a regression test.

## Silent failures

* `cca_validate()`, `cca_validate_time()`, `cca_validate_grouped()`, `cca_tune()`,
  `cca_nested_cv()` and `cca_compare()` now reject an unknown `method` name instead
  of returning an empty but legitimate-looking result, and warn when no fold
  produced a usable fit. `cca_compare()` names the method it recorded as `NA`.
* `cca_kernel()` warns when a canonical correlation lands within `1e-4` of the
  ceiling, which with a wide radial kernel indicates memorisation; the message names
  the observed value. `gamma_x`/`gamma_y` are documented accordingly.
* `cca_kernel_gcca()` requires the documented repeated-measures block form (a list
  with one matrix per subject) instead of silently reading `n` as rows x columns.

## Reproducibility and audit trail

* `cca_robust()`, `cca_mcd()`, `cca_robust_sparse()` and `cca_robust_kernel()`
  accept `seed`, because the MCD engines draw random subsets. The seed is recorded
  in `tuning` and in `refit_params`.
* `cca_sparse(engine = "auto")` reports which engine it selected and warns that the
  penalty scale differs between engines.
* `cca_rgcca()` records the effective `tau` and the effective `ncomp`, and warns when
  the requested number of components is reduced by the block rank.

## Outputs that did not happen

* `plot(<cca_bootstrap>, quantity = "loading" | "cross_loading" | "weight")` now
  draws: the interval layer used column names produced by named `quantile()` values
  (`lower.2.5.`), which no longer happens.
* `cca_plot(fit, "scree", bootstrap = bt)` and `cca_report(bootstrap = bt,
  include_figures = TRUE)` now produce their figure and their file: the interval
  layer no longer inherits the base plot's `correlation` aesthetic.
* `cca_plot()` serves inference and validation objects (bootstrap, validation,
  permutation, comparison, tuning, stability, robust comparison) through the same
  figure helpers as their `plot()` methods, so the documented figure kinds are
  reachable from one entry point without a second round trip.
* `cca_plot()` gains `type = "communality"` for fitted objects, the one figure kind
  that had no route, and an inference key applied to a fit now points at the object
  to build first. A companion object (`bootstrap =`, `permutation =`) that the
  requested type cannot use warns instead of being ignored in silence.
* `cca_export()` refuses plotly widgets with an explicit message instead of an
  obscure device error.
* `cca_grand_tour()` gains `print()` and `plot()` methods; the plot method points to
  `cca_tour()`/`cca_tour_render()` because a grand tour has no fixed frame set.

## Interface and messages

* `predict()` methods require paired blocks with the same number of rows and name the
  expected number of variables when the block does not match.
* `cca_robust_sparse()` and the sparse family report the penalties when sparsity
  removes every weight, instead of a generic 'no finite component' error.
* `cca_repeated()` names missing columns; `cca_tour_keyframes()` warns when
  `strategy = "objective"` has no objective trace to use.
* `cca_multiblock_cv()` no longer leaks the engine's `extra argument 'connection'`
  warning, and `cca_multiblock_stability(type = "stability")` explains that a
  sparse fit from `cca_sgcca()` is required.
* Deprecated `geom_errorbarh()` replaced by `geom_errorbar(orientation = "y")`.

# CCAflow 0.1.0

Initial comprehensive development release.

- Added a common object model for two-block CCA, interpretation quantities, diagnostics, inference, resampling, validation, teaching, visualization, and reporting.
- Added classical, ridge, shrinkage, sparse, elastic, group-sparse, resistant, rank, copula, kernel, mixed-data adapter, probabilistic, Bayesian adapter, deep adapter, functional, dynamic, repeated, multiway, GCCA/RGCCA/SGCCA/TGCCA, and multiple kernel/functional workflows.
- Added an optional CCA-Zoo bridge through `reticulate` for already configured linear, nonparametric/kernel, and probabilistic Python estimators; Python environments are never installed or modified automatically.
- Added training-versus-generalization safeguards, nested cross-validation, time-respecting validation, group-preserving validation, cluster bootstrap, and time-aware circular-shift permutation.
- Added canonical tours, guided tours, keyframe extraction, interactive exploration, and publication-ready figures/tables.
- Added six vignettes, automated tests, a local validation protocol, references, reporting template, and cheatsheet blueprint.
