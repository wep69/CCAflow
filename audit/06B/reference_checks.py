import numpy as np,json,itertools
from scipy.optimize import linear_sum_assignment
from scipy.linalg import subspace_angles,orthogonal_procrustes
s=np.array([[.9,.8],[.85,.1]]);i,j=linear_sum_assignment(-s);opt=s[i,j].sum();checks={'global_beats_greedy':bool(opt>1),'global_value':bool(np.isclose(opt,1.65))}
r=np.random.default_rng(62)
for n in range(2,7):
 a=r.random((n,n));i,j=linear_sum_assignment(-a);assert np.isclose(a[i,j].sum(),max(sum(a[k,p[k]] for k in range(n)) for p in itertools.permutations(range(n))))
checks['brute_force_oracle']=True
a=r.normal(size=(8,3));b=a[:,[2,0,1]]*[-1,1,-1];c=(a/np.linalg.norm(a,axis=0)).T@(b/np.linalg.norm(b,axis=0));i,j=linear_sum_assignment(-abs(c));checks['sign_and_swap']=bool(np.allclose(abs(c[i,j]),1));checks['subspace_invariance']=bool(np.max(subspace_angles(a,b))<1e-12)
q,_=np.linalg.qr(r.normal(size=(3,3)));rot,_=orthogonal_procrustes(a@q,a);checks['procrustes']=bool(np.allclose(a@q@rot,a));assert all(checks.values());print(json.dumps({'checks':checks,'optimal_score':opt,'greedy_score':1.0},indent=2))
