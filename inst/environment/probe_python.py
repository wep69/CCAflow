"""Report Python distribution metadata; optional explicit CCA-Zoo fit/transform."""
import argparse, importlib.metadata as md, json, platform, sys, traceback
from pathlib import Path
p=argparse.ArgumentParser(); p.add_argument('--output',required=True); p.add_argument('--smoke',action='store_true'); a=p.parse_args()
names=['cca-zoo','numpy','scipy','scikit-learn','torch','lightning','pytorch-lightning','pandas','matplotlib']
versions={}
for name in names:
    try: versions[name]={'version':md.version(name),'requires':md.requires(name) or []}
    except md.PackageNotFoundError: versions[name]={'version':None,'requires':[]}
r={'python':sys.version,'executable':sys.executable,'platform':platform.platform(),'distributions':versions,'smoke':'NOT_REQUESTED'}
if a.smoke:
    try:
        ver=versions['cca-zoo']['version']; assert ver and int(ver.split('.')[0]) in (2,3), 'Adapter requires latent_dimensions API generation 2/3 (2.5.0 candidate)'
        import numpy as np
        from cca_zoo.linear import CCA
        rng=np.random.default_rng(1204); X=rng.normal(size=(40,3)); Y=X+rng.normal(size=(40,3))
        model=CCA(latent_dimensions=1).fit([X,Y]); u,v=model.transform([X[:5],Y[:5]])
        assert u.shape==v.shape==(5,1) and np.isfinite(u).all() and np.isfinite(v).all()
        r['smoke']='PASS'; r['shape']=[list(u.shape),list(v.shape)]
    except Exception:
        r['smoke']='FAIL'; r['error']=traceback.format_exc()
Path(a.output).write_text(json.dumps(r,indent=2)+'\n',encoding='utf-8')
print('Python metadata collected; smoke:',r['smoke'])
sys.exit(1 if r['smoke']=='FAIL' else 0)
