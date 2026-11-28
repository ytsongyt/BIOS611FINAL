parse_workflow_items <- function(data,items=TASK_ITEMS) {
  stopifnot(all(WORKFLOW_COLUMNS %in% names(data)))
  tokens <- lapply(data[WORKFLOW_COLUMNS],function(x)lapply(x,function(v)if(is.na(v))character()else unique(trimws(strsplit(v,';',fixed=TRUE)[[1]]))))
  out <- lapply(items,function(item) {
    hit <- vapply(tokens,function(col)vapply(col,function(x)item %in% x,logical(1)),logical(nrow(data)))
    if(is.null(dim(hit)))hit <- matrix(hit,nrow=nrow(data))
    n <- rowSums(hit)
    if(any(n>1))stop('Task assigned to multiple mutually exclusive workflow statuses: ',item)
    ifelse(n==0,NA_integer_,as.integer(rowSums(hit[,1:2,drop=FALSE])>0))
  })
  as.data.frame(out,check.names=FALSE)
}
code_frustrations <- function(x) {
  x <- trimws(x);x[!is.na(x) & !nzchar(x)] <- NA_character_
  tokens <- lapply(x,function(v)if(is.na(v))character()else unique(trimws(strsplit(v,';',fixed=TRUE)[[1]])))
  allowed <- c(unname(FRUSTRATION_OPTIONS),FRUSTRATION_NONE,FRUSTRATION_NONREGULAR,'Other (write in):')
  unknown <- setdiff(unique(unlist(tokens)),allowed)
  if(length(unknown))stop('Unknown frustration labels: ',paste(unknown,collapse='; '))
  has <- function(v)vapply(tokens,function(z)v %in% z,logical(1))
  flags <- lapply(FRUSTRATION_OPTIONS,has)
  any_specific <- Reduce(`|`,flags)
  none <- has(FRUSTRATION_NONE);nonregular <- has(FRUSTRATION_NONREGULAR)
  conflict <- none & (any_specific | has('Other (write in):'))
  skipped <- nonregular & !any_specific & !none & !has('Other (write in):')
  usable <- !is.na(x) & !conflict & !skipped
  out <- as.data.frame(lapply(flags,function(z)ifelse(usable,as.integer(z),NA_integer_)))
  out$frust_no_problem_conflict <- conflict
  out$frust_nonregular <- nonregular
  out$frust_unanswered <- is.na(x)
  out$frust_nonregular_only <- skipped
  out
}
add_extension_features <- function(base,extra) {
  stopifnot(!anyDuplicated(base$ResponseId),!anyDuplicated(extra$ResponseId),setequal(base$ResponseId,extra$ResponseId))
  extra <- extra[match(base$ResponseId,extra$ResponseId),,drop=FALSE]
  stopifnot(identical(base$ResponseId,extra$ResponseId))
  role <- rep(NA_character_,nrow(extra))
  role[!is.na(extra$DevType) & startsWith(extra$DevType,'Developer,')] <- 'Software development'
  for(g in names(ROLE_GROUPS))role[extra$DevType %in% ROLE_GROUPS[[g]]] <- g
  if(any(!is.na(extra$DevType) & is.na(role)))stop('Unmapped job role: ',paste(unique(extra$DevType[!is.na(extra$DevType) & is.na(role)]),collapse='; '))
  if(any(!is.na(extra$Employment) & !extra$Employment %in% EMPLOYMENT_LEVELS))stop('Unknown employment category')
  if(any(!is.na(extra$AIComplex) & !extra$AIComplex %in% COMPLEX_LEVELS))stop('Unknown complex-task category')
  d <- cbind(base,extra[setdiff(names(extra),'ResponseId')],parse_workflow_items(extra),code_frustrations(extra$AIFrustration))
  d$role_group <- factor(role,levels=ROLE_LEVELS)
  d$Employment <- factor(d$Employment,levels=EMPLOYMENT_LEVELS)
  d$AIComplex <- factor(d$AIComplex,levels=COMPLEX_LEVELS)
  d
}
