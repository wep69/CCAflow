# Generated from man/cca-05e.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
f <- cca_classic(iris[,1:2],iris[,3:4],ncomp=2)
r <- cca_rank_variables(f)
a <- cca_rank_consensus(r,top_k=1)
.cca_example_call("cca_rank_table-01", cca_rank_table(r))
.cca_example_call("cca_rank_table-02", cca_rank_table(a,format="wide"))
s <- cca_select_variables(f,data.frame(metric=c("loading","cross_loading"),
 operator="abs_ge",threshold=c(0.5,0.3)),combine="any")
.cca_example_call("cca_selection_table-01", cca_selection_table(s))
.cca_example_call("cca_selection_table-02", cca_selection_table(s,format="summary"))
if (requireNamespace("ggplot2",quietly=TRUE)) {
 .cca_example_call("cca_rank_plot-01", cca_rank_plot(r))
 .cca_example_call("cca_rank_plot-02", cca_rank_plot(r,type="bump"))
 .cca_example_call("cca_rank_plot-03", cca_rank_plot(a,type="consensus"))
 .cca_example_call("cca_selection_plot-01", cca_selection_plot(s))
 .cca_example_call("cca_selection_plot-02", cca_selection_plot(s,type="counts"))
}

# Additional contrasting use cases (11A)
.cca_example_call("cca_rank_table-03", cca_rank_table(cca_rank_variables(f,level="aggregate"),format="wide"))
s2 <- cca_select_variables(f,data.frame(metric="redundancy",operator="top_k",threshold=1),level="aggregate")
.cca_example_call("cca_selection_table-03", cca_selection_table(s2,format="summary"))
if(requireNamespace("ggplot2",quietly=TRUE)) .cca_example_call("cca_selection_plot-03", cca_selection_plot(s2))
