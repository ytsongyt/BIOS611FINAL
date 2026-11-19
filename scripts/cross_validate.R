source('config/analysis.R');source('scripts/data_utils.R');source('scripts/model_utils.R')
library(dplyr)
ensure_dirs('derived_data','tables')
d <- readRDS('derived_data/cohorts.rds')$M1
fold <- stratified_folds(d$trust_binary,5,SEED)
oof <- list();metrics <- list()
for(k in 1:5) {
  train <- d[fold!=k,,drop=FALSE];test <- d[fold==k,,drop=FALSE]
  stopifnot(!length(intersect(train$ResponseId,test$ResponseId)))
  m <- fit_checked(FORMULA_TRUST,train)
  for(v in names(m$xlevels)) if(length(setdiff(unique(as.character(test[[v]])),m$xlevels[[v]]))) stop('Unseen test factor level: ',v)
  p <- predict(m,newdata=test,type='response');base <- mean(train$trust_binary)
  stopifnot(!anyNA(p),all(p>=0 & p<=1))
  oof[[k]] <- data.frame(ResponseId=test$ResponseId,fold=k,y=test$trust_binary,p=p,baseline_p=base)
  metrics[[k]] <- data.frame(fold=as.character(k),n=nrow(test),auc=as.numeric(pROC::auc(pROC::roc(test$trust_binary,p,levels=c(0,1),direction='<',quiet=TRUE))),
    brier=mean((p-test$trust_binary)^2),baseline_brier=mean((base-test$trust_binary)^2))
}
p <- bind_rows(oof)
stopifnot(nrow(p)==nrow(d),!anyDuplicated(p$ResponseId),setequal(p$ResponseId,d$ResponseId))
metrics[[6]] <- data.frame(fold='OOF pooled',n=nrow(p),auc=as.numeric(pROC::auc(pROC::roc(p$y,p$p,levels=c(0,1),direction='<',quiet=TRUE))),brier=mean((p$p-p$y)^2),baseline_brier=mean((p$baseline_p-p$y)^2))
readr::write_csv(p,'derived_data/oof_predictions.csv')
readr::write_csv(bind_rows(metrics),'tables/cv_metrics.csv')
print(bind_rows(metrics))
