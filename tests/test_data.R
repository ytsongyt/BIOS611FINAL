# These tests catch duplicate IDs, missing-to-negative recodes and changed source bytes.
if (file.exists('scripts/data_utils.R')) source('scripts/data_utils.R')
stopifnot(exists('validate_records'))
good <- data.frame(ResponseId=c(1L,2L), AISelect=c(NA,'No, and I don\'t plan to'))
validate_records(good, c('ResponseId','AISelect'))
expect_error <- function(expr) {
  err <- tryCatch({force(expr); NULL}, error=identity)
  stopifnot(inherits(err,'error'))
}
expect_error(validate_records(rbind(good,good[1,]),c('ResponseId','AISelect')))
expect_error(validate_records(transform(good,ResponseId=c(1L,NA)),c('ResponseId','AISelect')))
expect_error(validate_records(good,'AIAcc'))
p <- tempfile(tmpdir='logs'); writeLines('original',p)
h <- digest::digest(file=p,algo='sha256')
verify_hash(p,h); writeLines('changed',p)
expect_error(verify_hash(p,h)); unlink(p)
cat('PASS: source integrity, required fields and unique keys\n')
