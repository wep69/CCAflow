import csv, sys, re, json, collections, tarfile
from pathlib import Path
p=Path(sys.argv[1]); d=p/'inst/extdata/compatibility'
read=lambda x:list(csv.DictReader(x.open()))
i=read(d/'method_inventory.csv'); r=read(d/'capabilities_long.csv'); ns=set(re.findall(r'^export\(([^)]+)\)',(p/'NAMESPACE').read_text(),re.M))
methods={x['method'] for x in i}; procs={x['procedure'] for x in r}; pairs={(x['method'],x['procedure']):x for x in r}
with tarfile.open(sys.argv[2]) as t: old=list(csv.DictReader(t.extractfile('CCAflow/inst/extdata/compatibility/capabilities_long.csv').read().decode().splitlines()))
oldkeys={(x['method'],x['procedure']) for x in old}
dispatch=set(re.findall(r'"([a-z_]+)"', re.search(r'cca_fit <- function\(X, Y,\s*method = c\((.*?)\),', (p/'R/core.R').read_text(),re.S).group(1)))
checks={
 'rectangular_unique_registry':len(i)==len(methods)==29 and len(procs)==30 and len(r)==len(pairs)==870 and set(pairs)=={(m,q) for m in methods for q in procs},
 'old_pairs_preserved':oldkeys<=set(pairs),
 'dispatcher_matches_source':dispatch=={x['method'] for x in i if x['dispatcher']=='YES'},
 'all_method_entrypoints_exported_and_defined':all(x['entrypoint'] in ns and re.search(r'^'+re.escape(x['entrypoint'])+r'\s*<-\s*function', (p/x['source']).read_text(),re.M) for x in i),
 'all_procedure_entrypoints_exported':all(a in ns|{'predict','none dedicated'} for x in r for a in x['api'].split(';')),
 'runtime_never_promoted':all(x['runtime']=='NOT_RUN' for x in r+i),
 'maxvar_scoped':pairs['maxvar','multiblock_score_association']['scientific_policy']=='CONDITIONAL' and pairs['maxvar','multiblock_engine_resampling']['scientific_policy']=='NOT_APPLICABLE',
 'conditional_inference_restricted':{(x['method'],x['procedure']) for x in r if x['claim_scope']=='INFERENCE_CONDITIONAL'}=={('classic','wilks_bartlett'),('classic','sequential_permutation')}|{(m,q) for m in ['classic','ridge','shrinkage'] for q in ['iid_permutation_first','time_permutation']},
 'bootstrap_exploratory':all(x['claim_scope']=='EXPLORATORY' for x in r if x['scientific_policy']=='CONDITIONAL' and x['procedure'] in {'iid_bootstrap','grouped_bootstrap','design_bootstrap','uncertainty_geometry','bootstrap_importance','cluster_consensus_bootstrap'}),
 'nonlinear_original_weights_blocked':all(pairs[m,'input_linear_weights']['scientific_policy']=='BLOCKED' for m in ['rank','copula','kernel','robust_kernel','deep','zoo','mixed']),
 'structured_refits_blocked':all(pairs[m,'design_bootstrap']['scientific_policy']=='BLOCKED' for m in ['functional','dynamic','repeated','multiway','mixed']),
 'no_stale_planned_rows':not any(x['scientific_policy']=='PLANNED' or x['current_code']=='PLANNED' for x in r),
 'policy_context_consistent':all(bool(x['required_context'])==(x['scientific_policy']=='CONDITIONAL') for x in r),
 'gates_and_roadmap':len(read(p/'audit/12B3/gates.csv'))==14 and len(read(p/'audit/12B3/roadmap.csv'))==60
}
result={'checks':checks,'passed':sum(checks.values()),'total':len(checks),'methods':len(i),'procedures':len(procs),'rows':len(r),'policy_counts':dict(collections.Counter(x['scientific_policy'] for x in r)),'source_counts':dict(collections.Counter(x['current_code'] for x in r)),'old_pairs_retained':len(oldkeys),'runtime':'NOT_RUN'}
print(json.dumps(result,indent=2));assert all(checks.values())
