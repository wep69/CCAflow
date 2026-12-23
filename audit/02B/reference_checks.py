import numpy as np,json
x=np.array([[1,3],[2,1],[4,2],[5,8],[7,1],[8,4]],float)
y=np.array([[2,1],[4,3],[1,5],[5,2],[7,3],[9,6]],float)
ids=np.array([f'o{i}' for i in range(1,7)]); j=np.array([5,1,2,3,4,0]); restored=y[j][np.argsort(j)]
checks={'matching_recovers_y':bool(np.array_equal(restored,y))}
xx=x.copy(); yy=y.copy();xx[1,0]=np.nan;yy[3,1]=np.inf;keep=np.isfinite(xx).all(1)&np.isfinite(yy).all(1)
checks['paired_complete_ids']=ids[keep].tolist()==['o1','o3','o5','o6']
center=x.mean(0);scale=x.std(0,ddof=1);z=(x-center)/scale
checks['training_center']=bool(np.allclose(z.mean(0),0));checks['sample_scale']=bool(np.allclose(z.std(0,ddof=1),1))
new=(x[:2]+100-center)/scale;checks['heldout_not_recentered']=bool(np.all(new.mean(0)>10))
aug=np.column_stack((x,x[:,0],np.ones(6)));s=aug.std(0,ddof=1);s[s<=np.sqrt(np.finfo(float).eps)]=1;za=(aug-aug.mean(0))/s;d=np.linalg.svd(za,compute_uv=False);rank=int((d>d.max()*1e-10).sum());checks['rank_deficient']=rank==2
print(json.dumps({'checks':checks,'passed':sum(checks.values()),'total':len(checks),'training_center':center.tolist(),'training_scale':scale.tolist(),'heldout_means':new.mean(0).tolist(),'centered_rank':rank,'retained_ids':ids[keep].tolist()},indent=2)); assert all(checks.values())
