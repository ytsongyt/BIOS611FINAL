# Data provenance

The analysis uses the supplied Kaggle 2025 Stack Overflow Developer Survey release:
https://www.kaggle.com/datasets/aliaslam25/stack-overflow-developer-survey-2025

`archive.zip` is tracked in Git. `Rscript scripts/verify_data.R` checks its SHA-256,
extracts missing entries only, checks each entry, and verifies unique respondent IDs.
Existing extracted files are never silently replaced. The CSV and extracted PDF/schema
are ignored because the compressed source is sufficient to reproduce them.

The locked CSV has 49,191 rows and 172 columns. The official methodology page
https://survey.stackoverflow.co/2025/methodology reports 49,009 analysed responses.
The cause of this release/filter discrepancy has not been established. We do not
remove arbitrary rows or represent this release as identical to the official analysis
sample. All project counts use the locked local release. The field period is
May 29-June 23, 2025; recruitment was primarily through Stack Overflow channels.
Data attribution: Stack Overflow Developer Survey 2025, supplied via Kaggle.
Official survey data are published under ODbL 1.0; see https://survey.stackoverflow.co/.

`manifest.json` fixes the archive, entry hashes, dimensions and required fields.
No respondent free-text data are reproduced in the report.
