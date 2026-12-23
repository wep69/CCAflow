from pathlib import Path
import re,csv,shutil
P=Path('/tmp/cca12b5/CCAflow'); A=P/'audit/12B5'; A.mkdir(exist_ok=True); V=P/'vignettes'; D=P/'inst/documentation'; ver='0.9.3.9011'
def edit(f,func):
 p=P/f; p.write_text(func(p.read_text()))
edit('DESCRIPTION',lambda s:re.sub(r'^Version: .*','Version: '+ver,s,flags=re.M))
(P/'inst/CITATION').write_text('''if (!exists("meta") || is.null(meta)) meta <- utils::packageDescription("CCAflow")
bibentry(bibtype = "Manual", title = paste0("CCAflow: ", meta$Title),
  author = person(given = c("Walter", "Esfrain"), family = "Pereira",
                  comment = c(ORCID = "0000-0003-1085-0191")),
  year = substr(meta$Date, 1L, 4L), note = paste("R package version", meta$Version),
  url = meta$URL)
''')
for f in ['cran-comments.md','LOCAL_VALIDATION.md','IMPLEMENTATION_STATUS.md','FUNCTIONS.md','README.md','STATIC_VALIDATION_REPORT.md']:
 shutil.copy2(P/f,A/('historical-'+f))
(P/'cran-comments.md').write_text(f'''# Development snapshot {ver}: not submitted\n\nR CMD build and check: NOT RUN for this version. No current error, warning or note counts are claimed. Historical reports are preserved in `audit/12B5/historical-cran-comments.md`. Release blocked pending F01/F06 and scope, examples, engine parity and runtime checks. Do not submit to CRAN based on this document.\n''')
(P/'LOCAL_VALIDATION.md').write_text(f'''# CCAflow {ver}: pre-validation handoff\n\nThis is an unvalidated development snapshot. Detailed Windows 11 protocol belongs to 12C. Prepare an isolated library using `inst/environment/README.md`, select profiles and record installed versions and namespace probes. Run `audit/12B5/validate_12B5.R` after installation in a fresh R session.\n\nMinimum release evidence: R parse, installation, unit/regression tests with explicit skipped/failed states, Rd examples, vignette execution by engine, R CMD build and R CMD check, optional-engine tests and inferential calibration. Pandoc source-only rendering is not R execution. Historical instructions are preserved in `audit/12B5/historical-LOCAL_VALIDATION.md`.\n''')
for f in ['IMPLEMENTATION_STATUS.md','FUNCTIONS.md','STATIC_VALIDATION_REPORT.md']:
 edit(f,lambda s: f'> **Historical inventory.** For {ver}, consult `inst/extdata/compatibility/`, `NAMESPACE`, `man/` and `audit/12B5/`. This is not a current validation certificate.\n\n'+s)
edit('README.md',lambda s: f'> **Current development snapshot {ver} (12B.5). Release blocked.** Current documentation: `inst/documentation/portal/index.html` (source-only), `inst/documentation/RELEASE_STATUS.md`, and `LOCAL_VALIDATION.md`. No R tests, build or check have run for this version. Historical results below are not transferable.\n\n'+s)
edit('NEWS.md',lambda s:f'# CCAflow {ver} (development, 12B.5)\n\n- Reconcile package citation with DESCRIPTION and mark historical validation records.\n- Harmonize guidance and source-only documentation with 12B.1–12B.4.\n- No estimator or API changes; release remains blocked.\n\n'+s)
refs=(P/'inst/REFERENCES.bib').read_text(); keys=re.findall(r'@\w+\{([^,]+),',refs)
verified={'Winkler2020PermCCA':'https://pubmed.ncbi.nlm.nih.gov/32603857/','Helmer2024Stability':'https://www.nature.com/articles/s42003-024-05869-4','DonnatTuzhilina2026':'https://www.jmlr.org/papers/v27/','Gorecki2026Repeated':'https://link.springer.com/article/10.1007/s00362-026-01853-8'}
notice=f'**Development status ({ver}).** R examples have not been executed in this snapshot. The capability registry separates source exposure, scientific conditions and runtime status. Permutation p-values require justified null invariance; bootstrap summaries are exploratory and may be suppressed for insufficient valid draws. Nominal coverage is not established for zero or repeated roots. Interpret coefficients in their verified fitted representation, not automatically as original-variable effects. Optional engines require separate probes.'
for f in sorted(V.glob('[0-9][0-9]-*.Rmd')):
 s=f.read_text(); f.write_text(re.sub(r'\*\*Development note\.\*\*[^\n]*',notice,s,count=1))
for f in sorted(V.glob('*.Rmd')):
 if re.match(r'\d\d-',f.name): continue
 s=f.read_text(); i=s.index('\n---',4)+4; f.write_text(s[:i]+'\n\n'+notice+' Historical vignette; retained for local review.\n'+s[i:])
edit('man/diagnostics.Rd',lambda s:s.replace('cca_version_info()\nvi <- cca_version_info()\nvi[which(vi$available %in% TRUE), ]\nvi[!is.na(vi$version), c("package", "version")]\nn_engines <- sum(cca_version_info()$available, na.rm = TRUE)\nn_engines','''## Core dependency metadata
vi_core <- cca_version_info()
subset(vi_core, profile == "core", select = c(package, available, version))
## Optional graphics: components requiring separate loadability probes
vi_graphics <- cca_version_info()
subset(vi_graphics, profile == "graphics", select = c(package, status, runtime))
## Reproducibility: interpreter, libraries and external tools
vi_env <- cca_version_info()
attr(vi_env, "environment")'''))
edit('man/inference-validation.Rd',lambda s:s.replace('## ---- cca_permutation_time: circular-shift permutations for time series ----','## ---- cca_permutation_time: diagnostic shifts, no claim of cyclic invariance ----').replace('## ---- cca_bootstrap: case-resampling bootstrap intervals ----','## ---- cca_bootstrap: exploratory summaries; B below 20 suppresses intervals ----').replace('## ---- cca_bootstrap_grouped: cluster-resampling bootstrap intervals ----','## ---- cca_bootstrap_grouped: mechanics only; illustrative labels, not a justified sampling design ----').replace('## ---- cca_stability: bootstrap variable-selection stability ----','## ---- cca_stability: effective coefficient thresholds, not support recovery ----'))
edit('man/capabilities.Rd',lambda s:s.replace('runtime_validation records caller evidence, not verified package execution.','Caller assertions do not change runtime certification.'))
edit('inst/extdata/example_workflow.R',lambda s:s.replace('inf <- cca_permutation(fit, B = 199, seed = 42)','inf <- cca_permutation(fit, B = 199, seed = 42) # diagnostic only; exchangeability not established'))
(D/'RELEASE_STATUS.md').write_text(f'''# CCAflow {ver}: pre-validation edition\n\n**Release blocked.** No R execution, build, check or external-engine certification is claimed.\n\n- Permutation: explicit scientifically justified exchangeability or cyclic invariance required for p-values.\n- Bootstrap: minimum 20 valid draws and 90% valid by default; exploratory uncertainty. Earlier simulations found zero coverage for null roots and poor coverage for tied roots.\n- Weights: original-input coefficients require verified affine score reconstruction. Nonorthogonal axes require joint projection for explained variation.\n- Capabilities: 29 methods, 30 procedures; source exposure is separate from scientific conditions and runtime.\n- Dependency inventory: 40 direct declarations; CCA-Zoo 2.5.0 is a candidate; 4.x blocked.\n- Structured refits: generic guard blocks legacy fallback; unreachable branch retained pending regression testing (F14).\n- Atlas and conceptual infographics retain earlier reference data; 40 numbered HTMLs and combined PDF are source-only conversions; six legacy vignettes remain for local review.\n- Three-call counts do not certify three contrasting executable examples.\n''')
numbered=sorted(V.glob('[0-9][0-9]-*.Rmd'))
usage={k:[f.name for f in numbered if re.search(r'@'+re.escape(k)+r'(?![\w])',f.read_text())] for k in keys}
with (A/'bibliography_review.csv').open('w') as out:
 w=csv.writer(out);w.writerow(['key','used_in_numbered_vignettes','count','review_status','verification_source']);w.writerows([[k,';'.join(usage[k]),len(usage[k]),'PRIMARY_METADATA_RECONFIRMED' if k in verified else 'INHERITED_NOT_REVERIFIED',verified.get(k,'')] for k in keys])
s=(P/'audit/11E/portal.py').read_text().replace('0.9.3.9005',ver).replace('This source-only edition was rendered','Development snapshot '+ver+'. This source-only edition was rendered').replace('<h2>Downloads and reference material</h2>','<h2>Downloads and reference material</h2><p><a href="../RELEASE_STATUS.md">Current release status and safeguards</a></p>')
(A/'rebuild_portal.py').write_text(s)
