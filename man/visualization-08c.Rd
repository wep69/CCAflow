\name{cca_uncertainty_geometry}
\alias{cca_uncertainty_geometry}
\alias{cca_uncertainty_plot}
\title{Empirical bootstrap uncertainty geometry and plots}
\description{Construct a closed ellipse or triangular ellipsoid mesh from a fitted empirical region; display complete bootstrap draws, the region when available, and an optional original estimate.}
\usage{
cca_uncertainty_geometry(region, resolution = 36L)
cca_uncertainty_plot(object, target_index = 1L, estimate = NULL,
 labels = NULL, show_draws = TRUE, resolution = 36L,
 conf = .95, min_valid = 20L, min_fraction = .9)
}
\arguments{
\item{region}{Available output of \code{cca_ellipsoid()}.}
\item{resolution}{Integer from 12 to 180; angular resolution.}
\item{object}{Numeric two- or three-column bootstrap draws matrix, or output of \code{cca_score_uncertainty()} or \code{cca_loading_uncertainty()}.}
\item{target_index}{Index in the stored target array for score uncertainty.}
\item{estimate}{Optional finite original estimate in the same coordinates.}
\item{labels}{Optional axis labels.}
\item{show_draws}{Display complete draws.}
\item{conf,min_valid,min_fraction}{Region level and validity thresholds, used only when object is a matrix. Stored regions retain their original thresholds.}
}
\details{Mesh triangles use one-based vertex indices. Plotly receives zero-based indices. Equal coordinate units are used; the region is centered at the bootstrap mean, not necessarily the original estimate. Singular or insufficient regions are suppressed, with their reason shown. Score uncertainty concerns fixed reference rows or centroids; it is not a prediction region. Empirical coverage of the draws does not establish calibrated confidence coverage.}
\value{Geometry list with vertices, triangles and dimension; or a ggplot (2D) or Plotly widget (3D).}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
set.seed(81)
z <- matrix(rnorm(300), 100, 3)
r <- cca_ellipsoid(z)
cca_uncertainty_geometry(r, 24L)
if (requireNamespace("ggplot2", quietly = TRUE)) {
 cca_uncertainty_plot(z[, 1:2])
 cca_uncertainty_plot(cbind(z[, 1], z[, 1]))
}
if (requireNamespace("plotly", quietly = TRUE)) {
 cca_uncertainty_plot(z, estimate = c(0, 0, 0))
}

# Additional contrasting use cases (11A)
cca_uncertainty_geometry(cca_ellipsoid(z[,1:2]),resolution=48)
cca_uncertainty_geometry(cca_ellipsoid(z,level=.80),resolution=12)
}
