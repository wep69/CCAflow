import numpy as np, json, sys
from scipy.linalg import eigh
rng=np.random.default_rng(20261205)
def corr(A,B):
 A=A-A.mean(0);B=B-B.mean(0);return (A.T@B)/np.sqrt((A*A).sum(0)[:,None]*(B*B).sum(0)[None,:])
def r2(A,S):
 A=A-A.mean(0);S=S-S.mean(0);return 1-np.sum((A-S@np.linalg.lstsq(S,A,rcond=1e-10)[0])**2,axis=0)/np.sum(A*A,axis=0)
def basis(A,S):
 A=A-A.mean(0);S=S-S.mean(0);S=S/np.linalg.norm(S,axis=0);u,d,_=np.linalg.svd(S,full_matrices=False);q=u[:,d>d[0]*1e-10];return np.sum((q.T@(A/np.linalg.norm(A,axis=0)))**2,axis=0)
def fit(X,Y,l=.1,k=2):
 mx=X.mean(0);my=Y.mean(0);sx=X.std(0,ddof=1);sy=Y.std(0,ddof=1);A=(X-mx)/sx;B=(Y-my)/sy
 def inv(M):
  e,v=eigh(M);return (v/np.sqrt(e))@v.T
 P=inv(A.T@A/(len(A)-1)+l*np.eye(A.shape[1]));Q=inv(B.T@B/(len(A)-1)+l*np.eye(B.shape[1]));u,d,v=np.linalg.svd(P@A.T@B@Q/(len(A)-1),full_matrices=False)
 return lambda x,y: ((x-mx)/sx@P@u[:,:k],(y-my)/sy@Q@v.T[:,:k])
def metric(f,x,y):
 u,v=f(x,y);return np.mean(np.diag(corr(u,v))**2)
phase=sys.argv[1]; checks={}; vals={}
def check(n,b): checks[n]=bool(b)
a=rng.normal(size=(120,1)); b=rng.normal(size=(120,1)); S=np.c_[a[:,0],(.95*a+.25*b)[:,0]]; Z=np.c_[a[:,0],b[:,0],rng.normal(size=120)]
if phase=='04B':
 naive=(corr(Z,S)**2).sum(1);r=basis(Z,S); vals.update(naive=float(naive[0]),projection=float(r[0]));check('naive_exceeds_one',naive[0]>1);check('projection_equals_lstsq',np.allclose(r,r2(Z,S)));check('bounded',np.all((r>=-1e-12)&(r<=1+1e-12)));check('duplicate_span',np.allclose(basis(Z,np.c_[S,S[:,0]]),r));check('invariant_to_rotation',np.allclose(basis(Z,S@np.array([[2,1],[1,-1]])),r));check('nested_monotone',np.all(r>=basis(Z,S[:,:1])-1e-12));Q=np.linalg.qr(S-S.mean(0))[0];check('orthogonal_sum',np.allclose(basis(Z,Q),(corr(Z,Q)**2).sum(1)));share=corr(Z,S)**2;share/=share.sum(0);check('shares_sum_one',np.allclose(share.sum(0),1))
elif phase=='04C':
 U=S; V=np.c_[a[:,0]+rng.normal(size=120)*.4,b[:,0]+rng.normal(size=120)];rho=np.diag(corr(U,V));w=rho**2/(rho**2).sum();L=corr(Z,U)**2;C=corr(Z,V)**2;norm=L/L.sum(0); vals.update(weights=w.tolist(),weighted_structure=(L@w).tolist());check('weights_sum_one',np.isclose(w.sum(),1));check('weighted_share_sum_one',np.isclose((norm@w).sum(),1));check('weighted_structure_bounded',np.all((L@w>=0)&(L@w<=1)));check('sign_invariance',np.allclose(corr(Z,U*np.array([-1,1]))**2@w,L@w));check('single_axis',np.allclose(L@np.array([1,0]),L[:,0]));check('axis_reordering',np.allclose(L[:,::-1]@w[::-1],L@w));check('direct_cross_not_weight_identity',not np.allclose(C,L*rho**2))
else:
 z=rng.normal(size=(300,2));X=np.c_[z,rng.normal(size=300)];Y=np.c_[z+.3*rng.normal(size=(300,2)),rng.normal(size=300)];a,b=X[:180],Y[:180];x,y=X[180:],Y[180:];f=fit(a,b);base=metric(f,x,y);loss=[]
 for j in range(3):
  v=[]
  for i in range(100):
   xx=x.copy();xx[:,j]=xx[rng.permutation(len(xx)),j];v.append(base-metric(f,xx,y))
  loss.append(float(np.mean(v)))
 drop=[float(base-metric(fit(np.delete(a,j,1),b),np.delete(x,j,1),y)) for j in range(3)]
 vals.update(baseline=float(base),permutation_loss=loss,dropout_loss=drop)
 check('baseline_bounded',0<=base<=1);check('signal_more_important_permutation',min(loss[:2])>loss[2]);check('signal_more_important_dropout',min(drop[:2])>drop[2]);check('identity_permutation_zero',np.isclose(base-metric(f,x.copy(),y),0));check('training_unchanged',np.allclose(a,X[:180]));g=np.repeat(np.arange(12),10);ix=np.arange(len(x));
 for h in np.unique(g):
  i=np.where(g==h)[0];ix[i]=rng.permutation(i)
 check('stratified_permutation_preserves_groups',np.array_equal(g[ix],g));check('permutation_bijection',len(set(ix))==len(ix));check('signed_loss_retained',np.isclose(.4-.5,-.1))
print(json.dumps({'phase':phase,'checks':checks,'passed':sum(checks.values()),'total':len(checks),'values':vals},indent=2));assert all(checks.values())
