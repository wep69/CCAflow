import numpy as np, json, sys
ph=sys.argv[1]; checks={}; values={}
def check(name,ok):
    checks[name]=bool(ok)
if ph=='04E':
    # Analytic fixture: shares for one block under two dimension weights.
    a=np.array([[.6,.2],[.3,.3],[.1,.5]])
    w=np.array([.75,.25]); s=a@w
    check('normalized_block_share',np.isclose(s.sum(),1))
    check('group_partition_additivity',np.isclose(s[:2].sum()+s[2],1))
    check('group_sum_commutes_with_weighting',np.isclose(s[:2].sum(),a[:2].sum(axis=0)@w))
    check('partial_mapping_coverage',s[:2].sum()<1)
    check('group_mean_distinct_from_share_sum',not np.isclose(s[:2].mean(),s[:2].sum()))
    check('reordering_members_preserves_summary',np.isclose(s[[1,0]].sum(),s[:2].sum()))
    values={'shares':s.tolist(),'group_1_share':float(s[:2].sum()),'group_2_share':float(s[2])}
elif ph=='05A':
    import itertools
    # Exhaustive ternary consensus oracle, enumerate all completions of unknown values.
    def consensus(v,k):
        yes=v.count(True); u=v.count(None)
        return True if yes>=k else False if yes+u<k else None
    good=True;n=0
    for v in itertools.product([True,False,None],repeat=4):
        for k in range(1,5):
            outcomes={sum(bool(x) for x in z)>=k for z in itertools.product(*[([True,False] if x is None else [x]) for x in v])}
            expected=outcomes.pop() if len(outcomes)==1 else None
            good &= consensus(v,k)==expected;n+=1
    check('exhaustive_three_valued_consensus',good)
    x=np.array([.8,-.8,.5,.1]); check('absolute_inclusive',np.array_equal(abs(x)>=.5,[1,1,1,0]))
    check('signed_inclusive',np.array_equal(x>=.5,[1,0,1,0]))
    check('lower_inclusive',np.array_equal(x<=.1,[0,1,0,1]))
    r=np.array([1+np.sum(abs(x)>abs(z)) for z in x]);check('top_k_ties_included',np.array_equal(r<=1,[1,1,0,0]))
    shares=np.array([.6,.3,.1]);check('mean_rule',np.array_equal(shares>=shares.mean(),[1,0,0]))
    values={'ternary_cases':n,'top_1_including_ties':int(sum(r<=1))}
else:
    x=np.array([.2,.3,.45,.7,.8,np.nan]);a=.3;b=.7;grid=np.array([a,.4,.5,.6,b]);dense=np.linspace(a,b,200001)
    exact=np.clip((x-a)/(b-a),0,1);emp=np.array([np.mean(z>=dense) if np.isfinite(z) else np.nan for z in x]);
    check('continuous_matches_dense_quadrature',np.allclose(exact,emp,atol=1e-5,equal_nan=True))
    lower=np.clip((b-x)/(b-a),0,1);check('lower_threshold_complement',np.allclose(exact+lower,1,atol=1e-12,equal_nan=False) if np.all(np.isfinite(x)) else np.allclose((exact+lower)[:-1],1))
    m=x[:-1,None]>=grid;check('monotone_counts',np.all(np.diff(m.sum(axis=0))<=0));check('inclusive_equality',bool(m[1,0] and m[3,-1]));check('grid_distinct_from_continuous',not np.isclose(m[2].mean(),exact[2]));check('unknown_preserved',np.isnan(exact[-1]));check('absolute_sign_invariance',np.allclose(np.clip((abs(-x)-a)/(b-a),0,1),np.clip((abs(x)-a)/(b-a),0,1),equal_nan=True))
    values={'threshold_grid':grid.tolist(),'grid_counts':m.sum(axis=0).tolist(),'example_0_45_grid':float(m[2].mean()),'example_0_45_continuous':float(exact[2])}
print(json.dumps({'phase':ph,'scope':'Independent Python mathematical fixtures, not R execution','checks':checks,'values':values,'passed':sum(checks.values()),'total':len(checks)},indent=2));assert all(checks.values())
