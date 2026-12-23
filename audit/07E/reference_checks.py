import json
import numpy as np
checks={}
def check(n,ok,value=None): checks[n]={"pass":bool(ok),"value":value}
from sklearn.metrics import silhouette_samples,calinski_harabasz_score,davies_bouldin_score,adjusted_rand_score
from scipy.spatial.distance import cdist
z=np.array([[0,0],[0,1],[5,5],[5,6],[99,99]],float); labels=np.array([1,1,2,2,0]);ok=labels>0;x=z[ok];a=labels[ok];D=cdist(x,x);C=np.array([x[a==i].mean(0) for i in [1,2]])
s=[]
for i in range(len(x)):
 own=np.where(a==a[i])[0]; own=own[own!=i]; aa=D[i,own].mean();bb=D[i,a!=a[i]].mean();s.append((bb-aa)/max(aa,bb))
check('silhouette_reference',np.allclose(s,silhouette_samples(x,a)),float(np.mean(s)))
W=np.sum((x-C[a-1])**2);T=np.sum((x-x.mean(0))**2);ch=(T-W)*2/W;check('CH_reference',np.isclose(ch,calinski_harabasz_score(x,a)),float(ch))
spread=np.array([np.linalg.norm(x[a==i]-C[i-1],axis=1).mean() for i in [1,2]]);db=spread.sum()/np.linalg.norm(C[0]-C[1]);check('DB_reference',np.isclose(db,davies_bouldin_score(x,a)),float(db))
check('noise_coverage',ok.mean()==.8,float(ok.mean()))
check('ARI_label_invariance',adjusted_rand_score(a,10*a)==1,1.0)
from itertools import combinations
pairs=list(combinations(range(len(a)),2));A={p for p in pairs if a[p[0]]==a[p[1]]};b=np.array([1,2,1,2]);B={p for p in pairs if b[p[0]]==b[p[1]]};check('pair_jaccard',len(A&B)/len(A|B)==0,0.0)
P=np.array([[1,2],[1,2],[2,0]]);valid=(P[0]>0)&(P[2]>0);check('pairwise_coverage',valid.mean()==.5,float(valid.mean()))
print(json.dumps({"checks":checks,"passed":sum(v["pass"] for v in checks.values()),"total":len(checks)},indent=2));assert all(v["pass"] for v in checks.values())
