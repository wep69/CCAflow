import numpy as np
from scipy.cluster.hierarchy import linkage,cut_tree
from scipy.spatial.distance import pdist
from scipy.optimize import linear_sum_assignment
rng=np.random.default_rng(120); z=np.vstack([rng.normal(loc=-4,scale=.12,size=(10,2)),rng.normal(loc=4,scale=.12,size=(10,2))]); Z=(z-z.mean(0))/z.std(0,ddof=1); true=np.repeat([0,1],10)
checks={'sample_scaling':np.allclose(Z.std(0,ddof=1),1),'translation_invariance':np.allclose(pdist(z),pdist(z+10))}; values={}
for method in ['ward','average','complete']:
 cl=cut_tree(linkage(Z,method=method),n_clusters=2).ravel(); mat=np.array([[sum((true==i)&(cl==j)) for j in range(2)] for i in range(2)]); a,b=linear_sum_assignment(-mat); acc=mat[a,b].sum()/len(cl); ctr=np.array([Z[cl==i].mean(0) for i in range(2)]); within=np.sum((Z-ctr[cl])**2); between=np.sum(np.bincount(cl)[:,None]*ctr**2); checks[method+'_recovery']=acc==1;checks[method+'_ss']=np.isclose(within+between,np.sum(Z**2));values[method+'_accuracy']=float(acc)

import json
checks={k:bool(v) for k,v in checks.items()}
print(json.dumps(dict(checks=checks,values=values,passed=sum(checks.values()),total=len(checks)),indent=2));assert all(checks.values())
