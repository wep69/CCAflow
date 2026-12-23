"""Independent numerical oracles and explicit counterexamples; does not run R.
Usage: python reference_checks.py [output.json]. Requires numpy, scipy.
"""
import json, sys
import numpy as np
from scipy.linalg import cholesky, solve_triangular, subspace_angles
from scipy.optimize import linear_sum_assignment
from scipy.stats import rankdata
rng=np.random.default_rng(20261205)
TOL=1e-9
rows=[]
def add(id,description,observed,expected,ok,tol=None):
    rows.append(dict(id=id,description=description,observed=observed,expected=expected,tolerance=tol,passed=bool(ok)))
def close(id,desc,a,b,tol=TOL):
    err=float(np.max(np.abs(np.asarray(a)-np.asarray(b))))
    add(id,desc,err,0,err<=tol,tol)
def invsqrt(S):
    d,V=np.linalg.eigh(S); keep=d>max(d.max(),1)*1e-10
    return (V[:,keep]/np.sqrt(d[keep]))@V[:,keep].T
def covfit(X,Y,lx=0,ly=0,ax=0,ay=0):
    S=X.T@X/(len(X)-1); T=Y.T@Y/(len(X)-1); C=X.T@Y/(len(X)-1)
    G=(1-ax)*S+ax*np.diag(np.diag(S))+lx*np.eye(S.shape[0]); H=(1-ay)*T+ay*np.diag(np.diag(T))+ly*np.eye(T.shape[0])
    L,R=invsqrt(G),invsqrt(H); u,d,vt=np.linalg.svd(L@C@R,full_matrices=False)
    return d,L@u,R@vt.T,S,T,C,G,H
def cor(A,B):
    A=A-A.mean(0);B=B-B.mean(0)
    return (A/np.linalg.norm(A,axis=0)).T@(B/np.linalg.norm(B,axis=0))
def orth(n,k):
    z=rng.normal(size=(n,k));return np.linalg.qr(z-z.mean(0))[0]*np.sqrt(n-1)
z=orth(100,7); X=z[:,:3]; Y=np.column_stack([.8*z[:,0]+.6*z[:,3],.45*z[:,1]+np.sqrt(1-.45**2)*z[:,4],.2*z[:,2]+np.sqrt(.96)*z[:,5],z[:,6]])
# non-orthogonal changes of variable preserve canonical correlations
X=X@np.array([[1,1.3,.2],[0,1,.5],[0,0,1]])
Y=Y@np.array([[1,.6,.2,0],[0,1,.7,.3],[0,0,1,.4],[0,0,0,1]])
d,a,b,S,T,C,G,H=covfit(X,Y);U=X@a;V=Y@b
close('N01','known population-like exact sample roots',d,[.8,.45,.2])
close('N02','independent QR-SVD roots',d,np.linalg.svd(np.linalg.qr(X)[0].T@np.linalg.qr(Y)[0],compute_uv=False))
close('N03','classical X metric',a.T@S@a,np.eye(3))
close('N04','classical Y metric',b.T@T@b,np.eye(3))
close('N05','classical paired cross-correlation matrix',cor(U,V),np.diag(d))
close('N06','classical cross-loadings X identity',cor(X,V),cor(X,U)*d)
close('N07','classical cross-loadings Y identity',cor(Y,U),cor(Y,V)*d)
close('N08','classical directional redundancy X',np.mean(cor(X,V)**2,axis=0),np.mean(cor(X,U)**2,axis=0)*d*d)
rd,ra,rb,S,T,C,G,H=covfit(X,Y,.3,.6);L=cholesky(G,lower=True);R=cholesky(H,lower=True)
M=solve_triangular(L,C,lower=True);M=solve_triangular(R,M.T,lower=True).T
close('N09','ridge objective independent Cholesky-SVD',rd,np.linalg.svd(M,compute_uv=False))
close('N10','ridge metric normalization',ra.T@G@ra,np.eye(3))
rho=np.diag(cor(X@ra,Y@rb));delta=float(np.max(abs(rd-rho)))
add('N11','ridge objective differs from observed Pearson correlation',delta,'>0.01',delta>.01)
err=float(np.max(abs(cor(X,Y@rb)-cor(X,X@ra)*rho)))
add('N12','ridge cross-loading identity can fail',err,'>0.01',err>.01)
# Deliberately correlated scores: repeated directions are not additive.
z=orth(50,2);W=np.column_stack([z[:,0],.9*z[:,0]+np.sqrt(.19)*z[:,1]])
l=cor(z[:,[0]],W); naive=float(np.sum(l*l)); proj=float((l@np.linalg.pinv(cor(W,W))@l.T).item())
add('N13','nonorthogonal scores: naive communality exceeds 1',naive,'>1',naive>1)
close('N14','projection R2 corrects double counting',proj,1)
# Shrinking only marginal covariance while leaving cross-covariance unchanged can yield >1.
z=orth(60,2); Z=np.column_stack([z[:,0],.9*z[:,0]+np.sqrt(.19)*z[:,1]])
sd,*_=covfit(Z,Z,ax=1,ay=1); add('N15','shrinkage singular objective can exceed 1',float(sd[0]),'>1',sd[0]>1)
# scalar l2 division cancels under Euclidean normalization (away from zero cutoff)
v=np.array([.9,-.4,.05]);soft=np.sign(v)*np.maximum(abs(v)-.1,0); norm=lambda w:w/np.linalg.norm(w)
close('N16','elastic L2 cancellation',norm(soft/(1+.2)),norm(soft/(1+20)))
# Wilks full product vs truncated product
full=float(np.prod(1-d*d)); trunc=float(1-d[0]**2)
add('N17','truncated Wilks product differs from full',trunc-full,'>0.01',trunc-full>.01)
# Unequal dimensions in high-dimensional classical CCA force intersection.
z=orth(10,9); Xh=z[:,:6];Yh=z[:,3:9];hd,*_=covfit(Xh,Yh)
close('N18','forced unit roots from intersection of centered spaces',hd[:3],np.ones(3))
# A constructive similarity matrix realized by unit vectors (not necessarily Pearson correlations).
# Use 2x2 cross-Gram scaled to spectral norm <1, then embed as centered unit columns.
M=np.array([[.55,.48],[.50,.05]]); Q=orth(12,4)/np.sqrt(11); R=Q[:,:2]; C=R@M+Q[:,2:]@cholesky(np.eye(2)-M.T@M,lower=False)
sim=abs(cor(R,C)); greedy=sim[0,0]+sim[1,1];i,j=linear_sum_assignment(-sim); optimum=sim[i,j].sum()
add('N19','greedy alignment loses total similarity',float(optimum-greedy),'>0.1',optimum-greedy>.1)
angle=.7; rot=np.array([[np.cos(angle),-np.sin(angle)],[np.sin(angle),np.cos(angle)]])
close('N20','rotated tied-root subspace remains identical',subspace_angles(R,R@rot),[0,0])
# exact training map formula differs from prediction formula even without ties
x=np.array([1,2,3,4,5]);train=(rankdata(x)-.5)/len(x);predict=(np.searchsorted(np.sort(x),x,side='right')+.5)/(len(x)+1)
add('N21','rank training and projection map mismatch',float(max(abs(train-predict))),'>0.01',max(abs(train-predict))>.01)
add('N22','all failed permutations produce misleading p=1',1/(1+0),'1 (demonstrates defect, not valid inference)',True)
# Sparse deflation scores are orthogonal in residual space but raw projections need not be.
z=orth(100,5); xx=z[:,:3]@np.array([[1,.8,.5],[0,1,.7],[0,0,1]]); yy=np.column_stack([.8*z[:,0]+.6*z[:,3],.5*z[:,1]+np.sqrt(.75)*z[:,4]])
a1=np.array([1.,0,0]);u=xx@a1;xd=xx-np.outer(u,u@xx)/(u@u); a2=np.array([0.,1,0]);
close('N23','deflated score orthogonal to first direction',cor(u[:,None],(xd@a2)[:,None]),0)
raw=float(abs(cor(u[:,None],(xx@a2)[:,None]).item()));add('N24','raw second projection need not be orthogonal',raw,'>0.1',raw>.1)
out=dict(seed=20261205,numpy=np.__version__,tolerance=TOL,scope='Independent mathematics and counterexamples, not execution of CCAflow R code',passed=sum(r['passed'] for r in rows),total=len(rows),checks=rows)
print(json.dumps(out,indent=2));
if len(sys.argv)>1: open(sys.argv[1],'w').write(json.dumps(out,indent=2)+'\n')
sys.exit(0 if all(r['passed'] for r in rows) else 1)
