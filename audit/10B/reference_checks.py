import numpy as np,json,csv,pathlib,time
from scipy.linalg import eigh,svd

def data(rng,n,p,q,roots):
    x=rng.normal(size=(n,p));y=rng.normal(size=(n,q));r=np.array(roots);y[:,:len(r)]=x[:,:len(r)]*r+y[:,:len(r)]*np.sqrt(1-r*r);return x,y

def fit(x,y,l=0,k=3):
    cx=x.mean(0);cy=y.mean(0);sx=x.std(0,ddof=1);sy=y.std(0,ddof=1);a=(x-cx)/sx;b=(y-cy)/sy
    def w(z):
        e,v=eigh(z.T@z/(len(z)-1)+l*np.eye(z.shape[1]));return v/np.sqrt(e)
    wx,wy=w(a),w(b);u,d,vt=svd(wx.T@(a.T@b/(len(a)-1))@wy,full_matrices=False);A=wx@u[:,:k];B=wy@vt.T[:,:k]
    return A/sx[:,None],B/sy[:,None],d[:k]

def corr(x,y):
    x=x-x.mean(0);y=y-y.mean(0);return (x*y).sum(0)/np.sqrt((x*x).sum(0)*(y*y).sum(0))

def run():
    rng=np.random.default_rng(1002);rows=[];scenarios={'null':[0,0,0],'moderate':[.6,.3,.1],'strong':[.9,.7,.4],'near_tied':[.8,.79,.2]}
    for sc,r in scenarios.items():
      for n in [60,150,400]:
       for rep in range(100):
        x,y=data(rng,n,6,5,r);xt,yt=data(rng,500,6,5,r);C=np.zeros((6,5));C[:3,:3]=np.diag(r)
        for l in [0,.1,1]:
         t=time.perf_counter();A,B,obj=fit(x,y,l);dt=time.perf_counter()-t;tr=corr(x@A,y@B);te=corr(xt@A,yt@B);pop=np.diag(A.T@C@B)/np.sqrt((A*A).sum(0)*(B*B).sum(0))
         for j in range(3):rows.append(dict(scenario=sc,n=n,replicate=rep+1,ridge=l,component=j+1,target=r[j],training=tr[j],external=te[j],population_fixed_direction=pop[j],fit_seconds=dt))
    out=pathlib.Path(__file__).parent
    with (out/'benchmark_reference_draws.csv').open('w') as f:w=csv.DictWriter(f,fieldnames=rows[0]);w.writeheader();w.writerows(rows)
    summ=[]
    for sc in scenarios:
     for n in [60,150,400]:
      for l in [0,.1,1]:
       for j in [1,2,3]:
        z=[v for v in rows if (v['scenario'],v['n'],v['ridge'],v['component'])==(sc,n,l,j)];v=np.array([a['external'] for a in z]);p=np.array([a['population_fixed_direction'] for a in z]);tr=np.array([a['training'] for a in z]);summ.append(dict(scenario=sc,n=n,ridge=l,component=j,replicates=len(z),training_mean=tr.mean(),external_mean=v.mean(),external_mcse=v.std(ddof=1)/np.sqrt(len(v)),population_direction_mean=p.mean(),gap_mean=(tr-v).mean()))
    with (out/'benchmark_reference_summary.csv').open('w') as f:w=csv.DictWriter(f,fieldnames=summ[0]);w.writeheader();w.writerows(summ)
    checks={'ledger_complete':len(rows)==10800,'finite':all(np.isfinite(z['external']) for z in rows),'fixed_direction_bound':all(abs(z['population_fixed_direction'])<=max(scenarios[z['scenario']])+1e-10 for z in rows),'summary_complete':len(summ)==108,'classical_objective_parity':bool(np.allclose(corr(x@fit(x,y)[0],y@fit(x,y)[1]),fit(x,y)[2]))}
    print(json.dumps(dict(checks=checks,replicates=1200,fits=3600,rows=len(rows),summary_example=[z for z in summ if z['scenario']=='moderate' and z['component']==1 and z['ridge']==0]),indent=2))
if __name__=='__main__':run()
