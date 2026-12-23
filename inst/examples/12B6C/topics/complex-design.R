# Generated from man/complex-design.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
set.seed(13); n <- 72; id <- as.character(seq_len(n))
b <- rep(1:6,each=12); w <- rep(1:18,each=4); s <- rep(1:36,each=2)
a <- rep(letters[1:3], each=4, times=6)
r <- rnorm(6,sd=3)[b]
x <- cbind(x1=as.numeric(factor(a))+r+rnorm(n,sd=.3))
y <- cbind(y1=2*as.numeric(factor(a))+r+rnorm(n,sd=.3))
p <- cca_prepare_design(x,y,id,id,metadata=data.frame(row_id=id,b=b,w=w,s=s,a=a),
                        roles=c(treatment="a",block="b"))
.cca_example_call("cca_decompose_strata-01", cca_decompose_strata(p,c("b","w","s")))$ledger
.cca_example_call("cca_decompose_strata-02", cca_decompose_strata(p,c("b","w")))$ledger
.cca_example_call("cca_decompose_strata-03", cca_decompose_strata(p,"b"))$ledger
if (.cca_example_include_dontrun) {
if (requireNamespace("lme4",quietly=TRUE)) {
  m <- .cca_example_call("cca_mixed_means-01", cca_mixed_means(p,random="b"))
  cca_fit_prepared(m,method="ridge",params=list(ncomp=1))
}
}

# Additional contrasting use cases (11A)
if (.cca_example_include_dontrun) {
 if(requireNamespace("lme4",quietly=TRUE)) {
  .cca_example_call("cca_mixed_means-02", cca_mixed_means(p,random="b",reml=FALSE))
  .cca_example_call("cca_mixed_means-03", cca_mixed_means(p,random=c("b","w"),allow_singular=TRUE))
 }
}
