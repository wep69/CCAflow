# 3D rendering uses true selected coordinates and equal physical unit scales.
.cca_plotly_points <- function(p,Z,ids,groups,open=FALSE,palette=NULL) {
  if(is.null(palette))palette<-stats::setNames(grDevices::hcl.colors(length(unique(groups)),"Dark 3"),unique(groups))
  for(g in unique(groups)){i<-which(groups==g);d<-data.frame(x=Z[i,1],y=Z[i,2],z=Z[i,3],id=ids[i]);p<-plotly::add_trace(p,data=d,x=d$x,y=d$y,z=d$z,text=d$id,hoverinfo="text+x+y+z",type="scatter3d",mode="markers",name=paste0(g,if(open)" (supplementary)" else ""),marker=list(size=if(open)3 else 5,opacity=if(open).4 else .85,color=unname(palette[g])),inherit=FALSE)};p
}
.cca_scene <- function(labels) list(xaxis=list(title=labels[1]),yaxis=list(title=labels[2]),zaxis=list(title=labels[3]),aspectmode="data")
#' Interactive 3D scores in one canonical block
#' @export
cca_scores_3d <- function(object,block=c("x","y"),axes=c(1L,2L,3L),groups=NULL,standardize=FALSE) {
  block<-match.arg(block);.cca_require("plotly","cca_scores_3d");s<-.cca_display_scores(object,block,axes,3L,standardize)
  p<-.cca_plotly_points(plotly::plot_ly(),s$Z,s$ids,.cca_display_groups(s$ids,groups))
  plotly::layout(p,scene=.cca_scene(colnames(s$Z)),title=paste("Fitted scores:",s$space,if(standardize)"(standardized)" else ""))
}
#' Interactive 3D association vectors in one score block
#' @export
cca_vectors_3d <- function(object,score_block=c("x","y"),axes=c(1L,2L,3L),variables=NULL) {
  score_block<-match.arg(score_block);.cca_require("plotly","cca_vectors_3d");d<-.cca_display_vectors(object,score_block,axes,3L,variables)
  p<-plotly::plot_ly();for(i in seq_len(nrow(d))) {z<-data.frame(x=c(0,d$v1[i]),y=c(0,d$v2[i]),z=c(0,d$v3[i]),label=c("Origin",d$label[i]));p<-plotly::add_trace(p,data=z,x=z$x,y=z$y,z=z$z,text=z$label,hoverinfo="text+x+y+z",type="scatter3d",mode="lines+markers",name=d$label[i],marker=list(size=3),inherit=FALSE)}
  plotly::layout(p,scene=.cca_scene(paste0(toupper(score_block)," CV",axes," correlation")),title=paste(unique(d$association_space),"structural and cross associations; no unit-sphere constraint assumed",sep="; "))
}
#' Interactive 3D clustering, including supplementary experimental rows
#' @export
cca_cluster_3d <- function(object,axes=c(1L,2L,3L),show_replicates=TRUE) {
  .cca_require("plotly","cca_cluster_3d");if(!inherits(object,"cca_cluster_result")) .cca_stop("Expected a cluster result.")
  Z<-object$coordinates;j<-.cca_display_axes(axes,ncol(Z),3L);m<-object$membership
  if(nrow(Z)!=nrow(m)||any(!is.finite(Z))||anyNA(m$id)||anyDuplicated(m$id)||anyNA(m$cluster)) .cca_stop("Invalid fitted coordinates or labels.")
  lab<-function(x)ifelse(x==0,"Noise",paste("Cluster",x));g<-unique(lab(m$cluster));palette<-stats::setNames(grDevices::hcl.colors(length(g),"Dark 3"),g);if("Noise"%in%g)palette["Noise"]<-"#999999";p<-.cca_plotly_points(plotly::plot_ly(),Z[,j,drop=FALSE],m$id,lab(m$cluster),palette=palette)
  if(isTRUE(show_replicates)&&!is.null(object$replicates)){r<-object$replicates;if(!identical(colnames(r$coordinates),colnames(Z))||nrow(r$coordinates)!=nrow(r$membership)||any(!is.finite(r$coordinates))||anyNA(r$membership$cluster)||!all(lab(r$membership$cluster)%in%g)) .cca_stop("Invalid supplementary coordinates.");p<-.cca_plotly_points(p,r$coordinates[,j,drop=FALSE],r$membership$id,lab(r$membership$cluster),TRUE,palette)}
  plotly::layout(p,scene=.cca_scene(colnames(Z)[j]),title="Fitted-score clusters; supplementary rows inherit treatment labels")
}
