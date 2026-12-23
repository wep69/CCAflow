import numpy as np, json, sys
from scipy.linalg import eigh
rng=np.random.default_rng(391)
phase=sys.argv[1]; checks={}; values={}
def check(k,v): checks[k]=bool(v)
def close(a,b):return np.allclose(a,b,rtol=1e-9,atol=1e-9)
def project(Z,ids):
    A=np.eye(len(np.unique(ids)))[np.unique(ids,return_inverse=True)[1]]
    return A@np.linalg.pinv(A)@Z
n=48;u=np.repeat(np.arange(12),4);a=u//4;b=np.tile(np.repeat(np.arange(2),2),12)
X=rng.normal(size=(n,2))+np.c_[a,u/5];Y=X+rng.normal(size=(n,2));Z=np.c_[X,Y];Z-=Z.mean(0)
if phase=='03D':
    A=project(Z,a);B=project(Z,b);AB=project(Z,a*2+b)-A-B;E=Z-A-B-AB
    between=project(Z,u);within=Z-between
    check('reconstruction',close(A+B+AB+E,Z));check('orthogonality',all(close(i.T@j,0) for k,i in enumerate([A,B,AB,E]) for j in [A,B,AB,E][k+1:]));check('ss_additivity',close(sum(np.sum(i*i) for i in [A,B,AB,E]),np.sum(Z*Z)));check('within_group_zero',close(project(within,u),0));check('between_within_cross',close(between.T@within,0));check('between_mean',close(between[0],Z[:4].mean(0)))
    # Unbalanced cell design: sequential effects depend on order.
    idx=np.arange(n)!=0;z=Z[idx]-Z[idx].mean(0);pa=project(z,a[idx]);pb=project(z,b[idx]);check('unbalanced_order_dependence',not close(pa.T@pb,0));check('cross_cov_additivity',close(sum(i[:,:2].T@i[:,2:] for i in [A,B,AB,E]),Z[:,:2].T@Z[:,2:]));values={'between_ss':float(np.sum(between**2)),'within_ss':float(np.sum(within**2))}
elif phase=='03E':
    whole=np.repeat(np.arange(6),8);sub=np.repeat(np.arange(24),2)
    p=project(Z,whole);q=project(Z,sub)-p;r=Z-p-q
    check('nested_reconstruction',close(p+q+r,Z));check('nested_orthogonality',all(close(i.T@j,0) for i,j in [(p,q),(p,r),(q,r)]));check('stratum_ranks',np.linalg.matrix_rank(np.eye(6)[whole]) - 1==5 and 24-6==18 and 48-24==24)
    # Known variance oracle, not REML: GLS fixed means for balanced random intercept.
    n=60;unit=np.repeat(np.arange(10),6);trt=np.tile(np.repeat(np.arange(3),2),10);D=np.c_[np.ones(n),np.eye(3)[trt][:,1:]];L=np.c_[np.ones(3),np.eye(3)[:,1:]];inc=np.eye(10)[unit];V=4*inc@inc.T+.3*np.eye(n);y=D@np.array([2.,1.,-1.])+inc@rng.normal(size=10)+rng.normal(size=n)
    beta=np.linalg.solve(D.T@np.linalg.solve(V,D),D.T@np.linalg.solve(V,y));check('balanced_gls_group_means',close(L@beta,[y[trt==j].mean() for j in range(3)]));check('gls_normal_equations',close(D.T@np.linalg.solve(V,y-D@beta),0));check('fixed_covariance_psd',np.min(np.linalg.eigvalsh(np.linalg.inv(D.T@np.linalg.solve(V,D))))>0);values={'stratum_df':[5,18,24],'known_variance_gls_means':(L@beta).tolist()}
else:
    X=Z[:,:2];Y=Z[:,2:];sx=X.std(0,ddof=1);sy=Y.std(0,ddof=1);Xs=X/sx;Ys=Y/sy
    def invsqrt(S):d,V=eigh(S);return (V/d**.5)@V.T
    Wx=invsqrt(np.cov(Xs,rowvar=False)+.3*np.eye(2));Wy=invsqrt(np.cov(Ys,rowvar=False)+.2*np.eye(2));P,_,Qt=np.linalg.svd(Wx@(Xs.T@Ys/(len(X)-1))@Wy);A=Wx@P;B=Wy@Qt.T;U=Xs@A;V=Ys@B
    corr=lambda a,b:np.corrcoef(a.T,b.T)[:a.shape[1],a.shape[1]:]
    L=corr(X,U);C=corr(X,V);raw=A/sx[:,None];std=raw*sx[:,None]/U.std(0,ddof=1)
    check('affine_raw_reconstruction',close(X@raw,U));check('unit_sd_score_reconstruction',close(Xs@std,U/U.std(0,ddof=1)));check('structure_direct',close(L,corr(Xs,U)));check('cross_direct',close(C,corr(Xs,V)));check('squared_loadings_bounds',np.all(L**2<=1+1e-12));check('scaled_input_invariance',close(corr(X*np.array([5.,2.]),U),L));check('paired_sign_flip',close(corr(X,-U),-L));check('ridge_identity_not_assumed',not close(C,L*np.diag(corr(U,V))));values={'loadings':L.tolist(),'cross_loadings':C.tolist(),'standardized_weights':std.tolist()}
print(json.dumps({'phase':phase,'scope':'independent Python oracle, not R execution','checks':checks,'passed':sum(checks.values()),'total':len(checks),'values':values},indent=2));assert all(checks.values())
