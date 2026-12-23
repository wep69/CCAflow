# Validated frame extraction from an existing projection path, not a new tour solver.
cca_tour_frames <- function(tour,groups=NULL,max_points=500000L,tol=1e-7) {
  if(!inherits(tour,"cca_tour")||!is.matrix(tour$data)||!is.numeric(tour$data)||any(!is.finite(tour$data))||!length(tour$projections)||length(tour$bases)!=length(tour$projections)) .cca_stop("Finite tour data, bases and projections required.")
  .cca_scalar_number(tol,"tol",.Machine$double.eps,.01);n<-nrow(tour$data);F<-length(tour$projections);d<-ncol(tour$projections[[1]])
  if(!d%in%c(2L,3L)||n<2L) .cca_stop("Tours must have two or three actual axes and at least two rows.")
  max_points<-.cca_resample_integer(max_points,"max_points",1L);if(as.double(n)*F>max_points) .cca_stop("Tour exceeds max_points; shorten path or raise limit explicitly.")
  ids<-rownames(tour$data);if(is.null(ids))ids<-as.character(seq_len(n));if(anyNA(ids)||anyDuplicated(ids)) .cca_stop("Unique row IDs required.")
  g<-.cca_display_groups(ids,groups)
  frames<-lapply(seq_len(F),function(i){P<-tour$projections[[i]];Q<-tour$bases[[i]]
    if(!is.matrix(P)||!is.matrix(Q)||!identical(dim(P),c(n,d))||!identical(dim(Q),c(ncol(tour$data),d))||any(!is.finite(c(P,Q)))||max(abs(crossprod(Q)-diag(d)))>tol||max(abs(P-tour$data%*%Q))>tol*max(1,max(abs(P)))) .cca_stop(paste("Invalid tour frame",i))
    b<-data.frame(id=ids,group=g,frame=i,x=P[,1],y=P[,2]);if(d==3L)b$z<-P[,3];b})
  a<-do.call(rbind,frames);lim<-max(abs(unlist(a[c("x","y",if(d==3L)"z")])));if(!is.finite(lim)||lim==0) .cca_stop("Degenerate projection path.")
  list(data=a,dimension=d,range=c(-1,1)*lim*1.05,n_frames=F,basis_scope=tour$basis_scope,scope="Existing orthonormal projection frames, not a sequence of canonical correlations or an optimized geodesic")
}
cca_tour_animation <- function(tour,groups=NULL,frame_ms=150L,max_points=500000L) {
  .cca_require("plotly","cca_tour_animation");frame_ms<-.cca_resample_integer(frame_ms,"frame_ms",1L,10000L);a<-cca_tour_frames(tour,groups,max_points);d<-a$data
  if(a$dimension==2L){p<-plotly::plot_ly(d,x=d$x,y=d$y,frame=d$frame,ids=d$id,color=d$group,text=d$id,type="scatter",mode="markers",hoverinfo="text+x+y");p<-plotly::layout(p,xaxis=list(title="Projection axis 1",range=a$range,autorange=FALSE),yaxis=list(title="Projection axis 2",range=a$range,autorange=FALSE,scaleanchor="x",scaleratio=1))}
  else {p<-plotly::plot_ly(d,x=d$x,y=d$y,z=d$z,frame=d$frame,ids=d$id,color=d$group,text=d$id,type="scatter3d",mode="markers",hoverinfo="text+x+y+z");p<-plotly::layout(p,scene=list(xaxis=list(title="Projection axis 1",range=a$range,autorange=FALSE),yaxis=list(title="Projection axis 2",range=a$range,autorange=FALSE),zaxis=list(title="Projection axis 3",range=a$range,autorange=FALSE),aspectmode="cube"))}
  plotly::animation_opts(p,frame=frame_ms,transition=0,redraw=TRUE)
}
cca_export_figure <- function(plot,file,width=7,height=4.5,dpi=600) {
  if(!is.character(file)||length(file)!=1L||is.na(file)||!nzchar(file)||!dir.exists(dirname(file))) .cca_stop("Supply a file in an existing directory.")
  if(file.exists(file)) .cca_stop("Refusing to overwrite an existing file.")
  ext<-tolower(tools::file_ext(file));if(!ext%in%c("html","pdf","svg","png")) .cca_stop("Use HTML, PDF, SVG or PNG.")
  .cca_scalar_number(width,"width",.1,100);.cca_scalar_number(height,"height",.1,100);.cca_scalar_number(dpi,"dpi",72,2400)
  # Use a private staging directory, so dependency sidecars and failed renders cannot pollute destination.
  stage<-tempfile("ccaflow-render-",tmpdir=dirname(file));if(!dir.create(stage)) .cca_stop("Cannot create staging directory.");on.exit(unlink(stage,recursive=TRUE),add=TRUE)
  tmp<-file.path(stage,paste0("figure.",ext))
  if(ext=="html") {
    if(!inherits(plot,"htmlwidget")) .cca_stop("HTML export requires an htmlwidget.")
    .cca_require("htmlwidgets","cca_export_figure");.cca_require("rmarkdown","cca_export_figure")
    if(!rmarkdown::pandoc_available()) .cca_stop("Self-contained HTML export requires Pandoc.")
    htmlwidgets::saveWidget(plot,tmp,selfcontained=TRUE)
  } else {
    if(!inherits(plot,"ggplot")) .cca_stop("Static export requires a ggplot object; no widget screenshot conversion is attempted.")
    cca_export(plot,tmp,preset="custom",width=width,height=height,dpi=dpi)
  }
  if(!file.exists(tmp)||is.na(file.info(tmp)$size)||file.info(tmp)$size<=0) .cca_stop("Renderer did not produce a nonempty file.")
  if(!file.copy(tmp,file,overwrite=FALSE)) .cca_stop("Cannot publish output file (or destination already exists).")
  invisible(normalizePath(file,winslash="/",mustWork=TRUE))
}
