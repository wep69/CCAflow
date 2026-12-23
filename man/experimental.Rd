\name{cca_experimental}
\alias{cca_experimental}
\alias{cca_means}
\alias{cca_project_experimental}
\title{Experimental CCA at observation and treatment-mean levels}
\description{Compute explicitly defined paired experimental estimands and supplementary scores.}
\usage{
cca_means(prepared, group = NULL)
cca_experimental(prepared, level = c("individual", "means"), group = NULL,
                 method = "classic", params = list())
cca_project_experimental(object, prepared)
}
\arguments{
\item{prepared}{Original data from \code{cca_prepare_design()}.}
\item{group}{Metadata column containing treatment or group; defaults to treatment role.}
\item{level}{Fit individual rows or group means.}
\item{method,params}{Core method and named fitting parameters.}
\item{object}{Fitted simple-mean CCA.}
}
\details{Group means are computed from retained paired observations. Each group has equal weight in the subsequent CCA. The row-to-group map, original retention map and row/unit counts are retained. Repeated rows are not automatically independent experimental units. The individual analysis describes all retained rows. Supplementary projection applies the mean-level preprocessing and weights to the original rows, not a second fit. Generic inference, resampling and refit are deliberately disabled for these experimental estimands until design-specific procedures are validated.}
\value{A prepared aggregated object, a fitted \code{cca_fit}, or a list of supplementary scores and IDs.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
x <- as.matrix(iris[,1:2]); y <- as.matrix(iris[,3:4]); id <- seq_len(nrow(x))
p <- cca_prepare_design(x,y,id,id,
  metadata=data.frame(row_id=id,trt=iris$Species),roles=c(treatment="trt"))
m <- cca_means(p)
f <- cca_experimental(p,"means",method="ridge",params=list(ncomp=1))
cca_project_experimental(f,p)
cca_experimental(p,"individual",params=list(ncomp=1))

# Additional contrasting use cases (11A)
# Different group definition and aggregation level
q <- cca_prepare_design(x,y,id,id,metadata=data.frame(row_id=id,
  trt=rep(1:15,each=10),batch=rep(1:5,each=30)),roles=c(treatment="trt"))
# Alternative aggregation changes the estimand; labels are illustrative.
cca_means(q,group="batch")
cca_means(q)
g <- cca_experimental(q,"means",method="ridge",params=list(ncomp=2))
cca_project_experimental(g,q)
cca_project_experimental(cca_experimental(q,"means",method="classic",params=list(ncomp=1)),q)
}
