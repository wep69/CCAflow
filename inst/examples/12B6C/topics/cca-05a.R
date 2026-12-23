# Generated from man/cca-05a.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
f <- cca_classic(iris[,1:2],iris[,3:4],ncomp=2)
component_criteria <- .cca_example_call("cca_selection_criteria-01", cca_selection_criteria())
subset(component_criteria,signed)
aggregate_criteria <- .cca_example_call("cca_selection_criteria-02", cca_selection_criteria("aggregate"))
subset(aggregate_criteria,lower==0 & upper==1)
rule <- data.frame(metric="loading",operator="abs_ge",threshold=0.5)
.cca_example_call("cca_select_variables-01", cca_select_variables(f,rule))$table
rules <- rbind(rule,data.frame(metric="cross_loading",operator="abs_ge",threshold=0.4))
.cca_example_call("cca_select_variables-02", cca_select_variables(f,rules,combine="any"))$table
agg <- data.frame(metric="redundancy",operator="top_k",threshold=1)
.cca_example_call("cca_select_variables-03", cca_select_variables(f,agg,level="aggregate"))$table

# Additional contrasting use cases (11A)
# Check a proposed rule metric before applying it (not a significance test).
criteria <- .cca_example_call("cca_selection_criteria-03", cca_selection_criteria("component"))
stopifnot("loading" %in% criteria$metric, !"redundancy" %in% criteria$metric)
