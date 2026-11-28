source('config/analysis.R');source('config/extension.R');source('scripts/data_utils.R');source('scripts/extension_data_utils.R')
library(dplyr)
c <- readRDS('derived_data/cohorts.rds')
fields <- c('ResponseId','DevType','Employment','Industry','RemoteWork','AIComplex','AIFrustration',WORKFLOW_COLUMNS)
e <- readr::read_csv('archive/survey_results_public.csv',col_select=all_of(fields),
 col_types=readr::cols(.default=readr::col_character(),ResponseId=readr::col_integer()),na=c('NA',''),progress=FALSE)
if(nrow(readr::problems(e)))stop('Parse problems in extension columns')
d <- add_extension_features(c$D0,e)
daily <- d[!is.na(d$use_frequency) & d$use_frequency=='Daily' & !is.na(d$distrust_binary),,drop=FALSE]
bg <- daily[complete.cases(daily[c('coding_exp_group','Employment','role_group')]),,drop=FALSE]
tasks <- bg[complete.cases(bg[names(TASK_ITEMS)]),,drop=FALSE]
experience <- tasks[complete.cases(tasks[c('AIComplex',names(FRUSTRATION_OPTIONS))]),,drop=FALSE]
q <- list(trust=c$M1,threat=c$M2_allthreat,daily_observed=daily,daily_background=bg,daily_tasks=tasks,
 daily_experience=experience,daily_experience_consistent=experience[!experience$frust_nonregular,,drop=FALSE])
q$threat$AIThreat <- factor(q$threat$AIThreat,levels=THREAT3_LEVELS)
for(nm in names(q))stopifnot(!anyDuplicated(q[[nm]]$ResponseId))
stopifnot(nrow(q$trust)==25852,nrow(q$threat)==25590,nrow(daily)==15662,nrow(bg)==15480,nrow(tasks)==13773)
saveRDS_stable(q,'derived_data/extension_cohorts.rds')
flow <- bind_rows(lapply(names(q),function(nm)data.frame(cohort=nm,n=nrow(q[[nm]]),events=if(grepl('^daily',nm))sum(q[[nm]]$distrust_binary)else NA_integer_)))
write_csv_stable(flow,'tables/extension_cohort_flow.csv')
avars <- c('coding_exp_group','Employment','role_group','AIComplex','AIFrustration','Industry','RemoteWork',names(TASK_ITEMS),names(FRUSTRATION_OPTIONS))
a <- bind_rows(lapply(avars,function(v)data.frame(variable=v,available=sum(!is.na(daily[[v]])),denominator=nrow(daily)))) %>% mutate(pct=100*available/denominator)
write_csv_stable(a,'tables/extension_availability.csv')
qc <- daily[c('ResponseId','frust_no_problem_conflict','frust_nonregular','frust_unanswered','frust_nonregular_only')]
write_csv_stable(qc,'tables/extension_response_flags.csv')
qcsummary <- data.frame(flag=names(qc)[-1],n=vapply(qc[-1],sum,numeric(1)),denominator=nrow(qc))
write_csv_stable(qcsummary,'tables/extension_qc_summary.csv')
vars <- c('coding_exp_group','Employment','role_group','AIComplex',names(TASK_ITEMS),names(FRUSTRATION_OPTIONS))
desc <- bind_rows(lapply(vars,function(v) {
 x <- data.frame(variable=v,level=ifelse(is.na(daily[[v]]),'Missing',as.character(daily[[v]])),distrust=daily$distrust_binary)
 x %>% group_by(variable,level) %>% summarise(n=n(),explicit_distrust=sum(distrust),.groups='drop') %>% mutate(pct_distrust=100*explicit_distrust/n)
}))
write_csv_stable(desc,'tables/daily_descriptives.csv')
sel <- bind_rows(lapply(c('daily_tasks','daily_experience'),function(target) {
 included <- bg$ResponseId %in% q[[target]]$ResponseId
 bind_rows(lapply(c('coding_exp_group','Employment','role_group'),function(v)data.frame(target=target,status=ifelse(included,'Included','Excluded'),variable=v,level=as.character(bg[[v]])) %>% count(target,status,variable,level,name='n')))
}))
write_csv_stable(sel,'tables/extension_selection.csv')
t <- daily[!is.na(daily$AIThreat),,drop=FALSE] %>% mutate(accuracy_group=ifelse(distrust_binary==1,'Explicit distrust','Neutral / trust')) %>% count(accuracy_group,AIThreat,name='n') %>% group_by(accuracy_group) %>% mutate(denominator=sum(n),pct=100*n/denominator) %>% ungroup()
write_csv_stable(t,'tables/daily_threat_descriptives.csv')
print(flow);print(qcsummary)
