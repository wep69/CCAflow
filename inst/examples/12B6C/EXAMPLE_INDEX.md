# CCAflow 12B.6C: curated example catalogue

Three selected use cases for every exported function. The source locator points to the exact Rd topic and line. Cases share topic setup; a different case is not necessarily an independent statistical replicate. No R evaluation was performed. See the CSV for exact calls, guard conditions, source context and expected behavior.

## `cca_prepare`

- **cca_prepare-01**: Default paired centering and scaling. `diagnostics.Rd:117`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_prepare-02**: Uncentered standardized botanical data. `diagnostics.Rd:119`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_prepare-03**: Centered unscaled vehicle measurements. `diagnostics.Rd:121`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_audit`

- **cca_audit-01**: Synthetic agronomic blocks. `diagnostics.Rd:49`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_audit-02**: Botanical paired measurements. `diagnostics.Rd:50`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_audit-03**: Vehicle measurements with differing units. `diagnostics.Rd:51`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_recommend`

- **cca_recommend-01**: Nonlinear association flag. `diagnostics.Rd:83`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_recommend-02**: Mixed-data flag. `diagnostics.Rd:84`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_recommend-03**: High-dimensional and contamination flags. `diagnostics.Rd:85`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_set_metadata`

- **cca_set_metadata-01**: Attach treatment groups. `diagnostics.Rd:94`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_set_metadata-02**: Attach unique observation IDs. `diagnostics.Rd:98`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_set_metadata-03**: Attach supplementary vehicle attributes. `diagnostics.Rd:102`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_version_info`

- **cca_version_info-01**: Inspect fundamental dependency versions. `diagnostics.Rd:107`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_version_info-02**: Inspect optional graphics metadata. `diagnostics.Rd:110`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_version_info-03**: Capture environment and tool metadata. `diagnostics.Rd:113`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_fit`

- **cca_fit-01**: Dispatch classical estimator. `core-methods.Rd:96`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_fit-02**: Dispatch high-dimensional ridge. `core-methods.Rd:98`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_fit-03**: Dispatch nonlinear kernel. `core-methods.Rd:101`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_classic`

- **cca_classic-01**: Simulated linear association. `core-methods.Rd:106`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_classic-02**: Synthetic agronomic association. `core-methods.Rd:108`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_classic-03**: Observed botanical association. `core-methods.Rd:110`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_ridge`

- **cca_ridge-01**: High-dimensional regularization. `core-methods.Rd:116`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_ridge-02**: Near-collinear variables. `core-methods.Rd:119`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_ridge-03**: Observed vehicle scales. `core-methods.Rd:122`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_shrinkage`

- **cca_shrinkage-01**: Automatic shrinkage in high dimensions. `core-methods.Rd:127`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_shrinkage-02**: Fixed intensities under collinearity. `core-methods.Rd:129`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_shrinkage-03**: Observed vehicle blocks. `core-methods.Rd:132`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_sparse`

- **cca_sparse-01**: High-dimensional sparse direction. `core-methods.Rd:136`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_sparse-02**: Synthetic sparse signal. `core-methods.Rd:139`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_sparse-03**: Collinearity with explicit engine. `core-methods.Rd:142`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_elastic`

- **cca_elastic-01**: High-dimensional L1 penalty. `core-methods.Rd:148`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_elastic-02**: Sparse signal with combined L1/L2. `core-methods.Rd:151`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_elastic-03**: Near-collinear signal. `core-methods.Rd:154`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_group_sparse`

- **cca_group_sparse-01**: Grouped high-dimensional inputs. `core-methods.Rd:161`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_group_sparse-02**: Grouped sparse generator. `core-methods.Rd:168`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_group_sparse-03**: Grouped collinear variables. `core-methods.Rd:174`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_rank`

- **cca_rank-01**: Linear reference under rank transformation. `core-methods.Rd:180`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_rank-02**: Synthetic soil and plant data. `core-methods.Rd:182`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_rank-03**: Botanical rank association. `core-methods.Rd:184`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_copula`

- **cca_copula-01**: Gaussian-score transformation of simulated data. `core-methods.Rd:190`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_copula-02**: Agronomic transformed association. `core-methods.Rd:192`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_copula-03**: Vehicle transformed association. `core-methods.Rd:194`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_nonlinear`

- **cca_nonlinear-01**: Kernel dispatch. `core-methods.Rd:198`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_nonlinear-02**: Rank dispatch. `core-methods.Rd:201`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_nonlinear-03**: Copula dispatch. `core-methods.Rd:204`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_robust`

- **cca_robust-01**: Contamination sensitivity. `core-methods.Rd:209`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_robust-02**: Heavy-tailed data. `core-methods.Rd:211`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_robust-03**: Synthetic agricultural reference. `core-methods.Rd:213`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_mcd`

- **cca_mcd-01**: MCD under contamination. `core-methods.Rd:218`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_mcd-02**: MCD under heavy tails. `core-methods.Rd:220`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_mcd-03**: MCD on synthetic agricultural data. `core-methods.Rd:222`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_robust_sparse`

- **cca_robust_sparse-01**: Contamination and sparsity. `core-methods.Rd:227`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_robust_sparse-02**: Heavy tails and sparsity. `core-methods.Rd:230`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_robust_sparse-03**: Agronomic sparse representation. `core-methods.Rd:233`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_robust_kernel`

- **cca_robust_kernel-01**: Contaminated nonlinear representation. `core-methods.Rd:238`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_robust_kernel-02**: Heavy-tailed nonlinear representation. `core-methods.Rd:241`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_robust_kernel-03**: Agronomic nonlinear representation. `core-methods.Rd:244`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_robust_compare`

- **cca_robust_compare-01**: Compare under injected outliers. `diagnostics.Rd:88`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_robust_compare-02**: Compare under heavy tails. `diagnostics.Rd:89`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_robust_compare-03**: Compare on agricultural reference. `diagnostics.Rd:90`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_diagnose`

- **cca_diagnose-01**: Classical fit diagnostics. `diagnostics.Rd:54`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_diagnose-02**: Resistant fit diagnostics. `diagnostics.Rd:56`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_diagnose-03**: Kernel score diagnostics. `diagnostics.Rd:58`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_kernel`

- **cca_kernel-01**: RBF on nonmonotone association. `core-methods.Rd:249`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_kernel-02**: Linear kernel reference. `core-methods.Rd:251`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_kernel-03**: Polynomial kernel on agricultural blocks. `core-methods.Rd:253`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_probabilistic`

- **cca_probabilistic-01**: Synthetic agriculture latent covariance. `advanced-methods.Rd:61`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_probabilistic-02**: Botanical covariance model. `advanced-methods.Rd:65`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_probabilistic-03**: Vehicle covariance model. `advanced-methods.Rd:68`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_bayes`

- **cca_bayes-01**: One-dimensional agricultural Stan smoke fit. `advanced-methods.Rd:76`. Profile: `OPT_IN_DONTRUN`. Expected: `RETURN`.
- **cca_bayes-02**: Two-dimensional botanical Stan smoke fit. `advanced-methods.Rd:80`. Profile: `OPT_IN_DONTRUN`. Expected: `RETURN`.
- **cca_bayes-03**: Vehicle Stan smoke fit. `advanced-methods.Rd:82`. Profile: `OPT_IN_DONTRUN`. Expected: `RETURN`.

## `cca_deep`

- **cca_deep-01**: Linear callback with explicit transform. `advanced-methods.Rd:106`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_deep-02**: Fit-only callback on botanical data. `advanced-methods.Rd:110`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_deep-03**: Fit-only callback on unequal vehicle block widths. `advanced-methods.Rd:114`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_zoo`

- **cca_zoo-01**: Explicit Python bridge on synthetic agriculture. `advanced-methods.Rd:123`. Profile: `OPT_IN_DONTRUN`. Expected: `RETURN`.
- **cca_zoo-02**: One-dimensional botanical bridge. `advanced-methods.Rd:126`. Profile: `OPT_IN_DONTRUN`. Expected: `RETURN`.
- **cca_zoo-03**: Vehicle bridge with unequal block widths. `advanced-methods.Rd:129`. Profile: `OPT_IN_DONTRUN`. Expected: `RETURN`.

## `cca_mixed`

- **cca_mixed-01**: Binary/binary blocks. `advanced-methods.Rd:138`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_mixed-02**: Continuous treatment of zero-inflated blocks. `advanced-methods.Rd:142`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_mixed-03**: Continuous/binary mixed blocks. `advanced-methods.Rd:150`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_functional`

- **cca_functional-01**: Simulated curves and supplied grids. `advanced-methods.Rd:156`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_functional-02**: Sinusoidal noisy curves. `advanced-methods.Rd:163`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_functional-03**: Polynomial curves with ridge. `advanced-methods.Rd:170`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_dynamic`

- **cca_dynamic-01**: One-step lag on ordered economic data. `advanced-methods.Rd:176`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_dynamic-02**: Zero-lag weather association. `advanced-methods.Rd:180`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_dynamic-03**: Two-step lag on simulated autoregressive data. `advanced-methods.Rd:194`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_repeated`

- **cca_repeated-01**: Synthetic agricultural occasions. `advanced-methods.Rd:207`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_repeated-02**: Latent subject effects and four occasions. `advanced-methods.Rd:222`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_repeated-03**: Simulated repeated botanical measurements. `advanced-methods.Rd:234`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_multiway`

- **cca_multiway-01**: Independent tensors with one ridge dimension. `advanced-methods.Rd:244`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_multiway-02**: Shared latent tensors with two ridge dimensions. `advanced-methods.Rd:251`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_multiway-03**: Small full-rank matricized classical fit. `advanced-methods.Rd:258`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_gcca`

- **cca_gcca-01**: Three simulated blocks. `multiblock.Rd:74`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_gcca-02**: Botanical multiblock representation. `multiblock.Rd:77`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_gcca-03**: Vehicle multiblock representation. `multiblock.Rd:80`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_rgcca`

- **cca_rgcca-01**: Simulated multiblock association. `multiblock.Rd:83`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_rgcca-02**: USArrests multiblock representation. `multiblock.Rd:86`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_rgcca-03**: Agricultural multiblock representation. `multiblock.Rd:89`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_sgcca`

- **cca_sgcca-01**: Sparse simulated multiblock. `multiblock.Rd:92`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_sgcca-02**: Sparse vehicle multiblock. `multiblock.Rd:95`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_sgcca-03**: Sparse agricultural multiblock. `multiblock.Rd:98`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_tgcca`

- **cca_tgcca-01**: Tensor engine smoke on simulated blocks. `multiblock.Rd:106`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_tgcca-02**: Tensor engine smoke on botanical blocks. `multiblock.Rd:109`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_tgcca-03**: Tensor engine smoke on USArrests blocks. `multiblock.Rd:112`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_kernel_gcca`

- **cca_kernel_gcca-01**: Kernel repeated-curve representation. `multiblock.Rd:121`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_kernel_gcca-02**: Fourier functional basis. `multiblock.Rd:129`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_kernel_gcca-03**: B-spline basis and supplied grid. `multiblock.Rd:136`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_multiblock_tune`

- **cca_multiblock_tune-01**: Tune RGCCA tau. `multiblock.Rd:143`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_multiblock_tune-02**: Tune number of components. `multiblock.Rd:147`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_multiblock_tune-03**: Kernel multiblock grid search. `multiblock.Rd:155`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_multiblock_cv`

- **cca_multiblock_cv-01**: Predict third simulated block. `multiblock.Rd:163`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_multiblock_cv-02**: Predict first vehicle block. `multiblock.Rd:167`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_multiblock_cv-03**: Predict second agricultural block. `multiblock.Rd:171`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_multiblock_stability`

- **cca_multiblock_stability-01**: Regularized multiblock bootstrap. `multiblock.Rd:179`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_multiblock_stability-02**: Sparse selection stability. `multiblock.Rd:183`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_multiblock_stability-03**: One-dimensional botanical bootstrap. `multiblock.Rd:187`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_infer`

- **cca_infer-01**: Synthetic agricultural classical inference illustration. `inference-validation.Rd:68`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_infer-02**: Botanical asymptotic output illustration. `inference-validation.Rd:70`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_infer-03**: Vehicle asymptotic output illustration. `inference-validation.Rd:72`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_permutation`

- **cca_permutation-01**: Sequential classical closure under iid simulation. `inference-validation.Rd:77`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_permutation-02**: Global fixed ridge permutation under iid simulation. `inference-validation.Rd:82`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_permutation-03**: Diagnostic observed-data permutation without p-values. `inference-validation.Rd:86`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_permutation_time`

- **cca_permutation_time-01**: Economic shift diagnostic. `inference-validation.Rd:92`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_permutation_time-02**: Weather shift diagnostic. `inference-validation.Rd:96`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_permutation_time-03**: Autoregressive shift diagnostic. `inference-validation.Rd:106`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_bootstrap`

- **cca_bootstrap-01**: Exploratory classical bootstrap. `inference-validation.Rd:111`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_bootstrap-02**: Deliberate suppression with 19 draws. `inference-validation.Rd:114`. Profile: `NORMAL_TOPIC`. Expected: `RETURN_SUPPRESSION_ASSERTION_IN_TOPIC`.
- **cca_bootstrap-03**: High-dimensional fixed ridge bootstrap. `inference-validation.Rd:118`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_bootstrap_grouped`

- **cca_bootstrap_grouped-01**: Equal-size independent simulated clusters. `inference-validation.Rd:133`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_bootstrap_grouped-02**: Unequal-size independent simulated clusters. `inference-validation.Rd:140`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_bootstrap_grouped-03**: Reject one numeric cluster. `inference-validation.Rd:143`. Profile: `NORMAL_TOPIC`. Expected: `EXPECTED_ERROR`.

## `cca_stability`

- **cca_stability-01**: Classical effective coefficients. `inference-validation.Rd:149`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_stability-02**: Internal sparse effective coefficients. `inference-validation.Rd:153`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_stability-03**: High-dimensional ridge effective coefficients. `inference-validation.Rd:157`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_weight_diagnostics`

- **cca_weight_diagnostics-01**: Agronomic classical weight diagnostics. `diagnostics.Rd:62`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_weight_diagnostics-02**: High-dimensional ridge diagnostics. `diagnostics.Rd:70`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_weight_diagnostics-03**: Vehicle inflation threshold. `diagnostics.Rd:76`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_select_components`

- **cca_select_components-01**: Wilks decision illustration. `inference-validation.Rd:163`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_select_components-02**: Sequential iid permutation decision. `inference-validation.Rd:169`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_select_components-03**: CV-based dimension choice. `inference-validation.Rd:173`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_validate`

- **cca_validate-01**: Classical fixed estimator folds. `inference-validation.Rd:179`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_validate-02**: High-dimensional ridge folds. `inference-validation.Rd:184`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_validate-03**: Nonlinear kernel folds. `inference-validation.Rd:190`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_validate_time`

- **cca_validate_time-01**: Economic rolling origin. `inference-validation.Rd:197`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_validate_time-02**: Weather rolling origin. `inference-validation.Rd:201`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_validate_time-03**: Autoregressive rolling origin. `inference-validation.Rd:211`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_validate_grouped`

- **cca_validate_grouped-01**: Balanced simulated clusters. `inference-validation.Rd:216`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_validate_grouped-02**: Unequal simulated clusters. `inference-validation.Rd:219`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_validate_grouped-03**: Species-level transfer diagnostic. `inference-validation.Rd:223`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_nested_cv`

- **cca_nested_cv-01**: High-dimensional nested ridge tuning. `inference-validation.Rd:231`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_nested_cv-02**: Synthetic agricultural nested ridge tuning. `inference-validation.Rd:236`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_nested_cv-03**: Vehicle nested ridge tuning. `inference-validation.Rd:240`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_tune`

- **cca_tune-01**: High-dimensional penalty grid. `inference-validation.Rd:248`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_tune-02**: Agronomic penalty grid. `inference-validation.Rd:253`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_tune-03**: Vehicle penalty grid. `inference-validation.Rd:257`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_compare`

- **cca_compare-01**: High-dimensional linear/sparse comparison. `inference-validation.Rd:263`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_compare-02**: Nonlinear method comparison. `inference-validation.Rd:269`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_compare-03**: Agricultural classical and regularized comparison. `inference-validation.Rd:275`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_simulate`

- **cca_simulate-01**: Linear generator and truth. `teaching-tours.Rd:79`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_simulate-02**: High-dimensional generator dimensions. `teaching-tours.Rd:83`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_simulate-03**: Three-block generator. `teaching-tours.Rd:87`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_agri_data`

- **cca_agri_data-01**: Inspect generated variable names and treatment labels. `teaching-tours.Rd:96`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_agri_data-02**: Descriptive treatment means. `teaching-tours.Rd:102`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_agri_data-03**: Fixed train and supplementary projection. `teaching-tours.Rd:106`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_teach`

- **cca_teach-01**: Introductory narrative. `teaching-tours.Rd:68`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_teach-02**: Intermediate narrative. `teaching-tours.Rd:72`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_teach-03**: Advanced narrative. `teaching-tours.Rd:75`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_tour`

- **cca_tour-01**: Agricultural X projection. `teaching-tours.Rd:114`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_tour-02**: Botanical Y projection. `teaching-tours.Rd:117`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_tour-03**: Simulated linear X projection. `teaching-tours.Rd:120`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_grand_tour`

- **cca_grand_tour-01**: Agricultural X grand tour. `teaching-tours.Rd:125`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_grand_tour-02**: Botanical X grand tour. `teaching-tours.Rd:126`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_grand_tour-03**: Vehicle Y grand tour. `teaching-tours.Rd:127`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_guided_tour`

- **cca_guided_tour-01**: Agricultural X guided path. `teaching-tours.Rd:134`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_guided_tour-02**: Botanical Y guided path. `teaching-tours.Rd:137`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_guided_tour-03**: Simulated linear guided path. `teaching-tours.Rd:140`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_basis_tour`

- **cca_basis_tour-01**: Agricultural start-to-end basis. `teaching-tours.Rd:145`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_basis_tour-02**: Classical-to-resistant common-data basis. `teaching-tours.Rd:152`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_basis_tour-03**: Botanical start-to-end basis. `teaching-tours.Rd:158`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_compare_tour`

- **cca_compare_tour-01**: Agricultural classical versus ridge. `teaching-tours.Rd:164`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_compare_tour-02**: Simulated linear classical versus ridge. `teaching-tours.Rd:168`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_compare_tour-03**: Vehicle classical versus ridge. `teaching-tours.Rd:172`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_outlier_tour`

- **cca_outlier_tour-01**: Contaminated X projection. `teaching-tours.Rd:177`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_outlier_tour-02**: Heavy-tailed Y projection. `teaching-tours.Rd:182`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_outlier_tour-03**: Agricultural reference projection. `teaching-tours.Rd:185`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_tour_keyframes`

- **cca_tour_keyframes-01**: Evenly spaced frames. `teaching-tours.Rd:189`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_tour_keyframes-02**: Objective-guided selection. `teaching-tours.Rd:192`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_tour_keyframes-03**: Static plot keyframes. `teaching-tours.Rd:196`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_tour_render`

- **cca_tour_render-01**: Single static frame. `teaching-tours.Rd:202`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_tour_render-02**: Grouped static frame. `teaching-tours.Rd:204`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_tour_render-03**: Optional spinifex renderer. `teaching-tours.Rd:210`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_explorer`

- **cca_explorer-01**: Agronomic first axis. `teaching-tours.Rd:216`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_explorer-02**: Botanical second axis and top two variables. `teaching-tours.Rd:218`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_explorer-03**: Vehicle first axis and top three variables. `teaching-tours.Rd:220`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_plot`

- **cca_plot-01**: Canonical spectrum. `publication.Rd:55`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_plot-02**: Fitted scores. `publication.Rd:56`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_plot-03**: Classical structural correlation circle. `publication.Rd:57`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `theme_cca_publication`

- **theme_cca_publication-01**: Default typography. `publication.Rd:127`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **theme_cca_publication-02**: Larger typography. `publication.Rd:128`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **theme_cca_publication-03**: Compact grid style. `publication.Rd:129`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_palette`

- **cca_palette-01**: Eight categorical colors. `publication.Rd:134`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_palette-02**: Five grayscale colors. `publication.Rd:137`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_palette-03**: Three group colors. `publication.Rd:140`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_export`

- **cca_export-01**: Single-column PDF. `publication.Rd:148`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_export-02**: Double-column TIFF. `publication.Rd:151`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_export-03**: SVG vector export. `publication.Rd:154`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_table`

- **cca_table-01**: Observed correlations. `publication.Rd:161`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_table-02**: Coefficients and weight-space restrictions. `publication.Rd:163`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_table-03**: Structural loadings. `publication.Rd:165`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_report`

- **cca_report-01**: Exploratory bootstrap report. `publication.Rd:197`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_report-02**: External validation and permutation diagnostic report. `publication.Rd:206`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_report-03**: Kernel association report. `publication.Rd:212`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_object_schema`

- **cca_object_schema-01**: Classical fitted object. `object-schema.Rd:21`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_object_schema-02**: Prepared paired blocks. `object-schema.Rd:25`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_object_schema-03**: Kernel representation space. `object-schema.Rd:29`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_upgrade_object`

- **cca_upgrade_object-01**: Upgrade fitted classical object. `object-schema.Rd:22`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_upgrade_object-02**: Upgrade prepared blocks. `object-schema.Rd:26`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_upgrade_object-03**: Upgrade kernel object. `object-schema.Rd:30`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_prepare_design`

- **cca_prepare_design-01**: Explicit paired IDs. `design-preparation.Rd:34`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_prepare_design-02**: Repeated plot/time metadata. `design-preparation.Rd:38`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_prepare_design-03**: Matched IDs and complete-case trace. `design-preparation.Rd:43`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_apply_recipe`

- **cca_apply_recipe-01**: Transform full X block. `design-preparation.Rd:35`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_apply_recipe-02**: Transform supplementary Y subset. `design-preparation.Rd:40`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_apply_recipe-03**: Match and transform both blocks. `design-preparation.Rd:46`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_canonical_metrics`

- **cca_canonical_metrics-01**: Observed classical score correlation. `canonical-metrics.Rd:13`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_canonical_metrics-02**: Ridge optimization objective. `canonical-metrics.Rd:14`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_canonical_metrics-03**: Joint shrinkage PSD diagnostic. `canonical-metrics.Rd:15`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_capabilities`

- **cca_capabilities-01**: Classical Wilks policy. `capabilities.Rd:27`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_capabilities-02**: Ridge iid bootstrap policy. `capabilities.Rd:28`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_capabilities-03**: Kernel input-weight restrictions. `capabilities.Rd:29`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_fit_prepared`

- **cca_fit_prepared-01**: Classical prepared blocks. `capabilities.Rd:31`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_fit_prepared-02**: Ridge prepared blocks. `capabilities.Rd:32`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_fit_prepared-03**: Joint shrinkage prepared blocks. `capabilities.Rd:33`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_refit`

- **cca_refit-01**: Classical subset refit. `capabilities.Rd:35`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_refit-02**: Ridge refit with penalty override. `capabilities.Rd:36`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_refit-03**: Shrinkage refit with intensity override. `capabilities.Rd:37`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_validation_audit`

- **cca_validation_audit-01**: IID split ledger. `validation-audit.Rd:13`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_validation_audit-02**: Grouped split ledger. `validation-audit.Rd:15`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_validation_audit-03**: Rolling-origin ledger. `validation-audit.Rd:16`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_means`

- **cca_means-01**: Species means as descriptive aggregates. `experimental.Rd:28`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_means-02**: Alternative five-group batch means. `experimental.Rd:38`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_means-03**: Fifteen-group illustrative means. `experimental.Rd:39`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_experimental`

- **cca_experimental-01**: Mean-level ridge. `experimental.Rd:29`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_experimental-02**: Individual-level estimand. `experimental.Rd:31`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_experimental-03**: Fifteen-group two-dimensional ridge. `experimental.Rd:40`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_project_experimental`

- **cca_project_experimental-01**: Project replicates to three-group ridge means. `experimental.Rd:30`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_project_experimental-02**: Project replicates to fifteen-group ridge means. `experimental.Rd:41`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_project_experimental-03**: Project replicates to classical mean fit. `experimental.Rd:42`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_weighted_means`

- **cca_weighted_means-01**: Weights from metadata column. `experimental-adjustment.Rd:28`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_weighted_means-02**: Equal weights supplied by ID. `experimental-adjustment.Rd:33`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_weighted_means-03**: Alternating positive weights by ID. `experimental-adjustment.Rd:34`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_adjusted_means`

- **cca_adjusted_means-01**: Block adjustment. `experimental-adjustment.Rd:29`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_adjusted_means-02**: Block and numeric covariate adjustment. `experimental-adjustment.Rd:35`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_adjusted_means-03**: Numeric covariate adjustment. `experimental-adjustment.Rd:36`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_partial`

- **cca_partial-01**: Single nuisance classical adjustment. `partial-cca.Rd:31`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_partial-02**: Single nuisance ridge adjustment. `partial-cca.Rd:33`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_partial-03**: Continuous and categorical nuisance adjustment. `partial-cca.Rd:39`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_project_partial`

- **cca_project_partial-01**: Project original reference rows. `partial-cca.Rd:32`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_project_partial-02**: Project reference rows with joint nuisance adjustment. `partial-cca.Rd:40`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_project_partial-03**: Supplementary subset with training adjustment. `partial-cca.Rd:44`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_decompose_effects`

- **cca_decompose_effects-01**: Sequential A then B and interaction. `multilevel-cca.Rd:35`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_decompose_effects-02**: Sequential B then A and interaction. `multilevel-cca.Rd:43`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_decompose_effects-03**: Single A effect. `multilevel-cca.Rd:44`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_multilevel`

- **cca_multilevel-01**: Declared unit decomposition. `multilevel-cca.Rd:37`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_multilevel-02**: Alternative factor grouping A. `multilevel-cca.Rd:45`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_multilevel-03**: Alternative factor grouping B. `multilevel-cca.Rd:46`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_fit_effect`

- **cca_fit_effect-01**: Within-unit ridge association. `multilevel-cca.Rd:38`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_fit_effect-02**: Between-unit association. `multilevel-cca.Rd:39`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_fit_effect-03**: Residual experimental association. `multilevel-cca.Rd:40`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_decompose_strata`

- **cca_decompose_strata-01**: Three nested strata. `complex-design.Rd:34`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_decompose_strata-02**: Two nested strata. `complex-design.Rd:35`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_decompose_strata-03**: Single block stratum. `complex-design.Rd:36`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_mixed_means`

- **cca_mixed_means-01**: Random intercept REML. `complex-design.Rd:39`. Profile: `OPT_IN_DONTRUN`. Expected: `RETURN`.
- **cca_mixed_means-02**: Random intercept ML. `complex-design.Rd:47`. Profile: `OPT_IN_DONTRUN`. Expected: `RETURN`.
- **cca_mixed_means-03**: Two intercept terms with explicit singularity policy. `complex-design.Rd:48`. Profile: `OPT_IN_DONTRUN`. Expected: `RETURN`.

## `cca_structure`

- **cca_structure-01**: First classical axis. `importance-structure.Rd:30`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_structure-02**: X-side unscaled ridge coefficients. `importance-structure.Rd:32`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_structure-03**: Y-side second ridge axis. `importance-structure.Rd:33`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_structure_plot`

- **cca_structure_plot-01**: Structural lollipop. `importance-structure.Rd:35`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_structure_plot-02**: Cross-loading heatmap. `importance-structure.Rd:36`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_structure_plot-03**: Standardized-weight dot plot. `importance-structure.Rd:37`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_contribution`

- **cca_contribution-01**: Full classical shares. `importance-04b.Rd:21`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_contribution-02**: X-side first ridge component. `importance-04b.Rd:27`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_contribution-03**: Y-side second classical component. `importance-04b.Rd:28`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_redundancy`

- **cca_redundancy-01**: Block redundancy table. `importance-04b.Rd:23`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_redundancy-02**: Ordered cumulative X-side variables. `importance-04b.Rd:24`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_redundancy-03**: Y-side first-component redundancy. `importance-04b.Rd:29`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_importance`

- **cca_importance-01**: Correlation-squared aggregation. `importance-04c.Rd:31`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_importance-02**: Equal axis weighting. `importance-04c.Rd:33`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_importance-03**: Custom weighting. `importance-04c.Rd:34`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_importance_plot`

- **cca_importance_plot-01**: Default importance display. `importance-04c.Rd:35`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_importance_plot-02**: Redundancy bars. `importance-04c.Rd:39`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_importance_plot-03**: Y-side cross-loading lollipop. `importance-04c.Rd:40`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_importance_permutation`

- **cca_importance_permutation-01**: Marginal perturbation on held-out rows. `importance-04d.Rd:35`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_importance_permutation-02**: Within-stratum perturbation. `importance-04d.Rd:36`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_importance_permutation-03**: X-only perturbation. `importance-04d.Rd:41`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_importance_dropout`

- **cca_importance_dropout-01**: Drop each variable in both blocks. `importance-04d.Rd:38`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_importance_dropout-02**: X-only deletion refits. `importance-04d.Rd:42`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_importance_dropout-03**: Y-only deletion refits. `importance-04d.Rd:43`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_importance_group`

- **cca_importance_group-01**: Named variable groups. `cca-04e.Rd:37`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_importance_group-02**: Default block summary. `cca-04e.Rd:38`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_importance_group-03**: Partial group coverage. `cca-04e.Rd:39`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_compare_importance`

- **cca_compare_importance-01**: Full classical versus ridge importance. `cca-04e.Rd:40`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_compare_importance-02**: First-component comparison. `cca-04e.Rd:41`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_compare_importance-03**: Custom weighted comparison. `cca-04e.Rd:42`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_importance_group_plot`

- **cca_importance_group_plot-01**: Weighted group share. `cca-04e.Rd:44`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_importance_group_plot-02**: Group redundancy. `cca-04e.Rd:45`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_importance_group_plot-03**: Block-level display. `cca-04e.Rd:46`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_selection_criteria`

- **cca_selection_criteria-01**: Inspect signed component metrics. `cca-05a.Rd:28`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_selection_criteria-02**: Inspect bounded aggregate metrics. `cca-05a.Rd:30`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_selection_criteria-03**: Check availability of a proposed rule metric. `cca-05a.Rd:41`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_select_variables`

- **cca_select_variables-01**: Single loading threshold. `cca-05a.Rd:33`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_select_variables-02**: Any of two structural rules. `cca-05a.Rd:35`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_select_variables-03**: Aggregate redundancy top-k. `cca-05a.Rd:37`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_sensitivity`

- **cca_sensitivity-01**: Threshold sweep on first axis. `cca-05b.Rd:32`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_sensitivity-02**: Cross-loading threshold sweep. `cca-05b.Rd:33`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_sensitivity-03**: Aggregate redundancy sweep. `cca-05b.Rd:34`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_sensitivity_plot`

- **cca_sensitivity_plot-01**: Default first-axis sweep. `cca-05b.Rd:37`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_sensitivity_plot-02**: Heatmap of sensitivity. `cca-05b.Rd:38`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_sensitivity_plot-03**: Aggregate sweep display. `cca-05b.Rd:39`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_rank_variables`

- **cca_rank_variables-01**: First-axis ranks. `cca-05c.Rd:25`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_rank_variables-02**: Absolute and signed metrics. `cca-05c.Rd:26`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_rank_variables-03**: Aggregate ranks with equal weighting. `cca-05c.Rd:28`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_rank_consensus`

- **cca_rank_consensus-01**: Mean rank consensus. `cca-05d.Rd:24`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_rank_consensus-02**: Weighted rank consensus. `cca-05d.Rd:25`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_rank_consensus-03**: Pareto consensus. `cca-05d.Rd:26`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_rank_compare`

- **cca_rank_compare-01**: Top-one metric agreement. `cca-05d.Rd:27`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_rank_compare-02**: Aggregate rank agreement. `cca-05d.Rd:29`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_rank_compare-03**: Top-two metric agreement. `cca-05d.Rd:32`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_rank_table`

- **cca_rank_table-01**: Long individual ranking table. `cca-05e.Rd:27`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_rank_table-02**: Wide consensus table. `cca-05e.Rd:28`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_rank_table-03**: Wide aggregate ranking table. `cca-05e.Rd:42`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_selection_table`

- **cca_selection_table-01**: Detailed component selection. `cca-05e.Rd:31`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_selection_table-02**: Component count summary. `cca-05e.Rd:32`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_selection_table-03**: Aggregate selection summary. `cca-05e.Rd:44`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_rank_plot`

- **cca_rank_plot-01**: Rank heatmap. `cca-05e.Rd:34`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_rank_plot-02**: Rank bump display. `cca-05e.Rd:35`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_rank_plot-03**: Consensus display. `cca-05e.Rd:36`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_selection_plot`

- **cca_selection_plot-01**: Detailed component rules. `cca-05e.Rd:37`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_selection_plot-02**: Counts of selections. `cca-05e.Rd:38`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_selection_plot-03**: Aggregate selection. `cca-05e.Rd:45`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_resampling_plan`

- **cca_resampling_plan-01**: Paired rows. `resampling-06a.Rd:28`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_resampling_plan-02**: Independent cluster units. `resampling-06a.Rd:29`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_resampling_plan-03**: Moving temporal blocks. `resampling-06a.Rd:30`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_bootstrap_design`

- **cca_bootstrap_design-01**: Retained paired refits. `resampling-06a.Rd:32`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_bootstrap_design-02**: Stratified refits. `resampling-06a.Rd:35`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_bootstrap_design-03**: Ledger without retained fits. `resampling-06a.Rd:36`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_align`

- **cca_align-01**: Self-alignment reference. `alignment-06b.Rd:25`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_align-02**: Classical versus ridge. `alignment-06b.Rd:33`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_align-03**: Alternative gap policy in self-alignment. `alignment-06b.Rd:34`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_subspace`

- **cca_subspace-01**: Different orthogonal subspaces. `alignment-06b.Rd:26`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_subspace-02**: Identical subspaces. `alignment-06b.Rd:35`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_subspace-03**: One-dimensional angle comparison. `alignment-06b.Rd:36`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_align_bootstrap`

- **cca_align_bootstrap-01**: Default paired alignment ledger. `alignment-06b.Rd:29`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_align_bootstrap-02**: Alternative weak-gap threshold. `alignment-06b.Rd:37`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_align_bootstrap-03**: Ridge alignment with similarity threshold. `alignment-06b.Rd:38`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_bootstrap_ci`

- **cca_bootstrap_ci-01**: Native percentile summaries. `inference-06c.Rd:33`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_bootstrap_ci-02**: Basic bounds with raw domain flag. `inference-06c.Rd:39`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_bootstrap_ci-03**: Matched-axis percentile summaries. `inference-06c.Rd:41`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_permutation_sequential`

- **cca_permutation_sequential-01**: Roy sequential test on strong iid signal. `inference-06c.Rd:35`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_permutation_sequential-02**: Wilks sequential joint test. `inference-06c.Rd:37`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_permutation_sequential-03**: Roy test under iid global null. `inference-06c.Rd:44`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_bootstrap_importance`

- **cca_bootstrap_importance-01**: Component-level importance and ranks. `bootstrap-importance-06d.Rd:35`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_bootstrap_importance-02**: Aggregate consensus. `bootstrap-importance-06d.Rd:38`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_bootstrap_importance-03**: Loading-only first-axis top-one. `bootstrap-importance-06d.Rd:42`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_bootstrap_importance_plot`

- **cca_bootstrap_importance_plot-01**: Importance distribution. `bootstrap-importance-06d.Rd:39`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_bootstrap_importance_plot-02**: Rank distribution. `bootstrap-importance-06d.Rd:44`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_bootstrap_importance_plot-03**: Top-k frequency. `bootstrap-importance-06d.Rd:45`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_ellipsoid`

- **cca_ellipsoid-01**: Small deterministic two-dimensional cloud. `geometry-06e.Rd:32`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_ellipsoid-02**: Three-dimensional Gaussian cloud. `geometry-06e.Rd:42`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_ellipsoid-03**: Singular line cloud with suppression. `geometry-06e.Rd:43`. Profile: `NORMAL_TOPIC`. Expected: `RETURN_SINGULAR_REGION`.

## `cca_score_uncertainty`

- **cca_score_uncertainty-01**: Fixed reference rows. `geometry-06e.Rd:36`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_score_uncertainty-02**: Fixed centroid. `geometry-06e.Rd:44`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_score_uncertainty-03**: Y-side fixed reference row. `geometry-06e.Rd:45`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_subspace_stability`

- **cca_subspace_stability-01**: Classical loading subspace. `geometry-06e.Rd:37`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_subspace_stability-02**: Ridge loading subspace. `geometry-06e.Rd:50`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_subspace_stability-03**: Alternative empirical interval level. `geometry-06e.Rd:51`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_loading_uncertainty`

- **cca_loading_uncertainty-01**: X structural loadings. `geometry-06e.Rd:38`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_loading_uncertainty-02**: Y structural loadings. `geometry-06e.Rd:46`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_loading_uncertainty-03**: X cross-loadings. `geometry-06e.Rd:47`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_cluster`

- **cca_cluster-01**: Joint-score k-means. `clustering-07a.Rd:27`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_cluster-02**: X-side Ward clustering. `clustering-07a.Rd:28`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_cluster-03**: Unstandardized Y-side average clustering. `clustering-07a.Rd:29`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_cluster_plot`

- **cca_cluster_plot-01**: Joint partition coordinates. `clustering-07a.Rd:30`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_cluster_plot-02**: X-side Ward display. `clustering-07a.Rd:34`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_cluster_plot-03**: Alternative joint coordinate pair. `clustering-07a.Rd:35`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_cluster_means`

- **cca_cluster_means-01**: Mean-level clusters with supplementary replicates. `clustering-07b.Rd:32`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_cluster_means-02**: Mean-level Ward partition. `clustering-07b.Rd:33`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_cluster_means-03**: Weighted means and supplementary replicates. `clustering-07b.Rd:35`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_cluster_means_plot`

- **cca_cluster_means_plot-01**: Display supplementary replicates. `clustering-07b.Rd:36`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_cluster_means_plot-02**: Hide supplementary replicates. `clustering-07b.Rd:40`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_cluster_means_plot-03**: Average-linkage mean-level display. `clustering-07b.Rd:41`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_cluster_extended`

- **cca_cluster_extended-01**: Ward partition. `clustering-07c.Rd:31`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_cluster_extended-02**: PAM partition. `clustering-07c.Rd:33`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_cluster_extended-03**: Density-based DBSCAN. `clustering-07c.Rd:34`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_cluster_compare`

- **cca_cluster_compare-01**: K-means and average linkage. `clustering-07c.Rd:32`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_cluster_compare-02**: Ward and complete linkage. `clustering-07c.Rd:37`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_cluster_compare-03**: Average and spectral clustering. `clustering-07c.Rd:38`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_cluster_soft`

- **cca_cluster_soft-01**: Gaussian X-side membership. `clustering-07d.Rd:40`. Profile: `OPT_IN_DONTRUN`. Expected: `RETURN`.
- **cca_cluster_soft-02**: Fuzzy Y-side membership. `clustering-07d.Rd:55`. Profile: `OPT_IN_DONTRUN`. Expected: `RETURN`.
- **cca_cluster_soft-03**: Gaussian joint membership. `clustering-07d.Rd:56`. Profile: `OPT_IN_DONTRUN`. Expected: `RETURN`.

## `cca_coassociation`

- **cca_coassociation-01**: Label permutation and noise. `clustering-07d.Rd:36`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_coassociation-02**: Missing assignment. `clustering-07d.Rd:50`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_coassociation-03**: Complete two-partition reference. `clustering-07d.Rd:51`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_cluster_consensus`

- **cca_cluster_consensus-01**: Consensus with noise. `clustering-07d.Rd:37`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_cluster_consensus-02**: Consensus with missing assignment. `clustering-07d.Rd:52`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_cluster_consensus-03**: Complete-pair requirement. `clustering-07d.Rd:53`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_cluster_bootstrap`

- **cca_cluster_bootstrap-01**: Joint bootstrap partitions. `clustering-07d.Rd:44`. Profile: `OPT_IN_DONTRUN`. Expected: `RETURN`.
- **cca_cluster_bootstrap-02**: X-side average linkage. `clustering-07d.Rd:57`. Profile: `OPT_IN_DONTRUN`. Expected: `RETURN`.
- **cca_cluster_bootstrap-03**: Y-side complete linkage. `clustering-07d.Rd:58`. Profile: `OPT_IN_DONTRUN`. Expected: `RETURN`.

## `cca_cluster_validate`

- **cca_cluster_validate-01**: Three-cluster Ward diagnostics. `clustering-07e.Rd:28`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_cluster_validate-02**: Two-cluster average diagnostics. `clustering-07e.Rd:36`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_cluster_validate-03**: Four-cluster complete diagnostics. `clustering-07e.Rd:37`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_partition_agreement`

- **cca_partition_agreement-01**: Agreement of different partitions. `clustering-07e.Rd:29`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_partition_agreement-02**: Self-agreement. `clustering-07e.Rd:38`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_partition_agreement-03**: Row-order invariance by ID. `clustering-07e.Rd:39`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_cluster_validation_plot`

- **cca_cluster_validation_plot-01**: Ward validation display. `clustering-07e.Rd:30`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_cluster_validation_plot-02**: Average validation display. `clustering-07e.Rd:41`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_cluster_validation_plot-03**: Complete validation display. `clustering-07e.Rd:42`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_cluster_stability`

- **cca_cluster_stability-01**: Reference with noise-aware coassociation. `clustering-07e.Rd:33`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_cluster_stability-02**: Complete partition reference. `clustering-07e.Rd:45`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_cluster_stability-03**: Changed reference membership. `clustering-07e.Rd:46`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_scores_2d`

- **cca_scores_2d-01**: Grouped X scores. `visualization-08a.Rd:32`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_scores_2d-02**: Standardized Y scores. `visualization-08a.Rd:34`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_scores_2d-03**: Reordered labelled axes. `visualization-08a.Rd:40`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_vectors_2d`

- **cca_vectors_2d-01**: Y-side associations. `visualization-08a.Rd:33`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_vectors_2d-02**: X-side associations. `visualization-08a.Rd:41`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_vectors_2d-03**: Selected X variable. `visualization-08a.Rd:42`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_biplot_panels`

- **cca_biplot_panels-01**: Classical panels. `visualization-08a.Rd:35`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_biplot_panels-02**: Y-side ridge panels. `visualization-08a.Rd:44`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_biplot_panels-03**: Reordered unstandardized panels. `visualization-08a.Rd:45`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_scores_3d`

- **cca_scores_3d-01**: Three X axes. `visualization-08b.Rd:33`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_scores_3d-02**: Standardized Y axes. `visualization-08b.Rd:40`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_scores_3d-03**: Reordered three axes. `visualization-08b.Rd:41`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_vectors_3d`

- **cca_vectors_3d-01**: Y score associations. `visualization-08b.Rd:34`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_vectors_3d-02**: X score associations. `visualization-08b.Rd:42`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_vectors_3d-03**: Reordered Y axes. `visualization-08b.Rd:43`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_cluster_3d`

- **cca_cluster_3d-01**: Joint Ward partition. `visualization-08b.Rd:35`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_cluster_3d-02**: X average partition. `visualization-08b.Rd:44`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_cluster_3d-03**: Y complete partition with axis reorder. `visualization-08b.Rd:45`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_uncertainty_geometry`

- **cca_uncertainty_geometry-01**: Three-dimensional mesh. `visualization-08c.Rd:30`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_uncertainty_geometry-02**: Two-dimensional ellipse geometry. `visualization-08c.Rd:40`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_uncertainty_geometry-03**: Alternative region level and mesh resolution. `visualization-08c.Rd:41`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_uncertainty_plot`

- **cca_uncertainty_plot-01**: Two-dimensional cloud. `visualization-08c.Rd:32`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_uncertainty_plot-02**: Singular two-dimensional cloud. `visualization-08c.Rd:33`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_uncertainty_plot-03**: Three-dimensional cloud with fixed estimate. `visualization-08c.Rd:36`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_importance_distribution_plot`

- **cca_importance_distribution_plot-01**: Importance distribution. `visualization-08d.Rd:38`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_importance_distribution_plot-02**: Rank distribution. `visualization-08d.Rd:45`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_importance_distribution_plot-03**: Consensus distribution. `visualization-08d.Rd:46`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_selection_stability_plot`

- **cca_selection_stability_plot-01**: Consensus top-k. `visualization-08d.Rd:39`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_selection_stability_plot-02**: Structural top-k. `visualization-08d.Rd:47`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_selection_stability_plot-03**: Redundancy top-k. `visualization-08d.Rd:48`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_rank_probability_plot`

- **cca_rank_probability_plot-01**: Consensus rank probability. `visualization-08d.Rd:40`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_rank_probability_plot-02**: Attempted-draw denominator. `visualization-08d.Rd:49`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_rank_probability_plot-03**: Valid-draw denominator. `visualization-08d.Rd:50`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_tour_frames`

- **cca_tour_frames-01**: Extract validated frames. `visualization-08e.Rd:32`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_tour_frames-02**: Reject insufficient frame budget. `visualization-08e.Rd:43`. Profile: `NORMAL_TOPIC`. Expected: `EXPECTED_ERROR`.
- **cca_tour_frames-03**: Grouped frame extraction. `visualization-08e.Rd:45`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_tour_animation`

- **cca_tour_animation-01**: Default frame timing. `visualization-08e.Rd:33`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_tour_animation-02**: Slower frame timing. `visualization-08e.Rd:47`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_tour_animation-03**: Grouped interactive animation. `visualization-08e.Rd:48`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_export_figure`

- **cca_export_figure-01**: Vector PDF. `visualization-08e.Rd:37`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_export_figure-02**: Raster PNG with explicit DPI. `visualization-08e.Rd:51`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_export_figure-03**: Sized vector SVG. `visualization-08e.Rd:52`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_sparse_support`

- **cca_sparse_support-01**: Zero-penalty dense reference. `sparse-support-09a.Rd:14`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_sparse_support-02**: Elastic net with nonzero penalty. `sparse-support-09a.Rd:16`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_sparse_support-03**: Shared coordinate groups. `sparse-support-09a.Rd:18`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_project_structured`

- **cca_project_structured-01**: Functional grid recipe. `structured-09d.Rd:21`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_project_structured-02**: Dynamic lag recipe. `structured-09d.Rd:23`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_project_structured-03**: Tensor matricization recipe. `structured-09d.Rd:26`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_maxvar`

- **cca_maxvar-01**: Three-block standardized consensus. `multiblock-09e.Rd:25`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_maxvar-02**: Two-block one-dimensional consensus. `multiblock-09e.Rd:27`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_maxvar-03**: Three-block unscaled consensus. `multiblock-09e.Rd:28`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_multiblock_metrics`

- **cca_multiblock_metrics-01**: Three-block pairwise association. `multiblock-09e.Rd:26`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_multiblock_metrics-02**: Two-block one-dimensional association. `multiblock-09e.Rd:31`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_multiblock_metrics-03**: Unscaled three-block association. `multiblock-09e.Rd:32`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_simulation_catalog`

- **cca_simulation_catalog-01**: Inspect unique scenario registry. `simulation-10a.Rd:23`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_simulation_catalog-02**: Find Gaussian families. `simulation-10a.Rd:34`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_simulation_catalog-03**: Find subject-level scenarios. `simulation-10a.Rd:35`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_simulation_case`

- **cca_simulation_case-01**: Nearly tied analytic roots. `simulation-10a.Rd:25`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_simulation_case-02**: Lag-aligned truth. `simulation-10a.Rd:27`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_simulation_case-03**: Multiblock structure. `simulation-10a.Rd:29`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_benchmark`

- **cca_benchmark-01**: Null classical reference. `benchmark-10b.Rd:22`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_benchmark-02**: Strong classical/ridge comparison. `benchmark-10b.Rd:23`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_benchmark-03**: Dense joint shrinkage reference. `benchmark-10b.Rd:24`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_calibrate`

- **cca_calibrate-01**: Null false-positive illustration. `calibration-10c.Rd:20`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_calibrate-02**: Sparse signal and null later roots. `calibration-10c.Rd:21`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_calibrate-03**: Tied roots with Roy statistic. `calibration-10c.Rd:22`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_learning_curve`

- **cca_learning_curve-01**: Classical moderate size grid. `learning-10d.Rd:29`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_learning_curve-02**: Ridge strong size grid. `learning-10d.Rd:30`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_learning_curve-03**: Joint shrinkage null grid. `learning-10d.Rd:39`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.

## `cca_learning_plot`

- **cca_learning_plot-01**: External association curve. `learning-10d.Rd:32`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_learning_plot-02**: Training association curve. `learning-10d.Rd:41`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.
- **cca_learning_plot-03**: Training-external gap curve. `learning-10d.Rd:42`. Profile: `CONDITIONAL_GUARD`. Expected: `RETURN`.

## `cca_external_validate`

- **cca_external_validate-01**: Classical fixed external directions. `learning-10d.Rd:35`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_external_validate-02**: Ridge fixed external directions. `learning-10d.Rd:45`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
- **cca_external_validate-03**: Joint shrinkage fixed external directions. `learning-10d.Rd:47`. Profile: `NORMAL_TOPIC`. Expected: `RETURN`.
