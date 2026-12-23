import numpy as np,json
from collections import Counter
rng=np.random.default_rng(81);checks={};metrics={}
for d in [2,3]:
 z=rng.normal(size=(300,d))@np.diag(np.arange(1,d+1));mu=z.mean(0);S=np.cov(z,rowvar=False);l,V=np.linalg.eigh(S);r2=np.einsum('ij,jk,ik->i',z-mu,np.linalg.inv(S),z-mu);r=np.sqrt(np.sort(r2)[int(np.ceil(.95*len(z)))-1]);A=V@np.diag(np.sqrt(l)*r)
 n=36;t=2*np.pi*np.arange(n)/n
 if d==2:
  t=np.r_[t,2*np.pi];u=np.column_stack([np.cos(t),np.sin(t)])
 else:
  m=int(np.ceil(n/2));u=np.vstack([[0,0,1],*[np.column_stack([np.sin(p)*np.cos(t),np.sin(p)*np.sin(t),np.repeat(np.cos(p),n)]) for p in np.pi*np.arange(1,m)/m],[0,0,-1]])
  idx=lambda k,j:1+(k-1)*n+j%n
  faces=[]
  for j in range(n):
   faces.append((0,idx(1,j),idx(1,j+1)))
   for k in range(1,m-1):faces.extend([(idx(k,j),idx(k+1,j),idx(k+1,j+1)),(idx(k,j),idx(k+1,j+1),idx(k,j+1))])
   faces.append((len(u)-1,idx(m-1,j+1),idx(m-1,j)))
  e=Counter(tuple(sorted((a,b))) for f in faces for a,b in zip(f,f[1:]+f[:1]));checks['mesh_closed_manifold']=all(k==2 for k in e.values());checks['mesh_euler']=len(u)-len(e)+len(faces)==2;checks['mesh_non_degenerate']=all(len(set(f))==3 for f in faces) and min(np.linalg.norm(np.cross(u[b]-u[a],u[c]-u[a])) for a,b,c in faces)>0;metrics['mesh_vertices']=len(u);metrics['mesh_triangles']=len(faces)
 v=u@A.T+mu;dist=np.einsum('ij,jk,ik->i',v-mu,np.linalg.inv(S),v-mu);checks[f'boundary_{d}d']=np.allclose(dist,r*r,rtol=1e-10,atol=1e-10);checks[f'empirical_mass_{d}d']=np.isclose(np.mean(r2<=r*r+1e-12),.95)
 if d==2:checks['ellipse_closed']=np.allclose(v[0],v[-1])
checks['singular_detected']=np.linalg.matrix_rank(np.cov(np.column_stack([z[:,0],z[:,0]]),rowvar=False))==1
checks={k:bool(v) for k,v in checks.items()};print(json.dumps(dict(checks=checks,metrics=metrics,passed=sum(checks.values()),total=len(checks)),indent=2));assert all(checks.values())
