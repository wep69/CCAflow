\name{cca_capabilities}
\alias{cca_capabilities}
\alias{cca_fit_prepared}
\alias{cca_refit}
\title{Capability inspection and explicit prepared-data fitting}
\description{Inspect the conservative compatibility registry, fit core models using paired design metadata, and explicitly refit on new prepared data.}
\usage{
cca_capabilities(object_or_method, procedure = NULL, context = list())
cca_fit_prepared(prepared, method = "classic", params = list())
cca_refit(object, prepared, overrides = list())
}
\arguments{
\item{object_or_method}{Fitted CCAflow object or exact method identifier.}
\item{procedure}{Optional procedure identifiers from the registry.}
\item{context}{Named list of caller assertions. Consult the returned required_context column for procedure-specific names. For example, exchangeable, cyclic_invariant, full_cyclic_group, independent_gaussian_pairs, paired_ids, and projection_parity. Only literal TRUE is treated as a declaration. Caller assertions do not change runtime certification.}
\item{prepared}{A cca_design_prepared object with explicit paired IDs.}
\item{method}{One of classic, ridge or shrinkage for fitting.}
\item{params,overrides}{Named estimator parameters, excluding data and preprocessing controls.}
\item{object}{A fitted metric-aware core model.}
}
\details{The registry covers 29 estimator identifiers and 30 procedure identifiers (including the original 24). The fields current_code (source exposure), scientific_policy (method-level restriction), claim_scope (descriptive, exploratory, external association, or conditional inference), and runtime (NOT_RUN for this snapshot) are separate. BLOCKED means the scientific claim is not authorized even if a legacy entry point is exposed. NOT_APPLICABLE means there is no applicable route in this registry. A rejected object-level check yields REJECTED; a conditional operation with unchecked prerequisites yields REQUIRES_CHECKS. CONDITIONS_DECLARED records only the supplied evidence and inspected object checks, not certification. Missing procedure-specific inputs, including held-out data, resampling plans and aligned bootstrap objects, cannot be checked by this estimator or fit query. The dependency_hint field is descriptive, not an installation or engine version check. The function does not execute the requested procedure. Bootstrap uncertainty remains exploratory because nominal coverage has not been established. Use the specific API shown in the returned api field, including cca_project_structured or cca_project_partial where applicable. Refitting uses newly prepared raw paired data, preserves variable order and preprocessing options and re-estimates the recipe on the new training data. Experimental metadata alone does not authorize design-based inference.}
\value{A compatibility data frame, or a fitted cca_fit object including design provenance.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
x <- as.matrix(iris[,1:2]); y <- as.matrix(iris[,3:4]); id <- seq_len(nrow(x))
cca_capabilities("classic", "wilks_bartlett")
cca_capabilities("ridge", "iid_bootstrap")
cca_capabilities("kernel", "input_linear_weights")
p <- cca_prepare_design(x,y,id,id)
f <- cca_fit_prepared(p)
g <- cca_fit_prepared(p,"ridge",list(lambda_x=.5,lambda_y=.5))
h <- cca_fit_prepared(p,"shrinkage",list(shrinkage_scope="joint"))
p2 <- cca_prepare_design(x[1:75,],y[1:75,],id[1:75],id[1:75])
cca_refit(f,p2)
cca_refit(g,p2,list(lambda_x=.2))
cca_refit(h,p2,list(alpha_x=.3,alpha_y=.3))
}
