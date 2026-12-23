# Explicit opt-in dependency installation; run from an extracted CCAflow source.
a <- commandArgs(trailingOnly=TRUE)
if (length(a)<2L) stop("Usage: Rscript install_profile.R SOURCE PROFILE [--install]")
root <- normalizePath(a[1],mustWork=TRUE); profile <- a[2]
d <- utils::read.csv(file.path(root,"inst/extdata/environment/r_dependencies.csv"),stringsAsFactors=FALSE)
if (!profile %in% c(unique(d$profile),"all")) stop("Unknown profile")
selected <- d$package[d$declaration=="Suggests" & (d$profile==profile | profile=="all")]
cat("Profile:",profile,"\nSuggested packages:",paste(selected,collapse=", "),"\n")
if (!"--install" %in% a) { cat("Preview only. Add --install to install into the current R library.\n"); quit(status=0L) }
if (getRversion()<"4.2.0") stop("R >= 4.2.0 is required by DESCRIPTION")
if (length(selected)) utils::install.packages(selected,repos="https://cloud.r-project.org",dependencies=NA)
failed <- selected[!vapply(selected,function(p) tryCatch(requireNamespace(p,quietly=TRUE),error=function(e) FALSE),logical(1))]
if (length(failed)) stop("Unresolved packages: ",paste(failed,collapse=", "))
cat("Namespace loadability checked for selected packages; scientific tests remain necessary.\n")
