from pathlib import Path
import csv
r=Path('.')
def replace(path,old,new):
 p=r/path;s=p.read_text();assert old in s,(path,old);p.write_text(s.replace(old,new,1))
replace('R/inference-06c.R','  alpha<-(1-conf)/2; est<-object$fit$correlations','''  alpha<-(1-conf)/2; est<-object$fit$correlations
  # A sample gap is a diagnostic, never evidence of population separation.
  weak <- .cca_near_axes(object$fit,0.05)
  domain_lower <- if (identical(object$fit$method,"classic")) 0 else -1''')
replace('R/inference-06c.R','      valid=n,attempted=object$B,valid_fraction=n/object$B,interval_available=ok)','''      valid=n,attempted=object$B,valid_fraction=n/object$B,interval_available=ok,
      reference_weak_axis=weak[k],
      bounds_outside_domain=if(ok) q[1]<domain_lower || q[2]>1 else NA,
      nominal_coverage_verified=FALSE,
      claim_scope=if(ok) "EXPLORATORY_UNCALIBRATED" else "SUPPRESSED_INSUFFICIENT_DRAWS")''')
replace('R/inference-06c.R','      note="Conditional on successful draws; coverage not calibrated. Pilot percentile coverage was zero for null roots and poor for some tied roots. Basic intervals are not clipped; native denotes estimator order, not always sorted observed correlations.")','''      coverage_verified=FALSE,simultaneous=FALSE,reference_gap_diagnostic=0.05,
      estimand=if(target=="native") "native estimator-order resampling statistic" else "matched axis conditional on alignment and eligible draws",
      note="Conditional on successful draws; coverage not calibrated. Null and tied roots are nonregular; a sample gap cannot certify population separation. Basic bounds are not clipped. Native denotes estimator order, not always sorted observed correlations; matched weak axes remain masked. No BCa or simultaneous root interval is implemented.")''')
replace('R/legacy-inference-12b1.R','Pilot percentile intervals missed null roots and had poor coverage for some tied roots; valid-draw counts do not establish coverage.','Pilot percentile intervals missed null roots and had poor coverage for some tied roots; valid-draw counts do not establish coverage. Basic bounds are untrimmed; sample gaps are diagnostics only. No BCa or simultaneous root coverage is certified.')
replace('R/plots-tables.R','width = 0.12)\n    }','width = 0.12) + ggplot2::labs(caption="Bars: exploratory aligned bootstrap bounds; nominal coverage not established.")\n    }')
replace('R/plots-tables.R','title="Exploratory bootstrap uncertainty")','title="Exploratory bootstrap uncertainty",caption="Conditional on eligible aligned draws; nominal coverage not established.")')
replace('R/calibration-10c.R','scope="iid centered full-rank classical; rejection targets sequential rank null; pointwise native percentile coverage, not matched axes; finite Monte Carlo budget")','scope="iid centered full-rank classical; rejection targets sequential rank null; pointwise native percentile coverage, not matched axes; finite Monte Carlo budget",coverage_verified=FALSE)')
replace('man/inference-06c.Rd','\\item{conf}{Pointwise interval level.}','\\item{conf}{Requested exploratory pointwise quantile level; not a certified coverage probability.}')
replace('man/inference-06c.Rd','Basic bounds are not clipped.','Basic bounds are not clipped; the output flags bounds outside the relevant correlation domain, reference gaps at most 0.05, and unverified nominal coverage. Native bounds remain available as diagnostics of the estimator-order statistic, not population confidence intervals. Matched weak axes remain suppressed by alignment. An observed gap does not establish population separation. BCa and simultaneous root intervals are not implemented. See the inference policy in the installed documentation.')
replace('man/inference-validation.Rd','The percentile and basic intervals are not coverage-calibrated;','The percentile and basic intervals are not coverage-calibrated; returned correlation tables explicitly mark unverified coverage and any bounds outside the correlation domain;')
p=r/'inst/extdata/compatibility/capabilities_long.csv';rows=list(csv.DictReader(p.open()));fields=list(rows[0]);n=0
for x in rows:
 if x['procedure'] in ['iid_bootstrap','grouped_bootstrap','design_bootstrap','bootstrap_importance','uncertainty_geometry'] and x['scientific_policy']=='CONDITIONAL':
  x['reason']+=' Empirical exploratory summaries only; no nominal or simultaneous population coverage claim. Sample gaps and alignment do not certify population separation.';x['audit_refs']+=';F06';n+=1
with p.open('w',newline='') as f:w=csv.DictWriter(f,fieldnames=fields);w.writeheader();w.writerows(rows)
print('registry rows updated',n)
