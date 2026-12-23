import numpy as np,csv,json,pathlib
from scipy.linalg import svd

def data(rng,n,roots):
 x=rng.normal(size=(n,3));y=rng.normal(size=(n,3));r=np.array(roots);y=x*r+y*np.sqrt(1-r*r);return x,y

def bases(x,y):
 a=np.linalg.qr(x-x.mean(0))[0];b=np.linalg.qr(y-y.mean(0))[0];u,d,vt=svd(a.T@b);return a@u,b@vt.T,d

def root(x,y):return bases(x,y)[2]
def wilks(z):return -np.log1p(-np.minimum(z*z,1-np.finfo(float).eps)).sum()

def run():
 rng=np.random.default_rng(1003);N=200;B=199;rows=[];cases={'null':[0,0,0],'sparse':[.8,0,0],'moderate':[.6,.3,.1],'tied':[.8,.8,.2]}
 for sc,r in cases.items():
  for rep in range(N):
   x,y=data(rng,80,r);a,b,d=bases(x,y);obs=np.array([wilks(d[k:]) for k in range(3)]);null=np.empty((B,3));boot=np.empty((B,3))
   ix=np.stack([rng.permutation(80) for _ in range(B)])
   for k in range(3):
    z=np.linalg.svd(np.einsum('ni,bnj->bij',a[:,k:],b[ix,k:]),compute_uv=False)
    null[:,k]=-np.log1p(-np.minimum(z*z,1-np.finfo(float).eps)).sum(1)
   ix=rng.integers(0,80,(B,80));xb=x[ix];yb=y[ix]
   qa=np.linalg.qr(xb-xb.mean(1,keepdims=True))[0];qb=np.linalg.qr(yb-yb.mean(1,keepdims=True))[0]
   boot=np.linalg.svd(np.swapaxes(qa,1,2)@qb,compute_uv=False)
   p=np.maximum.accumulate((1+(null>=obs-1e-12).sum(0))/(B+1));lo,hi=np.quantile(boot,[.025,.975],axis=0)
   for j in range(3):rows.append(dict(scenario=sc,replicate=rep+1,component=j+1,truth=r[j],estimate=d[j],p_closed=p[j],lower=lo[j],upper=hi[j],rejected=int(p[j]<=.05),covered=int(lo[j]<=r[j]<=hi[j])))
 out=pathlib.Path(__file__).parent
 with (out/'calibration_reference_draws.csv').open('w') as f:w=csv.DictWriter(f,fieldnames=rows[0]);w.writeheader();w.writerows(rows)
 summ=[]
 for sc in cases:
  for j in range(1,4):
   z=[v for v in rows if v['scenario']==sc and v['component']==j];rej=np.mean([v['rejected'] for v in z]);cov=np.mean([v['covered'] for v in z]);summ.append(dict(scenario=sc,component=j,truth=z[0]['truth'],datasets=N,permutations=B,bootstrap=B,rejection=rej,rejection_mcse=np.sqrt(rej*(1-rej)/N),coverage=cov,coverage_mcse=np.sqrt(cov*(1-cov)/N),mean_width=np.mean([v['upper']-v['lower'] for v in z])))
 with (out/'calibration_reference_summary.csv').open('w') as f:w=csv.DictWriter(f,fieldnames=summ[0]);w.writeheader();w.writerows(summ)
 checks={'complete':len(rows)==2400,'p_range':all(0<v['p_closed']<=1 for v in rows),'closure_monotone':all(rows[i]['p_closed']<=rows[i+1]['p_closed']<=rows[i+2]['p_closed'] for i in range(0,len(rows),3)),'interval_order':all(v['lower']<=v['upper'] for v in rows),'boundary_failure_exposed':all(v['coverage']==0 for v in summ if v['truth']==0)}
 print(json.dumps(dict(checks=checks,datasets=800,permutations_per_dataset=B,bootstraps_per_dataset=B,summary=summ),indent=2))
if __name__=='__main__':run()
