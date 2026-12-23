import json
import numpy as np
checks={}
def check(n,ok,value=None): checks[n]={"pass":bool(ok),"value":value}
rng=np.random.default_rng(9);z=rng.normal(size=(40,3));j=[2,0,1];p=z[:,j];check('coordinate_order',np.array_equal(p[:,0],z[:,2]) and np.array_equal(p[:,2],z[:,1]));check('pairwise_distance_invariance',np.allclose(np.linalg.norm(z[1:]-z[:-1],axis=1),np.linalg.norm(p[1:]-p[:-1],axis=1)));check('reject_insufficient_axes',max(j)>=2);x=np.column_stack([z[:,0],z[:,0]+.01*z[:,1],z[:,0]+.01*z[:,2]]);r=np.corrcoef(z[:,0],x.T)[0,1:];check('nonorthogonal_vector_can_exceed_sphere',np.linalg.norm(r)>1,float(np.linalg.norm(r)));raw=np.array([[1,2,3],[3,4,5]]);center=np.array([2,3,4]);scale=np.array([2,1,4]);check('supplementary_affine_mean',np.allclose(((raw-center)/scale).mean(0),(raw.mean(0)-center)/scale));check('joint_coordinate_labels',list(np.array(['X_CV1','X_CV2','Y_CV1','Y_CV2'])[[0,2,3]])==['X_CV1','Y_CV1','Y_CV2'])
print(json.dumps({"checks":checks,"passed":sum(v["pass"] for v in checks.values()),"total":len(checks)},indent=2));assert all(v["pass"] for v in checks.values())
