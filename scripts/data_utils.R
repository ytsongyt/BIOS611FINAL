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
