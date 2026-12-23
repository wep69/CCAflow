# Usage: Rscript --vanilla run_examples.R SOURCE_ROOT NEW_OUTPUT_DIR [--topic=NAME|--case=ID] [--include-dontrun] [--timeout=SECONDS]
# A case selection runs its whole Rd topic in a fresh process to retain its shared setup.
args <- commandArgs(trailingOnly=TRUE)
if(length(args)<2L) stop("Supply source root and a NEW output directory.")
root <- normalizePath(args[1],winslash="/",mustWork=TRUE)
if(dir.exists(args[2])||file.exists(args[2])) stop("Output must not already exist.")
opts <- if(length(args)>2L) args[-c(1,2)] else character()
if(any(!grepl("^--(topic=.+|case=.+|include-dontrun|timeout=[0-9]+)$",opts))) stop("Unknown option.")
getopt <- function(name,default="") {
  a <- grep(paste0("^--",name,"="),opts,value=TRUE)
  if(length(a)>1L) stop("Duplicate option: ",name)
  if(length(a)) sub(paste0("^--",name,"="),"",a) else default
}
requested_topic <- getopt("topic"); requested_case <- getopt("case")
if(nzchar(requested_topic)&&nzchar(requested_case)) stop("Choose either topic or case.")
timeout <- as.integer(getopt("timeout","1800"))
if(is.na(timeout)||timeout<1L) stop("Invalid timeout.")
include <- "--include-dontrun" %in% opts
base <- file.path(root,"inst","examples","12B6C")
version <- read.dcf(file.path(root,"DESCRIPTION"),fields="Version")[1,1]
if(as.character(utils::packageVersion("CCAflow"))!=version) stop("Install this exact snapshot first.")
catalog <- utils::read.csv(file.path(base,"case_catalog.csv"),stringsAsFactors=FALSE,na.strings=NULL,check.names=FALSE)
if(nzchar(requested_case)) {
  if(!requested_case %in% catalog$case_id) stop("Unknown case ID.")
  requested_topic <- catalog$topic[match(requested_case,catalog$case_id)]
}
if(nzchar(requested_topic)&&!requested_topic %in% catalog$topic) stop("Unknown topic.")
if(nzchar(requested_topic)) catalog <- catalog[catalog$topic==requested_topic,,drop=FALSE]
dir.create(args[2],recursive=TRUE);out <- normalizePath(args[2],winslash="/",mustWork=TRUE)
exe <- file.path(R.home("bin"),if(.Platform$OS.type=="windows") "Rscript.exe" else "Rscript")
stopifnot(file.exists(exe))
all <- list(); overview <- list()
for(topic in unique(catalog$topic)) {
  folder <- file.path(out,topic);dir.create(folder)
  cmd <- c("--vanilla",shQuote(file.path(base,"worker.R")),shQuote(base),shQuote(topic),
           shQuote(folder),if(include) "yes" else "no",shQuote(version),shQuote(if(nzchar(requested_case)) requested_case else "ALL"))
  # Preserve the local library paths from the controlling session.
  old_libs <- Sys.getenv("R_LIBS",unset=NA_character_)
  Sys.setenv(R_LIBS=paste(.libPaths(),collapse=.Platform$path.sep))
  code <- tryCatch(system2(exe,cmd,stdout=file.path(folder,"stdout.log"),
                          stderr=file.path(folder,"stderr.log"),timeout=timeout),error=function(e) 255L)
  if(is.na(old_libs)) Sys.unsetenv("R_LIBS") else Sys.setenv(R_LIBS=old_libs)
  d <- catalog[catalog$topic==topic,c("case_id","function","purpose","topic","profile","expected")]
  p <- file.path(folder,"calls.csv")
  z <- if(file.exists(p)) tryCatch(utils::read.csv(p,stringsAsFactors=FALSE,na.strings=NULL,check.names=FALSE),error=function(e) NULL) else NULL
  d$status <- "NOT_REACHED";d$warnings <- "";d$error <- "";d$returned_class <- "";d$seconds <- NA_real_
  if(!is.null(z) && nrow(z)) {
    if(anyDuplicated(z$case_id)) stop("Duplicate execution record: ",topic)
    m <- match(d$case_id,z$case_id);hit <- which(!is.na(m))
    for(k in c("status","warnings","error","returned_class","seconds")) d[hit,k] <- z[m[hit],k]
  }
  untouched <- d$status=="NOT_REACHED"
  d$status[untouched & d$profile=="OPT_IN_DONTRUN" & !include] <- "OPT_IN_NOT_REQUESTED"
  untouched <- d$status=="NOT_REACHED"
  d$status[untouched] <- if(code!=0L) "NOT_REACHED_TOPIC_FAILED_OR_TIMEOUT" else "NOT_REACHED_GUARD_OR_CONTROL_FLOW"
  d$requested <- if(nzchar(requested_case)) d$case_id==requested_case else TRUE
  d$topic_exit <- code
  all[[topic]] <- d
  overview[[topic]] <- data.frame(topic=topic,exit_code=code,selected_cases=nrow(d),
    observed=sum(!grepl("^(NOT_REACHED|OPT_IN_NOT_REQUESTED)",d$status)))
  # Persist after every topic, not just after the entire run.
  utils::write.csv(do.call(rbind,all),file.path(out,"case_execution_ledger.csv"),row.names=FALSE)
  utils::write.csv(do.call(rbind,overview),file.path(out,"topic_execution_ledger.csv"),row.names=FALSE)
}
writeLines(capture.output(sessionInfo()),file.path(out,"controller_sessionInfo.txt"))
ledger <- do.call(rbind,all);print(table(ledger$status,useNA="ifany"))
cat("Returned calls and expected errors are execution evidence only; scientific interpretation and warnings require review.\n")
if(any(ledger$topic_exit!=0L)||any(ledger$status%in%c("ERROR","EXPECTED_ERROR_MISSING","ASSERTION_FAILED"))) quit(save="no",status=1L)
