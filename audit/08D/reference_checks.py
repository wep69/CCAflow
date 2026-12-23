import numpy as np,json
z=np.array([[1,2],[1.5,1],[np.nan,np.nan],[2,2]])
lev=np.unique(z[np.isfinite(z)]);cnt=np.array([np.sum(z==k,axis=0) for k in lev]);missing=np.sum(~np.isfinite(z),axis=0);mass=np.vstack([cnt,missing])/len(z);conditional=cnt/(len(z)-missing)
sel=np.array([1,1,0,np.nan]);valid=np.isfinite(sel).sum();yes=np.sum(sel==1);lower=yes/len(sel);upper=(yes+len(sel)-valid)/len(sel);point=yes/valid
checks={'attempted_mass_one':np.allclose(mass.sum(0),1),'conditional_mass_one':np.allclose(conditional.sum(0),1),'unknown_preserved':np.allclose(mass[-1],.25),'fractional_ties_preserved':1.5 in lev,'failure_bounds':lower<=point<=upper and lower==.5 and upper==.75,'all_invalid_mass_unknown':np.sum(~np.isfinite(np.full(4,np.nan)))/4==1}
checks={k:bool(v) for k,v in checks.items()};print(json.dumps(dict(checks=checks,metrics=dict(lower=lower,conditional=point,upper=upper,unknown=mass[-1].tolist()),passed=sum(checks.values()),total=len(checks)),indent=2));assert all(checks.values())
