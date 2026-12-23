from pathlib import Path
import re,json
r=Path(__file__).resolve().parents[2];p=r/'audit/12B6C/manual_changes.json';changes=json.loads(p.read_text())
def replace(f,old,new,reason):
 a=r/'man'/f;s=a.read_text();assert old in s; a.write_text(s.replace(old,new));changes.append(dict(topic=f,occurrences=s.count(old),reason=reason))
def sub(f,pat,new,reason):
 a=r/'man'/f;s=a.read_text();s,n=re.subn(pat,lambda m:new,s,flags=re.S);assert n==1;a.write_text(s);changes.append(dict(topic=f,occurrences=n,reason=reason))
sub('inference-validation.Rd',r'## ---- cca_validate_grouped:.*?(?=## ---- cca_nested_cv:)', '''## ---- cca_validate_grouped: group-preserving cross-validation ----
# The earlier simulated cluster IDs are genuine sampling-unit labels.
vg_balanced <- cca_validate_grouped(Xg,Yg,groups=groups,method="classic",
  folds=3,repeats=2,seed=1)
print(vg_balanced)
vg_unequal <- cca_validate_grouped(X2,Y2,groups=g2,method="ridge",
  folds=5,repeats=1,seed=2)
print(vg_unequal)
# Species holdout is a domain-transfer diagnostic, not iid validation.
vg_iris <- cca_validate_grouped(iris[,1:2],iris[,3:4],groups=iris$Species,
  method="ridge",folds=3,repeats=1,seed=3)
print(vg_iris)

''','Validate actual balanced and unbalanced sampling clusters; label species holdout as domain transfer.')
replace('inference-validation.Rd','## ---- cca_infer: classical asymptotic (Wilks/Bartlett) inference ----','## ---- cca_infer: classical asymptotic (Wilks/Bartlett) inference ----\n## Observed datasets illustrate output only; independence and Gaussian\n## model assumptions must be justified before scientific inference.','Clarify assumptions of observed-data demonstrations.')
replace('inference-validation.Rd','cca_sparse(hd$X, hd$Y, penalty_x = 0.3, penalty_y = 0.3),','cca_sparse(hd$X, hd$Y, penalty_x = 0.3, penalty_y = 0.3,engine="internal"),','Select explicit internal engine in stability example.')
replace('teaching-tours.Rd','kf_iris <- cca_tour_keyframes(tour_iris, n = 5, strategy = "even", plots = TRUE)\nlength(kf_iris$plots)','if(requireNamespace("ggplot2",quietly=TRUE)) {\n  kf_iris <- cca_tour_keyframes(tour_iris,n=5,strategy="even",plots=TRUE)\n  length(kf_iris$plots)\n}','Guard optional static graphics dependency.')
replace('teaching-tours.Rd','p_frame <- cca_tour_render(tour_agri, engine = "static", frame = 6)\nclass(p_frame)\n\np_group <- cca_tour_render(tour_agri, engine = "static", frame = 12,\n                           group = ag$treatment)\nclass(p_group)','if(requireNamespace("ggplot2",quietly=TRUE)) {\n  p_frame <- cca_tour_render(tour_agri,engine="static",frame=6)\n  class(p_frame)\n  p_group <- cca_tour_render(tour_agri,engine="static",frame=12,group=ag$treatment)\n  class(p_group)\n}','Guard graphics renderer.')
replace('teaching-tours.Rd','ex_agri <- cca_explorer(fit_ag, component = 1, interactive = FALSE)\nnames(ex_agri)\n\nex_iris <- cca_explorer(fit_iris, component = 1, interactive = FALSE)\nnames(ex_iris)\n\nex_mtcars <- cca_explorer(fit_mtcars, component = 1, interactive = FALSE)\nnames(ex_mtcars)','if(requireNamespace("ggplot2",quietly=TRUE)) {\n  ex_agri <- cca_explorer(fit_ag,component=1,interactive=FALSE)\n  names(ex_agri)\n  ex_iris <- cca_explorer(fit_iris,component=2,top=2,interactive=FALSE)\n  names(ex_iris)\n  ex_mtcars <- cca_explorer(fit_mtcars,component=1,top=3,interactive=FALSE)\n  names(ex_mtcars)\n}','Contrast component and displayed-variable count; guard optional plots.')
replace('importance-04d.Rd','tr <- seq(1,150,by=2); te <- seq(2,150,by=2)\nX <- as.matrix(iris[,1:2]); Y <- as.matrix(iris[,3:4])','tr <- seq(1,150,by=2); te <- seq(2,150,by=2)\n# Independent simulated rows; strata below are illustrative fixed groups.\nd <- cca_simulation_case("moderate",n=150,seed=32)\nX <- d$X; Y <- d$Y\n# The perturbations are marginal or within strata, not model-based conditional.\nstrata <- rep(1:3,each=50)','Use explicitly simulated independent paired rows for external perturbation and dropout.')
replace('importance-04d.Rd','strata=iris$Species[te]','strata=strata[te]','Match the replacement data and clarify stratification.')
# external importance checks IDs vs rownames? use rownames to align; inspect before running
replace('importance-04d.Rd','X <- d$X; Y <- d$Y','X <- d$X; Y <- d$Y\nrownames(X) <- rownames(Y) <- as.character(seq_len(nrow(X)))','Match explicit IDs to training/test row names.')
replace('publication.Rd','file.exists(c(f_pdf, f_tiff, f_svg))','stopifnot(all(file.exists(c(f_pdf,f_tiff,f_svg))))\n  unlink(c(f_pdf,f_tiff,f_svg))','Check nonmissing artifacts and clean temporary outputs.')
p.write_text(json.dumps(changes,indent=2));print('targeted edits',len(changes))
