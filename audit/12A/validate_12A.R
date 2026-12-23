# Run only on a local R installation, after installing the audited source.
args <- commandArgs(trailingOnly=TRUE)
if(length(args)!=1L) stop("Supply the extracted CCAflow directory")
root <- normalizePath(args[1],mustWork=TRUE)
stopifnot(requireNamespace("CCAflow",quietly=TRUE))
stopifnot(as.character(utils::packageVersion("CCAflow"))=="0.9.3.9006")
api <- read.csv(file.path(root,"audit","12A","api_audit.csv"),stringsAsFactors=FALSE)
ns <- asNamespace("CCAflow")
actual <- getNamespaceExports("CCAflow")
stopifnot(setequal(api$symbol,actual))
log <- lapply(list.files(file.path(root,"R"),full.names=TRUE,pattern="[.]R$"),function(f) {
  msg <- tryCatch({parse(f);""},error=function(e)conditionMessage(e))
  data.frame(file=basename(f),status=if(nzchar(msg))"FAIL" else "PASS",message=msg)
})
parse_log <- do.call(rbind,log)
write.csv(parse_log,"CCAflow_12A_parse.csv",row.names=FALSE)
api$runtime_formals <- vapply(api$symbol,function(n)paste(names(formals(get(n,envir=ns))),collapse=";"),character(1))
api$match_runtime <- api$formal_arguments==api$runtime_formals
write.csv(api,"CCAflow_12A_api_runtime.csv",row.names=FALSE)
writeLines(capture.output(sessionInfo()),"CCAflow_12A_session.txt")
stopifnot(all(parse_log$status=="PASS"),all(api$match_runtime))
# This is not a replacement for R CMD check, testthat or the engine matrix.
