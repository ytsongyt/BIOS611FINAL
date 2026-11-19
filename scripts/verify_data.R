source('scripts/data_utils.R')
ensure_dirs('archive','logs')
m <- jsonlite::fromJSON('source_data/manifest.json',simplifyVector=FALSE)
verify_hash('archive.zip',m$archive_sha256)
entries <- utils::unzip('archive.zip',list=TRUE)$Name
allowed <- vapply(m$entries,`[[`,character(1),'name')
if (!setequal(entries,allowed) || anyDuplicated(entries)) stop('Unexpected ZIP contents')
for (e in m$entries) {
  path <- file.path('archive',e$name)
  if (!file.exists(path)) utils::unzip('archive.zip',files=e$name,exdir='archive')
  verify_hash(path,e$sha256)
}
d <- readr::read_csv('archive/survey_results_public.csv',na=c('NA',''),
                     col_types=readr::cols_only(ResponseId=readr::col_integer()),progress=FALSE)
schema <- readr::read_csv('archive/survey_results_schema.csv',show_col_types=FALSE)
header <- names(readr::read_csv('archive/survey_results_public.csv',n_max=0,show_col_types=FALSE))
validate_records(d,'ResponseId')
if (!all(m$required_columns %in% header)) stop('Required CSV field missing')
if (nrow(d)!=m$expected_rows || length(header)!=m$expected_columns) stop('Locked dataset dimensions changed')
if (!all(setdiff(m$required_columns,'ResponseId') %in% schema$qname)) stop('Required schema question missing')
jsonlite::write_json(list(status='PASS',version=m$version,rows=nrow(d),columns=length(header),
                         unique_ids=length(unique(d$ResponseId)),archive_sha256=m$archive_sha256,
                         official_published_n=49009,version_discrepancy='Official LFS object matches local bytes; 49191 raw rows vs 49009 displayed results remains unexplained; no rows removed'),
                    'logs/data_validation.json',auto_unbox=TRUE,pretty=TRUE)
cat('PASS: source archive and entries verified; ',nrow(d),' unique records\n',sep='')
