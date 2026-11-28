# Covariance-aware, non-causal standardized predictions for the extension.
mark_analysis <- function(m,d,family) {
  m$analysis_ids <- d$ResponseId
  m$analysis_outcomes <- as.character(model.response(model.frame(formula(m),d)))
  m$analysis_family <- family
  m
}
fit_multinomial_checked <- function(formula,data) {
  data <- droplevels(data)
  y <- model.response(model.frame(formula,data,na.action=na.fail))
  if(!is.factor(y) || nlevels(y)!=3 || any(table(y)==0))stop('Three observed outcome categories required')
  X <- model.matrix(formula,data)
  if(qr(X)$rank!=ncol(X))stop('Rank-deficient multinomial design')
  m <- nnet::multinom(formula,data=data,trace=FALSE,Hess=TRUE,model=TRUE,maxit=1000,
    abstol=1e-9,reltol=1e-10,MaxNWts=5000)
  if(m$convergence!=0 || any(!is.finite(coef(m))) || any(!is.finite(vcov(m))))stop('Multinomial convergence/covariance failure')
  if(any(abs(coef(m))>15) || any(sqrt(diag(vcov(m)))>10))stop('Potential multinomial separation')
  if(min(eigen(m$Hessian,symmetric=TRUE,only.values=TRUE)$values)<=1e-8)stop('Singular multinomial Hessian')
  mark_analysis(m,data,'multinomial')
}
fit_binary_extension <- function(formula,data)mark_analysis(fit_checked(formula,data),data,'binomial')
multinomial_components <- function(model) {
  B <- coef(model)
  if(!is.matrix(B) || nrow(B)!=2)stop('Expected a three-class multinomial model')
  keys <- as.vector(t(outer(rownames(B),colnames(B),paste,sep=':')))
  V <- vcov(model)
  if(!setequal(keys,colnames(V)))stop('Unknown multinomial covariance parameter order')
  list(beta=B,V=V[keys,keys,drop=FALSE],classes=model$lev)
}
multinomial_moments <- function(beta,X,classes) {
  X <- X[,colnames(beta),drop=FALSE]
  eta <- cbind(0,X%*%t(beta));eta <- eta-apply(eta,1,max)
  p <- exp(eta);p <- p/rowSums(p)
  G <- t(vapply(seq_len(ncol(p)),function(k)unlist(lapply(2:ncol(p),function(l)
    colMeans(X*as.numeric(p[,k]*((k==l)-p[,l])))),use.names=FALSE),numeric(length(beta))))
  rownames(G) <- classes
  list(estimate=colMeans(p),gradient=G)
}
model_X <- function(model,nd)model.matrix(delete.response(terms(model)),nd,contrasts.arg=model$contrasts,xlev=model$xlevels)
set_values <- function(data,values) {
  nd <- data
  for(v in names(values)) {
    z <- values[[v]]
    if(is.factor(data[[v]])) {
      if(!z %in% levels(data[[v]]))stop('Unknown scenario factor level: ',v)
      nd[[v]] <- factor(rep(z,nrow(nd)),levels=levels(data[[v]]))
    } else nd[[v]] <- rep(z,nrow(nd))
  }
  nd
}
mean_probability_ci <- function(p,se) {
  if(!is.finite(p) || p<=0 || p>=1)stop('Degenerate standardized probability')
  plogis(qlogis(p)+c(-1,1)*qnorm(.975)*se/(p*(1-p)))
}
multinomial_standardize <- function(model,data,variable,levels,reference) {
  c <- multinomial_components(model);mom <- list()
  for(lev in levels) {
    nd <- set_values(data,setNames(list(lev),variable))
    mom[[as.character(lev)]] <- multinomial_moments(c$beta,model_X(model,nd),c$classes)
  }
  if(!as.character(reference) %in% names(mom))stop('Reference absent from scenarios')
  probabilities <- contrasts <- list()
  for(lev in names(mom))for(k in seq_along(c$classes)) {
    a <- mom[[lev]];g <- a$gradient[k,];se <- sqrt(max(0,drop(g%*%c$V%*%g)))
    ci <- mean_probability_ci(a$estimate[k],se)
    probabilities[[length(probabilities)+1]] <- data.frame(level=lev,outcome=c$classes[k],estimate=a$estimate[k],lower=ci[1],upper=ci[2],se=se,n=nrow(data))
    gd <- g-mom[[as.character(reference)]]$gradient[k,]
    sd <- sqrt(max(0,drop(gd%*%c$V%*%gd)))
    delta <- a$estimate[k]-mom[[as.character(reference)]]$estimate[k]
    contrasts[[length(contrasts)+1]] <- data.frame(level=lev,reference=as.character(reference),outcome=c$classes[k],difference_pp=100*delta,
      lower_pp=100*(delta-qnorm(.975)*sd),upper_pp=100*(delta+qnorm(.975)*sd),se_pp=100*sd,n=nrow(data))
  }
  list(probabilities=do.call(rbind,probabilities),contrasts=do.call(rbind,contrasts))
}
binary_scenarios <- function(model,data,scenarios) {
  V <- vcov(model);B <- coef(model);G <- matrix(NA_real_,length(scenarios),length(B));rows <- list()
  for(i in seq_along(scenarios)) {
    nd <- set_values(data,scenarios[[i]]);X <- model_X(model,nd)[,names(B),drop=FALSE]
    p <- plogis(drop(X%*%B));g <- colMeans(X*as.numeric(p*(1-p)))
    G[i,] <- g;avg <- mean(p);se <- sqrt(max(0,drop(g%*%V%*%g)));ci <- mean_probability_ci(avg,se)
    rows[[i]] <- data.frame(scenario=i,estimate=avg,lower=ci[1],upper=ci[2],se=se,n=nrow(data))
  }
  list(probabilities=do.call(rbind,rows),gradient=G,V=V)
}
probability_difference <- function(result,i,j) {
  gd <- result$gradient[i,]-result$gradient[j,]
  se <- sqrt(max(0,drop(gd%*%result$V%*%gd)))
  d <- result$probabilities$estimate[i]-result$probabilities$estimate[j]
  data.frame(difference_pp=100*d,lower_pp=100*(d-qnorm(.975)*se),upper_pp=100*(d+qnorm(.975)*se),se_pp=100*se)
}
nested_comparison <- function(small,large) {
  if(is.null(small$analysis_ids) || !identical(small$analysis_ids,large$analysis_ids) ||
    !identical(small$analysis_outcomes,large$analysis_outcomes) || !identical(small$analysis_family,large$analysis_family))stop('LRT requires the same respondents, outcome and family')
  if(!all(attr(terms(small),'term.labels') %in% attr(terms(large),'term.labels')))stop('Models are not nested')
  a <- logLik(small);b <- logLik(large);df <- attr(b,'df')-attr(a,'df');lr <- 2*as.numeric(b-a)
  if(df<=0 || lr < -1e-5)stop('Invalid nested likelihood comparison')
  lr <- max(0,lr)
  data.frame(statistic=lr,df=df,p_value=pchisq(lr,df,lower.tail=FALSE),n=length(small$analysis_ids),AIC_small=AIC(small),AIC_large=AIC(large))
}
multinomial_coefficients <- function(model) {
  c <- multinomial_components(model);B <- c$beta;se <- matrix(sqrt(diag(c$V)),nrow=nrow(B),byrow=TRUE)
  data.frame(outcome=rep(rownames(B),each=ncol(B)),term=rep(colnames(B),times=nrow(B)),
    estimate=as.vector(t(B)),std_error=as.vector(t(se)),RRR=exp(as.vector(t(B))),
    lower=exp(as.vector(t(B-1.96*se))),upper=exp(as.vector(t(B+1.96*se))))
}
