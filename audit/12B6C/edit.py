from pathlib import Path
import re,json
r=Path(__file__).resolve().parents[2]; changes=[]
def edit(file,old,new,reason):
 p=r/'man'/file;s=p.read_text();assert old in s,(file,old);n=s.count(old);p.write_text(s.replace(old,new));changes.append(dict(topic=file,occurrences=n,reason=reason))
def sub(file,pat,new,reason):
 p=r/'man'/file;s=p.read_text();s,n=re.subn(pat,lambda m:new,s,flags=re.S);assert n==1,(file,n);p.write_text(s);changes.append(dict(topic=file,occurrences=n,reason=reason))
# inference: population assumption explicit synthetic iid, positive/negative/regularized distinct.
sub('inference-06c.Rd',r'\\examples\{.*?\n\}',r'''\examples{
# Independent Gaussian rows; training roots are not population roots.
d <- cca_simulation_case("strong",n=120,seed=2)
f <- cca_classic(d$X,d$Y,ncomp=3)
b <- cca_bootstrap_design(f,cca_resampling_plan(f$n,B=49,seed=2))
# Ordered native roots: exploratory, not calibrated confidence bounds.
cca_bootstrap_ci(b)
# Full-rank classical sequential Roy test, with independent simulated rows.
cca_permutation_sequential(f,B=99,seed=3,exchangeable=TRUE)
# Wilks tests the remaining dimensions jointly; closure is still mandatory.
cca_permutation_sequential(f,B=99,seed=3,statistic="wilks",exchangeable=TRUE)
# Basic bounds may leave the domain; inspect the diagnostic flags.
cca_bootstrap_ci(b,conf=.80,type="basic")
# Matched axes can be masked even when ordered roots are available.
cca_bootstrap_ci(cca_align_bootstrap(b),target="matched")
# Global null: finite Monte Carlo illustration, not a calibration experiment.
z <- cca_simulation_case("null",n=60,seed=19)
cca_permutation_sequential(cca_classic(z$X,z$Y),B=99,seed=19,exchangeable=TRUE)
}''','Replace unsupported exchangeability declaration on iris; distinguish ordered/matched/basic intervals and Roy/Wilks/null.')
sub('inference-validation.Rd',r'## ---- cca_permutation:.*?(?=## ---- cca_permutation_time:)', '''## ---- cca_permutation: three scientifically distinct outputs ----
# Known iid Gaussian training rows: sequential classical test.
d_agri <- cca_simulation_case("moderate",n=90,seed=2)
perm_classic <- cca_permutation(cca_classic(d_agri$X,d_agri$Y), B=99, seed=1,
  exchangeable=TRUE)
print(perm_classic$p_closed)
# Fixed ridge penalties: only a global independence test, not axis p-values.
hd <- cca_simulation_case("high_dim",n=60,seed=3)
perm_ridge <- cca_permutation(cca_ridge(hd$X,hd$Y,lambda_x=.1,lambda_y=.1,
  ncomp=3),B=99,seed=2,exchangeable=TRUE)
print(perm_ridge$p_global)
# Observed rows: no scientific declaration; diagnostic distribution only.
perm_diagnostic <- cca_permutation(cca_classic(iris[,1:2],iris[,3:4]),B=19,seed=3)
stopifnot(all(is.na(perm_diagnostic$p_value)))

''','Show sequential/global/diagnostic separately; no unsupported inference for observed rows.')
sub('inference-validation.Rd',r'## ---- cca_bootstrap_grouped:.*?(?=## ---- cca_stability:)', '''## ---- cca_bootstrap_grouped: independent simulated clusters ----
set.seed(81)
groups <- rep(1:30,each=4)
u <- rnorm(30)[groups]
Xg <- cbind(x1=u+rnorm(120),x2=rnorm(120))
Yg <- cbind(y1=.8*u+rnorm(120),y2=rnorm(120))
boot_cluster <- cca_bootstrap_grouped(cca_classic(Xg,Yg),groups,B=99,seed=1)
print(boot_cluster$correlation_ci)
# Unequal cluster sizes: sampling preserves whole units, not individual rows.
g2 <- rep(1:30,times=rep(c(2,3,5),10)); n2 <- length(g2)
u2 <- rnorm(30)[g2]
X2 <- cbind(x1=u2+rnorm(n2),x2=rnorm(n2))
Y2 <- cbind(y1=.8*u2+rnorm(n2),y2=rnorm(n2))
boot_unequal <- cca_bootstrap_grouped(cca_ridge(X2,Y2),g2,B=99,seed=2)
print(boot_unequal$correlation_ci)
# Deliberately invalid: one independent cluster cannot support this plan.
invalid_group <- try(cca_bootstrap_grouped(cca_classic(Xg,Yg),rep(7L,120),B=99),
  silent=TRUE)
stopifnot(inherits(invalid_group,"try-error"))

''','Replace treatment/species labels used as resampling clusters by independent simulated clusters; include expected rejection.')
# Remove specialized bootstrap positive example with uncertain refit, use positive core and explicit insufficiency.
sub('inference-validation.Rd',r'nm <- cca_simulate\(n = 80, scenario = "nonmonotone", seed = 7\)\nboot_kernel <- cca_bootstrap\(.*?print\(boot_kernel\$correlation_ci\)', '''# Joint shrinkage with fixed intensities: exploratory root summaries.
boot_shrink <- cca_bootstrap(cca_shrinkage(d_agri$X,d_agri$Y,alpha_x=.2,
  alpha_y=.2,shrinkage_scope="joint"),B=99,seed=3)
print(boot_shrink$correlation_ci)''','Use core shrinkage in positive bootstrap instead of unvalidated specialized refit.')
edit('inference-validation.Rd','sel_perm <- cca_select_components(cca_classic(d_agri$X, d_agri$Y),','iid <- cca_simulation_case("moderate",n=100,seed=11)\nsel_perm <- cca_select_components(cca_classic(iid$X, iid$Y),','Use explicitly iid data for sequential selection.')
# noargs catalogue distinguish downstream use
edit('cca-05a.Rd','cca_selection_criteria()\ncca_selection_criteria("aggregate")','component_criteria <- cca_selection_criteria()\nsubset(component_criteria,signed)\naggregate_criteria <- cca_selection_criteria("aggregate")\nsubset(aggregate_criteria,lower==0 & upper==1)','Inspect signed vs bounded aggregate criteria.')
edit('cca-05a.Rd','# Identify the available aggregate metrics before writing a rule\ncca_selection_criteria("aggregate")$metric','# Check a proposed rule metric before applying it (not a significance test).\ncriteria <- cca_selection_criteria("component")\nstopifnot("loading" %in% criteria$metric, !"redundancy" %in% criteria$metric)','Third use is validation of a proposed metric, not identical aggregate print.')
edit('simulation-10a.Rd','cca_simulation_catalog()\nd <-','catalog <- cca_simulation_catalog()\nstopifnot(!anyDuplicated(catalog$scenario))\nd <-','Catalogue integrity and discovery as an independent purpose.')
# identify mechanism differences, not just sample size
edit('teaching-tours.Rd','## ---- cca_agri_data: three sample sizes with distinct seeds ----','## ---- cca_agri_data: data audit, group summaries and fixed holdout ----','Different analysis goals for fixed generator.')
edit('teaching-tours.Rd','ag120 <- cca_agri_data(n = 120, seed = 20)\nnrow(ag120$X)','ag120 <- cca_agri_data(n = 120, seed = 20)\n# Descriptive treatment means of synthetic soil variables, not ANOVA.\naggregate(ag120$X,list(treatment=ag120$treatment),mean)','Use treatment summaries rather than just count rows.')
edit('teaching-tours.Rd','ag200 <- cca_agri_data(n = 200, seed = 30)\nnrow(ag200$X)','ag200 <- cca_agri_data(n = 200, seed = 30)\n# Disjoint fixed training and supplementary data (synthetic illustration).\nfit200 <- cca_ridge(ag200$X[1:140,],ag200$Y[1:140,],ncomp=2)\npr200 <- predict(fit200,newdata_x=ag200$X[141:200,],\n  newdata_y=ag200$Y[141:200,])\ncor(pr200$x[,1],pr200$y[,1])','Use separate training and projection, not just a different n.')
# fix repeated examples; explicit scientific contrast
edit('experimental.Rd','cca_means(p,group="trt")\nq <- cca_prepare_design(x,y,id,id,metadata=data.frame(row_id=id,trt=rep(1:15,each=10)),roles=c(treatment="trt"))\ncca_means(q)','q <- cca_prepare_design(x,y,id,id,metadata=data.frame(row_id=id,\n  trt=rep(1:15,each=10),batch=rep(1:5,each=30)),roles=c(treatment="trt"))\n# Alternative aggregation changes the estimand; labels are illustrative.\ncca_means(q,group="batch")\ncca_means(q)','Avoid duplicated default group; compare different aggregation levels.')
edit('visualization-08e.Rd','cca_tour_frames(tour,max_points=10000L)','# Expected rejection: frame data must respect a declared cell budget.\nlimited <- try(cca_tour_frames(tour,max_points=10L),silent=TRUE)\nstopifnot(inherits(limited,"try-error"))','Resource guard demonstration, not an identical result under a nonbinding limit.')
edit('visualization-08e.Rd','f <- tempfile(fileext=".svg"); cca_export_figure(p,f); unlink(f)','f <- tempfile(fileext=".svg"); cca_export_figure(p,f,width=5,height=4); unlink(f)','Explicit vector sizing and format.')
# Existing "deep" callbacks are not actual deep models.
edit('advanced-methods.Rd','## Deep CCA through pure-R callbacks (no Python required)','## Callback adapter contract using linear CCA (not a trained deep neural network).\n## The examples illustrate callback plumbing, not evidence of deep model accuracy.','Do not describe linear callbacks as trained deep models.')
sub('advanced-methods.Rd',r'## Bayesian probabilistic CCA.*?(?=## Callback adapter)',r'''## Bayesian adapter smoke cases; opt in after Stan/toolchain validation.
## Short single chains cannot establish convergence or posterior accuracy.
\dontrun{
if (requireNamespace("rstan", quietly=TRUE)) {
  d <- cca_agri_data(n=40,seed=1)
  bf <- cca_bayes(as.matrix(d$X[,c("soil_N","soil_P")]),
    as.matrix(d$Y[,c("photosynthesis","biomass")]),ncomp=1,
    iter=120,chains=1,refresh=0,seed=1)
  print(bf)
  print(cca_bayes(as.matrix(iris[1:40,1:2]),as.matrix(iris[1:40,3:4]),
    ncomp=2,iter=120,chains=1,refresh=0,seed=2))
  print(cca_bayes(as.matrix(mtcars[,c("mpg","cyl")]),
    as.matrix(mtcars[,c("disp","hp")]),ncomp=2,iter=120,chains=1,refresh=0,seed=3))
}
}

''','Make Stan examples explicit opt-in; remove silent try and dependent suppression.')
sub('advanced-methods.Rd',r'## CCA-Zoo bridge.*?(?=## Semiparametric)',r'''## CCA-Zoo: opt in only after selecting and probing a compatible interpreter.
\dontrun{
py <- Sys.getenv("RETICULATE_PYTHON")
if (requireNamespace("reticulate", quietly=TRUE) && nzchar(py)) {
  d <- cca_agri_data(n=60,seed=1)
  zfit <- cca_zoo(d$X,d$Y,model="CCA",module="linear",ncomp=2,python=py)
  print(zfit)
  print(predict(zfit,newdata_x=d$X[1:5,],newdata_y=d$Y[1:5,]))
  zfit <- cca_zoo(as.matrix(iris[,1:2]),as.matrix(iris[,3:4]),
    model="CCA",module="linear",ncomp=1,python=py)
  print(zfit)
  zfit <- cca_zoo(as.matrix(mtcars[,1:4]),as.matrix(mtcars[,5:7]),
    model="CCA",module="linear",ncomp=2,python=py)
  print(zfit)
}
}

''','Avoid lazy interpreter guard that skips configured but uninitialized environment; require explicit opt-in.')
edit('advanced-methods.Rd','fit <- cca_dynamic(X, Y, lag = 1, method = "ridge", ncomp = 2)\nfit\n\n## Repeated','fit <- cca_dynamic(X, Y, lag = 2, method = "ridge", ncomp = 2)\nfit\n\n## Repeated','Contrasting lag and synthetic temporal structure; no causal interpretation.')
edit('advanced-methods.Rd','fit <- cca_multiway(X, Y, ncomp = 2)\nfit\n\nset.seed(2)','fit <- cca_multiway(X, Y, method="ridge",ncomp=1)\nfit\n\nset.seed(2)','Independent tensor example with one requested dimension.')
edit('advanced-methods.Rd','fit <- cca_multiway(X, Y, ncomp = 2)\nfit\n\nset.seed(3)','fit <- cca_multiway(X, Y, method="ridge",ncomp=2)\nfit\n\nset.seed(3)','Shared latent tensor example with two ridge dimensions.')
edit('advanced-methods.Rd','fit <- cca_multiway(X, Y, ncomp = 2)\nfit\n}', 'fit <- cca_multiway(X, Y, method="classic",ncomp=2)\nfit\n}','Full-rank small matricized blocks with classical estimator; not tensor decomposition.')
# fix positive small examples while preserving explicit negative cases
for f in ['geometry-06e.Rd','bootstrap-importance-06d.Rd']:
 p=r/'man'/f;s=p.read_text();t=s.replace('B=5,seed=','B=49,seed=').replace('B=6,seed=','B=49,seed=').replace(',min_valid=2,min_fraction=.4','').replace(',min_valid=2','')
 if t!=s:p.write_text(t);changes.append(dict(topic=f,occurrences=1,reason='Positive illustrative summaries use default validity thresholds; no relaxation to force availability.'))
# alignments with tiny B are deliberately ledger only; add a note.
edit('alignment-06b.Rd','b <- cca_bootstrap_design(f,cca_resampling_plan(f$n,B=3,seed=3))','# Three attempts illustrate ledger/alignment mechanics only, not uncertainty.\nb <- cca_bootstrap_design(f,cca_resampling_plan(f$n,B=3,seed=3))','Distinguish ledger from statistical summary.')
# prevent examples from trying to evaluate B-only or nonorthogonal circle as certified; retain other examples.
edit('publication.Rd','p_circle <- cca_plot(fit_ridge, "circle")','p_circle <- cca_plot(fit_ag, "circle")','Circle example uses classical orthogonal score axes.')
edit('sparse-support-09a.Rd','cca_sparse_support(cca_sparse(x, y, penalty_x=0, penalty_y=0))\ncca_sparse_support(cca_elastic(x, y, l1_x=0, l1_y=0))\ncca_sparse_support(cca_group_sparse(x, y, 1:3, 1:3, penalty_x=0, penalty_y=0))','''# Zero penalty is a dense reference, not evidence of variable recovery.
cca_sparse_support(cca_sparse(x,y,penalty_x=0,penalty_y=0,engine="internal"))
# Elastic-net direction/effective distinction with nonzero L1 penalty.
cca_sparse_support(cca_elastic(x,y,l1_x=.05,l1_y=.05,l2_x=.1,l2_y=.1))
# Group penalty: two coordinates share one group.
cca_sparse_support(cca_group_sparse(x,y,c(1,1,2),c(1,1,2),
  penalty_x=.05,penalty_y=.05))''','Show actual penalty and group structure rather than three unpenalized fits.')
# make third stability example visibly distinct
edit('multiblock.Rd','fit <- cca_rgcca(ir_bl, ncomp = 2)\n  bs <- cca_multiblock_stability(fit, type = "bootstrap", n_boot = 10)','fit <- cca_rgcca(ir_bl, ncomp = 1)\n  bs <- cca_multiblock_stability(fit, type = "bootstrap", n_boot = 20)','Contrast sparse stability vs bootstrap of differing number of blocks/dimensions.')
# all manual examples reproducible seed before any random use, not altering algorithm.
for p in sorted((r/'man').glob('*.Rd')):
 s=p.read_text()
 if '\\examples{' in s:
  s=s.replace('\\examples{','\\examples{\n# Reproducible topic setup; numerical output requires local R validation.\nset.seed(1262026)',1);p.write_text(s)
(r/'audit/12B6C').mkdir(exist_ok=True)
(r/'audit/12B6C/manual_changes.json').write_text(json.dumps(changes,indent=2))
print('Targeted edits',len(changes))
