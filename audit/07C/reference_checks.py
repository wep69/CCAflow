import json
checks={}
def check(name,ok,value=None):
 checks[name]={"pass":bool(ok),"value":value}
import numpy as np
from scipy.spatial.distance import cdist
from scipy.linalg import eigh
from scipy.cluster.hierarchy import linkage,fcluster
from sklearn.cluster import KMeans,DBSCAN
from sklearn.metrics import adjusted_rand_score
rng=np.random.default_rng(44);z=np.r_[rng.normal(-4,.15,(20,2)),rng.normal(4,.15,(20,2))];truth=np.repeat([0,1],20)
D=cdist(z,z);A=np.exp(-.5*D**2);np.fill_diagonal(A,0);d=A.sum(1);S=A/np.sqrt(np.outer(d,d));ev,U=eigh(S);u=U[:,-2:];u/=np.linalg.norm(u,axis=1)[:,None]
check('normalized_adjacency_symmetric',np.allclose(S,S.T));check('spectral_unit_rows',np.allclose(np.linalg.norm(u,axis=1),1));ari=adjusted_rand_score(truth,KMeans(2,n_init=10,random_state=1).fit_predict(u));check('spectral_separated_partition',ari==1,ari)
cl=DBSCAN(eps=.6,min_samples=4).fit_predict(np.r_[z,[[100,100]]]);check('density_noise_excluded',cl[-1]==-1);check('density_partition',adjusted_rand_score(truth,cl[:-1])==1)
for method in ['ward','average','complete']:check(method+'_partition',adjusted_rand_score(truth,fcluster(linkage(z,method=method),2,criterion='maxclust'))==1)

print(json.dumps({"checks":checks,"passed":sum(x["pass"] for x in checks.values()),"total":len(checks)},indent=2));assert all(x["pass"] for x in checks.values())
