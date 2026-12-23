\name{cca_object_schema}
\alias{cca_object_schema}
\alias{cca_upgrade_object}
\title{Inspect and migrate the structural schema of CCAflow objects}
\usage{
cca_object_schema(object)
cca_upgrade_object(object)
}
\arguments{\item{object}{A two-block fit, prepared-data object or multiblock object from CCAflow.}}
\description{An additive compatibility layer for existing S3 list objects. Inspection is structural only. Migration sets a version attribute without recalculating estimates, changing classes or authorizing inference.}
\details{Unknown schema versions and missing required fields are rejected by migration. Nonlinear feature weights are not assumed to represent original variables. Engine-specific multiblock internals are not validated. A structurally valid object is not necessarily scientifically admissible. Existing constructors retain their legacy behavior.}
\value{Inspection returns a list with class, schema version, dimensions, representation, structural validity, errors and notes. Migration returns the original object with a schema version attribute.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
set.seed(1)
x <- matrix(rnorm(60), 20, 3)
y <- matrix(rnorm(40), 20, 2)
# Basic: legacy fit
fit <- cca_classic(x, y)
cca_object_schema(fit)
cca_object_schema(cca_upgrade_object(fit))
# Applied: prepared blocks
p <- cca_prepare(x, y)
cca_object_schema(p)
cca_upgrade_object(p)
# Advanced: kernel coordinates are not input weights
k <- cca_kernel(x, y, ncomp = 1)
cca_object_schema(k)$coordinate_space
cca_upgrade_object(k)
}
