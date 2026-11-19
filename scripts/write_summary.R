source('scripts/summary_utils.R')
rd <- function(name)readr::read_csv(paste0('tables/',name,'.csv'),show_col_types=FALSE)
t <- list(patterns=rd('joint_response_patterns'),probabilities=rd('adjusted_probabilities'),
 contrasts=rd('adjusted_contrasts'),cv=rd('cv_metrics'),adoption=rd('adoption_overall'),
 marginals=rd('attitude_trust_marginals'),cohorts=rd('cohort_flow'),sensitivities=rd('sensitivity_contrasts'))
writeLines(enc2utf8(chinese_summary(t)),'RESULTS_SUMMARY_ZH.md',useBytes=TRUE)
