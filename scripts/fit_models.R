source('config/analysis.R');source('scripts/data_utils.R');source('scripts/model_utils.R');source('scripts/summary_utils.R')
library(dplyr)
ensure_dirs('models','tables')
c <- readRDS('derived_data/cohorts.rds')
coeff <- probs <- contrasts <- diagnostics <- raw <- support <- list()
run <- function(name,d,formula,exposure,reference,conditioning,primary=FALSE) {
  m <- fit_checked(formula,d)
  levs <- levels(d[[exposure]])
  levs <- levs[levs %in% as.character(d[[exposure]])]
  z <- standardized_predictions(m,d,exposure,levs,reference)
  meta <- function(x) mutate(x,model=name,cohort=if(primary)if(name=='trust')'M1' else 'M2' else name,conditioning=conditioning)
  probs[[name]] <<- meta(z$probabilities);contrasts[[name]] <<- meta(z$contrasts)
  coeff[[name]] <<- broom::tidy(m) %>% mutate(model=name,OR=exp(estimate),lower=exp(estimate-1.96*std.error),upper=exp(estimate+1.96*std.error),n=nrow(d))
  y <- model.response(model.frame(m))
  diagnostics[[name]] <<- data.frame(model=name,n=nrow(d),events=sum(y),converged=m$converged,
    max_abs_beta=max(abs(coef(m))),max_se=max(sqrt(diag(vcov(m)))),min_prediction=min(fitted(m)),max_prediction=max(fitted(m)),AIC=AIC(m))
  if(primary) {
    saveRDS(m,paste0('models/',name,'_glm.rds'))
    raw[[name]] <<- response_table(d,d[[exposure]],ifelse(y==1,'Yes','No'),if(name=='trust')'M1' else 'M2',c('No','Yes')) %>% mutate(model=name)
    counts <- d %>% count(use_frequency,coding_exp_group,MainBranch,trust_level,.drop=FALSE)
    support[[name]] <<- mutate(counts,model=name)
  }
  invisible(m)
}
run('trust',c$M1,FORMULA_TRUST,'use_frequency',USE_LEVELS[1],'Current users with observed trust and valid covariates',TRUE)
run('threat',c$M2,FORMULA_THREAT,'trust_level',TRUST_MODEL[1],'Current users with definitive Yes/No threat answers and valid covariates',TRUE)
for(target in c('trust','threat')) {
  d <- c[[if(target=='trust')'M1' else 'M2']]
  f <- if(target=='trust')FORMULA_TRUST else FORMULA_THREAT
  exposure <- if(target=='trust')'use_frequency' else 'trust_level'
  ref <- if(target=='trust')USE_LEVELS[1] else TRUST_MODEL[1]
  cond <- if(target=='trust')'Current users; observed trust' else 'Current users; definitive Yes/No threat'
  pro <- d[d$MainBranch==BRANCH_LEVELS[1],,drop=FALSE]
  run(paste0(target,'_professional'),pro,update(f,.~.-MainBranch),exposure,ref,cond)
  run(paste0(target,'_experience_le60'),d[!d$experience_extreme,,drop=FALSE],f,exposure,ref,cond)
  age <- d[!is.na(d$Age) & d$Age!='Prefer not to say',,drop=FALSE]
  run(paste0(target,'_plus_age'),age,update(f,.~.+Age),exposure,ref,cond)
  work <- d[!is.na(d$WorkExp) & d$WorkExp>=0 & d$WorkExp<=100 & d$WorkExp==floor(d$WorkExp),,drop=FALSE]
  work$coding_exp_group <- cut(work$WorkExp,breaks=c(-Inf,5,10,20,Inf),right=FALSE,labels=EXP_LEVELS)
  run(paste0(target,'_work_experience'),work,f,exposure,ref,paste(cond,'WorkExp replaces coding experience; blank zero years not imputed'))
}
u <- c$M2_allthreat
u$threat_binary <- as.integer(u$AIThreat=='Yes')
run('threat_yes_vs_rest',u,FORMULA_THREAT,'trust_level',TRUST_MODEL[1],'Current users; Yes vs No/unsure')
u$threat_binary <- as.integer(u$AIThreat=='No')
run('threat_no_vs_rest',u,FORMULA_THREAT,'trust_level',TRUST_MODEL[1],'Current users; No vs Yes/unsure')
write <- function(x,p)readr::write_csv(x,paste0('tables/',p))
primary <- c('trust','threat')
write(bind_rows(coeff[primary]),'model_coefficients.csv')
write(bind_rows(probs[primary]),'adjusted_probabilities.csv')
write(bind_rows(contrasts[primary]),'adjusted_contrasts.csv')
write(bind_rows(diagnostics[primary]),'model_diagnostics.csv')
write(bind_rows(raw),'model_sample_descriptives.csv')
write(bind_rows(support),'model_support_counts.csv')
write(bind_rows(probs[setdiff(names(probs),primary)]),'sensitivity_probabilities.csv')
write(bind_rows(contrasts[setdiff(names(contrasts),primary)]),'sensitivity_contrasts.csv')
write(bind_rows(diagnostics[setdiff(names(diagnostics),primary)]),'sensitivity_diagnostics.csv')
write(bind_rows(coeff[setdiff(names(coeff),primary)]),'sensitivity_coefficients.csv')
print(bind_rows(probs[primary]));print(bind_rows(contrasts[primary]))
