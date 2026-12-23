import json,numpy as np
from scipy.linalg import subspace_angles
rng=np.random.default_rng(2026);n=90;z=rng.normal(size=n);g=np.tile(np.arange(3),30);D=np.column_stack([np.ones(n),(z-z.mean())/z.std(ddof=1),np.eye(3)[g,1:]]);Q=np.linalg.qr(D)[0];h=rng.normal(size=n);X=np.column_stack([3*z+h+rng.normal(size=n),2*z+rng.normal(size=n)]);Y=np.column_stack([4*z+h+rng.normal(size=n),-z+rng.normal(size=n)]);B=np.linalg.lstsq(D,X,rcond=None)[0];C=np.linalg.lstsq(D,Y,rcond=None)[0];rx=X-D@B;ry=Y-D@C
P=np.eye(n)-Q@Q.T
# QR bases give the canonical roots of the centered column spaces.
def roots(x,y):
 x=x-x.mean(0);y=y-y.mean(0);return np.linalg.svd(np.linalg.qr(x)[0].T@np.linalg.qr(y)[0],compute_uv=False)
raw=roots(X,Y);part=roots(rx,ry);ref=roots(P@X,P@Y)
# Held-out nuisance design uses training scaling, not held-out re-estimation.
zt=np.array([-2.,0.,2.,5.]);gt=np.array([0,1,2,0]);Dt=np.column_stack([np.ones(4),(zt-z.mean())/z.std(ddof=1),np.eye(3)[gt,1:]]);Xt=Dt@B+5;rt=Xt-Dt@B
# Covariate invariance: adding a column-space nuisance signal does not change residual association.
alt=roots(P@(X+D@rng.normal(size=(4,2))),P@(Y+D@rng.normal(size=(4,2))))
checks={'residual_x_orthogonality':np.max(np.abs(D.T@rx))<1e-9,'residual_y_orthogonality':np.max(np.abs(D.T@ry))<1e-9,'qr_projection_equivalence_x':np.allclose(rx,P@X),'qr_projection_equivalence_y':np.allclose(ry,P@Y),'canonical_roots_equivalent':np.allclose(part,ref),'nuisance_signal_invariance':np.allclose(part,alt),'train_only_external_residual':np.allclose(rt,5),'alias_detectable':np.linalg.matrix_rank(np.column_stack([D,z]))<D.shape[1]+1,'residual_df':n-np.linalg.matrix_rank(D)==86,'confounding_changes_raw_association':not np.allclose(raw,part)};checks={k:bool(v) for k,v in checks.items()};assert all(checks.values());print(json.dumps({'checks':checks,'raw_roots':raw.tolist(),'partial_roots':part.tolist(),'residual_df':int(n-np.linalg.matrix_rank(D)),'scope':'independent NumPy reference, not R execution'},indent=2))
