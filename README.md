# AI use, accuracy trust and perceived job threat

A BIOS 611 project analysing the 2025 Stack Overflow Developer Survey. Four
figures connect adoption, paired sentiment/trust responses, use-frequency
associations and perceived career threat. All results are descriptive or
associational within an opt-in survey. No causal or population-representative
claims are made.

## Data

The Git repository includes `archive.zip` (about 17 MiB). No Kaggle account is
needed to rebuild. `make data-check` verifies SHA-256, extracts missing source
files under `archive/`, and checks respondent identity and dimensions. Existing
source files are not silently overwritten. The extracted 134 MiB CSV is ignored.

Original source: [Kaggle download](https://www.kaggle.com/datasets/aliaslam25/stack-overflow-developer-survey-2025).
The CSV's SHA-256 is identical to the object in the
[official 2025 archive](https://github.com/StackExchange/Survey/tree/main/packages/archive/2025).
The raw file has 49,191 records, while the official methodology page reports
49,009 analysed responses; the cause of the displayed-count difference remains
unestablished. This project does not drop arbitrary records to match it.
See `source_data/manifest.json`, `upstream_comparison.json` and `source_data/README.md`.
Attribution: Stack Overflow Developer Survey 2025, supplied via Kaggle.

## Build and run with Docker

Docker must be running. From the repository directory:

```bash
docker build --platform linux/amd64 -t bios611-ai-survey .
docker run --rm --platform linux/amd64 -v "$PWD":/project -w /project bios611-ai-survey make -j2 all
```

This produces `report.pdf` and a self-contained `report.html`, four PNG figures,
CSV tables, fitted models and checks. The base image is pinned by digest;
`renv.lock` freezes the R 4.6.1 dependency environment. The image is AMD64 and
runs through Docker's emulation on ARM Macs. Image construction retrieves packages;
analysis/report rebuilding uses the tracked archive and needs no live data download.
The image includes Pandoc and LaTeX. This is a command-line build, not an RStudio server.

For a clean rebuild:

```bash
docker run --rm --platform linux/amd64 -v "$PWD":/project -w /project bios611-ai-survey make clean
docker run --rm --platform linux/amd64 -v "$PWD":/project -w /project bios611-ai-survey make -j2 all
```

`clean` removes only generated artifacts and logs. It preserves code, the source
ZIP, extracted source data, provenance and planning materials.

## Report and outputs

- `report.Rmd`: English report source in Background, Methods, Results and Discussion format; reads completed analysis artifacts.
- `report.pdf` / `report.html`: generated report with four main figures, presented in findings-led order: career threat, favorability/trust, frequency/trust, then adoption context. The report numbers these as Figures 1-4; pipeline filenames retain their original numbering.
- `figures/fig01_ai_use.png` through `fig04_trust_threat.png`: 300 dpi graphics. Figure 2 uses the adopted paired-flow presentation; ribbon widths encode observed paired counts, with explicit distrust highlighted among favorable respondents.
- `tables/`: denominators, paired patterns, standardized predictions and contrasts,
  full OR coefficients, diagnostics, selection comparisons and sensitivities.
- `models/`: primary trust and threat logistic model objects.
- `derived_data/oof_predictions.csv`: one out-of-fold record per trust-model respondent.
- `logs/check_artifacts.json`, `session_info.txt`: analytical checks and actual runtime.
- `RESULTS_SUMMARY_ZH.md`: concise Chinese reading guide to the results.

## Developer workflow

The whole project is organised as a Makefile. `config/analysis.R` fixes categories,
reference groups, formulas and seed. Short scripts separate source verification,
cleaning, cohort creation, summaries, model fitting, CV and each figure. Report
rendering does not refit models. Shared multi-output stages use a directory lock
and re-check timestamps after acquiring it. Content-identical sibling outputs keep their timestamps during recovery; real input changes invalidate the stage once. Portable Make 3.81 and GNU Make can
both rebuild missing outputs under `make -j2` without concurrent writers.

```bash
make data-check        # immutable source verification / missing extraction
make models            # primary + prespecified sensitivity models
make figures           # four graphics
make test              # focused behavioural tests
make check             # tests + integrated artifact checks
make report.pdf        # all needed upstream artifacts + PDF
make report.html       # same artifacts + self-contained HTML
```

Local execution requires the R packages in `renv.lock`, Pandoc and XeLaTeX. The
canonical acceptance environment is Docker. `scripts/render_report.R` also detects
the bundled Pandoc in a standard macOS RStudio installation; no host-only path is
used inside the container. Ordinary host libraries may produce version differences.

Report Figures 1-3 use current AI users, with distinct valid-question/complete-case
cohorts. The threat model conditions on definitive Yes/No answers; unsure responses
remain in descriptive figures and receive separately labelled outcome sensitivities.
Probability differences are model-adjusted associations, not causal effects.
No outcome-driven interactions or subgroup searches are part of the primary analysis.

## Verification from a fresh clone

```bash
git clone --no-local /path/to/this/repository /path/to/fresh-clone
cd /path/to/fresh-clone
docker run --rm --platform linux/amd64 -v "$PWD":/project -w /project bios611-ai-survey make -j2 all
docker run --rm --platform linux/amd64 -v "$PWD":/project -w /project bios611-ai-survey make -q all
```

The final command should exit 0 when nothing needs rebuilding. Changing one figure
script should rebuild that graphic and the reports; deleting a generated table
should recreate its producing stage. `EXECUTION_LOG.md` records actual acceptance
and any deviations from the original plan. No remote repository has been published.

The independently reviewed calculations and corrections are recorded in `planning/FINAL_REVIEW.md`. The base/R package versions are locked; TeX packages are installed from the live TeX Live 2026 repository, so a future PDF need not be byte-identical.
