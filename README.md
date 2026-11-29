# AI Engagement, Accuracy Trust, and Perceived Job Threat

Repository: [ytsongyt/BIOS611FINAL](https://github.com/ytsongyt/BIOS611FINAL).

Reports: [Main report (PDF)](report.pdf) | [Supplementary methods and results (PDF)](supplement.pdf).

A BIOS 611 project analysing the 2025 Stack Overflow Developer Survey. Four main
figures examine AI-use frequency and accuracy trust, paired attitudes and
reported daily-user experiences, three-category career threat, and predictive
model comparisons. Results describe associations within a voluntary survey;
they do not identify causal effects or represent all developers.

## Data

The repository includes `archive.zip` (about 17 MiB). No Kaggle account or live
data download is required to rebuild the reports. `make data-check` verifies
SHA-256, extracts missing files under `archive/`, and checks respondent identity
and dimensions. Existing source files are not silently overwritten.

The supplied data came from [Kaggle](https://www.kaggle.com/datasets/aliaslam25/stack-overflow-developer-survey-2025).
The CSV's SHA-256 matches the object in the
[official 2025 survey archive](https://github.com/StackExchange/Survey/tree/main/packages/archive/2025).
The raw file contains 49,191 records and 172 variables; the official methodology
page reports 49,009 analysed responses. The cause of this difference remains
unestablished, and no records are removed merely to match the published count.
See `source_data/manifest.json`, `source_data/upstream_comparison.json`, and
`source_data/README.md` for provenance, checksums, and attribution.

## Build the reports with Docker

Start Docker, then run:

```bash
git clone https://github.com/ytsongyt/BIOS611FINAL.git
cd BIOS611FINAL
docker build --platform linux/amd64 -t bios611-ai-survey .
docker run --rm --platform linux/amd64 -v "$PWD":/project -w /project bios611-ai-survey make -j2 all
```

This builds `report.pdf`, `report.html`, `supplement.pdf`, and `supplement.html`,
together with their data, models, tables, figures, and analytical checks. The
volume mount saves outputs in the repository directory. The Docker image
includes the source archive, Pandoc, LaTeX, and the R dependencies; its default
command is `make report.pdf`. AMD64 runs through Docker emulation on ARM Macs.
Image construction requires network access to retrieve software dependencies;
analysis and report generation use the included data archive.

To build only the main PDF, replace `make -j2 all` with `make report.pdf`.
For a clean rebuild, run `make clean` inside the same container before building.
`clean` preserves code, the source ZIP, extracted source data, and provenance.

## Reports and analytical outputs

- `report.Rmd`: main English report with Background, Methods, Results, Discussion,
  references, four numbered analytical figures, and an unnumbered sample flow.
- `supplement.Rmd`: supplementary data definitions, missingness, specifications,
  estimates, model comparisons, sensitivity analyses, and two supplementary figures.
- `figures/fig01_frequency_experience`: observed and standardized accuracy trust
  by AI-use frequency.
- `figures/fig02_paired_daily`: paired attitudes and task/frustration probability
  differences among daily users.
- `figures/fig03_threat_multinomial`: standardized No, Unsure, and Yes job-threat
  probabilities and contrasts against neutral accuracy trust.
- `figures/fig04_model_comparison`: matched-fold held-out log-loss comparisons.
- `derived_data/`, `tables/`, and `models/`: analysis populations, fitted models,
  complete estimates, diagnostics, sensitivity results, and out-of-fold predictions.
- `logs/`: source validation, integrated analytical checks, figure geometry checks,
  and the actual R runtime record.

Figures are generated as vector PDFs for the PDF reports and PNGs for HTML.
The main and supplementary PDFs are included in Git for convenient reading.
Other generated outputs are ignored by Git. All reports and analytical artifacts
can be rebuilt from the included source data.

## Analysis and developer workflow

The whole project is organised as a Makefile. Short scripts separate source
verification, cleaning, population definitions, summaries, model fitting,
cross-validation, figure generation, and report rendering.
`config/analysis.R` and `config/extension.R` fix categories, reference groups,
formulas, feature definitions, and seeds. `tests/` checks the analysis and build
dependencies. Report rendering reads completed artifacts without refitting models.
Shared multi-output stages use directory locks and preserve timestamps for
content-identical outputs during missing-file recovery.

```bash
make data-check        # verify source data and extract missing entries
make models            # fit the binary and multinomial association models
make extensions        # additional populations, models, and matched five-fold CV
make figures           # main and supplementary report figures
make test              # behavioural analysis and dependency tests
make check             # tests and integrated analytical checks
make report.pdf        # build required artifacts and render the main PDF
make report.html       # render the main HTML
make supplement.pdf    # render the supplementary PDF
make supplement.html   # render the supplementary HTML
```

Local execution requires the R packages in `renv.lock`, Pandoc, and XeLaTeX.
Docker is the canonical build environment. The base image is pinned by digest,
and `renv.lock` fixes the R 4.6.1 dependency environment. TeX packages are installed
from the live TeX Live 2026 repository, so future PDFs need not be byte-identical.
`scripts/render_report.R` can also detect Pandoc in a standard macOS RStudio
installation for local builds.

The main threat model retains No, Unsure, and Yes among 25,590 complete-case
current users. The binary trust model uses 25,852 respondents. Daily-user and
interaction analyses are exploratory. Standardized probability differences and
conditional odds/category-relative ratios describe concurrent associations.
Nested comparisons use identical respondents. Models within each prediction
outcome share five held-out folds, with prevalence baselines estimated using
training respondents only. Multiclass and binary Brier scores use different
scales and should not be compared across outcomes.

## Verify a clean build

From a new clone, build the Docker image and run the commands above. After
`make -j2 all`, run:

```bash
docker run --rm --platform linux/amd64 -v "$PWD":/project -w /project bios611-ai-survey make -q all
```

Exit status 0 means no output needs rebuilding. Editing a figure script rebuilds
its graphic and dependent reports. Deleting a generated table recreates its
producing stage. `make check` verifies source integrity, eligibility, estimates,
uncertainty calculations, out-of-fold coverage, and model-comparison arithmetic.
