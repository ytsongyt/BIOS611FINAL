# Post-estimation only: reuse the saved fit; never fit/update a model here.
source('config/analysis.R');source('config/extension.R');source('scripts/data_utils.R')
source('scripts/model_utils.R');source('scripts/extension_model_utils.R')
library(dplyr)
m <- readRDS('models/extension_models.rds')$daily_experience
d <- readRDS('derived_data/extension_cohorts.rds')$daily_experience
stopifnot(identical(m$analysis_ids,d$ResponseId),nrow(d)==13170)
labels <- c(frust_almost_right='Almost-correct outputs',frust_debug_time='Debugging burden',
 frust_understanding='Difficult to understand',frust_confidence='Reduced own confidence')
stopifnot(setequal(names(labels),names(FRUSTRATION_OPTIONS)))
probs <- contrasts <- list()
for(v in names(FRUSTRATION_OPTIONS)) {
 z <- binary_scenarios(m,d,list(setNames(list(0),v),setNames(list(1),v)))
 result <- probability_difference(z,2,1)
 # Independently check predictions and a finite-difference contrast gradient.
 nd0 <- nd1 <- d;nd0[[v]] <- 0;nd1[[v]] <- 1
 p0 <- predict(m,nd0,type='response');p1 <- predict(m,nd1,type='response')
 stopifnot(max(abs(z$probabilities$estimate-c(mean(p0),mean(p1))))<1e-12)
 X0 <- model.matrix(delete.response(terms(m)),nd0,contrasts.arg=m$contrasts,xlev=m$xlevels)[,names(coef(m)),drop=FALSE]
 X1 <- model.matrix(delete.response(terms(m)),nd1,contrasts.arg=m$contrasts,xlev=m$xlevels)[,names(coef(m)),drop=FALSE]
 eta0 <- drop(X0%*%coef(m));eta1 <- drop(X1%*%coef(m));eps <- 1e-6
 g <- vapply(seq_along(coef(m)),function(j) {
  plus <- mean(plogis(eta1+eps*X1[,j]))-mean(plogis(eta0+eps*X0[,j]))
  minus <- mean(plogis(eta1-eps*X1[,j]))-mean(plogis(eta0-eps*X0[,j]))
  (plus-minus)/(2*eps)
 },numeric(1))
 se <- sqrt(drop(g%*%vcov(m)%*%g))
 stopifnot(abs(result$difference_pp-100*mean(p1-p0))<1e-10,abs(result$se_pp-100*se)<1e-5)
 probs[[v]] <- mutate(z$probabilities,variable=v,label=unname(labels[v]),flag=c(0L,1L),model='daily_experience')
 contrasts[[v]] <- mutate(result,variable=v,label=unname(labels[v]),reference=0L,level=1L,n=nrow(d),model='daily_experience')
}
write_csv_stable(bind_rows(probs),'tables/daily_frustration_probabilities.csv')
write_csv_stable(bind_rows(contrasts),'tables/daily_frustration_contrasts.csv')
cat('PASS: saved-model predictions and independent finite-difference contrast SEs; no model fitting\n')
print(bind_rows(contrasts))
