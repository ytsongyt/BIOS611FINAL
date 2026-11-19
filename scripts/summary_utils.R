wilson_interval <- function(k,n) {
  if(n==0) return(c(lower=NA_real_,upper=NA_real_))
  z <- qnorm(.975); p <- k/n; den <- 1+z*z/n
  ctr <- (p+z*z/(2*n))/den; half <- z*sqrt(p*(1-p)/n+z*z/(4*n*n))/den
  c(lower=max(0,ctr-half),upper=min(1,ctr+half))
}
pattern_summary <- function(d,pattern_id,cohort,condition,outcome) {
  stopifnot(length(condition)==nrow(d),length(outcome)==nrow(d),!anyNA(condition),!anyNA(outcome),!anyDuplicated(d$ResponseId))
  den <- sum(condition); k <- sum(condition & outcome); ci <- wilson_interval(k,den)
  data.frame(pattern_id=pattern_id,cohort=cohort,numerator=k,denominator=den,
    estimate=if(den)k/den else NA_real_,lower=ci[1],upper=ci[2],ci_method='95% Wilson',
    joint_n=k,joint_denominator=nrow(d),joint_pct=if(nrow(d))100*k/nrow(d) else NA_real_)
}
response_table <- function(d,group,response,cohort,levels) {
  x <- data.frame(group=ifelse(is.na(group),'Missing',as.character(group)),response=as.character(response))
  if(anyNA(x$response)) stop('Response table requires observed responses')
  x <- dplyr::count(x,group,response,name='n')
  x <- tidyr::complete(x,group,response=levels,fill=list(n=0))
  x <- dplyr::group_by(x,group)
  x <- dplyr::mutate(x,denominator=sum(n),pct=100*n/denominator,cohort=cohort)
  dplyr::ungroup(x)
}
