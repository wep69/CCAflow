"""Independent numerical identities, not execution of CCAflow R code."""
import json
import numpy as np
from scipy.stats import rankdata, norm
rng=np.random.default_rng(20261206)
x=rng.normal(size=(160,3))*[2.,.4,9.]+[8,1,4]
a=np.array([[.6,-.2],[-.7,.4],[.3,.8]])
c=np.median(x,axis=0);s=np.array([1.2,2.3,3.4]);z=(x-c)/s;u=z@a
raw=a/s[:,None];std=raw*x.std(0,ddof=1)[:,None]/u.std(0,ddof=1)
cor=lambda X,Y: np.corrcoef(X.T,Y.T)[:X.shape[1],X.shape[1]:]
checks={}
checks['affine_raw_reconstruction']=bool(np.allclose((x-c)@raw,u,rtol=1e-12,atol=1e-12))
checks['standardized_score_reconstruction']=bool(np.allclose((x-x.mean(0))/x.std(0,ddof=1)@std,(u-u.mean(0))/u.std(0,ddof=1)))
f=np.array([7.,.2,2.]);xr=x*f;rawr=raw/f[:,None]
checks['feature_unit_invariance']=bool(np.allclose(rawr*xr.std(0,ddof=1)[:,None]/u.std(0,ddof=1),std))
k=np.array([2.,.25]);checks['positive_score_scale_invariance']=bool(np.allclose((raw*k)*x.std(0,ddof=1)[:,None]/(u*k).std(0,ddof=1),std))
checks['same_shape_wrong_projection_detected']=bool(not np.allclose(z@(2*a),u))
xt=np.c_[np.exp(x[:,0]/2),x[:,1],x[:,2]];t=(rankdata(xt,axis=0)-.5)/len(x);v=norm.ppf(t)@a
rraw=cor(xt,v);rtrans=cor(norm.ppf(t),v)
checks['raw_and_transformed_loading_not_equivalent']=bool(np.max(np.abs(rraw-rtrans))>.05)
# A pair of nonorthogonal score directions: joint R2 is bounded, while sum of marginal squared correlations need not be.
w=np.c_[u[:,0],u[:,0]+.1*u[:,1]];w=w-w.mean(0);q=np.linalg.qr(w)[0];v0=w[:,0]/np.linalg.norm(w[:,0]);r2=float(np.sum((q.T@v0)**2));marg=float(np.sum(cor(v0[:,None],w)**2))
checks['joint_projection_not_marginal_sum']=bool(abs(r2-1)<1e-10 and marg>1.9)
# standardized common coordinate system for comparing coefficients from different fitted preprocessing
s2=np.array([3.,.5,7.]);a2=raw*s2[:,None];u2=((x-c)/s2)@a2;std2=(a2/s2[:,None])*x.std(0,ddof=1)[:,None]/u2.std(0,ddof=1)
checks['common_tour_coordinate_invariance']=bool(np.allclose(std,std2))
# Nonorthogonal score coordinates can produce association vector norms greater than one.
checks['no_unit_circle_for_nonorthogonal_axes']=bool(np.sqrt(marg)>1 and abs(np.corrcoef(w.T)[0,1])>1e-8)
result={'scope':'Independent Python numerical identities; not execution of R or engine validation','seed':20261206,'checks':checks,'passed':sum(checks.values()),'total':len(checks),'max_raw_transformed_loading_difference':float(np.max(np.abs(rraw-rtrans))),'joint_r_squared':r2,'sum_marginal_squared_correlations':marg,'native_standardized_max_difference':float(np.max(np.abs(a-std)))}
print(json.dumps(result,indent=2));assert all(checks.values())
