import json
import numpy as np
checks={}
def check(n,ok,value=None): checks[n]={"pass":bool(ok),"value":value}
rng=np.random.default_rng(123);x=rng.normal(size=(100,3));y=x+rng.normal(size=(100,3));u=np.linalg.qr(x-x.mean(0))[0];v=np.linalg.qr(y-y.mean(0))[0];j=[1,0]
z=u[:,j];s=(z-z.mean(0))/z.std(0,ddof=1);check('axis_order',np.array_equal(z[:,0],u[:,1]));check('centering',np.allclose(s.mean(0),0));check('scale',np.allclose(s.std(0,ddof=1),1));cross=np.corrcoef(y.T,u.T)[:3,3:];direct=np.corrcoef(y[:,0],u[:,1])[0,1];check('cross_association',np.isclose(cross[0,1],direct));check('orthogonal_circle',np.all(np.sum(cross[:,j]**2,axis=1)<=1+1e-12));w=np.column_stack([x[:,0],x[:,0]+.05*x[:,1]]);r=np.corrcoef(x[:,0],w.T)[0,1:];check('nonorthogonal_no_circle',np.sum(r*r)>1,float(np.sum(r*r)));ids=['a','b','c'];g={'c':3,'a':1,'b':2};check('keyed_groups',[g[i] for i in ids]==[1,2,3])
print(json.dumps({"checks":checks,"passed":sum(v["pass"] for v in checks.values()),"total":len(checks)},indent=2));assert all(v["pass"] for v in checks.values())
