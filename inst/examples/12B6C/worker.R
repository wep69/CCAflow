# Run one manual topic in a clean R session. Never install packages implicitly.
args <- commandArgs(trailingOnly=TRUE)
stopifnot(length(args)==6L)
base <- normalizePath(args[1],winslash="/",mustWork=TRUE)
topic <- args[2]; out <- normalizePath(args[3],winslash="/",mustWork=TRUE)
.cca_example_include_dontrun <- identical(args[4],"yes")
expected_version <- args[5]; requested <- args[6]
library(CCAflow)
if (as.character(utils::packageVersion("CCAflow")) != expected_version)
  stop("Installed CCAflow does not match the source snapshot.")
cat <- utils::read.csv(file.path(base,"case_catalog.csv"),stringsAsFactors=FALSE,
                       na.strings=NULL,check.names=FALSE)
cat <- cat[cat$topic==topic,,drop=FALSE]
log <- file.path(out,"calls.csv")
ledger <- data.frame(case_id=character(),status=character(),warnings=character(),
                     error=character(),returned_class=character(),seconds=numeric())
utils::write.csv(ledger,log,row.names=FALSE)
append_record <- function(row) {
  utils::write.table(row,log,sep=",",row.names=FALSE,col.names=FALSE,
                     append=TRUE,quote=TRUE,qmethod="double",fileEncoding="UTF-8")
}
.cca_example_call <- function(id, expr) {
  ix <- match(id,cat$case_id)
  if (is.na(ix)) stop("Unknown case ID: ",id)
  w <- character(); error <- ""; start <- proc.time()[["elapsed"]]
  val <- tryCatch(withCallingHandlers(withVisible(force(expr)),
    warning=function(z) { w <<- c(w,conditionMessage(z)); invokeRestart("muffleWarning") }),
    error=function(z) { error <<- conditionMessage(z); z })
  expected <- cat$expected[ix]
  if (inherits(val,"error")) {
    ok <- expected=="EXPECTED_ERROR" && grepl(cat$expected_error_pattern[ix],error,fixed=TRUE)
    status <- if(ok) "EXPECTED_ERROR_OBSERVED" else "ERROR"
    cls <- ""
  } else {
    status <- if(expected=="EXPECTED_ERROR") "EXPECTED_ERROR_MISSING" else if(length(w)) "RETURNED_WITH_WARNING" else "RETURNED"
    cls <- paste(class(val$value),collapse=";")
    if (expected=="RETURN_SINGULAR_REGION") {
      if (!identical(val$value$available,FALSE) || !grepl("Singular",val$value$reason,fixed=TRUE)) status <- "ASSERTION_FAILED"
      else status <- "EXPECTED_SUPPRESSION_OBSERVED"
    }
    if (expected=="RETURN_SUPPRESSION_ASSERTION_IN_TOPIC") {
      q <- val$value$correlation_ci$interval_available
      if (is.null(q) || !length(q) || anyNA(q) || any(q)) status <- "ASSERTION_FAILED"
      else status <- "EXPECTED_SUPPRESSION_OBSERVED"
    }
  }
  append_record(data.frame(case_id=id,status=status,warnings=paste(w,collapse=" | "),
    error=error,returned_class=cls,seconds=proc.time()[["elapsed"]]-start))
  if(inherits(val,"error")) stop(val) # Preserve the original surrounding try() semantics.
  if(status %in% c("ASSERTION_FAILED","EXPECTED_ERROR_MISSING")) stop("Example contract failed: ",id)
  if(isTRUE(val$visible)) val$value else invisible(val$value)
}
# Every topic runs in its own working directory so relative outputs cannot overwrite source files.
setwd(out)
writeLines(capture.output(sessionInfo()),"sessionInfo.txt")
writeLines(c(paste("Version:",expected_version),paste("Topic:",topic),paste("Requested case:",requested),
             paste("Include dontrun:",.cca_example_include_dontrun)),"configuration.txt")
err <- tryCatch({sys.source(file.path(base,"topics",paste0(topic,".R")),envir=new.env(parent=globalenv()));NULL},
                error=function(e) conditionMessage(e))
writeLines(if(is.null(err)) "TOPIC_RETURNED" else paste("TOPIC_ERROR",err),"topic_status.txt")
# Return value alone is not a numerical correctness certificate. Any failed selected call blocks this topic.
z <- utils::read.csv(log,stringsAsFactors=FALSE,na.strings=NULL)
bad <- z$status %in% c("ERROR","ASSERTION_FAILED","EXPECTED_ERROR_MISSING")
quit(save="no",status=if(!is.null(err)||any(bad)) 1L else 0L,runLast=FALSE)
