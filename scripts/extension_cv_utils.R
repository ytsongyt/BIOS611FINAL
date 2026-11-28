stratify_multiclass <- function(y,k=5,seed=20261118L) {
  stopifnot(!anyNA(y),min(table(y))>=k)
  set.seed(seed);out <- integer(length(y))
  for(lev in levels(factor(y))) {
    at <- which(y==lev);out[at] <- sample(rep(seq_len(k),length.out=length(at)))
  }
  out
}
score_probabilities <- function(y,P,classes) {
  P <- as.matrix(P)
  if(nrow(P)!=length(y) || ncol(P)!=length(classes) || anyNA(P) || any(!is.finite(P)) ||
     any(P<0 | P>1) || any(abs(rowSums(P)-1)>1e-8))stop('Invalid probability matrix')
  target <- match(as.character(y),classes)
  if(anyNA(target))stop('Unrecognized outcome class')
  log_loss <- -log(pmax(P[cbind(seq_along(target),target)],1e-15))
  Y <- matrix(0,nrow(P),ncol(P));Y[cbind(seq_along(target),target)] <- 1
  brier <- if(ncol(P)==2)(P[,2]-Y[,2])^2 else rowSums((P-Y)^2)
  list(log_loss=mean(log_loss),brier=mean(brier),individual_log_loss=log_loss,individual_brier=brier)
}
cross_validate_models <- function(data,outcome,formulas,family,folds=NULL,seed=20261118L) {
  stopifnot(!anyDuplicated(data$ResponseId),family %in% c('binomial','multinomial'))
  y <- data[[outcome]]
  classes <- if(family=='multinomial')levels(y)else c('0','1')
  if(is.null(folds))folds <- stratify_multiclass(factor(y,levels=classes),5,seed)
  stopifnot(length(folds)==nrow(data),setequal(unique(folds),1:5),!anyNA(folds))
  oof <- list()
  for(k in 1:5) {
    train <- data[folds!=k,,drop=FALSE];test <- data[folds==k,,drop=FALSE]
    stopifnot(!length(intersect(train$ResponseId,test$ResponseId)))
    prior <- as.numeric(prop.table(table(factor(train[[outcome]],levels=classes))))
    for(name in c('Baseline',names(formulas))) {
      if(name=='Baseline')P <- matrix(prior,nrow(test),length(prior),byrow=TRUE) else {
        fit <- if(family=='multinomial')fit_multinomial_checked(formulas[[name]],train)else fit_binary_extension(formulas[[name]],train)
        for(v in names(fit$xlevels))if(length(setdiff(unique(as.character(test[[v]])),fit$xlevels[[v]])))stop('Unseen held-out factor level: ',v)
        if(family=='multinomial')P <- as.matrix(predict(fit,test,type='probs'))[,classes,drop=FALSE] else {
          p <- predict(fit,test,type='response');P <- cbind(1-p,p)
        }
      }
      score <- score_probabilities(test[[outcome]],P,classes)
      colnames(P) <- paste0('p',seq_along(classes))
      oof[[length(oof)+1]] <- cbind(data.frame(ResponseId=test$ResponseId,fold=k,model=name,y=as.character(test[[outcome]])),as.data.frame(P),
        data.frame(log_loss=score$individual_log_loss,brier=score$individual_brier))
      cat('CV',family,'fold',k,name,'n =',nrow(test),'\n');flush.console()
    }
  }
  oof <- dplyr::bind_rows(oof)
  for(name in unique(oof$model)) {
    z <- oof[oof$model==name,,drop=FALSE]
    stopifnot(!anyDuplicated(z$ResponseId),setequal(z$ResponseId,data$ResponseId))
  }
  metrics <- oof %>% dplyr::group_by(model,fold) %>% dplyr::summarise(n=dplyr::n(),log_loss=mean(log_loss),brier=mean(brier),.groups='drop') %>% dplyr::mutate(fold=as.character(fold))
  pooled <- oof %>% dplyr::group_by(model) %>% dplyr::summarise(fold='OOF pooled',n=dplyr::n(),log_loss=mean(log_loss),brier=mean(brier),.groups='drop')
  list(oof=oof,metrics=dplyr::bind_rows(metrics,pooled),folds=data.frame(ResponseId=data$ResponseId,fold=folds),classes=classes)
}
paired_cv_comparisons <- function(oof,pairs) {
  dplyr::bind_rows(lapply(pairs,function(pair) {
    a <- oof[oof$model==pair[1],];b <- oof[oof$model==pair[2],]
    b <- b[match(a$ResponseId,b$ResponseId),]
    stopifnot(identical(a$ResponseId,b$ResponseId),identical(a$fold,b$fold),identical(a$y,b$y))
    data.frame(reference=pair[1],model=pair[2],n=nrow(a),
      log_loss_improvement=mean(a$log_loss-b$log_loss),brier_improvement=mean(a$brier-b$brier),
      relative_log_loss_pct=100*mean(a$log_loss-b$log_loss)/mean(a$log_loss),relative_brier_pct=100*mean(a$brier-b$brier)/mean(a$brier))
  }))
}
verify_legacy_oof <- function(new,old,tolerance=1e-9) {
  if(anyDuplicated(new$ResponseId) || anyDuplicated(old$ResponseId) || !setequal(new$ResponseId,old$ResponseId))stop('OOF respondent mismatch')
  old <- old[match(new$ResponseId,old$ResponseId),]
  if(anyNA(new$fold) || anyNA(old$fold) || any(new$fold!=old$fold))stop('OOF fold mismatch')
  if('y' %in% names(new) && 'y' %in% names(old) && !identical(as.character(new$y),as.character(old$y)))stop('OOF outcome mismatch')
  if(anyNA(new$p) || anyNA(old$p) || max(abs(new$p-old$p))>tolerance)stop('OOF prediction mismatch')
  invisible(TRUE)
}

# Validate source rows before match() can silently discard duplicated IDs.
legacy_folds <- function(original,ids) {
  if(anyNA(original$ResponseId) || anyDuplicated(original$ResponseId) || anyNA(ids) || anyDuplicated(ids) ||
     !setequal(original$ResponseId,ids))stop('Invalid legacy OOF respondent IDs')
  if(anyNA(original$fold) || !setequal(unique(original$fold),1:5))stop('Invalid legacy OOF folds')
  original$fold[match(ids,original$ResponseId)]
}
