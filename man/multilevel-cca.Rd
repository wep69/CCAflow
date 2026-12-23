\name{cca_decompose_effects}
\alias{cca_decompose_effects}
\alias{cca_multilevel}
\alias{cca_fit_effect}
\title{Descriptive paired experimental effect decomposition}
\usage{
cca_decompose_effects(prepared, terms, tol = 1e-10)
cca_multilevel(prepared, unit = NULL, tol = 1e-10)
cca_fit_effect(decomposition, effect, method = "classic", params = list())
}
\arguments{
\item{prepared}{Original paired data from \code{cca_prepare_design()}.}
\item{terms}{Named ordered list of categorical metadata columns. A character vector within a term represents joint cells, e.g. an interaction after its lower-order effects. Numeric grouping columns are treated as categories.}
\item{tol}{Relative numerical rank and negligible variation tolerance.}
\item{unit}{Globally unique unit ID column; defaults to the declared unit role.}
\item{decomposition}{Output of the decomposition functions.}
\item{effect}{Name of a component in the decomposition.}
\item{method}{Classic, ridge or shrinkage.}
\item{params}{Named core estimator parameters.}
}
\description{Sequential orthogonal projections of the two centered blocks onto categorical design spaces; the residual completes the decomposition. The between/within case uses unit indicators.}
\details{The centered blocks are reconstructed by summation. Degrees of freedom are dimensions of the projected spaces, not denominator degrees of freedom for tests. Effects depend on term order in unbalanced designs. Include lower-order effects first when interpreting interactions. Row weighting gives units with more observations greater weight in the between component. Use separate unit-level aggregation for equal unit weights. No generic permutation, bootstrap, Wilks inference or raw-row external projection is authorized for effect fits. Constant effect variables are rejected rather than silently deleted.}
\value{A \code{cca_effect_decomposition} with paired effect matrices, ranks, sums of squares and provenance; or an experimental \code{cca_fit} from \code{cca_fit_effect()}.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
set.seed(12)
n <- 36; id <- as.character(seq_len(n))
u <- rep(1:9, each=4); a <- rep(letters[1:3], each=12)
b <- rep(c("low","high"), 18)
x <- cbind(x1=rnorm(n)+u/4, x2=rnorm(n)); y <- x + matrix(rnorm(2*n),n)
colnames(y) <- c("y1","y2")
p <- cca_prepare_design(x,y,id,id,metadata=data.frame(row_id=id,u=u,a=a,b=b),
                        roles=c(unit="u",treatment="a"))
d <- cca_decompose_effects(p,list(A="a",B="b",AB=c("a","b")))
d$ledger
m <- cca_multilevel(p); m$ledger
cca_fit_effect(m,"within",method="ridge",params=list(ncomp=1))
cca_fit_effect(m,"between",params=list(ncomp=1))
cca_fit_effect(d,"residual",params=list(ncomp=1))

# Additional contrasting use cases (11A)
cca_decompose_effects(p,list(B="b",A="a",AB=c("a","b")))$ledger
cca_decompose_effects(p,list(A="a"))$ledger
cca_multilevel(p,unit="a")$ledger
cca_multilevel(p,unit="b")$ledger
}
