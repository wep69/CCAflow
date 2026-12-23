\name{cca_cluster_validate}
\alias{cca_cluster_validate}
\alias{cca_partition_agreement}
\alias{cca_cluster_validation_plot}
\alias{cca_cluster_stability}
\title{Descriptive cluster validation and agreement}
\description{Compute internal diagnostics in the fitted Euclidean coordinate space, compare ID-keyed partitions and summarize conditional coassociation stability.}
\usage{
cca_cluster_validate(object, max_rows=3000L)
cca_partition_agreement(a,b)
cca_cluster_validation_plot(object)
cca_cluster_stability(object,reference)
}
\arguments{
\item{object}{A cluster result, a validation result for plotting, or a named coassociation result (possibly within a bootstrap result) for stability.}
\item{max_rows}{Maximum number of assigned rows for dense distance calculations.}
\item{a,b}{Data frames with unique identical ID sets in column id and integer cluster labels; zero denotes noise and NA denotes missing.}
\item{reference}{Data frame with matching id and positive integer cluster labels.}
}
\details{Silhouette uses mean Euclidean dissimilarity and assigns singleton silhouettes zero. Calinski-Harabasz uses between and within sums of squares. Davies-Bouldin uses mean Euclidean distance to group centers. All internal metrics exclude noise and report assigned coverage. Undefined metrics remain NA. Adjusted Rand and pairwise Jaccard compare only jointly assigned rows and are invariant to label permutations. Stability reports mean conditional coassociation and pair coverage within and outside the reference group; singleton within-group stability is undefined. No automatic winner, significance test or out-of-bag claim.}
\value{A list of summary and individual metrics, a data frame of agreement metrics, a ggplot, or a table of coassociation stability.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
f <- cca_classic(iris[,1:2],iris[,3:4])
a <- cca_cluster(f,k=3,method="ward.D2")
b <- cca_cluster(f,k=2,method="average")
v <- cca_cluster_validate(a)
cca_partition_agreement(a$membership,b$membership)
if(requireNamespace("ggplot2",quietly=TRUE)) cca_cluster_validation_plot(v)
p <- cbind(c(1,1,2,2),c(2,2,1,1),c(1,1,0,2))
rownames(p) <- letters[1:4]
cca_cluster_stability(cca_coassociation(p),data.frame(id=letters[1:4],cluster=c(1,1,2,2)))

# Additional contrasting use cases (11A)
vb <- cca_cluster_validate(b)
vc <- cca_cluster_validate(cca_cluster(f,k=4,method="complete"))
cca_partition_agreement(a$membership,a$membership)
cca_partition_agreement(b$membership,revrows <- b$membership[nrow(b$membership):1,])
if(requireNamespace("ggplot2",quietly=TRUE)) {
 cca_cluster_validation_plot(vb)
 cca_cluster_validation_plot(vc)
}
ref <- data.frame(id=letters[1:4],cluster=c(1,1,2,2))
cca_cluster_stability(cca_coassociation(p[,1:2]),ref)
cca_cluster_stability(cca_coassociation(p),transform(ref,cluster=c(1,2,2,2)))
}
