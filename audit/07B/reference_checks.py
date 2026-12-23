import json
checks={}
def check(name,ok,value=None):
 checks[name]={"pass":bool(ok),"value":value}
import numpy as np
from scipy.cluster.hierarchy import linkage, fcluster
rng=np.random.default_rng(22)
z=rng.normal(size=(24,4));g=np.repeat(np.arange(6),4);w=rng.uniform(.5,2,len(g))
mean=np.array([z[g==i].mean(0) for i in range(6)])
weighted=np.array([np.average(z[g==i],axis=0,weights=w[g==i]) for i in range(6)])
A=rng.normal(size=(4,3));b=rng.normal(size=3)
q=z@A+b
check('simple_projection_commutes',np.allclose(np.array([q[g==i].mean(0) for i in range(6)]),mean@A+b))
check('weighted_projection_commutes',np.allclose(np.array([np.average(q[g==i],axis=0,weights=w[g==i]) for i in range(6)]),weighted@A+b))
mu=mean@A+b;sc=mu.std(0,ddof=1);m=(mu-mu.mean(0))/sc;r=(q-mu.mean(0))/sc
check('mean_recipe_preserved',np.allclose(np.array([r[g==i].mean(0) for i in range(6)]),m))
cl=fcluster(linkage(m,method='ward'),3,criterion='maxclust');check('membership_inheritance',len(cl[g])==24 and all(len(set(cl[g][g==i]))==1 for i in range(6)))

print(json.dumps({"checks":checks,"passed":sum(x["pass"] for x in checks.values()),"total":len(checks)},indent=2));assert all(x["pass"] for x in checks.values())
