stopifnot('Extension feature helpers must exist'=file.exists('scripts/extension_data_utils.R'))
source('config/analysis.R');source('config/extension.R');source('scripts/extension_data_utils.R')
x <- as.data.frame(setNames(rep(list(rep(NA_character_,4)),length(WORKFLOW_COLUMNS)),WORKFLOW_COLUMNS),check.names=FALSE)
x[[WORKFLOW_COLUMNS[1]]][2] <- 'Writing code'
x[[WORKFLOW_COLUMNS[4]]][3] <- 'Writing code'
x[[WORKFLOW_COLUMNS[3]]][4] <- 'Writing code'
z <- parse_workflow_items(x)
stopifnot(is.na(z$task_write[1]),z$task_write[2]==1,z$task_write[3]==0,z$task_write[4]==0,
 all(is.na(z$task_debug)))
x[[WORKFLOW_COLUMNS[2]]][2] <- 'Writing code'
stopifnot(inherits(try(parse_workflow_items(x),silent=TRUE),'try-error'))
p <- unname(FRUSTRATION_OPTIONS[1]);none <- FRUSTRATION_NONE;nonregular <- FRUSTRATION_NONREGULAR
f <- code_frustrations(c(NA,none,p,paste(none,p,sep=';'),nonregular,paste(nonregular,p,sep=';')))
stopifnot(is.na(f$frust_almost_right[1]),f$frust_almost_right[2]==0,f$frust_almost_right[3]==1,
 is.na(f$frust_almost_right[4]),f$frust_no_problem_conflict[4],is.na(f$frust_almost_right[5]),
 f$frust_nonregular[5],f$frust_almost_right[6]==1)
stopifnot(inherits(try(code_frustrations('unrecognized answer'),silent=TRUE),'try-error'))
cat('PASS: missing/plan/current workflow states, conflicting matrix answers and frustration eligibility\n')

# Other is a problem answer too; contradictory none/other must stay unknown.
f <- code_frustrations(c(paste('Other (write in):',FRUSTRATION_NONE,sep=';'),'Other (write in):','', '  '))
stopifnot(f$frust_no_problem_conflict[1],all(is.na(f[1,names(FRUSTRATION_OPTIONS)])),
 all(f[2,names(FRUSTRATION_OPTIONS)]==0),all(is.na(f[3,names(FRUSTRATION_OPTIONS)])),
 all(is.na(f[4,names(FRUSTRATION_OPTIONS)])),all(f$frust_unanswered[3:4]))
