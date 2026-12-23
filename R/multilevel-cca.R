# Paired, row-weighted orthogonal decomposition. No design-based inference.
.cca_effect_ids <- function(metadata, columns) {
  if (!is.character(columns) || !length(columns) || anyNA(columns) || anyDuplicated(columns) || any(!columns %in% names(metadata)))
    .cca_stop("Specify distinct metadata columns.")
  v <- lapply(metadata[columns], function(z) {
    if (!(is.factor(z)||is.character(z)||is.logical(z)||is.numeric(z)) || !is.null(dim(z)) || anyNA(z) || any(!nzchar(trimws(as.character(z)))) || (is.numeric(z)&&any(!is.finite(z)))) .cca_stop("Invalid grouping metadata.")
    match(as.character(z),unique(as.character(z)))
  })
  # Integer coding before concatenation prevents collisions from labels.
  do.call(paste,c(v,sep=":"))
}
.cca_effect_indicator <- function(id) {
  lev <- unique(id); outer(id,lev,`==`)*1
}
.cca_effect_basis <- function(a,tol,reference=max(1,sqrt(sum(a^2)))) {
  d <- svd(a,nu=min(dim(a)),nv=0L)
  keep <- d$d > tol*reference
  d$u[,keep,drop=FALSE]
}
#' Decompose paired experimental blocks into sequential orthogonal effects
#' @export
cca_decompose_effects <- function(prepared, terms, tol=1e-10) {
  .cca_exp_prepared(prepared); .cca_scalar_number(tol,"tol",.Machine$double.eps,1-.Machine$double.eps)
  if (!is.list(terms)||!length(terms)||is.null(names(terms))||anyNA(names(terms))||any(!nzchar(names(terms)))||anyDuplicated(names(terms))||any(names(terms)%in%c("residual","total"))) .cca_stop("Supply a named list of categorical effect columns, excluding residual and total.")
  X<-sweep(prepared$X,2,colMeans(prepared$X),"-"); Y<-sweep(prepared$Y,2,colMeans(prepared$Y),"-")
  n<-nrow(X); Q<-matrix(1/sqrt(n),n,1); effects<-list(); rank<-integer()
  for (nm in names(terms)) {
    a<-.cca_effect_indicator(.cca_effect_ids(prepared$metadata,terms[[nm]]))
    z<-a-Q%*%crossprod(Q,a)
    # Reorthogonalize against accumulated basis before rank detection.
    z<-z-Q%*%crossprod(Q,z); b<-.cca_effect_basis(z,tol,max(1,sqrt(sum(a^2))))
    effects[[nm]]<-list(X=b%*%crossprod(b,X),Y=b%*%crossprod(b,Y)); rank[nm]<-ncol(b);Q<-cbind(Q,b)
  }
  effects$residual<-list(X=X-Q%*%crossprod(Q,X),Y=Y-Q%*%crossprod(Q,Y));rank["residual"]<-n-ncol(Q)
  for (nm in names(effects)) {colnames(effects[[nm]]$X)<-colnames(X);colnames(effects[[nm]]$Y)<-colnames(Y)}
  ledger<-data.frame(effect=names(effects),df=unname(rank),ss_x=vapply(effects,function(z)sum(z$X^2),numeric(1)),ss_y=vapply(effects,function(z)sum(z$Y^2),numeric(1)),stringsAsFactors=FALSE)
  structure(list(effects=effects,ledger=ledger,total=list(X=X,Y=Y),terms=terms,ids=prepared$ids,metadata=prepared$metadata,roles=prepared$roles,row_map=prepared$row_map,scale=prepared$recipe$scale,tolerance=tol,scope="sequential_type_I_row_weighted_descriptive"),class="cca_effect_decomposition")
}
#' Separate between-unit and within-unit association
#' @export
cca_multilevel <- function(prepared, unit=NULL, tol=1e-10) {
  .cca_exp_prepared(prepared)
  if (is.null(unit)) unit<-unname(prepared$roles["unit"])
  if (length(unit)!=1L) .cca_stop("Declare one globally unique unit column.")
  out<-cca_decompose_effects(prepared,list(between=unit),tol)
  names(out$effects)[2]<-"within";out$ledger$effect[2]<-"within"
  out$scope<-"between_within_row_weighted_descriptive";out
}
#' Fit a CCA to a named experimental effect without IID inference
#' @export
cca_fit_effect <- function(decomposition, effect, method="classic", params=list()) {
  if (!inherits(decomposition,"cca_effect_decomposition") || !is.character(effect)||length(effect)!=1L||is.na(effect)||!effect%in%names(decomposition$effects)) .cca_stop("Select a valid named decomposition effect.")
  d<-decomposition; z<-d$effects[[effect]]; df<-d$ledger$df[match(effect,d$ledger$effect)]
  if (!is.finite(df)||df<1L) .cca_stop("Effect has zero estimable degrees of freedom.")
  # Do not silently remove zero-variation variables or invent dimensions.
  if (any(apply(z$X,2,stats::sd)<=d$tolerance*pmax(1,apply(d$total$X,2,stats::sd))) || any(apply(z$Y,2,stats::sd)<=d$tolerance*pmax(1,apply(d$total$Y,2,stats::sd)))) .cca_stop("Effect contains zero/negligible variation; select variables explicitly before decomposition.")
  p<-cca_prepare_design(z$X,z$Y,d$ids,d$ids,metadata=d$metadata,roles=d$roles,center=TRUE,scale=d$scale)
  f<-cca_fit_prepared(p,method,params)
  if (sum(c(p$diagnostics$x$centered_rank,p$diagnostics$y$centered_rank))>df) .cca_warn("Effect ranks exceed its available dimension in total; associations may be structurally inflated.")
  f<-.cca_mark_experimental(f,paste0("effect:",effect),list(kind="effect",df=df,scope=d$scope,terms=d$terms,source_row_map=d$row_map,ledger=d$ledger))
  class(f)<-c("cca_effect_fit",class(f));f
}

# Effects depend on the full experimental design; raw-row projection is not defined.
predict.cca_effect_fit <- function(object, ...) {
  .cca_stop("Effect-specific external projection is not implemented; raw rows are not effect matrices.")
}
