# Run against installed exact snapshot in an isolated R library, not source().
# Optional smoke probes may compile Stan or initialize an explicitly configured Python.
a <- commandArgs(trailingOnly=TRUE)
if (length(a)<2L) stop("Usage: Rscript probe_environment.R PROFILE OUTPUT_DIR [--expected-version=VERSION] [--stan-compile] [--zoo-smoke]")
profile <- a[1]; dest <- a[2]
if (!dir.exists(dest)) dir.create(dest,recursive=TRUE)
flags <- a[-c(1L,2L)]
if (any(!grepl("^--expected-version=",flags) & !flags %in% c("--stan-compile","--zoo-smoke"))) stop("Unknown probe option")
version_flags <- grep("^--expected-version=",flags,value=TRUE)
if (length(version_flags)>1L) stop("Supply only one expected version")
script_arg <- grep("^--file=",commandArgs(FALSE),value=TRUE)
if (length(script_arg)!=1L) stop("Run this script with Rscript")
script <- normalizePath(sub("^--file=","",script_arg),mustWork=TRUE)
source(file.path(dirname(script),"probe_version.R"),local=TRUE)
expected <- .cca_probe_expected_version(script,if(length(version_flags))sub("^--expected-version=","",version_flags) else NULL)
if (!requireNamespace("CCAflow",quietly=TRUE)) stop("Install CCAflow first")
installed <- as.character(utils::packageVersion("CCAflow"))
.cca_probe_check_version(installed,expected)
utils::write.csv(data.frame(expected=expected,installed=installed,library=find.package("CCAflow")),
                 file.path(dest,"snapshot_identity.csv"),row.names=FALSE)
v <- CCAflow::cca_version_info()
if (!profile %in% c(unique(v$profile),"all")) stop("Unknown profile")
utils::write.csv(v,file.path(dest,"version_inventory.csv"),row.names=FALSE,na="")
writeLines(capture.output(str(attr(v,"environment"))),file.path(dest,"environment.txt"))
writeLines(capture.output(sessionInfo()),file.path(dest,"session_before.txt"))
ledger <- list()
probe <- function(id,expr) {
  warnings <- character(); t <- proc.time()[[3]]
  x <- tryCatch(withCallingHandlers(force(expr),warning=function(w) {
    warnings <<- c(warnings,conditionMessage(w)); invokeRestart("muffleWarning")
  }),error=function(e)e)
  state <- if(inherits(x,"error")) "FAIL" else if(length(warnings)) "WARNING_REVIEW" else "PASS"
  ledger[[length(ledger)+1L]] <<- data.frame(probe=id,status=state,
    seconds=proc.time()[[3]]-t,message=if(inherits(x,"error"))conditionMessage(x) else "",
    warnings=paste(warnings,collapse=" | "),stringsAsFactors=FALSE)
  invisible(x)
}
probe("core::CCAflow",{
  set.seed(1204); X <- matrix(rnorm(120),40,3); Y <- X+matrix(rnorm(120),40,3)
  f <- CCAflow::cca_classic(X,Y,ncomp=2)
  stopifnot(length(f$correlations)==2L,all(is.finite(f$correlations)))
})
sel <- v$package[v$declaration %in% c("Imports","Suggests") & (v$profile==profile | profile=="all" | v$profile=="core")]
for (p in sel) probe(paste0("namespace::",p),{if(!requireNamespace(p,quietly=TRUE))stop("Package not loadable: ",p)})
if ("--stan-compile" %in% a) probe("stan::compile_pcca",{
  if (!requireNamespace("rstan",quietly=TRUE)) stop("Install rstan")
  f <- system.file("stan","pcca.stan",package="CCAflow")
  stopifnot(nzchar(f)); m <- rstan::stan_model(file=f,auto_write=FALSE); stopifnot(inherits(m,"stanmodel"))
})
if ("--zoo-smoke" %in% a) probe("python::CCA-Zoo_fit_predict",{
  p <- Sys.getenv("RETICULATE_PYTHON",unset="")
  if (!nzchar(p)||!file.exists(p)||dir.exists(p))stop("Set RETICULATE_PYTHON to an existing executable")
  set.seed(1204); X <- matrix(rnorm(120),40,3); Y <- X+matrix(rnorm(120),40,3)
  f <- CCAflow::cca_zoo(X,Y,ncomp=1,python=p)
  z <- predict(f,newdata_x=X[1:5,,drop=FALSE],newdata_y=Y[1:5,,drop=FALSE])
  stopifnot(all(dim(z$x)==c(5,1)),all(dim(z$y)==c(5,1)),all(is.finite(z$x)),all(is.finite(z$y)))
  writeLines(capture.output(reticulate::py_config()),file.path(dest,"python_config.txt"))
  writeLines(c(f$engine_version,f$python_executable),file.path(dest,"zoo_engine.txt"))
})
if (!"--stan-compile" %in% a) ledger[[length(ledger)+1L]] <- data.frame(probe="stan::compile_pcca",status="NOT_REQUESTED",seconds=NA_real_,message="",warnings="")
if (!"--zoo-smoke" %in% a) ledger[[length(ledger)+1L]] <- data.frame(probe="python::CCA-Zoo_fit_predict",status="NOT_REQUESTED",seconds=NA_real_,message="",warnings="")
r <- do.call(rbind,ledger)
utils::write.csv(r,file.path(dest,"probe_ledger.csv"),row.names=FALSE,na="")
writeLines(capture.output(sessionInfo()),file.path(dest,"session_after.txt"))
# Actual installed transitive versions; not a resolver lockfile.
ip <- as.data.frame(utils::installed.packages()[,c("Package","Version","LibPath","Built"),drop=FALSE],stringsAsFactors=FALSE)
utils::write.csv(ip,file.path(dest,"installed_R_packages.csv"),row.names=FALSE)
print(r); if(any(r$status %in% c("FAIL","WARNING_REVIEW"))) quit(status=1L)
