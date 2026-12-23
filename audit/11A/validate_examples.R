# After installing the package and optional dependencies, run in a clean directory.
library(CCAflow)
root <- system.file("help",package="CCAflow")
exports <- getNamespaceExports("CCAflow")
ledger <- lapply(exports,function(n) {
 msg <- tryCatch({utils::example(n,package="CCAflow",ask=FALSE,run.dontrun=FALSE,run.donttest=TRUE,local=TRUE);NA_character_},error=function(e) conditionMessage(e))
 data.frame(function_name=n,status=if(is.na(msg)) "completed" else "failed",message=msg)
})
write.csv(do.call(rbind,ledger),"CCAflow-example-validation.csv",row.names=FALSE)
print(sessionInfo())
