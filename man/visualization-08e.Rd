\name{cca_tour_frames}
\alias{cca_tour_frames}
\alias{cca_tour_animation}
\alias{cca_export_figure}
\title{Validated tour frames, interactive animations and editorial export}
\description{Extract existing orthonormal projections on a fixed scale, render an interactive animation, or save a figure through a staged export.}
\usage{
cca_tour_frames(tour, groups = NULL, max_points = 500000L, tol = 1e-7)
cca_tour_animation(tour, groups = NULL, frame_ms = 150L,
 max_points = 500000L)
cca_export_figure(plot, file, width = 7, height = 4.5, dpi = 600)
}
\arguments{
\item{tour}{A cca_tour object with two or three projection axes.}
\item{groups}{Optional named groups keyed to row IDs.}
\item{max_points}{Maximum total observation-frame combinations.}
\item{tol}{Numerical tolerance for frame orthogonality and reconstruction.}
\item{frame_ms}{Frame duration in milliseconds.}
\item{plot}{A ggplot for PDF, SVG or PNG; an htmlwidget for HTML.}
\item{file}{New output file in an existing directory. Existing files are not overwritten.}
\item{width,height}{Static figure dimensions in inches.}
\item{dpi}{Static raster resolution.}
}
\details{The animation displays the existing path, not an optimized geodesic or evolving canonical roots. Frames preserve IDs and a common symmetric range; 3D browser playback requires local validation. HTML export uses htmlwidgets and Pandoc in a staging directory; external resources embedded by custom widgets are not independently audited. Static output uses the existing cca_export function, with svglite optional for SVG. Widget screenshots, GIF and MP4 export are not implemented here.}
\value{Frame data and metadata; Plotly widget; or invisible output path.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
set.seed(83)
x <- matrix(rnorm(180),60,3)
tour <- cca_basis_tour(x,diag(3)[,1:2],diag(3)[,2:3],frames=6)
cca_tour_frames(tour)
if (requireNamespace("plotly",quietly=TRUE)) cca_tour_animation(tour)
if (requireNamespace("ggplot2",quietly=TRUE)) {
 p <- cca_tour_render(tour,engine="static")
 f <- tempfile(fileext=".pdf")
 cca_export_figure(p,f)
 unlink(f)
}

# Additional contrasting use cases (11A)
# Expected rejection: frame data must respect a declared cell budget.
limited <- try(cca_tour_frames(tour,max_points=10L),silent=TRUE)
stopifnot(inherits(limited,"try-error"))
cca_tour_frames(tour,groups=setNames(rep(c("A","B"),each=30),as.character(1:60)))
if(requireNamespace("plotly",quietly=TRUE)) {
 cca_tour_animation(tour,frame_ms=300L)
 cca_tour_animation(tour,groups=setNames(rep(c("A","B"),each=30),as.character(1:60)))
}
if(requireNamespace("ggplot2",quietly=TRUE)) {
 f <- tempfile(fileext=".png"); cca_export_figure(p,f,dpi=300); unlink(f)
 f <- tempfile(fileext=".svg"); cca_export_figure(p,f,width=5,height=4); unlink(f)
}
}
