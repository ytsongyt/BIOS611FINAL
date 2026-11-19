args <- commandArgs(trailingOnly=TRUE); format <- if(length(args))args[1] else 'pdf'
if(!rmarkdown::pandoc_available()) {
 p <- '/Applications/RStudio.app/Contents/Resources/app/quarto/bin/tools'
 if(file.exists(file.path(p,'pandoc'))) Sys.setenv(RSTUDIO_PANDOC=p)
}
stopifnot(rmarkdown::pandoc_available())
rmarkdown::render('report.Rmd',output_format=if(format=='pdf')'pdf_document' else 'html_document',output_file=paste0('report.',format),quiet=TRUE,envir=new.env(parent=globalenv()))
