source('config/analysis.R');source('scripts/data_utils.R')
library(dplyr)
c <- readRDS('derived_data/cohorts.rds')
stopifnot(!anyDuplicated(c$D0$ResponseId))
for(nm in c('D2','D3','D4','M1','M2')) stopifnot(all(c[[nm]]$ResponseId %in% c$U$ResponseId))
for(nm in c('fig01','fig02','fig03','fig04')) {
 t <- readr::read_csv(paste0('tables/',nm,'_data.csv'),show_col_types=FALSE)
 g <- t %>% group_by(group) %>% summarise(pct=sum(pct),n=sum(n),den=first(denominator),.groups='drop')
 stopifnot(max(abs(g$pct-100))<1e-8,all(g$n==g$den))
}
p <- readr::read_csv('tables/joint_response_patterns.csv',show_col_types=FALSE)
stopifnot(all(p$numerator<=p$denominator),all(p$numerator==p$joint_n),all(p$estimate>=0 & p$estimate<=1))
stopifnot(p$numerator[p$pattern_id=='daily_distrust']==sum(c$D3$use_frequency=='Daily' & c$D3$distrust_binary==1))
stopifnot(p$denominator[p$pattern_id=='favorable_distrust']==sum(c$D2$favorable_binary==1))
a <- readr::read_csv('tables/adjusted_probabilities.csv',show_col_types=FALSE)
stopifnot(all(a$lower>=0 & a$upper<=1),all(a$estimate>=a$lower & a$estimate<=a$upper))
for(nm in c('trust','threat')) {
 m <- readRDS(paste0('models/',nm,'_glm.rds'));d <- c[[if(nm=='trust')'M1' else 'M2']]
 for(i in which(a$model==nm)) {
   nd <- d;v <- a$exposure[i];nd[[v]] <- factor(a$level[i],levels=levels(d[[v]]))
   stopifnot(abs(mean(predict(m,nd,type='response'))-a$estimate[i])<1e-9)
 }
}
o <- readr::read_csv('derived_data/oof_predictions.csv',show_col_types=FALSE)
stopifnot(!anyDuplicated(o$ResponseId),setequal(o$ResponseId,c$M1$ResponseId),!anyNA(o$p))
for(k in 1:5) stopifnot(!length(intersect(o$ResponseId[o$fold==k],o$ResponseId[o$fold!=k])))
meta <- jsonlite::fromJSON('source_data/manifest.json')
verify_hash('archive.zip',meta$archive_sha256)
ensure_dirs('logs')
jsonlite::write_json(list(status='PASS',checks=c('cohort subsets','percentages and denominators','paired overlap','standardized predictions','OOF coverage and disjoint folds','source checksum'),timestamp=as.character(Sys.time())),
 'logs/check_artifacts.json',pretty=TRUE,auto_unbox=TRUE)
writeLines(capture.output(sessionInfo()),'logs/session_info.txt')
cat('PASS: integrated analytical artifacts\n')
