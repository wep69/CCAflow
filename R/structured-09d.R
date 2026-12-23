# Explicit projection in the training representation; no generic raw-data refit.
.cca_structured_pair_ids <- function(x,y) {
  if (!is.null(x) && (anyNA(x)||anyDuplicated(x)||any(!nzchar(x)))) .cca_stop("Invalid X observation identifiers.")
  if (!is.null(y) && (anyNA(y)||anyDuplicated(y)||any(!nzchar(y)))) .cca_stop("Invalid Y observation identifiers.")
  if (!is.null(x)&&!is.null(y)&&!identical(as.character(x),as.character(y))) .cca_stop("Observation identifiers/order differ between blocks.")
}
.cca_curve_mats <- function(block) {
  if(is.matrix(block)||is.data.frame(block)) block<-list(curve=block)
  if(!is.list(block)||!length(block)) .cca_stop("Functional blocks must contain curve matrices.")
  if(is.null(names(block))) names(block)<-paste0("f",seq_along(block))
  if(anyNA(names(block))||any(!nzchar(names(block)))||anyDuplicated(names(block))) .cca_stop("Functional variable names must be unique and nonempty.")
  mats<-lapply(block,.cca_as_matrix,name="functional curve")
  if(length(unique(vapply(mats,nrow,integer(1))))!=1L||length(unique(vapply(mats,ncol,integer(1))))!=1L||any(!vapply(mats,function(m) all(is.finite(m)),logical(1)))) .cca_stop("Functional curves must share dimensions and be finite.")
  for(m in mats) .cca_structured_pair_ids(rownames(mats[[1]]),rownames(m))
  mats
}
.cca_curve_apply <- function(block,recipe,time=NULL) {
  mats<-.cca_curve_mats(block)
  if(!identical(names(mats),recipe$names)) .cca_stop("Functional variable names/order differ from training.")
  if(is.null(time)) time<-recipe$time
  if(!is.numeric(time)||!identical(as.numeric(time),as.numeric(recipe$time))||ncol(mats[[1]])!=length(time)) .cca_stop("Functional projection requires the original training grid.")
  out<-do.call(cbind,lapply(seq_along(mats),function(j) {
    a<-mats[[j]] %*% t(recipe$operator);colnames(a)<-paste0(names(mats)[j],"_b",seq_len(ncol(a)));a
  }))
  rownames(out)<-rownames(mats[[1]]);out
}
.cca_repeated_matrix <- function(data,id,time,x_vars,y_vars,levels=NULL) {
  if(!is.data.frame(data)) .cca_stop("data must be a data.frame.")
  if(any(!c(id,time,x_vars,y_vars)%in%names(data))) .cca_stop("Column(s) not found in data.")
  if(!length(x_vars)||!length(y_vars)||anyDuplicated(x_vars)||anyDuplicated(y_vars)||length(id)!=1L||length(time)!=1L||id==time) .cca_stop("Invalid repeated-measures columns.")
  if(anyNA(data[[id]])||anyNA(data[[time]])) .cca_stop("Missing subject or time identifier.")
  if(any(!vapply(data[c(x_vars,y_vars)],is.numeric,logical(1)))) .cca_stop("Repeated variables must be numeric.")
  uid<-unique(as.character(data[[id]])); tt<-as.character(data[[time]])
  ut<-if(is.null(levels)) as.character(sort(unique(data[[time]]))) else levels
  if(any(!tt%in%ut)) .cca_stop("Unexpected time level in new subjects.")
  make<-function(vars) {
    out<-matrix(NA_real_,length(uid),length(vars)*length(ut),dimnames=list(uid,as.vector(t(outer(vars,ut,function(v,t) paste0(v,"_t",t))))))
    k<-1L
    for(v in vars) for(t in ut) { for(i in seq_along(uid)) { z<-data[[v]][as.character(data[[id]])==uid[i]&tt==t];z<-z[is.finite(z)];if(length(z)) out[i,k]<-mean(z) };k<-k+1L }
    out
  }
  X<-make(x_vars);Y<-make(y_vars);keep<-stats::complete.cases(X,Y)
  list(X=X[keep,,drop=FALSE],Y=Y[keep,,drop=FALSE],ids=uid[keep],excluded=uid[!keep],time_levels=ut,
       duplicate_cells=sum(duplicated(data.frame(id=as.character(data[[id]]),time=tt))))
}
.cca_tensor_flatten <- function(A,nm,expected=NULL) {
  d<-dim(A)
  if(length(d)<2L||!is.numeric(A)||any(!is.finite(A))||any(d<1L)) .cca_stop("Expected a finite numeric array with subjects in its first mode.")
  if(!is.null(expected)&&!identical(as.integer(d[-1]),as.integer(expected))) .cca_stop("Tensor feature dimensions differ from training.")
  matrix(A,nrow=d[1],dimnames=list(dimnames(A)[[1]],paste0(tolower(nm),"_",seq_len(prod(d[-1])))))
}
#' Project raw structured observations using an existing training recipe
#' @export
cca_project_structured <- function(object,X=NULL,Y=NULL,data=NULL,time_x=NULL,time_y=NULL) {
  if(!inherits(object,"cca_fit")||!object$method%in%c("functional","dynamic","repeated","multiway")) .cca_stop("Expected a structured CCA fit.")
  if(!object$base_method%in%c("classic","ridge","shrinkage")) .cca_stop("Explicit raw projection currently supports classic, ridge and shrinkage base estimators.")
  if(object$method=="functional") {
    if(is.null(object$functional_x$operator)||is.null(object$functional_y$operator)) .cca_stop("Refit legacy functional objects to obtain a training recipe.")
    X<-.cca_curve_apply(X,object$functional_x,time_x);Y<-.cca_curve_apply(Y,object$functional_y,time_y)
  } else if(object$method=="dynamic") {
    X<-.cca_as_matrix(X,"X");Y<-.cca_as_matrix(Y,"Y");.cca_structured_pair_ids(rownames(X),rownames(Y))
    if(nrow(X)!=nrow(Y)||nrow(X)<=abs(object$dynamic$lag)) .cca_stop("Incompatible new time series lengths.")
    lag<-object$dynamic$lag;n<-nrow(X);ix<-seq_len(n-abs(lag))+max(-lag,0L);iy<-seq_len(n-abs(lag))+max(lag,0L)
    X<-X[ix,,drop=FALSE];Y<-Y[iy,,drop=FALSE]
  } else if(object$method=="repeated") {
    r<-object$repeated;z<-.cca_repeated_matrix(data,r$id,r$time,r$x_vars,r$y_vars,r$time_levels)
    if(length(z$excluded)) .cca_stop("New repeated-measures subjects must be complete on the training grid.")
    X<-z$X;Y<-z$Y
  } else {
    X<-.cca_tensor_flatten(X,"X",object$multiway$dim_x[-1]);Y<-.cca_tensor_flatten(Y,"Y",object$multiway$dim_y[-1])
  }
  if(object$method!="dynamic") .cca_structured_pair_ids(rownames(X),rownames(Y))
  if(!identical(colnames(X),colnames(object$X))||!identical(colnames(Y),colnames(object$Y))||any(!is.finite(X))||any(!is.finite(Y))) .cca_stop("Projection feature names/order or values differ from training contract.")
  ans<-predict.cca_fit(object,X,Y)
  if(object$method=="dynamic") {ans$x_index<-ix;ans$y_index<-iy}
  if(object$method=="repeated") ans$ids<-z$ids
  ans
}
