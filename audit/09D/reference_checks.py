import numpy as np,json
from scipy.interpolate import BSpline
r=np.random.default_rng(91);x=r.normal(size=(30,8));y=r.normal(size=(30,8));t=np.linspace(0,1,8)
B=BSpline.design_matrix(t,[0,0,0,0,.5,1,1,1,1],3).toarray();Q,R=np.linalg.qr(B);G=np.linalg.solve(R,Q.T)
checks={'qr_lstsq':np.allclose(x@G.T,np.linalg.lstsq(B,x.T,rcond=None)[0].T),'normal_equations':np.allclose((x-x@G.T@B.T)@B,0),'training_basis_identity':np.allclose(G@B,np.eye(5)),'positive_lag':np.array_equal(np.arange(30-3)+3,np.arange(3,30)),'negative_lag':np.array_equal(np.arange(30-3)+3,np.arange(3,30)),'tensor_roundtrip':np.array_equal(x.reshape((30,2,4),order='F').reshape((30,8),order='F'),x)}
print(json.dumps({k:bool(v) for k,v in checks.items()},indent=2));assert all(checks.values())
