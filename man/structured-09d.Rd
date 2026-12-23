\name{cca_project_structured}
\alias{cca_project_structured}
\title{Project structured observations with the training representation}
\description{Explicit projection of curves, lag-aligned series, complete repeated subjects or matricized arrays for classical, ridge and shrinkage base fits.}
\usage{cca_project_structured(object, X = NULL, Y = NULL, data = NULL,
 time_x = NULL, time_y = NULL)}
\arguments{
\item{object}{Structured fit created with the corresponding wrapper.}
\item{X,Y}{Paired raw blocks in the same order and representation as training.}
\item{data}{Long-format data for repeated measures.}
\item{time_x,time_y}{Optional functional grids; must match training exactly. If omitted, training grids are assumed.}
}
\details{Functional basis regression uses a stored QR operator on a fixed grid. Dynamic projection aligns new series internally; positive lag pairs X at t with Y at t+lag. Equal row counts do not establish temporal synchrony. Repeated subjects must have finite data in every training cell; duplicate cells are averaged. Tensor matricization uses R column-major order and does not impose tensor separability. Generic resampling of structured or mixed estimands is blocked; raw-data inference is not implemented. Legacy generic prediction still expects the fitted representation. MixedCCA engine roots are latent; its observed linear proxy scores are distinct.}
\value{List of projected scores, with indices or identifiers where appropriate.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
set.seed(90)
x <- matrix(rnorm(80),20,4); y <- x + matrix(rnorm(80),20,4)
f <- cca_functional(x,y,basis_df_x=4,basis_df_y=4,ncomp=2)
cca_project_structured(f,x,y)
d <- cca_dynamic(x,y,lag=1,ncomp=2)
cca_project_structured(d,x,y)
a <- array(x,c(20,2,2)); b <- array(y,c(20,2,2))
m <- cca_multiway(a,b,ncomp=2)
cca_project_structured(m,a,b)
}
