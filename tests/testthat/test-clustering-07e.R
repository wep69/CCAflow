test_that("internal validation and agreements are label invariant and report noise", {
 z<-rbind(c(0,0),c(0,1),c(5,5),c(5,6),c(99,99))
 a<-structure(list(coordinates=z,membership=data.frame(id=letters[1:5],cluster=c(1,1,2,2,0)),method="fixture"),class="cca_cluster_result")
 v<-cca_cluster_validate(a);expect_equal(v$summary$coverage,.8);expect_true(is.na(v$individual$silhouette[5]));expect_equal(v$summary$calinski_harabasz,100)
 b<-a$membership[5:1,];b$cluster<-b$cluster*10
 expect_equal(cca_partition_agreement(a$membership,b)$adjusted_rand,1)
 expect_equal(cca_partition_agreement(a$membership,b)$pair_jaccard,1)
 if(requireNamespace("ggplot2",quietly=TRUE)) expect_true(length(ggplot2::ggplot_build(cca_cluster_validation_plot(v))$data)>0)
})
test_that("coassociation stability preserves coverage and singleton undefined", {
 p<-cbind(c(1,1,2),c(2,2,0));rownames(p)<-letters[1:3]
 r<-cca_cluster_stability(cca_coassociation(p),data.frame(id=letters[1:3],cluster=c(1,1,2)))$table
 expect_equal(r$within[1],1);expect_true(is.na(r$within[3]));expect_equal(r$outside_coverage[1],.5)
})
