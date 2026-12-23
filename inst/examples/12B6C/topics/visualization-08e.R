# Generated from man/visualization-08e.Rd. Run through run_examples.R, not directly.
# Shared topic setup; selected calls are instrumented without changing arguments.
# Reproducible topic setup; numerical output requires local R validation.
set.seed(1262026)
set.seed(83)
x <- matrix(rnorm(180),60,3)
tour <- cca_basis_tour(x,diag(3)[,1:2],diag(3)[,2:3],frames=6)
.cca_example_call("cca_tour_frames-01", cca_tour_frames(tour))
if (requireNamespace("plotly",quietly=TRUE)) .cca_example_call("cca_tour_animation-01", cca_tour_animation(tour))
if (requireNamespace("ggplot2",quietly=TRUE)) {
 p <- cca_tour_render(tour,engine="static")
 f <- tempfile(fileext=".pdf")
 .cca_example_call("cca_export_figure-01", cca_export_figure(p,f))
 unlink(f)
}

# Additional contrasting use cases (11A)
# Expected rejection: frame data must respect a declared cell budget.
limited <- try(.cca_example_call("cca_tour_frames-02", cca_tour_frames(tour,max_points=10L)),silent=TRUE)
stopifnot(inherits(limited,"try-error"))
.cca_example_call("cca_tour_frames-03", cca_tour_frames(tour,groups=setNames(rep(c("A","B"),each=30),as.character(1:60))))
if(requireNamespace("plotly",quietly=TRUE)) {
 .cca_example_call("cca_tour_animation-02", cca_tour_animation(tour,frame_ms=300L))
 .cca_example_call("cca_tour_animation-03", cca_tour_animation(tour,groups=setNames(rep(c("A","B"),each=30),as.character(1:60))))
}
if(requireNamespace("ggplot2",quietly=TRUE)) {
 f <- tempfile(fileext=".png"); .cca_example_call("cca_export_figure-02", cca_export_figure(p,f,dpi=300)); unlink(f)
 f <- tempfile(fileext=".svg"); .cca_example_call("cca_export_figure-03", cca_export_figure(p,f,width=5,height=4)); unlink(f)
}
