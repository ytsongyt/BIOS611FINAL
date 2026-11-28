stopifnot('Extension CV helpers must exist'=file.exists('scripts/extension_cv_utils.R'))
library(dplyr)
source('config/analysis.R');source('scripts/model_utils.R');source('scripts/extension_model_utils.R');source('scripts/extension_cv_utils.R')
P <- rbind(c(.8,.1,.1),c(.2,.5,.3),c(.1,.2,.7))
s <- score_probabilities(c('No','Unsure','Yes'),P,c('No','Unsure','Yes'))
stopifnot(abs(s$log_loss+mean(log(c(.8,.5,.7))))<1e-12,abs(s$brier-mean(c(.06,.38,.14)))<1e-12)
b <- score_probabilities(c('0','1'),rbind(c(.75,.25),c(.2,.8)),c('0','1'))
stopifnot(abs(b$brier-mean(c(.25^2,.2^2)))<1e-12)
y <- factor(rep(c('No','Unsure','Yes'),each=40),levels=c('No','Unsure','Yes'))
f <- stratify_multiclass(y,5,43)
stopifnot(identical(f,stratify_multiclass(y,5,43)),all(table(f,y)==8))
d <- data.frame(ResponseId=1001:1120,y=y,x=rep(c(-1,0,1),40))
z <- cross_validate_models(d,'y',list(Intercept=y~1,WithX=y~x),'multinomial',f)
for(m in unique(z$oof$model))stopifnot(nrow(z$oof[z$oof$model==m,])==nrow(d),!anyDuplicated(z$oof$ResponseId[z$oof$model==m]))
for(k in 1:5) {
 a <- z$oof[z$oof$model=='Baseline' & z$oof$fold==k,]
 expected <- prop.table(table(factor(y[f!=k],levels=levels(y))))
 stopifnot(max(abs(as.matrix(a[c('p1','p2','p3')])-matrix(as.numeric(expected),nrow(a),3,byrow=TRUE)))<1e-12,
 setequal(a$ResponseId,d$ResponseId[f==k]))
}
stopifnot(inherits(try(score_probabilities('No',matrix(c(.6,.5,.1),1),levels(y)),silent=TRUE),'try-error'))
cat('PASS: proper score definitions, fixed stratification, shared OOF IDs and training-only baseline\n')
# CSV import may store folds as double while the new fold loop uses integers.
a <- data.frame(ResponseId=1:2,fold=1:2,p=c(.2,.8),y=c(0,1))
b <- transform(a,ResponseId=as.numeric(ResponseId),fold=as.numeric(fold),y=as.character(y))
stopifnot('OOF equivalence guard must exist'=exists('verify_legacy_oof'))
verify_legacy_oof(a,b)
b$fold[2] <- 1
stopifnot(inherits(try(verify_legacy_oof(a,b),silent=TRUE),'try-error'))

# Validate imported original folds before alignment can discard duplicate IDs.
stopifnot('Legacy fold import guard must exist'=exists('legacy_folds'))
original <- data.frame(ResponseId=1:10,fold=rep(1:5,2),p=.5,y=rep(0:1,5))
stopifnot(identical(legacy_folds(original,10:1),rev(original$fold)))
stopifnot(inherits(try(legacy_folds(rbind(original,original[1,]),1:10),silent=TRUE),'try-error'),
 inherits(try(legacy_folds(original[-1,],1:10),silent=TRUE),'try-error'))
# A factor level seen only in one held-out fold must fail, not get a fabricated prediction.
d$rare <- factor(ifelse(f==1,'heldout_only',ifelse(d$ResponseId %% 2==0,'common_a','common_b')))
error <- try(cross_validate_models(d,'y',list(Rare=y~rare),'multinomial',f),silent=TRUE)
stopifnot(inherits(error,'try-error'),grepl('Unseen held-out factor level',as.character(error)))
