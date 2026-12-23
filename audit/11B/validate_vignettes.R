# Run after installing CCAflow and rmarkdown/knitr.
args <- commandArgs(trailingOnly=TRUE)
if(length(args)!=1L) stop("Supply extracted CCAflow directory")
pkg <- normalizePath(args[1],mustWork=TRUE)
files <- list.files(file.path(pkg,"vignettes"),pattern="^[0-9][0-9]-.*\\.Rmd$",full.names=TRUE)
stopifnot(length(files)==40L)
# Render source-only vignettes first; run code separately in isolated environments.
ledger <- lapply(files,function(f) {
 msg <- tryCatch({rmarkdown::render(f,quiet=TRUE,envir=new.env(parent=globalenv()));NA_character_},error=function(e) conditionMessage(e))
 data.frame(file=basename(f),status=if(is.na(msg)) "rendered" else "failed",message=msg)
})
write.csv(do.call(rbind,ledger),"CCAflow-vignette-render-ledger.csv",row.names=FALSE)
print(sessionInfo())
