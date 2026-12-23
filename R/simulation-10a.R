# Benchmark case registry. Do not confuse latent generator parameters with roots.
#' List controlled simulation families and estimands
#' @export
cca_simulation_catalog <- function() {
  data.frame(
    scenario=c("null","weak","moderate","strong","near_tied","tied","sparse","dense","high_dim","collinear","rank_deficient","scale_imbalance","heavy_tail","contamination","monotone","nonlinear","binary","ordinal","zero_inflated","missing_mcar","missing_mar","confounded","blocked_factorial","split_plot","ar1","lagged","functional","repeated","multiblock","tensor"),
    family=c(rep("gaussian",12),rep("distribution",7),rep("missingness",2),"confounding",rep("experimental",2),rep("temporal",2),rep("structured",4)),
    target=c(rep("exact_population_roots",10),"rank_deficient_gaussian","exact_population_roots",rep("observed_roots_not_supplied",7),rep("complete_data_roots_only",2),"conditional_population_roots",rep("design_specific",2),"marginal_population_roots", "lag_aligned_population_roots",rep("representation_specific",4)),
    unit=c(rep("observation",22),"plot","whole_plot","time","time","subject","subject","subject","subject"),
    stringsAsFactors=FALSE)
}
.cca_simulation_roots <- function(p,q,rho) {
  c(rho,rep(0,min(p,q)-length(rho)))
}
#' Generate a reproducible controlled benchmark dataset
#' @export
cca_simulation_case <- function(scenario="moderate",n=150L,p=6L,q=5L,rho=0.8,seed=1L) {
  catalog<-cca_simulation_catalog();scenario<-match.arg(scenario,catalog$scenario)
  for(a in list(n=n,p=p,q=q,seed=seed)) { .cca_scalar_number(a,"integer parameter",1,.Machine$integer.max);if(a!=floor(a)) .cca_stop("Integer parameter required.") }
  if(n<12L||p<3L||q<3L) .cca_stop("Require n >= 12 and p,q >= 3.")
  if(scenario=="high_dim") {p<-max(p,ceiling(0.8*n));q<-max(q,ceiling(0.7*n))}
  if(as.double(n)*(p+as.double(q))>2e6) .cca_stop("Simulation exceeds two million base matrix cells.")
  if(scenario=="dense" && (as.double(p)^2+as.double(q)^2)>2e6) .cca_stop("Dense rotations exceed two million matrix cells.")
  .cca_scalar_number(rho,"rho",0.05,0.99)
  .cca_with_seed(seed,{
    n<-as.integer(n);p<-as.integer(p);q<-as.integer(q)
    rr<-switch(scenario,null=c(0,0,0),weak=c(.2,.1,0),moderate=c(.6,.3,.1),strong=c(.9,.7,.4),near_tied=c(.8,.79,.2),tied=c(.8,.8,.2),sparse=c(rho,0,0),c(rho,rho/2,rho/4))
    roots<-.cca_simulation_roots(p,q,rr);X<-matrix(stats::rnorm(n*p),n,p);Y<-matrix(stats::rnorm(n*q),n,q)
    for(j in seq_along(rr)) Y[,j]<-rr[j]*X[,j]+sqrt(1-rr[j]^2)*Y[,j]
    truth<-list(generator_roots=roots,population_roots=NULL,complete_data_roots=NULL,conditional_roots=NULL,lag_aligned_roots=NULL,marginal_roots=NULL,support=NULL,notes="No analytic observed roots supplied for this representation.")
    metadata<-data.frame(id=paste0("id",seq_len(n)),stringsAsFactors=FALSE);extra<-list()
    if(scenario%in%c("null","weak","moderate","strong","near_tied","tied","sparse","dense","high_dim","scale_imbalance")) {
      truth$population_roots<-roots;truth$notes<-"Known roots of the population Gaussian covariance pair, not sample estimates."
    }
    if(scenario=="dense") {X<-X%*%qr.Q(qr(matrix(stats::rnorm(p*p),p,p)));Y<-Y%*%qr.Q(qr(matrix(stats::rnorm(q*q),q,q)))}
    if(scenario=="sparse") truth$support<-list(x=1L,y=1L)
    if(scenario=="collinear") {X[,p]<-X[,1]+.001*X[,p];Y[,q]<-Y[,1]+.001*Y[,q];truth$notes<-"Invertible but ill-conditioned linear transformations preserve exact roots; rank truncation may alter the estimand.";truth$population_roots<-roots}
    if(scenario=="rank_deficient") {X[,p]<-X[,1];Y[,q]<-Y[,1];truth$notes<-"Exact duplicate variables; numerical rank reduction required."}
    if(scenario=="scale_imbalance") {X<-sweep(X,2,10^seq(-3,3,length.out=p),"*");Y<-sweep(Y,2,10^seq(3,-3,length.out=q),"*")}
    if(scenario=="heavy_tail") {s<-sqrt(3/stats::rchisq(n,3));X<-X*s;Y<-Y*s}
    if(scenario=="contamination") {ix<-sample.int(n,max(1L,floor(.05*n)));X[ix,]<-X[ix,]+8;Y[ix,]<-Y[ix,]-6;extra$contaminated_ids<-metadata$id[ix]}
    if(scenario=="monotone") {X[,1]<-exp(X[,1]/2);Y[,1]<-exp(Y[,1]/2)}
    if(scenario=="nonlinear") Y[,1]<-X[,1]^2+stats::rnorm(n,sd=.2)
    if(scenario=="binary") {X<-1*(X>0);Y<-1*(Y>0)}
    if(scenario=="ordinal") {X<-matrix(as.integer(cut(X,c(-Inf,-.5,.5,Inf))),n,p);Y<-matrix(as.integer(cut(Y,c(-Inf,-.5,.5,Inf))),n,q)}
    if(scenario=="zero_inflated") {X[stats::runif(length(X))<.35]<-0;Y[stats::runif(length(Y))<.35]<-0}
    if(scenario=="missing_mcar") {X[stats::runif(length(X))<.1]<-NA_real_;Y[stats::runif(length(Y))<.1]<-NA_real_;truth$complete_data_roots<-roots}
    if(scenario=="missing_mar") {ix<-stats::runif(n)<stats::plogis(X[,1]-1);Y[ix,2]<-NA_real_;truth$complete_data_roots<-roots;extra$missing_driver<-"observed X1"}
    if(scenario=="confounded") {z<-stats::rnorm(n);X[,1]<-X[,1]+2*z;Y[,1]<-Y[,1]+2*z;metadata$covariate<-z;truth$conditional_roots<-roots;truth$notes<-"Conditional Gaussian roots after linear adjustment for the observed covariate."}
    if(scenario=="blocked_factorial") {metadata$block<-factor(rep(seq_len(ceiling(n/4)),each=4,length.out=n));metadata$A<-factor(rep(c(0,0,1,1),length.out=n));metadata$B<-factor(rep(c(0,1,0,1),length.out=n));b<-stats::rnorm(nlevels(metadata$block))[as.integer(metadata$block)];a<-as.integer(metadata$A)-1;v<-as.integer(metadata$B)-1;X[,1]<-X[,1]+b+a+v;Y[,1]<-Y[,1]+b+2*a*v;extra$complete_factorial_blocks<-n%%4==0}
    if(scenario=="split_plot") {metadata$whole_plot<-factor(rep(seq_len(ceiling(n/3)),each=3,length.out=n));metadata$A<-factor((as.integer(metadata$whole_plot)-1)%%2);metadata$B<-factor(rep(1:3,length.out=n));b<-stats::rnorm(nlevels(metadata$whole_plot))[as.integer(metadata$whole_plot)];X[,1]<-X[,1]+b+as.integer(metadata$A);Y[,1]<-Y[,1]+b+as.integer(metadata$B);extra$complete_whole_plots<-n%%3==0}
    if(scenario=="ar1") {for(i in 2:n) {X[i,]<-.7*X[i-1,]+sqrt(1-.7^2)*X[i,];Y[i,]<-.7*Y[i-1,]+sqrt(1-.7^2)*Y[i,]};metadata$time<-seq_len(n);truth$marginal_roots<-roots;truth$notes<-"Stationary marginal Gaussian roots; rows are serially dependent."}
    if(scenario=="lagged") {lag<-2L;Y<-rbind(matrix(stats::rnorm(lag*q),lag,q),Y[seq_len(n-lag),,drop=FALSE]);metadata$time<-seq_len(n);truth$lag_aligned_roots<-roots;extra$lag<-lag;truth$notes<-"Positive lag pairs X[t] with Y[t+2]; truth is for aligned pairs."}
    if(scenario=="functional") {tt<-seq(0,1,length.out=16);X<-outer(X[,1],sin(2*pi*tt))+outer(X[,2],cos(2*pi*tt))+matrix(stats::rnorm(n*16,sd=.2),n);Y<-outer(Y[,1],cos(2*pi*tt))+outer(Y[,2],sin(2*pi*tt))+matrix(stats::rnorm(n*16,sd=.2),n);extra$time_x<-extra$time_y<-tt}
    if(scenario=="repeated") {tt<-1:4;long<-data.frame(id=rep(metadata$id,each=4),time=rep(tt,n),x=rep(X[,1],each=4)+rep(tt,n)/4+stats::rnorm(n*4,sd=.2),y=rep(Y[,1],each=4)+rep(tt,n)/3+stats::rnorm(n*4,sd=.2));extra$data<-long;extra$id_column<-"id";extra$time_column<-"time";extra$x_vars<-"x";extra$y_vars<-"y"}
    colnames(X)<-paste0("X",seq_len(ncol(X)));colnames(Y)<-paste0("Y",seq_len(ncol(Y)));rownames(X)<-rownames(Y)<-metadata$id
    if(scenario=="multiblock") {Z<-matrix(stats::rnorm(n*q),n,q);Z[,1]<-.7*X[,1]+sqrt(1-.7^2)*Z[,1];colnames(Z)<-paste0("Z",seq_len(q));rownames(Z)<-metadata$id;extra$blocks<-list(X=X,Y=Y,Z=Z)}
    if(scenario=="tensor") {extra$tensor_x<-array(c(X,X+matrix(stats::rnorm(n*p,sd=.3),n,p)),c(n,p,2),dimnames=list(metadata$id,NULL,NULL));extra$tensor_y<-array(c(Y,Y+matrix(stats::rnorm(n*q,sd=.3),n,q)),c(n,q,2),dimnames=list(metadata$id,NULL,NULL))}
    list(scenario=scenario,X=X,Y=Y,metadata=metadata,truth=truth,extra=extra,seed=seed,parameters=list(n=n,p=p,q=q,rho=rho),contract=catalog[catalog$scenario==scenario,,drop=FALSE],rng_kind=RNGkind(),version="10A-v1")
  })
}
