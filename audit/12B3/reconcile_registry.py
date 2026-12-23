from pathlib import Path
import csv,re,sys
P=Path(sys.argv[1]); D=P/'inst/extdata/compatibility'
def read(p):return list(csv.DictReader(p.open()))
def write(p,rows):
 with p.open('w',newline='') as f:
  w=csv.DictWriter(f,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
old=read(D/'capabilities_long.csv'); inv=read(D/'method_inventory.csv'); methods=[x['method'] for x in inv]; assert len(inv)==28 and len(old)==672, 'Run on 12B.2 registry only'; oldp=list(dict.fromkeys(x['procedure'] for x in old)); lookup={(x['method'],x['procedure']):x for x in old}
notes={'elastic':('alternating elastic-net regressions','L2 affects direction; nonconvex alternating fit, no global optimum claim.'),'sparse':('internal deflation or PMA','Deflated support differs from effective coefficients; engine parity pending.'),'group_sparse':('internal group approximation','Group support and effective coefficients differ after deflation.'),'robust_sparse':('resistant scatter plus sparse','Scatter-based sparse directions; engine parity and selection calibration pending.'),'rank':('empirical rank + classical','Training empirical map revised; public associations use stored numeric input; original affine weights unavailable.'),'copula':('normal scores + classical','Training empirical map revised; public associations use stored numeric input; original affine weights unavailable.'),'zoo':('CCA-Zoo adapter','Dispatcher includes zoo; engine/version and projection parity pending.'),'functional':('base estimator','Spline recipe; raw projection limited to core bases on same training grid; generic refit blocked.'),'dynamic':('base estimator','Lag-aligned rows; explicit projection with fixed lag; generic refit blocked.'),'repeated':('base estimator','Complete subject-wide rows; original occasion grid required; generic refit blocked.'),'multiway':('base estimator','Matricization, not tensor-constrained estimation; raw projection restricted to core bases.'),'mixed':('mixedCCA adapter','Latent correlations differ from auxiliary observed scores; generic refit blocked.')}
for x in inv:
 m=x['method']; x['dispatcher']='YES' if m in methods[:18] else 'NO'
 if m in notes:x['engine'],x['notes']=notes[m]
 x['object_kind']='multiblock' if x['space']=='multiblock' else 'fit';x['source_status']='IMPLEMENTED_IN_SOURCE';x['runtime']='NOT_RUN'
inv.append(dict(method='maxvar',entrypoint='cca_maxvar',space='multiblock',engine='internal MAXVAR SVD',optional_dependency='none',dispatcher='NO',source='R/multiblock-09e.R',notes='Unregularized descriptive common-score model; no native refit or inference.',object_kind='multiblock',source_status='IMPLEMENTED_IN_SOURCE',runtime='NOT_RUN'))
write(D/'method_inventory.csv',inv)
core={'classic','ridge','shrinkage'}; structured={'functional','dynamic','repeated','multiway'}; multi={x['method'] for x in inv if x['object_kind']=='multiblock'}; rg={'gcca','rgcca','sgcca','tgcca'}; sparse={'sparse','elastic','group_sparse','robust_sparse'}; affine=core|sparse|{'robust','mcd','probabilistic','bayes'}; paired=set(methods)-multi; generic=paired-structured-{'mixed'}
# procedure identifiers remain stable; additional routes are deliberately separate.
extra=['prepared_refit','design_bootstrap','external_validation','bootstrap_importance','cluster_consensus_bootstrap','multiblock_score_association']
procs=oldp+extra
# api, phase, scientific scope, caller assertions, optional dependency hints, input route
spec={
'score_association':('cca_canonical_metrics','04A','DESCRIPTIVE','interpretation_review','none','fit'),
'input_linear_weights':('cca_structure;cca_weight_diagnostics','12B.2','DESCRIPTIVE','coordinate_review','none','fit'),
'analysis_space_weights':('cca_structure','12B.2','DESCRIPTIVE','coordinate_review','none','fit'),
'structure_cross_loadings':('cca_structure','04A','DESCRIPTIVE','interpretation_review','none','fit'),
'joint_communality_redundancy':('cca_contribution;cca_redundancy','04B','DESCRIPTIVE','interpretation_review','none','fit'),
'wilks_bartlett':('cca_infer','06C','INFERENCE_CONDITIONAL','independent_gaussian_pairs','none','fit'),
'iid_permutation_first':('cca_permutation','12B.1','INFERENCE_CONDITIONAL','exchangeable','none','fit'),
'sequential_permutation':('cca_permutation_sequential','06C','INFERENCE_CONDITIONAL','exchangeable','none','fit'),
 'time_permutation':('cca_permutation_time','12B.1','INFERENCE_CONDITIONAL','cyclic_invariant;full_cyclic_group','none','fit'),
'iid_bootstrap':('cca_bootstrap;cca_bootstrap_ci','12B.1','EXPLORATORY','independent_pairs;resampling_review','none','fit'),
'grouped_bootstrap':('cca_bootstrap_grouped','12B.1','EXPLORATORY','independent_clusters;resampling_review','none','fit'),
'sparse_selection_frequency':('cca_sparse_support;cca_stability','09A','EXPLORATORY','selection_calibration','none','fit'),
'external_projection':('predict','09D','DESCRIPTIVE','projection_parity;paired_ids','estimator-specific','fit'),
'iid_nested_cv':('cca_validate;cca_nested_cv','02E','EXTERNAL_ASSOCIATION','independent_pairs;split_review;projection_parity','estimator-specific','raw_paired_data'),
'grouped_temporal_cv':('cca_validate_grouped;cca_validate_time','02E','EXTERNAL_ASSOCIATION','split_review;projection_parity','estimator-specific','raw_paired_data'),
'experimental_design':('cca_experimental;cca_fit_prepared;cca_adjusted_means;cca_mixed_means','03E','DESCRIPTIVE','design_review','lme4 for mixed means','prepared_data'),
'multicriteria_rank':('cca_rank_variables;cca_select_variables;cca_rank_consensus','05E','DESCRIPTIVE','interpretation_review','none','fit'),
'external_perturbation_importance':('cca_importance_permutation;cca_importance_dropout','04D','EXTERNAL_ASSOCIATION','independent_holdout;paired_ids;projection_parity;perturbation_review','none','fit_and_holdout'),
'clustering':('cca_cluster;cca_cluster_extended;cca_cluster_means;cca_cluster_soft','07E','DESCRIPTIVE','clustering_review','cluster/dbscan/mclust for optional algorithms','fit'),
'scores_2d':('cca_scores_2d;cca_vectors_2d','08A','DESCRIPTIVE','coordinate_review','ggplot2','fit'),
'scores_3d':('cca_scores_3d;cca_vectors_3d','08B','DESCRIPTIVE','coordinate_review','plotly','fit'),
'uncertainty_geometry':('cca_score_uncertainty;cca_loading_uncertainty;cca_uncertainty_plot','08C','EXPLORATORY','resampling_review;alignment_review','ggplot2/plotly for plots','aligned_bootstrap'),
'posterior_uncertainty':('cca_bayes','09C','EXPLORATORY','posterior_diagnostics','rstan','fit'),
'multiblock_engine_resampling':('cca_multiblock_stability;cca_multiblock_tune;cca_multiblock_cv','09E','EXPLORATORY','engine_review;resampling_review','RGCCA/multiCCA route-specific','multiblock_or_raw_blocks'),
'prepared_refit':('cca_refit','02D','DESCRIPTIVE','paired_ids;preprocessing_review','none','fit_and_prepared_data'),
'design_bootstrap':('cca_resampling_plan;cca_bootstrap_design;cca_align_bootstrap','06B','EXPLORATORY','resampling_review;alignment_review','none','fit_and_plan'),
'external_validation':('cca_external_validate','10D','EXTERNAL_ASSOCIATION','independent_holdout;paired_ids;projection_parity','none','fit_and_holdout'),
'bootstrap_importance':('cca_bootstrap_importance','06D','EXPLORATORY','resampling_review;alignment_review;interpretation_review','none','aligned_bootstrap'),
'cluster_consensus_bootstrap':('cca_cluster_bootstrap;cca_coassociation;cca_cluster_consensus','07D','EXPLORATORY','resampling_review;alignment_review;clustering_review','none','aligned_bootstrap'),
'multiblock_score_association':('cca_multiblock_metrics','09E','DESCRIPTIVE','interpretation_review;paired_ids','none','multiblock')}
rows=[]
for x in inv:
 m=x['method']; ismulti=m in multi
 for pr in procs:
  api,phase,scope,ctx,dep,kind=spec[pr]; code='NOT_APPLICABLE';pol='NOT_APPLICABLE';reason='Procedure does not apply to this representation or no dedicated route exists.'; route=api
  def setp(c,p,r):return c,p,r
  if pr in {'score_association','structure_cross_loadings','joint_communality_redundancy','multicriteria_rank','scores_2d','scores_3d','clustering'} and not ismulti:
   code,pol,reason=setp('EXPOSED','CONDITIONAL','Use stored paired scores and declared numeric representation; finite nonconstant scores, valid IDs and relevant dimension/estimand checks. No causal or inferential claim.')
   if pr=='multicriteria_rank':reason+=' Undefined criteria remain undefined; compare only compatible metrics.'
   if pr=='joint_communality_redundancy':reason+=' Use joint projection, not sums of squared marginal loads for nonorthogonal scores.'
   if pr=='clustering':reason+=' Select explicit stored-row or treatment-mean estimand; partial/effect workflows are not authorized.'
  elif pr in {'input_linear_weights','analysis_space_weights'} and not ismulti:
   allowed=affine if pr=='input_linear_weights' else affine|structured
   code,pol,reason=setp('LIMITED','CONDITIONAL','Only verified affine reconstruction in the declared stored representation; original weights additionally require no derived/partial/experimental space.') if m in allowed else setp('LIMITED','BLOCKED','Original or stored-block affine coefficients are not certified for this representation; association metrics remain available.')
  elif pr=='wilks_bartlett' and m=='classic':code,pol,reason=setp('EXPOSED','CONDITIONAL','Full centered ranks, complete nondegenerate roots, n > p+q, positive Bartlett factor and independent Gaussian pairs.')
  elif pr in {'iid_permutation_first','sequential_permutation','time_permutation'} and m in generic:
   allow=m in core and (pr!='sequential_permutation' or m=='classic')
   code,pol,reason=setp('EXPOSED' if allow else 'LIMITED','CONDITIONAL' if allow else 'BLOCKED','Declared null exchangeability, all attempts valid; core global first-root test only except classical sequential closure. Circular p-values require full cyclic group and cyclic null invariance.' if allow else 'No certified inference for this method/procedure; diagnostic legacy distributions may exist.')
  elif pr in {'iid_bootstrap','grouped_bootstrap'} and m in generic:
   code,pol,reason=setp('EXPOSED' if m in core else 'LIMITED','CONDITIONAL' if m in core else 'BLOCKED','Exploratory refits only; design assumptions, all attempts and weak-axis alignment checks required. Nominal interval coverage not established.' if m in core else 'Legacy specialized refits may be attempted; method/engine parity and inference are not certified.')
  elif pr=='sparse_selection_frequency' and (m in sparse or m=='sgcca'):
   code,pol,reason=setp('LIMITED','BLOCKED','Support of deflated directions differs from effective coefficient threshold frequency; calibrated support recovery unavailable.')
  elif pr=='external_projection' and not ismulti:
   code,pol,reason=setp('EXPOSED','CONDITIONAL','Training recipe and score orientation must be preserved; named paired external inputs and projection parity required.')
   if m in structured:route='cca_project_structured';reason+=' Core base estimators only; matching raw training representation required.'
   if m=='mixed':code,pol,reason=setp('LIMITED','BLOCKED','Generic numeric predict is not a validated mixed latent projection.')
  elif pr in {'iid_nested_cv','grouped_temporal_cv'} and m in generic:
   code,pol,reason=setp('EXPOSED' if m in core else 'LIMITED','CONDITIONAL' if m in core else 'BLOCKED','Raw paired data only; training-only recipe/tuning, appropriate independent/group/time splits, complete ledger, external score correlation.' if m in core else 'Dispatcher route exists but specialized fresh refits and projection parity remain unvalidated.')
  elif pr=='experimental_design' and m in core:code,pol,reason=setp('EXPOSED','CONDITIONAL','Explicit prepared units, means, adjusted means, partial/effect strata; descriptive only, not generic design-based inference.')
  elif pr in {'external_perturbation_importance','external_validation','prepared_refit','design_bootstrap','uncertainty_geometry','bootstrap_importance','cluster_consensus_bootstrap'} and m in core:
   code,pol,reason=setp('EXPOSED','CONDITIONAL',{'external_perturbation_importance':'Ordinary metric-aware core fits; disjoint paired holdout IDs and fixed projection parity; marginal/stratified perturbations, not conditional dependence modeling.', 'external_validation':'Ordinary core fits; independent disjoint paired holdout, preserved variable names and training recipe.', 'prepared_refit':'New prepared paired raw blocks with identical feature names/order and preprocessing options; no structured/partial/experimental refit.', 'design_bootstrap':'Six caller-declared paired sampling schemes; core estimators only; transformed experimental/partial refits blocked.', 'uncertainty_geometry':'Aligned retained core bootstrap fits; fixed targets, weak axes and singular regions excluded; not prediction or calibrated confidence region.', 'bootstrap_importance':'Aligned retained core bootstrap fits; preserve undefined metrics and ranks; empirical uncertainty conditional on valid draws.', 'cluster_consensus_bootstrap':'Aligned retained core bootstrap fits; fixed reference projections, not out-of-bag validation.'}[pr])
  elif pr=='posterior_uncertainty' and m=='bayes':code,pol,reason=setp('LIMITED','BLOCKED','Ordered covariance-root draws available; diagnostics and latent identification incomplete.')
  elif pr=='multiblock_engine_resampling' and m in multi-{'maxvar'}:code,pol,reason=setp('LIMITED','BLOCKED','Engine-specific adapters exist; resampling contracts, engine parity and calibration not validated.')
  elif pr=='multiblock_score_association' and m in rg|{'maxvar'}:code,pol,reason=setp('EXPOSED','CONDITIONAL','Finite stored component matrices and aligned subject rows required; observed cross-block correlations, not native objectives or inference.')
  elif pr=='multiblock_score_association' and m in multi:code,pol,reason=setp('LIMITED','BLOCKED','Adapter does not standardize component matrices.')
  # For unsupported generic routes existing legacy API may be callable, but no method-specific scientific route exists.
  elif pr in {'iid_permutation_first','sequential_permutation','time_permutation','iid_bootstrap','grouped_bootstrap','prepared_refit','design_bootstrap','external_validation','external_perturbation_importance','iid_nested_cv','grouped_temporal_cv'} and m in structured|{'mixed'}:code,pol,reason=setp('REJECTED','BLOCKED','Structured/mixed estimand requires a method-specific contract; generic procedure not authorized.')
  if pr=='sparse_selection_frequency' and m=='sgcca':route='cca_multiblock_stability';kind='multiblock';dep='RGCCA'
  oldrow=lookup.get((m,pr),{})
  rows.append(dict(method=m,procedure=pr,current_code=code,scientific_policy=pol,coordinate_scope=('original input' if pr=='input_linear_weights' else x['space']),api=route if code!='NOT_APPLICABLE' else 'none dedicated',reason=reason,target_phase=phase,audit_refs=oldrow.get('audit_refs','F07')+';F07',runtime='NOT_RUN',claim_scope=scope if pol=='CONDITIONAL' else ('DIAGNOSTIC_OR_UNVALIDATED' if pol=='BLOCKED' else 'NONE'),required_context=ctx if pol=='CONDITIONAL' else '',dependency_hint=dep if code in {'EXPOSED','LIMITED'} else 'none',input_kind=kind,estimator_entrypoint=x['entrypoint'],estimator_dependency=x['optional_dependency']))
write(D/'capabilities_long.csv',rows)
