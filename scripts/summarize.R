source('config/analysis.R'); source('scripts/data_utils.R');source('scripts/summary_utils.R')
library(dplyr);library(tidyr)
ensure_dirs('tables')
c <- readRDS('derived_data/cohorts.rds')
use_map <- setNames(c('Monthly / infrequently','Weekly','Daily','Plan to use','No plans'),AISELECT_LEVELS)
write <- function(x,path)write_csv_stable(x,file.path('tables',path))
x <- c$D1
write(response_table(x,x$coding_exp_group,use_map[x$AISelect],'D1',unname(use_map)),'fig01_data.csv')
write(response_table(x,rep('All',nrow(x)),use_map[x$AISelect],'D1',unname(use_map)),'adoption_overall.csv')
write(response_table(c$D2,c$D2$AISent,c$D2$AIAcc,'D2',TRUST_DISPLAY),'fig02_data.csv')
write(response_table(c$D3,c$D3$use_frequency,c$D3$AIAcc,'D3',TRUST_DISPLAY),'fig03_data.csv')
write(response_table(c$D4,c$D4$AIAcc,c$D4$AIThreat,'D4',THREAT_LEVELS),'fig04_data.csv')
write(response_table(c$D2_all,c$D2_all$AISent,c$D2_all$AIAcc,'D2_all',TRUST_DISPLAY),'fig02_all_data.csv')
write(response_table(c$D4_all,c$D4_all$AIAcc,c$D4_all$AIThreat,'D4_all',THREAT_LEVELS),'fig04_all_data.csv')
pat <- bind_rows(
 pattern_summary(c$D3,'daily_distrust','D3',c$D3$use_frequency=='Daily',c$D3$distrust_binary==1),
 pattern_summary(c$D2,'favorable_distrust','D2',c$D2$favorable_binary==1,c$D2$distrust_binary==1),
 pattern_summary(c$D4,'trusting_threat_yes','D4',c$D4$trust_binary==1,c$D4$AIThreat=='Yes'))
write(pat,'joint_response_patterns.csv')
write(data.frame(cohort='D2',measure=c('Favorable / very favorable','Somewhat / highly trust'),
 n=c(sum(c$D2$favorable_binary),sum(c$D2$trust_binary)),denominator=nrow(c$D2)) %>% mutate(pct=100*n/denominator),'attitude_trust_marginals.csv')
print(pat)
