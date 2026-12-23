import numpy as np,json
rng=np.random.default_rng(420)
x=rng.normal(size=(80,4)); y=x@rng.normal(size=(4,3))+rng.normal(size=(80,3)); x-=x.mean(0);y-=y.mean(0)
S=x.T@x/79; T=y.T@y/79; C=x.T@y/79
def solve(S,T,C):
 def W(a):
  d,v=np.linalg.eigh(a); k=d>d.max()*1e-10;return v[:,k]/np.sqrt(d[k])
 a,b=W(S),W(T);u,r,vt=np.linalg.svd(a.T@C@b,full_matrices=False);return a@u,b@vt.T,r
A,B,r=solve(S,T,C); qx=np.linalg.qr(x)[0];qy=np.linalg.qr(y)[0];rho=np.linalg.svd(qx.T@qy,compute_uv=False)
R,Q,d=solve(S+np.eye(4),T+np.eye(3),C); obs=np.diag(np.corrcoef((x@R).T,(y@Q).T)[:3,3:]);
alpha,beta=.6,.8; sx=(1-alpha)*S+alpha*np.diag(np.diag(S));sy=(1-beta)*T+beta*np.diag(np.diag(T));c=np.sqrt((1-alpha)*(1-beta))*C
joint=np.block([[sx,c],[c.T,sy]]);_,_,rr=solve(sx,sy,c)
# one-dimensional and deliberately incoherent marginal covariance example
bad=np.array([[1,.9],[.9,1]]);_,_,bad_r=solve(np.eye(2),np.eye(2),bad)
xdup=np.c_[x,x[:,0]];_,_,rdup=solve(xdup.T@xdup/79,T,xdup.T@y/79)
checks={'classical_qr_equivalence':np.allclose(r,rho),'metric_normalization':np.allclose(A.T@S@A,np.eye(3)),'observed_classical':np.allclose(np.diag(np.corrcoef((x@A).T,(y@B).T)[:3,3:]),r),'ridge_distinct':np.max(abs(obs-d))>1e-4,'joint_psd':np.linalg.eigvalsh(joint).min()>-1e-10,'joint_objective_bounded':rr.max()<=1+1e-10,'marginal_counterexample':bad_r.max()>1,'duplicate_rank_reference':np.allclose(rdup,r),'one_variable':np.allclose(solve(S[:1,:1],T,C[:1,:])[2],np.linalg.norm(C[:1,:]@np.linalg.inv(np.linalg.cholesky(T)).T)/np.sqrt(S[0,0]))}
# independently verify scalar relation using quadratic form (avoid dependence on Cholesky orientation)
checks['one_variable']=np.allclose(solve(S[:1,:1],T,C[:1,:])[2]**2,(C[:1,:]@np.linalg.solve(T,C[:1,:].T)/S[0,0]).ravel())
print(json.dumps({'checks':{k:bool(v) for k,v in checks.items()},'passed':sum(map(bool,checks.values())),'total':len(checks),'classical':r.tolist(),'ridge_objective':d.tolist(),'ridge_observed':obs.tolist(),'joint_min_eigenvalue':float(np.linalg.eigvalsh(joint).min()),'marginal_max_objective':float(bad_r.max()),'scope':'Independent NumPy reference; not R execution'},indent=2)); assert all(checks.values())
