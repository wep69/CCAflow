import numpy as np, json,sys
from scipy.linalg import eigh
from scipy.stats import rankdata,norm
from scipy.optimize import minimize
from pathlib import Path
phase=sys.argv[1]; rng=np.random.default_rng(93); checks={};details={}
def check(n,v):checks[n]=bool(v)
def close(a,b):return np.allclose(a,b,atol=1e-9,rtol=1e-9)
if phase=='09A':
 x=rng.normal(size=(120,4));y=x@rng.normal(size=(4,3))+rng.normal(size=(120,3));x-=x.mean(0);y-=y.mean(0)
 X=x.copy();Y=y.copy();P=np.eye(4);Q=np.eye(3);us=[];vs=[];aa=[];bb=[]
 for k in range(3):
  a,_,b=np.linalg.svd(X.T@Y,full_matrices=False);a=a[:,0];b=b[0];u=X@a;v=Y@b;A=P@a;B=Q@b;aa.append(A);bb.append(B);us.append(u);vs.append(v)
  P-=np.outer(A,u@X)/(u@u);Q-=np.outer(B,v@Y)/(v@v);X=x@P;Y=y@Q
 U=np.array(us).T;V=np.array(vs).T
 check('effective_x',close(x@np.array(aa).T,U));check('effective_y',close(y@np.array(bb).T,V));check('orthogonal_x',close(U.T@U,np.diag(np.diag(U.T@U))));check('orthogonal_y',close(V.T@V,np.diag(np.diag(V.T@V))))
 x[:,1]=x[:,0]+.2*x[:,1];t=y[:,0];G=x.T@x/len(x);h=x.T@t/len(x)
 a=np.linalg.solve(G+.01*np.eye(4),h);b=np.linalg.solve(G+2*np.eye(4),h);a/=np.linalg.norm(a);b/=np.linalg.norm(b)
 check('ridge_direction_changes',np.linalg.norm(a-b)>1e-4);details['normalized_direction_distance']=float(np.linalg.norm(a-b));check('legacy_scalar_cancellation',close(h/np.linalg.norm(h),(h/3)/np.linalg.norm(h/3)))
 # coordinate update objective with L1 and ridge; independent convex minimization check
 pen=.03;ridge=.2;z=np.zeros(4)
 for _ in range(10000):
  old=z.copy()
  for j in range(4):
   r=h[j]-G[j]@z+G[j,j]*z[j];z[j]=np.sign(r)*max(abs(r)-pen,0)/(G[j,j]+ridge)
  if np.max(abs(z-old))<1e-12:break
 grad=G@z-h+ridge*z; nz=abs(z)>1e-10
 check('elastic_kkt',np.max(abs(grad[nz]+pen*np.sign(z[nz])))<1e-8 and np.all(abs(grad[~nz])<=pen+1e-8))
elif phase=='09B':
 s=np.array([1,1,2,4,4,4,8.]);u=(rankdata(s)-.5)/len(s);mapped=(np.searchsorted(s,s,'left')+np.searchsorted(s,s,'right'))/(2*len(s));check('training_ties',close(u,mapped));check('normal_scores',close(norm.ppf(u),norm.ppf(mapped)));z=np.array([-2,1,3,8,100.]);r=np.clip((np.searchsorted(s,z,'left')+np.searchsorted(s,z,'right'))/(2*len(s)),.5/len(s),1-.5/len(s));check('tails_finite',np.isfinite(norm.ppf(r)).all());check('monotone',np.all(np.diff(r)>=0));details['training_map']=u.tolist()
 A=rng.normal(size=(5,5));S=A@A.T;d,e=eigh(S);P=np.sqrt(5)*np.diag(np.sqrt(d))@e.T;P=np.vstack((P,-P));check('scatter_exact',close(P.T@P/len(P),S));check('scatter_centered',close(P.mean(0),0));check('cross_scatter_exact',close(P[:,:2].T@P[:,2:]/len(P),S[:2,2:]));
 # outlier alters ordinary moment much more than winsorized covariance in this scenario
 Z=rng.normal(size=(100,4));Z[:,2]=Z[:,0]+.2*Z[:,2];Z[0]=1e4;med=np.median(Z,0);mad=np.median(abs(Z-med),0)*1.4826;W=np.clip((Z-med)/mad,-4.5,4.5);check('winsor_scatter_differs',np.linalg.norm(np.cov(Z.T)-np.cov(W.T))>1e4)
elif phase=='09C':
 x=rng.normal(size=(40,3));K=x@x.T;C=K-K.mean(0)-K.mean(1)[:,None]+K.mean();d,e=eigh(C);i=d>1e-10;F=e[:,i]*np.sqrt(d[i]);check('kernel_training_projection',close(C@e[:,i]/np.sqrt(d[i]),F));check('kernel_centered',close(C.mean(0),0));check('kernel_psd',min(d)>-1e-9)
 u=rng.normal(size=(40,2));v=u*np.array([-1,1]);sign=np.sign(np.sum(u*v,axis=0));check('encoder_orientation',close(v*sign,u));check('negative_signed_correlation',np.corrcoef(u[:,0],v[:,0])[0,1]<-.999)
 wx=rng.normal(size=(3,2));wy=rng.normal(size=(4,2));R=np.linalg.qr(rng.normal(size=(2,2)))[0];check('latent_rotation_covariance',close(wx@wy.T,(wx@R)@(wy@R).T));check('latent_rotation_marginal',close(wx@wx.T,(wx@R)@(wx@R).T));
 # one-dimensional nonlinear mapping demonstrates ordered model roots differ from root at posterior mean covariance
 covs=[np.array([[1,.2],[.2,1]]),np.array([[4,1],[1,1]])];roots=[c[0,1]/np.sqrt(c[0,0]*c[1,1]) for c in covs];C=np.mean(covs,axis=0);root=C[0,1]/np.sqrt(C[0,0]*C[1,1]);check('posterior_root_not_mean_root',abs(root-np.mean(roots))>1e-3);details['root_of_mean_covariance']=float(root);details['mean_of_roots']=float(np.mean(roots))
 print('',end='')
result=dict(phase=phase,scope='Independent numerical reference; R implementation not executed',checks=checks,passed=sum(checks.values()),total=len(checks),details=details);print(json.dumps(result,indent=2));assert all(checks.values())
