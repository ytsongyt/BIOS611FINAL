source('config/analysis.R');source('config/extension.R');source('scripts/data_utils.R')
source('scripts/model_utils.R');source('scripts/extension_model_utils.R')
library(dplyr)
c <- readRDS('derived_data/extension_cohorts.rds')
models <- list();diagnostics <- list();coeff <- list();tests <- list()
record <- function(name,m,d) {
  models[[name]] <<- m
  multi <- inherits(m,'multinom')
  z <- if(multi)multinomial_coefficients(m)else broom::tidy(m) %>% mutate(OR=exp(estimate),lower=exp(estimate-1.96*std.error),upper=exp(estimate+1.96*std.error))
  coeff[[name]] <<- mutate(z,model=name,n=nrow(d))
  probs <- if(multi)predict(m,type='probs')else fitted(m)
  diagnostics[[name]] <<- data.frame(model=name,n=nrow(d),logLik=as.numeric(logLik(m)),df=attr(logLik(m),'df'),AIC=AIC(m),
    converged=if(multi)m$convergence==0 else m$converged,max_se=max(sqrt(diag(vcov(m)))),
    min_prediction=min(probs),max_prediction=max(probs))
  cat('Fitted',name,'n =',nrow(d),'\n');flush.console()
}
for(nm in names(THREAT_FORMULAS))record(paste0('threat_',nm),fit_multinomial_checked(THREAT_FORMULAS[[nm]],c$threat),c$threat)
for(pair in list(c('M0','M1'),c('M0','M2'),c('M1','M3'),c('M2','M3'),c('M0','M3'))) {
  a <- paste0('threat_',pair[1]);b <- paste0('threat_',pair[2])
  tests[[paste(a,b)]] <- mutate(nested_comparison(models[[a]],models[[b]]),small=a,large=b)
}
s <- multinomial_standardize(models$threat_M3,c$threat,'trust_level',TRUST_DISPLAY,TRUST_MODEL[1])
write_csv_stable(s$probabilities,'tables/threat_multinomial_probabilities.csv')
write_csv_stable(s$contrasts,'tables/threat_multinomial_contrasts.csv')
# Same primary model, with frequency contrasted while retaining the observed trust distribution.
sf <- multinomial_standardize(models$threat_M3,c$threat,'use_frequency',USE_LEVELS,USE_LEVELS[1])
write_csv_stable(sf$probabilities,'tables/threat_frequency_probabilities.csv')
write_csv_stable(sf$contrasts,'tables/threat_frequency_contrasts.csv')
for(nm in c('daily_background','daily_tasks','daily_common_background','daily_common_tasks','daily_experience','daily_experience_consistent')) {
  d <- c[[if(grepl('^daily_common',nm))'daily_experience' else nm]]
  f <- if(nm %in% c('daily_background','daily_common_background'))DAILY_BACKGROUND else if(nm %in% c('daily_tasks','daily_common_tasks'))DAILY_TASK_FORMULA else DAILY_EXPERIENCE_FORMULA
  record(nm,fit_binary_extension(f,d),d)
}
for(pair in list(c('daily_common_background','daily_common_tasks'),c('daily_common_tasks','daily_experience'))) {
  tests[[paste(pair,collapse=' ')]] <- mutate(nested_comparison(models[[pair[1]]],models[[pair[2]]]),small=pair[1],large=pair[2])
}
# Task associations are the focal daily-user characterization, not the secondary experience block.
taskp <- taskc <- list()
for(v in names(TASK_ITEMS)) {
  z <- binary_scenarios(models$daily_tasks,c$daily_tasks,list(setNames(list(0),v),setNames(list(1),v)))
  taskp[[v]] <- mutate(z$probabilities,task=v,current_use=c(0,1))
  taskc[[v]] <- mutate(probability_difference(z,2,1),task=v,n=nrow(c$daily_tasks))
}
write_csv_stable(bind_rows(taskp),'tables/daily_task_probabilities.csv')
write_csv_stable(bind_rows(taskc),'tables/daily_task_contrasts.csv')
mi <- fit_binary_extension(TRUST_INTERACTION_FORMULA,c$trust)
record('trust_interaction',mi,c$trust)
m0 <- mark_analysis(readRDS('models/trust_glm.rds'),c$trust,'binomial')
tests$trust_interaction <- mutate(nested_comparison(m0,mi),small='trust_additive',large='trust_interaction')
grid <- expand.grid(use_frequency=USE_LEVELS,coding_exp_group=EXP_LEVELS,stringsAsFactors=FALSE)
scenarios <- lapply(seq_len(nrow(grid)),function(i)as.list(grid[i,]))
z <- binary_scenarios(mi,c$trust,scenarios)
probs <- bind_cols(grid,z$probabilities)
contrast <- bind_rows(lapply(EXP_LEVELS,function(g)bind_rows(lapply(USE_LEVELS[-1],function(v) {
 i <- which(grid$use_frequency==v & grid$coding_exp_group==g);j <- which(grid$use_frequency==USE_LEVELS[1] & grid$coding_exp_group==g)
 mutate(probability_difference(z,i,j),coding_exp_group=g,level=v,reference=USE_LEVELS[1],n=nrow(c$trust))
}))))
write_csv_stable(probs,'tables/trust_interaction_probabilities.csv')
write_csv_stable(contrast,'tables/trust_interaction_contrasts.csv')
write_csv_stable(bind_rows(coeff),'tables/extension_coefficients.csv')
write_csv_stable(bind_rows(diagnostics),'tables/extension_model_diagnostics.csv')
write_csv_stable(bind_rows(tests),'tables/extension_nested_tests.csv')
write_csv_stable(c$threat %>% count(use_frequency,coding_exp_group,MainBranch,trust_level,.drop=FALSE),'tables/threat_multinomial_support.csv')
saveRDS_stable(models,'models/extension_models.rds')
cat('PASS: extension models and covariance-aware estimates\n')
print(s$contrasts[s$contrasts$level=='Highly trust',])
print(bind_rows(tests))
