knitr::opts_chunk$set(echo=FALSE,message=FALSE,warning=FALSE,fig.align='center',out.width='100%')
library(dplyr)
rd <- function(n)readr::read_csv(paste0('tables/',n,'.csv'),show_col_types=FALSE)
f <- rd('extension_cohort_flow');oldf <- rd('cohort_flow');mp <- rd('threat_multinomial_probabilities');mc <- rd('threat_multinomial_contrasts')
coef <- rd('extension_coefficients');lt <- rd('extension_nested_tests');ip <- rd('trust_interaction_contrasts')
qc <- rd('extension_qc_summary');
cv <- rd('extension_cv_comparisons');cth <- rd('cv_threat_multinomial');ctr <- rd('cv_trust_comparison')
pat <- rd('joint_response_patterns');marg <- rd('attitude_trust_marginals');ad <- rd('adoption_overall');tp <- rd('daily_task_contrasts')
legacy <- rd('model_coefficients');legacypr <- rd('adjusted_probabilities');legacyct <- rd('adjusted_contrasts')
num <- function(x)format(x,big.mark=',',trim=TRUE,scientific=FALSE)
pct <- function(x)sprintf('%.1f%%',100*x);one <- function(x)sprintf('%.1f',x);two <- function(x)sprintf('%.2f',x)
pval <- function(x)ifelse(x<.001,'<0.001',sprintf('%.3f',x))
n <- function(key)f$n[f$cohort==key];on <- function(key)oldf$n[oldf$cohort==key]
prob <- function(lev,outcome)mp[mp$level==lev & mp$outcome==outcome,]
diff <- function(lev,outcome)mc[mc$level==lev & mc$outcome==outcome,]
beta <- function(model,term)coef[coef$model==model & coef$term==term,]
gain <- function(outcome,reference,model)cv[cv$outcome==outcome & cv$reference==reference & cv$model==model,]
score <- function(tab,model,metric)tab[tab$model==model & tab$fold=='OOF pooled',][[metric]]
h <- diff('Highly trust','Yes');u <- diff('Highly trust',"I'm not sure");no <- diff('Highly trust','No')
hd <- diff('Highly distrust',"I'm not sure");db <- beta('daily_tasks','task_debug')
vp <- beta('daily_experience','AIComplexVery poor at handling complex tasks');fr <- beta('daily_experience','frust_debug_time')
inter <- lt[lt$large=='trust_interaction',];tradd <- lt[lt$small=='threat_M1' & lt$large=='threat_M3',]
fy <- pat[pat$pattern_id=='favorable_distrust',];dy <- pat[pat$pattern_id=='daily_distrust',]
gt <- gain('Threat (3 categories)','Baseline','M3');gi <- gain('Accuracy trust (binary)','Full','Interaction')
ld <- legacypr[legacypr$model=='trust' & legacypr$level=='Daily',];lm <- legacypr[legacypr$model=='trust' & legacypr$level=='Monthly / infrequently',]
lc <- legacyct[legacyct$model=='trust' & legacyct$level=='Daily',]
fig_file <- function(name)normalizePath(paste0('figures/',name,if(knitr::is_latex_output())'.pdf' else '.png'),mustWork=TRUE)
page <- function()if(knitr::is_latex_output())cat('\\newpage\n')
fp <- rd('daily_frustration_contrasts');fpr <- rd('daily_frustration_probabilities')
fb <- fp[fp$variable=='frust_debug_time',]
