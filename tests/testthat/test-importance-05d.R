test_that("Pareto layers and Kendall W handle ties and oppositions", {
 s<-rbind(c(3,1),c(1,3),c(2,2),c(1,1),c(0,0))
 expect_equal(CCAflow:::.cca_pareto_fronts(s),c(1L,1L,1L,2L,3L))
 expect_equal(CCAflow:::.cca_kendall_w(cbind(c(1.5,1.5,3),c(1.5,1.5,3))),1)
 expect_equal(CCAflow:::.cca_kendall_w(cbind(1:3,3:1)),0)
 expect_true(is.na(CCAflow:::.cca_kendall_w(matrix(2,3,2))))
})
test_that("consensus uses fixed universes, zero weights and exact ties", {
 f<-cca_classic(iris[,1:2],iris[,3:4],ncomp=2);r<-cca_rank_variables(f)
 a<-cca_rank_consensus(r,"mean",top_k=1);b<-cca_rank_consensus(r,"borda",top_k=1)
 expect_equal(a$table$consensus_rank,b$table$consensus_rank)
 w<-cca_rank_consensus(r,"weighted",weights=c(1,0,0))
 expect_equal(w$table$consensus_rank,unname(r$ranks[,1]))
 r$ranks[,2]<-NA_real_;r$scores[,2]<-NA_real_
 expect_true(all(is.na(cca_rank_consensus(r)$table$selected)))
 expect_equal(cca_rank_consensus(r,"weighted",weights=c(1,0,0))$table$consensus_rank,unname(r$ranks[,1]))
 expect_error(cca_rank_consensus(r,"weighted",weights=c(0,0,0)),"positive sum")
})
test_that("agreement includes pairwise Jaccard and W by group", {
 f<-cca_classic(iris[,1:2],iris[,3:4]);r<-cca_rank_variables(f)
 a<-cca_rank_compare(r,top_k=1)
 expect_equal(nrow(a$pairwise),12);expect_equal(nrow(a$overall),4)
 expect_true(all(a$pairwise$jaccard_top_k>=0&a$pairwise$jaccard_top_k<=1))
})
