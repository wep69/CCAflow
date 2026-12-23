"""Independent Gaussian reference experiment, not CCAflow execution."""
import os
os.environ['OPENBLAS_NUM_THREADS']='1';os.environ['OMP_NUM_THREADS']='1'
import numpy as np
from scipy.special import ndtr,ndtri
from pathlib import Path
import csv,json,sys
from collections import defaultdict
out=Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).parent
out.mkdir(parents=True,exist_ok=True)
seed=1262026; reps=100; B=199; p=6;q=5; H=240
rng=np.random.default_rng(seed)
scenarios={'null':[0,0,0,0,0],'sparse':[.8,0,0,0,0],'moderate':[.6,.3,.1,0,0],'tied':[.8,.8,.2,0,0]}
def roots(d):
 d=d-d.mean(axis=-2,keepdims=True);c=np.swapaxes(d,-1,-2)@d
 lx=np.linalg.cholesky(c[...,:p,:p]);ly=np.linalg.cholesky(c[...,p:,p:]);w=np.linalg.solve(lx,c[...,:p,p:]);w=np.swapaxes(np.linalg.solve(ly,np.swapaxes(w,-1,-2)),-1,-2)
 return np.linalg.svd(w,compute_uv=False)
def generate(n,r):
 x=rng.normal(size=(n,p));y=rng.normal(size=(n,q));y=x[:,:q]*r+y*np.sqrt(1-r*r);return np.column_stack([x,y])
def bca(draw,est,jack):
 prop=((draw<est).sum(0)+.5*(draw==est).sum(0))/B
 with np.errstate(all='ignore'):
  z0=ndtri(prop);d=jack.mean(0)-jack;a=(d**3).sum(0)/(6*(d*d).sum(0)**1.5);za=ndtri([.025,.975])[:,None];div=1-a*(z0+za);pr=ndtr(z0+(z0+za)/div)
 result=np.full((2,q),np.nan)
 for j in range(q):
  if np.isfinite(pr[:,j]).all() and (div[:,j]>0).all() and 1/(B+1)<=pr[0,j]<=pr[1,j]<=B/(B+1):result[:,j]=np.quantile(draw[:,j],pr[:,j])
 return result
rows=[];holds=[]
for s,r in scenarios.items():
 r=np.array(r)
 for n in (120,240):
  ms=[int(n**.70),int(n**.85)];jk=np.array([np.delete(np.arange(n),j) for j in range(n)])
  for rep in range(1,reps+1):
   d=generate(n,r);est=roots(d);boot=roots(d[rng.integers(n,size=(B,n))]);z=np.quantile(boot,[.025,.975],axis=0)
   methods={'percentile':z,'basic':2*est-z[::-1],'BCa_diagnostic':bca(boot,est,roots(d[jk]))}
   for tag,m in zip(('0.70','0.85'),ms):
    sub=roots(d[np.stack([rng.choice(n,m,replace=False) for _ in range(B)])]);methods['subsampling_'+tag]=est-np.quantile(np.sqrt(m)*(sub-est),[.975,.025],axis=0)/np.sqrt(n)
   for method,bounds in methods.items():
    for j,(lo,hi) in enumerate(bounds.T):
     ok=np.isfinite([lo,hi]).all();rows.append(dict(scenario=s,n=n,replicate=rep,component=j+1,method=method,truth=r[j],estimate=est[j],lower=lo,upper=hi,valid=int(ok),covered=int(lo<=r[j]<=hi) if ok else '',width=hi-lo if ok else '',outside_domain=int(lo<0 or hi>1) if ok else '',m=ms[0] if method.endswith('0.70') else ms[1] if method.endswith('0.85') else ''))
   x=d[:,:p]-d[:,:p].mean(0);y=d[:,p:]-d[:,p:].mean(0);qx,rx=np.linalg.qr(x);qy,ry=np.linalg.qr(y);u,_,vt=np.linalg.svd(qx.T@qy,full_matrices=False);a=np.linalg.solve(rx,u[:,0]);b=np.linalg.solve(ry,vt.T[:,0]);truth=float((a[:q]*r)@b/np.linalg.norm(a)/np.linalg.norm(b));h=generate(H,r);rh=float(np.corrcoef(h[:,:p]@a,h[:,p:]@b)[0,1]);lo,hi=np.tanh(np.arctanh(rh)+np.array([-1,1])*ndtri(.975)/np.sqrt(H-3));holds.append(dict(scenario=s,n=n,replicate=rep,n_external=H,conditional_truth=truth,canonical_root=r[0],external=rh,lower=lo,upper=hi,covered=int(lo<=truth<=hi),width=hi-lo))
  print(s,n,'done',flush=True)
def save(name,rows):
 with (out/name).open('w',newline='') as f:
  w=csv.DictWriter(f,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
def wilson(k,n):
 if not n:return ('','')
 z=ndtri(.975);p=k/n;c=(p+z*z/(2*n))/(1+z*z/n);h=z*np.sqrt(p*(1-p)/n+z*z/(4*n*n))/(1+z*z/n);return max(0,c-h),min(1,c+h)
g=defaultdict(list)
for v in rows:g[(v['scenario'],v['n'],v['component'],v['method'])].append(v)
summary=[]
for (s,n,j,method),group in g.items():
 v=[r for r in group if r['valid']];k=sum(r['covered'] for r in v);N=len(v);lo,hi=wilson(k,N);summary.append(dict(scenario=s,n=n,component=j,method=method,truth=group[0]['truth'],attempted=len(group),valid=N,covered=k,coverage=k/N if N else '',wilson_lower=lo,wilson_upper=hi,coverage_failure_lower=k/len(group),coverage_failure_upper=(k+len(group)-N)/len(group),mean_width=float(np.mean([r['width'] for r in v])) if N else '',outside_domain=sum(r['outside_domain'] for r in v)))
g=defaultdict(list)
for v in holds:g[(v['scenario'],v['n'])].append(v)
hsummary=[]
for (s,n),v in g.items():
 k=sum(r['covered'] for r in v);lo,hi=wilson(k,len(v));hsummary.append(dict(scenario=s,n=n,n_external=H,attempted=len(v),covered=k,coverage=k/len(v),wilson_lower=lo,wilson_upper=hi,mean_conditional_truth=np.mean([r['conditional_truth'] for r in v]),mean_width=np.mean([r['width'] for r in v])))
for name,v in [('interval_draws.csv',rows),('interval_summary.csv',summary),('holdout_draws.csv',holds),('holdout_summary.csv',hsummary)]:save(name,v)
checks={'all_attempts':len(rows)==4*2*reps*q*5,'all_holdouts':len(holds)==4*2*reps,'bounds_order':all(r['lower']<=r['upper'] for r in rows if r['valid']),'null_percentile_misses':all(r['covered']==0 for r in rows if r['scenario']=='null' and r['method']=='percentile'),'failure_bounds_order':all(r['coverage_failure_lower']<=r['coverage_failure_upper'] for r in summary),'holdout_signed_domain':all(-1<=r['lower']<=r['upper']<=1 for r in holds),'null_conditional_truth':all(r['conditional_truth']==0 for r in holds if r['scenario']=='null')}
(out/'reference_results.json').write_text(json.dumps(dict(scope='Independent Python Gaussian reference; no R code executed',seed=seed,reps=reps,B=B,p=p,q=q,holdout_n=H,datasets=len(holds),interval_attempts=len(rows),checks=checks,numpy=np.__version__),indent=2));assert all(checks.values())
