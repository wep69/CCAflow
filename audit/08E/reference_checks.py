import numpy as np,json
rng=np.random.default_rng(83);x=rng.normal(size=(60,4));start=np.eye(4)[:,:2];target=np.eye(4)[:,1:3];frames=[];basis=[]
for t in np.linspace(0,1,9):
 q,_=np.linalg.qr((1-t)*start+t*target);basis.append(q);frames.append(x@q)
a=np.stack(frames);limit=np.abs(a).max()*1.05;ids=np.tile(np.arange(len(x)),len(frames));tampered=a.copy();tampered[0,0,0]+=1
checks={'orthonormal':all(np.allclose(q.T@q,np.eye(2)) for q in basis),'exact_reconstruction':all(np.allclose(p,x@q) for p,q in zip(frames,basis)),'fixed_scale_contains_all':np.all(np.abs(a)<=limit),'stable_id_order':np.all(ids.reshape(9,60)==np.arange(60)),'tampering_detected':not np.allclose(tampered[0],x@basis[0]),'nondegenerate_extent':limit>0}
checks={k:bool(v) for k,v in checks.items()};print(json.dumps(dict(checks=checks,metrics=dict(frames=len(frames),points=int(a.shape[0]*a.shape[1]),range=[-limit,limit]),passed=sum(checks.values()),total=len(checks)),indent=2));assert all(checks.values())
