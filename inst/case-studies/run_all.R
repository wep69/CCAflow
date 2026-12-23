# Run each case independently and retain failures.
root <- system.file("case-studies", package="CCAflow")
files <- list.files(root, pattern="^[0-9].*\\.R$",full.names=TRUE)
ledger <- lapply(files,function(f) {
  msg <- tryCatch({source(f,local=new.env(parent=globalenv()));NA_character_},error=function(e) conditionMessage(e))
  data.frame(case=basename(f),status=if(is.na(msg)) "ok" else "failed",message=msg)
})
print(do.call(rbind,ledger))
