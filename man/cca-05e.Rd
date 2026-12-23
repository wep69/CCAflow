\name{cca_rank_table}
\alias{cca_rank_table}
\alias{cca_selection_table}
\alias{cca_rank_plot}
\alias{cca_selection_plot}
\title{Reporting tables and figures for descriptive ranks and selection}
\description{Create reporting tables and optional ggplot2 visualizations preserving undefined classifications.}
\usage{
cca_rank_table(result, format = c("long", "wide"))
cca_selection_table(result, format = c("long", "summary"))
cca_rank_plot(result, type = c("heatmap", "bump", "consensus"))
cca_selection_plot(result, type = c("heatmap", "counts"))
}
\arguments{
\item{result}{Ranking or consensus result for rank functions; output from \code{cca_select_variables()} for selection functions.}
\item{format}{Long or wide ranking table, or long or summary selection table. For consensus, long returns one row per variable and wide appends criterion ranks.}
\item{type}{Rank heatmap, bump chart, consensus dotplot (requires consensus result), selection heatmap or stacked counts.}
}
\details{Figures require ggplot2. Facets separate blocks and dimensions. Rank one is best. Undefined ranks are grey in heatmaps and counted in subtitles when omitted in other rank plots. Bump charts connect criteria in display order, not time; they have no inferential interpretation. Unknown selection is a distinct state. No confidence intervals are implied.}
\value{A data frame or ggplot object.}
\examples{
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
f <- cca_classic(iris[,1:2],iris[,3:4],ncomp=2)
r <- cca_rank_variables(f)
a <- cca_rank_consensus(r,top_k=1)
cca_rank_table(r)
cca_rank_table(a,format="wide")
s <- cca_select_variables(f,data.frame(metric=c("loading","cross_loading"),
 operator="abs_ge",threshold=c(0.5,0.3)),combine="any")
cca_selection_table(s)
cca_selection_table(s,format="summary")
if (requireNamespace("ggplot2",quietly=TRUE)) {
 cca_rank_plot(r)
 cca_rank_plot(r,type="bump")
 cca_rank_plot(a,type="consensus")
 cca_selection_plot(s)
 cca_selection_plot(s,type="counts")
}

# Additional contrasting use cases (11A)
cca_rank_table(cca_rank_variables(f,level="aggregate"),format="wide")
s2 <- cca_select_variables(
  f, data.frame(metric = "redundancy", operator = "top_k", threshold = 1),
  level = "aggregate"
)
cca_selection_table(s2,format="summary")
if(requireNamespace("ggplot2",quietly=TRUE)) cca_selection_plot(s2)
}
