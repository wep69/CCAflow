# Mesh vertices are in the actual coordinate system; triangles use R indices.
cca_uncertainty_geometry <- function(region, resolution=36L) {
  n<-.cca_resample_integer(resolution,"resolution",12L,180L)
  if(!is.list(region)||!isTRUE(region$available)) .cca_stop("An available cca_ellipsoid region is required.")
  A<-region$axes; mu<-region$center; d<-length(mu)
  if(!d%in%c(2L,3L)||!is.matrix(A)||!identical(dim(A),c(d,d))||any(!is.finite(c(A,mu)))||qr(A)$rank!=d) .cca_stop("Invalid region geometry.")
  theta<-2*pi*(0:(n-1L))/n
  if(d==2L) return(list(vertices=sweep(cbind(cos(c(theta,2*pi)),sin(c(theta,2*pi)))%*%t(A),2,mu,"+"),triangles=NULL,dimension=d))
  m<-as.integer(ceiling(n/2)); phi<-pi*seq_len(m-1L)/m
  unit<-rbind(c(0,0,1),do.call(rbind,lapply(phi,function(p)cbind(sin(p)*cos(theta),sin(p)*sin(theta),rep(cos(p),n)))),c(0,0,-1))
  idx<-function(r,j) 1L+(r-1L)*n+((j-1L)%%n)+1L
  faces<-matrix(0L,2L*n*(m-1L),3L);h<-0L
  for(j in seq_len(n)) {
    h<-h+1L;faces[h,]<-c(1L,idx(1L,j),idx(1L,j+1L))
    if(m>2L) for(r in seq_len(m-2L)) {h<-h+1L;faces[h,]<-c(idx(r,j),idx(r+1L,j),idx(r+1L,j+1L));h<-h+1L;faces[h,]<-c(idx(r,j),idx(r+1L,j+1L),idx(r,j+1L))}
    h<-h+1L;faces[h,]<-c(nrow(unit),idx(m-1L,j+1L),idx(m-1L,j))
  }
  list(vertices=sweep(unit%*%t(A),2,mu,"+"),triangles=faces,dimension=d)
}
# Render the empirical region already computed by the inference module.
cca_uncertainty_plot <- function(object,target_index=1L,estimate=NULL,labels=NULL,
                                 show_draws=TRUE,resolution=36L,conf=.95,min_valid=20L,min_fraction=.9) {
  if(!is.logical(show_draws)||length(show_draws)!=1L||is.na(show_draws)) .cca_stop("show_draws must be TRUE/FALSE.")
  if(is.matrix(object)) {z<-object;reg<-cca_ellipsoid(z,conf,min_valid,min_fraction)}
  else if(is.list(object)&&is.array(object$draws)&&length(dim(object$draws))==3L) {
    j<-.cca_resample_integer(target_index,"target_index",1L,dim(object$draws)[2]);z<-matrix(object$draws[,j,],nrow=dim(object$draws)[1]);reg<-object$regions[[j]]
    if(is.null(estimate))estimate<-object$estimate[j,];if(is.null(labels))labels<-paste0(toupper(object$block)," CV",object$components," / score SD")
  } else if(is.list(object)&&is.matrix(object$draws)&&!is.null(object$region)) {
    z<-object$draws;reg<-object$region;if(is.null(estimate))estimate<-object$table$estimate
    if(is.null(labels))labels<-paste0(object$table$metric," CV",object$table$component)
  } else .cca_stop("Supply a draws matrix, score uncertainty, or loading uncertainty result.")
  d<-ncol(z);if(!d%in%c(2L,3L)||!is.numeric(z)||!is.list(reg)||length(reg$center)!=d) .cca_stop("Two or three uncertainty coordinates required.")
  if(!is.null(estimate)&&(!is.numeric(estimate)||length(estimate)!=d||any(!is.finite(estimate)))) .cca_stop("Invalid reference estimate.")
  if(is.null(labels))labels<-if(!is.null(colnames(z)))colnames(z) else paste("Coordinate",seq_len(d))
  if(!is.character(labels)||length(labels)!=d||anyNA(labels)) .cca_stop("Invalid labels.")
  good<-apply(is.finite(z),1,all);a<-as.data.frame(z[good,,drop=FALSE]);names(a)<-c("x","y","z")[seq_len(d)]
  if(!nrow(a)&&is.null(estimate)) .cca_stop("No complete draws or finite reference estimate to display.")
  if(!show_draws&&!isTRUE(reg$available)&&is.null(estimate)) .cca_stop("No visible geometry; enable complete draws or supply an estimate.")
  subtitle<-paste0("Empirical bootstrap region, not prediction or calibrated coverage; ",sum(good),"/",nrow(z)," complete draws; ",if(isTRUE(reg$available))paste0(100*reg$level,"% empirical region") else paste("region unavailable:",reg$reason))
  geom<-if(isTRUE(reg$available))cca_uncertainty_geometry(reg,resolution) else NULL
  if(d==2L) {
    .cca_require("ggplot2","cca_uncertainty_plot");p<-ggplot2::ggplot()+ggplot2::coord_equal()+ggplot2::theme_minimal()+ggplot2::labs(x=labels[1],y=labels[2],subtitle=subtitle)
    if(show_draws&&nrow(a))p<-p+ggplot2::geom_point(data=a,ggplot2::aes(x=x,y=y),alpha=.35,colour="#4477AA")
    if(!is.null(geom))p<-p+ggplot2::geom_polygon(data=data.frame(x=geom$vertices[,1],y=geom$vertices[,2]),ggplot2::aes(x=x,y=y),fill="#4477AA",alpha=.10,colour="#4477AA")
    if(!is.null(estimate))p<-p+ggplot2::geom_point(data=data.frame(x=estimate[1],y=estimate[2]),ggplot2::aes(x=x,y=y),shape=4,size=3,colour="#AA3377")
    return(p)
  }
  .cca_require("plotly","cca_uncertainty_plot");p<-plotly::plot_ly()
  if(show_draws&&nrow(a))p<-plotly::add_trace(p,data=a,x=a$x,y=a$y,z=a$z,type="scatter3d",mode="markers",name="Complete draws",marker=list(size=3,opacity=.4,color="#4477AA"),inherit=FALSE)
  if(!is.null(geom)){v<-geom$vertices;f<-geom$triangles-1L;p<-plotly::add_trace(p,x=v[,1],y=v[,2],z=v[,3],i=f[,1],j=f[,2],k=f[,3],type="mesh3d",opacity=.20,color=I("#4477AA"),name="Empirical region",inherit=FALSE)}
  if(!is.null(estimate))p<-plotly::add_trace(p,x=estimate[1],y=estimate[2],z=estimate[3],type="scatter3d",mode="markers",marker=list(size=6,color="#AA3377"),name="Reference estimate",inherit=FALSE)
  plotly::layout(p,scene=.cca_scene(labels),title=subtitle)
}
