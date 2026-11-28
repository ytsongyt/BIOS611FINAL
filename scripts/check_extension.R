source('config/extension.R')
x <- readRDS('derived_data/extension_cohorts.rds');m <- readRDS('models/extension_models.rds')
rd <- function(n)readr::read_csv(paste0('tables/',n,'.csv'),show_col_types=FALSE)
p <- rd('threat_multinomial_probabilities');z <- rd('threat_multinomial_contrasts')
stopifnot(all(p$n==nrow(x$threat)),all(p$estimate>=p$lower & p$estimate<=p$upper),
 all(p$lower>=0 & p$upper<=1),max(abs(tapply(p$estimate,p$level,sum)-1))<1e-9,
 max(abs(tapply(z$difference_pp,z$level,sum)))<1e-8)
stopifnot(identical(m$threat_M3$analysis_ids,x$threat$ResponseId),
 nrow(x$daily_tasks)==13773,nrow(x$daily_experience)==13170,
 all(complete.cases(x$daily_experience[c('AIComplex',names(FRUSTRATION_OPTIONS))])))
for(pair in list(c('oof_threat_multinomial','threat'),c('oof_trust_comparison','trust'))) {
 o <- readr::read_csv(paste0('derived_data/',pair[1],'.csv'),show_col_types=FALSE)
 d <- x[[pair[2]]]
 for(name in unique(o$model)) {
  a <- o[o$model==name,];stopifnot(!anyDuplicated(a$ResponseId),setequal(a$ResponseId,d$ResponseId))
 }
 for(k in 1:5) {
  a <- o[o$model=='Baseline' & o$fold==k,];b <- o[o$model=='Baseline' & o$fold!=k,]
  classes <- if(pair[2]=='threat')THREAT3_LEVELS else c('0','1')
  prior <- as.numeric(prop.table(table(factor(b$y,levels=classes))))
  P <- as.matrix(a[paste0('p',seq_along(classes))])
  stopifnot(max(abs(P-matrix(prior,nrow(a),length(prior),byrow=TRUE)))<1e-12)
 }
}
old <- readr::read_csv('derived_data/oof_predictions.csv',show_col_types=FALSE)
new <- readr::read_csv('derived_data/oof_trust_comparison.csv',show_col_types=FALSE)
new <- new[new$model=='Full',];new$p <- new$p2
source('scripts/extension_cv_utils.R');verify_legacy_oof(new,old)
jsonlite::write_json(list(status='PASS',checks=c('three-class sums and intervals','matched model cohorts','daily eligibility',
 'one OOF prediction per respondent/model','training-only baselines','original full-trust OOF equivalence')),
 'logs/check_extension.json',auto_unbox=TRUE,pretty=TRUE)
cat('PASS: extension statistical artifacts and model comparisons\n')
