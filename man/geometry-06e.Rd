\name{cca_ellipsoid}
\alias{cca_ellipsoid}
\alias{cca_score_uncertainty}
\alias{cca_subspace_stability}
\alias{cca_loading_uncertainty}
\title{Empirical geometric uncertainty for aligned CCA refits}
\description{Quantify fixed-reference score and loading geometry and loading-subspace stability.}
\usage{
cca_ellipsoid(draws, level = 0.95, min_valid = 20L, min_fraction = 0.9,
  tol = 1e-10)
cca_score_uncertainty(object, rows, block = c("x", "y"),
  components = c(1L, 2L), target = c("rows", "centroid"),
  conf = 0.95, min_valid = 20L, min_fraction = 0.9)
cca_subspace_stability(object, conf = 0.95, min_valid = 20L, min_fraction = 0.9)
cca_loading_uncertainty(object, variable, block = c("x", "y"),
  components = c(1L, 2L), metric = c("loading", "cross_loading"),
  conf = 0.95, min_valid = 20L, min_fraction = 0.9)
}
\arguments{
\item{draws}{Numeric matrix of two or three coordinates, one row per attempted draw.}
\item{object}{Aligned bootstrap retaining refits.}
\item{level,conf}{Empirical region or pointwise percentile level.}
\item{min_valid,min_fraction,tol}{Minimum valid count and fraction, relative covariance eigenvalue tolerance.}
\item{rows,target}{Fixed original reference row indices, or their fixed centroid.}
\item{block,components}{Block and reference canonical axes.}
\item{variable,metric}{Variable label and structural or cross loading.}
}
\details{Each candidate projects the same original rows using its own preprocessing, then standardizes by its training score SD and aligns signs and order. Weak axes are missing. The ellipsoid uses the complete-draw mean, sample covariance and empirical quantile of squared Mahalanobis distances. Singular regions are unavailable. The columns of axes are semiaxis vectors. These regions are descriptive, not prediction regions, and coverage is not calibrated. Subspace summaries use radians and projection distance even when individual axes are unstable.}
\value{Tables, draws and ledgers; ellipsoid center, covariance, axes, radius and eligibility.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
cca_ellipsoid(matrix(c(1,0,0,1,-1,0,0,-1),4,2,byrow=TRUE),min_valid=3)
f <- cca_classic(iris[,1:2],iris[,3:4])
b <- cca_align_bootstrap(cca_bootstrap_design(f,
  cca_resampling_plan(f$n,B=49,seed=8)))
cca_score_uncertainty(b,rows=1:3)$table
cca_subspace_stability(b)$table
cca_loading_uncertainty(b,colnames(f$X)[1])$table

# Additional contrasting use cases (11A)
set.seed(7)
cca_ellipsoid(matrix(rnorm(120),40,3),level=.80)
cca_ellipsoid(cbind(1:30,1:30))
cca_score_uncertainty(b,rows=1:3,target="centroid")$table
cca_score_uncertainty(b,rows=4,block="y")$table
cca_loading_uncertainty(b,colnames(f$Y)[1],block="y")$table
cca_loading_uncertainty(b,colnames(f$X)[2],metric="cross_loading")$table
r <- cca_ridge(iris[,1:2],iris[,3:4])
br <- cca_align_bootstrap(cca_bootstrap_design(r,cca_resampling_plan(r$n,B=49,seed=9)))
cca_subspace_stability(br)$table
cca_subspace_stability(b,conf=.80)$table
}
