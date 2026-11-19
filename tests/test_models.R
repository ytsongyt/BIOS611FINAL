# Hand-derived group proportions detect wrong standardization and contrast scaling.
if(file.exists('scripts/model_utils.R')) source('scripts/model_utils.R')
stopifnot(exists('standardized_predictions'),exists('stratified_folds'))
d <- data.frame(y=c(rep(1,2),rep(0,8),rep(1,8),rep(0,2)),x=factor(rep(c('a','b'),each=10)))
m <- glm(y~x,data=d,family=binomial())
p <- standardized_predictions(m,d,'x',c('a','b'),'a')
stopifnot(max(abs(p$probabilities$estimate-c(.2,.8)))<1e-6,
 abs(p$contrasts$difference_pp[2]-60)<1e-5,
 p$contrasts$difference_pp[1]==0,p$contrasts$se_pp[1]==0,
 all(p$probabilities$lower>=0),all(p$probabilities$upper<=1))
f <- stratified_folds(rep(c(0,1),each=20),5,10)
stopifnot(length(f)==40,all(table(f)==8),all(table(f,rep(c(0,1),each=20))==4))
cat('PASS: standardized probabilities, covariance-aware differences and stratified folds\n')
