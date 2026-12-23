\name{cca_validation_audit}
\alias{cca_validation_audit}
\title{Audit attempted validation splits and failures}
\description{Summarize the complete split ledger from new validation or nested-CV objects.}
\usage{cca_validation_audit(object)}
\arguments{\item{object}{A validation or nested CV result with a split ledger.}}
\value{A list of attempted, successful, partial and failed counts, completeness, successful fraction, split ledger, attempted indices and runtime provenance.}
\details{Successful means all requested or fitted component correlations are finite in that split. Partial and failed attempts are retained; no uncertainty or design validity is implied. Tuning uses only candidates with complete splits and common dimension counts for the mean objective. Fold seeds are recorded for seeded IID and grouped fits. Rolling-origin validation does not control stochastic estimator seeds unless provided in method parameters.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
x <- as.matrix(iris[,1:2]); y <- as.matrix(iris[,3:4])
cca_validation_audit(cca_validate(x,y,folds=3,repeats=1))
g <- rep(1:30,each=5)
cca_validation_audit(cca_validate_grouped(x,y,g,folds=3,repeats=1))
cca_validation_audit(cca_validate_time(x,y,initial=60,assess=30))
}
