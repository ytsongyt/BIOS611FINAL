status <- system2('python3','tests/test_extension_pipeline.py')
stopifnot(status==0)
