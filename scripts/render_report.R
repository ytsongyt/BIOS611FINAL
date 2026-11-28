main <- function() {
  args <- commandArgs(trailingOnly=TRUE); format <- if(length(args))args[1] else 'pdf'
  document <- if(length(args)>1)args[2] else 'report'
  stopifnot(format %in% c('pdf','html'),document %in% c('report','supplement'))
  dir.create('logs/locks',recursive=TRUE,showWarnings=FALSE)
  lock <- 'logs/locks/render.lock'; acquired <- FALSE
  for(i in seq_len(3000)) {
    if(dir.create(lock,showWarnings=FALSE)) {acquired <- TRUE;break}
    Sys.sleep(.2)
  }
  if(!acquired) stop('Timed out waiting for report renderer')
  on.exit(unlink(lock,recursive=TRUE),add=TRUE)
  intermediate <- file.path('logs',paste0('render-',document,'-',format))
  dir.create(intermediate,recursive=TRUE,showWarnings=FALSE)
  if(!rmarkdown::pandoc_available()) {
    p <- '/Applications/RStudio.app/Contents/Resources/app/quarto/bin/tools'
    if(file.exists(file.path(p,'pandoc'))) Sys.setenv(RSTUDIO_PANDOC=p)
  }
  stopifnot(rmarkdown::pandoc_available())
  rmarkdown::render(paste0(document,'.Rmd'),output_format=if(format=='pdf')'pdf_document' else 'html_document',
    output_file=paste0(document,'.',format),output_dir=getwd(),intermediates_dir=intermediate,
    quiet=TRUE,envir=new.env(parent=globalenv()))
}
main()
