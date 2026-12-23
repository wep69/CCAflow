"""Independent checks of acceptance-policy arithmetic, not execution of R code."""
import numpy as np,json
from collections import Counter

def evaluate(attempts):
    counts=Counter(s for s,v in attempts)
    complete=all(s=='ok' and len(v)>0 and np.all(np.isfinite(v)) for s,v in attempts)
    common=len({len(v) for s,v in attempts})==1
    return dict(attempted=len(attempts),successful=counts['ok'],partial=counts['partial'],failed=len(attempts)-counts['ok']-counts['partial'],eligible=complete and common,score=float(np.mean([np.mean(v) for s,v in attempts])) if complete and common else None)
a=evaluate([('ok',[.95]),('fit_error',[]),('ok',[.9])]);b=evaluate([('ok',[.6]),('ok',[.55]),('ok',[.62])]);c=evaluate([('ok',[.5,.2]),('partial',[.6,float('nan')])]);d=evaluate([('ok',[.4]),('ok',[.5,.6])]); e=evaluate([('fit_error',[]),('prediction_error',[])]);f=evaluate([('ok',[-.6]),('ok',[.2])]);
checks={'incomplete_high_score_excluded':a['score'] is None and not a['eligible'],'complete_candidate_eligible':b['eligible'],'partial_not_successful':c['partial']==1 and not c['eligible'],'unequal_dimension_counts_rejected':not d['eligible'],'all_fail_counted':e['failed']==2 and e['score'] is None,'signed_generalization_retained':np.isclose(f['score'],-.2)}
print(json.dumps({'checks':{k:bool(v) for k,v in checks.items()},'passed':sum(map(bool,checks.values())),'total':len(checks),'complete_candidate_score':b['score'],'scope':'Independent acceptance-policy arithmetic, not R execution'},indent=2));assert all(checks.values())
