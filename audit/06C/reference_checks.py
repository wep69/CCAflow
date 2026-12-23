import numpy as np,json
from scipy.linalg import svd,qr
r=np.random.default_rng(63);n=80;x=r.normal(size=(n,4));y=np.c_[x[:,0]+r.normal(size=n),r.normal(size=n)]
a=qr(x-x.mean(0),mode='economic')[0];b=qr(y-y.mean(0),mode='economic')[0];u,d,vt=svd(a.T@b,full_matrices=True);A=a@u;B=b@vt.T
checks={};checks['full_unequal_basis']=A.shape==(80,4) and B.shape==(80,2)
checks['full_score_crossproduct']=bool(np.allclose(A.T@B,np.vstack([np.diag(d),np.zeros((2,2))])))
checks['remaining_root_identity']=bool(np.isclose(svd(A[:,1:].T@B[:,1:],compute_uv=False)[0],d[1]))
checks['truncated_wilks_differs']=bool(not np.isclose(np.prod(1-d*d),1-d[0]**2))
null=np.array([[(svd(A[:,k:].T@B[ix,k:],compute_uv=False)[0]) for k in range(2)] for ix in [r.permutation(n) for _ in range(99)]]);raw=(1+(null>=d).sum(0))/100;closed=np.maximum.accumulate(raw);checks['plus_one_and_closure']=bool(np.all(raw>=.01) and np.all(np.diff(closed)>=0) and np.all(closed>=raw))
v=np.array([.25,.5,.7,.9]);q=np.quantile(v,[.025,.975]);basic=2*.6-q[::-1];checks['basic_interval']=bool(np.allclose(basic,[.315,.93125]))
checks['cyclic_group']=all(((i+j)%n) in range(n) for i in range(n) for j in range(n));checks['restricted_not_group']=((2+(n-2))%n) not in range(2,n-1)
assert all(checks.values());print(json.dumps({'checks':checks,'roots':d.tolist(),'example_raw':raw.tolist(),'example_closed':closed.tolist(),'note':'Illustrative independent reference, not calibration; shared row permutation per replicate.'},indent=2))
