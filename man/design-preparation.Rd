\name{cca_prepare_design}
\alias{cca_prepare_design}
\alias{cca_apply_recipe}
\title{Explicit paired-data preparation and training-only transformation}
\usage{
cca_prepare_design(X, Y, ids_x, ids_y, metadata = NULL,
  roles = NULL, pairing = c("strict", "match"), center = TRUE,
  scale = TRUE, na_action = c("fail", "complete"), tol = 1e-10)
cca_apply_recipe(recipe, X = NULL, Y = NULL, ids_x = NULL,
  ids_y = NULL, pairing = c("strict", "match"))
}
\arguments{
\item{X,Y}{Numeric matrices or data frames with unique, nonempty variable names.}
\item{ids_x,ids_y}{Unique, nonmissing observation identifiers, one per input row. Repeated experimental units use metadata, not duplicate row IDs.}
\item{metadata}{Optional data frame with unique \code{row_id} values matching all input observations. Matched by key.}
\item{roles}{Named character vector mapping unit, treatment, block, replicate, time, site, whole_plot or subplot to metadata columns.}
\item{pairing}{Strict identity and order by default; match allows explicit reordering of Y only when ID sets are equal.}
\item{center,scale}{Logical training preprocessing options.}
\item{na_action}{Fail on nonfinite rows by default; complete removes paired rows explicitly and records reasons.}
\item{tol}{Relative singular-value cutoff for centered-rank diagnostics.}
\item{recipe}{Training recipe or prepared design object.}
}
\description{Prepares explicitly paired observations, retains a row-level audit trail and records experimental metadata. Applies training centering and scaling to new observations without estimating new parameters.}
\details{Metadata does not establish independence, a valid randomization scheme or eligibility for inference. No aggregation, imputation or variable deletion is performed. Constant and near-zero-scale variables are flagged; rank and conditioning are descriptive diagnostics of centered prepared blocks. The scale fallback follows the existing CCAflow preprocessing convention. New data require exact variable order and finite values. The recipe is not an estimator or prediction method; integrate with model-specific refit and prediction only after their contracts are established. No automatic linkage to legacy fitting APIs is made.}
\value{\code{cca_prepare_design()} returns a versioned \code{cca_design_prepared} object inheriting from \code{cca_prepared}, with original retained blocks, transformed blocks, row mapping, metadata, roles, unit summary, diagnostics and recipe. \code{cca_apply_recipe()} returns transformed blocks and aligned IDs.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
set.seed(10)
x <- matrix(rnorm(24), 8, 3, dimnames = list(NULL, c("N", "P", "K")))
y <- matrix(rnorm(16), 8, 2, dimnames = list(NULL, c("yield", "height")))
id <- paste0("r", seq_len(8))
# Basic: explicit pairing and training transformation
p <- cca_prepare_design(x, y, id, id)
cca_apply_recipe(p, X = x, ids_x = id)
# Applied: repeated observations within plots; no independence assumed
m <- data.frame(row_id = id, plot = rep(1:4, each = 2), day = rep(1:2, 4))
p2 <- cca_prepare_design(x, y, id, id, m, roles = c(unit = "plot", time = "day"))
p2$unit_summary
cca_apply_recipe(p2$recipe, Y = y[1:2, , drop = FALSE], ids_y = id[1:2])
# Advanced: explicit matching, missing-row trace and held-out paired transformation
x[3, 1] <- NA
p3 <- cca_prepare_design(x, y[8:1, , drop = FALSE], id, rev(id),
  pairing = "match", na_action = "complete")
p3$row_map
cca_apply_recipe(p3, X = x[1:2, , drop = FALSE], Y = y[2:1, , drop = FALSE],
  ids_x = id[1:2], ids_y = id[2:1], pairing = "match")
}
