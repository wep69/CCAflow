import numpy as np,json
r=np.random.default_rng(61); n=12; g=np.repeat(np.arange(4),3); x=np.arange(n);y=2*x+1
checks={}
i=r.choice(n,n);checks['paired_indices']=bool(np.all(y[i]==2*x[i]+1))
i=np.concatenate([np.flatnonzero(g==k) for k in r.choice(4,4)]);checks['whole_cluster']=bool(np.all(np.ptp(np.bincount(i,minlength=n).reshape(4,3),axis=1)==0))
i=np.concatenate([r.choice(np.arange(5),5),r.choice(np.arange(5,12),7)]);checks['stratum_count']=bool(sum(i<5)==5)
i=np.concatenate([np.arange(j,j+3) for j in r.integers(0,10,4)]);checks['moving_block']=bool(np.all(np.diff(i.reshape(4,3),axis=1)==1))
idx=[11,0,1];checks['stationary_wrap']=bool(np.all((np.diff(idx)%n)==1))
assert all(checks.values());print(json.dumps(checks,indent=2))
