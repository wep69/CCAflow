import numpy as np
z=np.array([[1.,0.],[0.,1.],[-1.,0.],[0.,-1.]]); center=z.mean(0); S=np.cov(z,rowvar=False); e,V=np.linalg.eigh(S); r2=np.sum(((z-center)@V/np.sqrt(e))**2,axis=1); radius=np.sqrt(np.max(r2)); axes=V*np.sqrt(e)*radius
sing=np.cov(np.column_stack([np.arange(25),np.arange(25)]),rowvar=False)
A=np.eye(3)[:,:2]; B=A@np.array([[0,-1],[1,0]]); sv=np.linalg.svd(A.T@B,compute_uv=False)
raw=np.array([[2.,4.],[6.,8.]]); w=np.array([[.5],[-.5]]); proj=((raw-np.array([1.,2.]))/np.array([2.,4.]))@w
checks={'center':np.allclose(center,0),'covariance':np.allclose(S,np.eye(2)*2/3),'ellipsoid_axes':np.allclose(axes@axes.T,np.eye(2)),'empirical_containment':np.all(r2<=radius**2+1e-12),'singularity':np.linalg.eigvalsh(sing)[0]<1e-10,'rotation_invariance':np.allclose(sv,1),'fixed_projection':np.allclose(proj,[[0.],[.5]])}
values={'radius':float(radius),'axes_product':(axes@axes.T).tolist(),'projection':proj.ravel().tolist()}

import json
checks={k:bool(v) for k,v in checks.items()}
print(json.dumps(dict(checks=checks,values=values,passed=sum(checks.values()),total=len(checks)),indent=2));assert all(checks.values())
