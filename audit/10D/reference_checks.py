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
    rng=np.random.default_rng(1004);rows=[];r=[.6,.3,.1]
    for n in [30,60,120,240,480]:
      for rep in range(150):
        x,y=data(rng,n,6,5,r);xt,yt=data(rng,800,6,5,r)
        for l in [0,.1,1]:
          A,B,_=fit(x,y,l);tr=corr(x@A,y@B);te=corr(xt@A,yt@B)
          rows.append(dict(n=n,replicate=rep+1,ridge=l,training=tr[0],external=te[0],gap=tr[0]-te[0]))
    out=pathlib.Path(__file__).parent
    with (out/'learning_reference_draws.csv').open('w') as f:w=csv.DictWriter(f,fieldnames=rows[0]);w.writeheader();w.writerows(rows)
    summ=[]
    for n in [30,60,120,240,480]:
     for l in [0,.1,1]:
      z=[v for v in rows if v['n']==n and v['ridge']==l];v=np.array([a['external'] for a in z]);g=np.array([a['gap'] for a in z]);summ.append(dict(n=n,ridge=l,replicates=len(z),external_mean=v.mean(),external_mcse=v.std(ddof=1)/np.sqrt(len(v)),gap_mean=g.mean(),gap_mcse=g.std(ddof=1)/np.sqrt(len(g))))
    with (out/'learning_reference_summary.csv').open('w') as f:w=csv.DictWriter(f,fieldnames=summ[0]);w.writeheader();w.writerows(summ)
    # fixed directions: additive shifts of holdout do not alter correlation
    A,B,_=fit(x,y);z=corr(xt@A,yt@B);shift=corr((xt+17)@A,(yt-10)@B)
    checks={'complete':len(rows)==2250,'finite':all(np.isfinite(v['external']) for v in rows),'fixed_direction_shift_invariance':bool(np.allclose(z,shift)),'summary_complete':len(summ)==15,'mcse_nonnegative':all(v['external_mcse']>=0 for v in summ)}
    print(json.dumps(dict(checks=checks,datasets=750,fits=2250,summary=summ),indent=2))
if __name__=='__main__':run()
