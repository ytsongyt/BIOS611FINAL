validate_records <- function(d, required) {
  missing <- setdiff(required, names(d))
  if (length(missing)) stop('Missing required fields: ',paste(missing,collapse=', '))
  if (anyNA(d$ResponseId) || anyDuplicated(d$ResponseId)) stop('ResponseId must be present and unique')
  invisible(TRUE)
}
verify_hash <- function(path, expected) {
  if (!file.exists(path) || !identical(digest::digest(file=path,algo='sha256'),expected)) stop('Source hash mismatch: ',path)
  invisible(TRUE)
}
ensure_dirs <- function(...) for (p in c(...)) dir.create(p,recursive=TRUE,showWarnings=FALSE)
check_labels <- function(x, allowed, name) {
  unknown <- setdiff(unique(x[!is.na(x)]),allowed)
  if(length(unknown)) stop('Unknown ',name,' labels: ',paste(unknown,collapse=', '))
}
clean_survey <- function(d) {
  validate_records(d,c('ResponseId','MainBranch','Age','YearsCode','WorkExp','AISelect','AISent','AIAcc','AIThreat'))
  allowed <- list(AISelect=AISELECT_LEVELS,AISent=SENT_LEVELS,AIAcc=TRUST_DISPLAY,AIThreat=THREAT_LEVELS,MainBranch=BRANCH_LEVELS,Age=AGE_LEVELS)
  for(nm in names(allowed)) check_labels(d[[nm]],allowed[[nm]],nm)
  d$current_user <- ifelse(is.na(d$AISelect),NA,d$AISelect %in% USE_RAW)
  d$use_frequency <- factor(USE_LEVELS[match(d$AISelect,USE_RAW)],levels=USE_LEVELS)
  d$YearsCode <- suppressWarnings(as.numeric(d$YearsCode))
  valid <- !is.na(d$YearsCode) & is.finite(d$YearsCode) & d$YearsCode>=0 & d$YearsCode<=100 & d$YearsCode==floor(d$YearsCode)
  d$experience_invalid <- !is.na(d$YearsCode) & !valid
  d$YearsCode[!valid] <- NA_real_
  d$experience_extreme <- !is.na(d$YearsCode) & d$YearsCode>60
  d$coding_exp_group <- cut(d$YearsCode,breaks=c(-Inf,5,10,20,Inf),right=FALSE,labels=EXP_LEVELS)
  d$WorkExp <- suppressWarnings(as.numeric(d$WorkExp)) # NA is retained: zero years was instructed to be blank.
  d$trust_level <- factor(d$AIAcc,levels=TRUST_MODEL,ordered=FALSE)
  d$trust_binary <- ifelse(is.na(d$AIAcc),NA_integer_,as.integer(d$AIAcc %in% c('Somewhat trust','Highly trust')))
  d$distrust_binary <- ifelse(is.na(d$AIAcc),NA_integer_,as.integer(d$AIAcc %in% c('Somewhat distrust','Highly distrust')))
  d$favorable_binary <- ifelse(is.na(d$AISent),NA_integer_,as.integer(d$AISent %in% c('Favorable','Very favorable')))
  d$threat_binary <- ifelse(d$AIThreat %in% c('Yes','No'),as.integer(d$AIThreat=='Yes'),NA_integer_)
  d$MainBranch <- factor(d$MainBranch,levels=BRANCH_LEVELS)
  d$Age <- factor(d$Age,levels=AGE_LEVELS)
  d
}
make_cohorts <- function(d) {
  u <- !is.na(d$current_user) & d$current_user
  pair2 <- !is.na(d$AISent) & !is.na(d$AIAcc)
  pair4 <- !is.na(d$AIAcc) & !is.na(d$AIThreat)
  m1 <- u & !is.na(d$AIAcc) & !is.na(d$coding_exp_group) & !is.na(d$MainBranch)
  m2all <- m1 & !is.na(d$AIThreat)
  masks <- list(D0=rep(TRUE,nrow(d)),D1=!is.na(d$AISelect),U=u,D2=u & pair2,
    D2_all=pair2,D3=u & !is.na(d$AIAcc),M1=m1,D4=u & pair4,D4_all=pair4,
    M2=m2all & !is.na(d$threat_binary),M2_allthreat=m2all)
  lapply(masks,function(i)d[i,,drop=FALSE])
}
stable_file_writer <- function(path,writer) {
  ensure_dirs(dirname(path));tmp <- tempfile(pattern='.pending-',tmpdir=dirname(path))
  on.exit(unlink(tmp),add=TRUE)
  writer(tmp)
  same <- file.exists(path) && identical(digest::digest(file=path,algo='sha256'),digest::digest(file=tmp,algo='sha256'))
  if(!same && !file.rename(tmp,path)) stop('Cannot replace generated artifact: ',path)
  invisible(path)
}
write_csv_stable <- function(x,file,...) stable_file_writer(file,function(tmp)readr::write_csv(x,tmp,...))
saveRDS_stable <- function(object,file,...) stable_file_writer(file,function(tmp)saveRDS(object,tmp,...))
