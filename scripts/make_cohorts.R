source('config/analysis.R'); source('scripts/data_utils.R')
library(dplyr); library(tidyr)
ensure_dirs('derived_data','tables')
d <- readRDS('derived_data/survey_clean.rds'); c <- make_cohorts(d)
saveRDS_stable(c,'derived_data/cohorts.rds')
parent <- c(D0='D0',D1='D0',U='D1',D2='U',D2_all='D0',D3='U',M1='D3',D4='U',D4_all='D0',M2='D4',M2_allthreat='D4')
flow <- bind_rows(lapply(names(c),function(nm)data.frame(cohort=nm,parent=parent[[nm]],n=nrow(c[[nm]]),parent_n=nrow(c[[parent[[nm]]]])))) %>% mutate(excluded=parent_n-n)
write_csv_stable(flow,'tables/cohort_flow.csv')
sel <- bind_rows(lapply(c('D2','D3','D4','M1','M2'),function(nm) {
  src <- if(nm %in% c('M1','M2')) parent[[nm]] else 'U'
  base <- c[[src]]; status <- ifelse(base$ResponseId %in% c[[nm]]$ResponseId,'Included','Excluded')
  bind_rows(lapply(c('coding_exp_group','MainBranch','use_frequency'),function(v){
    data.frame(source_cohort=src,target_cohort=nm,status=status,variable=v,level=ifelse(is.na(base[[v]]),'Missing',as.character(base[[v]]))) %>% count(source_cohort,target_cohort,status,variable,level,name='n') %>% group_by(source_cohort,target_cohort,status,variable) %>% mutate(pct=100*n/sum(n)) %>% ungroup()
  }))
}))
write_csv_stable(sel,'tables/selection_comparison.csv')
dict <- data.frame(variable=c('current_user','coding_exp_group','use_frequency','trust_level','trust_binary','distrust_binary','favorable_binary','threat_binary','WorkExp'),
 definition=c('AISelect equals one of three current Yes categories; missing remains NA','YearsCode valid integer 0-100; bins 0-4,5-9,10-19,20+; >60 flagged','Monthly/infrequently (reference),Weekly,Daily; only current users','Five nominal model levels; neutral reference; original order retained for plots','Somewhat/Highly trust=1; neutral/distrust=0; missing=NA','Somewhat/Highly distrust=1; neutral/trust=0; missing=NA','Favorable/Very favorable=1; other observed responses=0; missing=NA','Yes=1; No=0; unsure/missing=NA','Professional experience; blanks stay NA because zero was instructed to be blank'))
write_csv_stable(dict,'tables/variable_dictionary.csv')
print(flow)
