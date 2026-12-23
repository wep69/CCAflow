import json
checks={}
def check(name,ok,value=None):
 checks[name]={"pass":bool(ok),"value":value}
import numpy as np
from scipy.spatial.distance import squareform
from scipy.cluster.hierarchy import linkage,fcluster
from sklearn.metrics import adjusted_rand_score
P=np.array([[1,2,1],[1,2,1],[2,1,0],[2,1,2]],float)
def co(P):
 n,B=P.shape;num=np.zeros((n,n));den=num.copy()
 for v in P.T:
  valid=np.isfinite(v)&(v>0);ok=np.outer(valid,valid);den+=ok;num+=ok&(v[:,None]==v[None,:])
 return np.divide(num,den,out=np.full_like(num,np.nan),where=den>0),num,den
p,num,den=co(P);check('label_invariance',np.allclose(p,co(P*10)[0],equal_nan=True));check('pair_denominator',den[0,2]==2);check('noise_not_cluster',den[2,2]==2);check('bounds',num[0,2]/3==0 and (num[0,2]+3-den[0,2])/3==1/3);check('coverage_rejection',not np.all(den/3>=.9));check('coverage_acceptance',np.all(den/3>=.6));D=1-p;np.fill_diagonal(D,0);cl=fcluster(linkage(squareform(D),method='average'),2,criterion='maxclust');check('consensus_partition',adjusted_rand_score([1,1,2,2],cl)==1);check('all_noise_undefined',np.isnan(co(np.zeros((4,3)))[0]).all())

print(json.dumps({"checks":checks,"passed":sum(x["pass"] for x in checks.values()),"total":len(checks)},indent=2));assert all(x["pass"] for x in checks.values())
