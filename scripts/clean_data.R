source('config/analysis.R'); source('scripts/data_utils.R')
ensure_dirs('derived_data','tables')
fields <- c('ResponseId','MainBranch','Age','YearsCode','WorkExp','AISelect','AISent','AIAcc','AIThreat')
d <- readr::read_csv('archive/survey_results_public.csv',na=c('NA',''),
 col_types=readr::cols(.default=readr::col_skip(),ResponseId=readr::col_integer(),MainBranch=readr::col_character(),
 Age=readr::col_character(),YearsCode=readr::col_double(),WorkExp=readr::col_double(),AISelect=readr::col_character(),
 AISent=readr::col_character(),AIAcc=readr::col_character(),AIThreat=readr::col_character()),progress=FALSE)
if(nrow(readr::problems(d))) stop('CSV parse problems; inspect source')
d <- clean_survey(d)
saveRDS_stable(d,'derived_data/survey_clean.rds')
