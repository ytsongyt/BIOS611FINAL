files <- list.files('tests',pattern='^test_.*[.]R$',full.names=TRUE)
for(f in files) {cat('\n',f,'\n');sys.source(f,envir=new.env(parent=globalenv()))}
cat('\nPASS: all ',length(files),' behavioural test files\n',sep='')
