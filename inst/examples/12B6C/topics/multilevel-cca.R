# Generated from man/multilevel-cca.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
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
d <- .cca_example_call("cca_decompose_effects-01", cca_decompose_effects(p,list(A="a",B="b",AB=c("a","b"))))
d$ledger
m <- .cca_example_call("cca_multilevel-01", cca_multilevel(p)); m$ledger
.cca_example_call("cca_fit_effect-01", cca_fit_effect(m,"within",method="ridge",params=list(ncomp=1)))
.cca_example_call("cca_fit_effect-02", cca_fit_effect(m,"between",params=list(ncomp=1)))
.cca_example_call("cca_fit_effect-03", cca_fit_effect(d,"residual",params=list(ncomp=1)))

# Additional contrasting use cases (11A)
.cca_example_call("cca_decompose_effects-02", cca_decompose_effects(p,list(B="b",A="a",AB=c("a","b"))))$ledger
.cca_example_call("cca_decompose_effects-03", cca_decompose_effects(p,list(A="a")))$ledger
.cca_example_call("cca_multilevel-02", cca_multilevel(p,unit="a"))$ledger
.cca_example_call("cca_multilevel-03", cca_multilevel(p,unit="b"))$ledger
