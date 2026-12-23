import numpy as np
from scipy.stats import rankdata
x=np.array([.8,.5,.5,.1]); r=rankdata(-x,method='average'); c=rankdata(-x,method='min')
a=np.array([1.,0.,1.,np.nan,1.]); valid=np.isfinite(a); s=np.nansum(a); B=len(a)
q=np.quantile(np.array([.2,.4,.6,.8]),[.025,.5,.975]); checks={'average_ties':np.allclose(r,[1,2.5,2.5,4]),'inclusive_top_k':np.sum(c<=2)==3,'conditional_frequency':np.isclose(s/valid.sum(),.75),'failure_bounds':np.allclose([s/B,(s+B-valid.sum())/B],[.6,.8]),'percentiles':np.allclose(q,[.215,.5,.785]),'sign_reorientation':np.allclose(np.array([-0.8,.5])*np.array([-1,1]),[.8,.5]),'consensus_ties':np.allclose(rankdata(np.mean([[1,3],[3,1],[2,2]],axis=1)),[2,2,2])}
values={'conditional_frequency':float(s/valid.sum()),'failure_bounds':[float(s/B),float((s+B-valid.sum())/B)],'ranks':r.tolist()}

import json
checks={k:bool(v) for k,v in checks.items()}
print(json.dumps(dict(checks=checks,values=values,passed=sum(checks.values()),total=len(checks)),indent=2));assert all(checks.values())
