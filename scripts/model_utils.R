stratified_folds <- function(y,k=5,seed=20261118L) {
  stopifnot(!anyNA(y),length(unique(y))==2,min(table(y))>=k)
  set.seed(seed); folds <- integer(length(y))
  for(v in unique(y)) {
    at <- which(y==v); folds[at] <- sample(rep(seq_len(k),length.out=length(at)))
  }
  folds
}
standardized_predictions <- function(model,data,variable,levels,reference) {
  beta <- coef(model); V <- vcov(model)
  if(any(!is.finite(beta)) || any(!is.finite(V))) stop('Non-finite model estimates')
  probs <- list(); gradients <- list()
  for(lev in levels) {
    nd <- data
    if(is.factor(data[[variable]])) nd[[variable]] <- factor(rep(lev,nrow(nd)),levels=base::levels(data[[variable]])) else nd[[variable]] <- lev
    X <- model.matrix(delete.response(terms(model)),nd,contrasts.arg=model$contrasts,xlev=model$xlevels)
    X <- X[,names(beta),drop=FALSE]
    pp <- plogis(drop(X %*% beta)); p <- mean(pp)
    g <- colMeans(X * as.numeric(pp*(1-pp)))
    se <- sqrt(max(0,drop(t(g) %*% V %*% g)))
    se_logit <- se/(p*(1-p)); ci <- plogis(qlogis(p)+c(-1,1)*qnorm(.975)*se_logit)
    probs[[lev]] <- data.frame(exposure=variable,level=lev,estimate=p,lower=ci[1],upper=ci[2],se=se,n=nrow(data),interval_method='Delta, logit-transformed mean probability')
    gradients[[lev]] <- g
  }
  out <- do.call(rbind,probs); rownames(out) <- NULL
  contrasts <- lapply(levels,function(lev) {
    gd <- gradients[[lev]]-gradients[[reference]]
    se <- sqrt(max(0,drop(t(gd)%*%V%*%gd)))
    diff <- probs[[lev]]$estimate-probs[[reference]]$estimate
    data.frame(exposure=variable,level=lev,reference=reference,difference_pp=100*diff,
      lower_pp=100*(diff-qnorm(.975)*se),upper_pp=100*(diff+qnorm(.975)*se),se_pp=100*se,n=nrow(data))
  })
  list(probabilities=out,contrasts=do.call(rbind,contrasts))
}
fit_checked <- function(formula,data) {
  data <- droplevels(data)
  if(length(unique(model.response(model.frame(formula,data))))!=2) stop('Binary outcome must have two observed classes')
  m <- glm(formula,data=data,family=binomial())
  if(!m$converged || any(!is.finite(coef(m))) || any(!is.finite(vcov(m)))) stop('Model failed convergence/finite checks')
  if(any(abs(coef(m))>15) || any(sqrt(diag(vcov(m)))>10)) stop('Potential separation: inspect sparse tables')
  m
}
work_experience_cohort <- function(data,target=c('trust','threat')) {
  target <- match.arg(target)
  valid <- !is.na(data$WorkExp) & is.finite(data$WorkExp) & data$WorkExp>=0 & data$WorkExp<=100 & data$WorkExp==floor(data$WorkExp)
  valid <- valid & !is.na(data$use_frequency) & !is.na(data$MainBranch) & !is.na(data$trust_binary)
  if(target=='threat') valid <- valid & !is.na(data$threat_binary)
  d <- data[valid,,drop=FALSE]
  d$coding_exp_group <- cut(d$WorkExp,breaks=c(-Inf,5,10,20,Inf),right=FALSE,labels=EXP_LEVELS)
  d
}
