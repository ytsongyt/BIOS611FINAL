stopifnot('Extension model helpers must exist'=file.exists('scripts/extension_model_utils.R'))
source('config/analysis.R');source('scripts/model_utils.R');source('scripts/extension_model_utils.R')
set.seed(817)
d <- data.frame(ResponseId=1:360,x=rep(c(-1,0,1),120),z=rep(c(0,1),each=180),y=factor(sample(c('No','Unsure','Yes'),360,TRUE),levels=c('No','Unsure','Yes')))
m <- fit_multinomial_checked(y~x+z,d)
c <- multinomial_components(m);X <- model.matrix(~x+z,d)
z <- multinomial_moments(c$beta,X,c$classes)
stopifnot(max(abs(z$estimate-colMeans(predict(m,type='probs'))))<1e-8)
b <- as.vector(t(c$beta));eps <- 1e-5
f <- function(v)multinomial_moments(matrix(v,nrow=nrow(c$beta),byrow=TRUE,dimnames=dimnames(c$beta)),X,c$classes)$estimate
G <- vapply(seq_along(b),function(j){a<-b;e<-b;a[j]<-a[j]+eps;e[j]<-e[j]-eps;(f(a)-f(e))/(2*eps)},numeric(3))
stopifnot(max(abs(z$gradient-G))<1e-7,max(abs(colSums(z$gradient)))<1e-10)
s <- multinomial_standardize(m,d,'z',c(0,1),0)
stopifnot(max(abs(tapply(s$probabilities$estimate,s$probabilities$level,sum)-1))<1e-10,
 abs(sum(s$contrasts$difference_pp[s$contrasts$level==1]))<1e-10)
# Independently finite-difference the paired contrast, including covariance.
f2 <- function(v){B<-matrix(v,nrow=nrow(c$beta),byrow=TRUE,dimnames=dimnames(c$beta));a<-d;e<-d;a$z<-1;e$z<-0;multinomial_moments(B,model.matrix(~x+z,a),c$classes)$estimate-multinomial_moments(B,model.matrix(~x+z,e),c$classes)$estimate}
H <- vapply(seq_along(b),function(j){a<-b;e<-b;a[j]<-a[j]+eps;e[j]<-e[j]-eps;(f2(a)-f2(e))/(2*eps)},numeric(3))
se <- sqrt(diag(H%*%c$V%*%t(H)))
stopifnot(max(abs(s$contrasts$se_pp[s$contrasts$level==1]/100-se))<1e-7)
small <- fit_multinomial_checked(y~x,d);other <- fit_multinomial_checked(y~z,d)
lr <- nested_comparison(small,m);stopifnot(lr$df==2,lr$statistic>=0)
stopifnot(inherits(try(nested_comparison(small,other),silent=TRUE),'try-error'))
changed <- d;changed$ResponseId <- changed$ResponseId+1L
stopifnot(inherits(try(nested_comparison(small,fit_multinomial_checked(y~x+z,changed)),silent=TRUE),'try-error'))
d$yb <- as.integer(d$y=='Yes');mb <- fit_binary_extension(yb~x+z,d)
a <- binary_scenarios(mb,d,list(list(z=0),list(z=1)))
cc <- probability_difference(a,2,1)
p0 <- d;p0$z<-0;p1<-d;p1$z<-1
stopifnot(abs(cc$difference_pp/100-(mean(predict(mb,p1,type='response'))-mean(predict(mb,p0,type='response'))))<1e-10)
cat('PASS: multinomial coefficient order, independent gradients/contrast covariance, nested eligibility and binary scenarios\n')
