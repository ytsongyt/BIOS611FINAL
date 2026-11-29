# AI use, accuracy trust and perceived job threat

Repository: [ytsongyt/BIOS611FINAL](https://github.com/ytsongyt/BIOS611FINAL).

A BIOS 611 project analysing the 2025 Stack Overflow Developer Survey. Four
main figures connect frequency and accuracy trust, paired favorability/trust responses,
daily-user task associations, three-category career threat and model comparison. All results are descriptive or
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

This produces `report.pdf` / `report.html` and a separate `supplement.pdf` / `supplement.html`, four main figures, an unnumbered sample flow, and two supplementary figures,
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
- `report.pdf` / `report.html`: focused English main report with four figures, all portrait.
- `supplement.Rmd` / `supplement.pdf` / `supplement.html`: separate technical methods, complete estimates, model comparisons and supplementary figures.
- `figures/fig01_frequency_experience.png` / `.pdf`: five-level trust distributions and overall standardized trust probabilities. Experience-specific estimates appear in `supp02_experience`.
- `figures/fig02_paired_daily.png`: paired-response flow plus task/frustration probability differences among daily users, arranged vertically on a portrait page. Ribbons encode counts, not temporal changes.
- `figures/fig03_threat_multinomial.png`: adjusted No, unsure and Yes probabilities and three shared-scale contrast facets against neutral trust.
- `figures/fig04_model_comparison.png`: matched out-of-fold log-loss lollipops with direct pooled labels and five fold-specific points; Brier remains in the supplementary table.
- Original `fig01_ai_use.png` through `fig04_trust_threat.png`: preserved legacy/supplementary graphics.
- `tables/`: eligibility, task/experience coding checks, OR/RRR coefficients, standardized probabilities and contrasts, nested tests, diagnostics and matched CV scores.
- `models/extension_models.rds`: multinomial, daily-user and interaction model objects; original binary models remain available.
- `derived_data/oof_threat_multinomial.csv`, `oof_trust_comparison.csv`: one out-of-fold record per respondent/model.
- `logs/check_artifacts.json`, `check_extension.json`, `session_info.txt`: analytical checks and actual runtime.
- `RESULTS_SUMMARY_ZH.md`: generated Chinese reading guide.

## Developer workflow

The whole project is organised as a Makefile. `config/analysis.R` and `config/extension.R` fix categories,
reference groups, formulas, feature definitions and seeds. `nnet` supplies multinomial regression. Short scripts separate source verification,
cleaning, cohort creation, summaries, model fitting, CV and each figure. Report
rendering does not refit models. Shared multi-output stages use a directory lock
and re-check timestamps after acquiring it. Content-identical sibling outputs keep their timestamps during recovery; real input changes invalidate the stage once. Portable Make 3.81 and GNU Make can
both rebuild missing outputs under `make -j2` without concurrent writers.

```bash
make data-check        # immutable source verification / missing extraction
make models            # original and extension association models
make extensions        # extension features, models and matched five-fold CV
make figures           # four main and preserved legacy graphics
make test              # focused behavioural tests
make check             # tests + integrated artifact checks
make report.pdf        # all needed upstream artifacts + PDF
make report.html       # same artifacts + self-contained HTML
make supplement.pdf    # separate supplementary methods/results
make supplement.html   # self-contained supplementary HTML
```

Local execution requires the R packages in `renv.lock`, Pandoc and XeLaTeX. The
canonical acceptance environment is Docker. `scripts/render_report.R` also detects
the bundled Pandoc in a standard macOS RStudio installation; no host-only path is
used inside the container. Ordinary host libraries may produce version differences.

The main threat model retains No, unsure and Yes answers among 25,590 complete-case current users. A separate daily-user analysis characterizes explicit distrust using fixed background and four task-use variables; reported difficulty/frustrations form a secondary block with additional eligibility checks. The original Yes/No model remains supplementary. Interactions and subgroup extensions were proposed after the original results and are labelled exploratory. Probability differences and conditional ORs/RRRs describe associations, not causal effects. Large cross-sectional experience associations can also reflect conceptual overlap with accuracy trust.

All nested comparisons use identical respondents, and CV models for each outcome share five held-out folds. Baseline probabilities use training respondents only. Multiclass Brier scores sum squared errors over three categories; binary Brier scores use the positive class only. Their absolute values should not be compared across outcomes.

## Verification from a fresh clone

```bash
git clone https://github.com/ytsongyt/BIOS611FINAL.git
cd BIOS611FINAL
docker run --rm --platform linux/amd64 -v "$PWD":/project -w /project bios611-ai-survey make -j2 all
docker run --rm --platform linux/amd64 -v "$PWD":/project -w /project bios611-ai-survey make -q all
```

The final command should exit 0 when nothing needs rebuilding. Changing one figure
script should rebuild that graphic and the reports; deleting a generated table
should recreate its producing stage. `EXECUTION_LOG.md` records actual acceptance
and any deviations from the original plan.

The original review is retained in `planning/FINAL_REVIEW.md`; the November 27 extension is documented in `planning/analysis_extension_2026-11-27/`, with final verification in `VALIDATION.md`. The base/R package versions are locked; TeX packages are installed from the live TeX Live 2026 repository, so a future PDF need not be byte-identical.

The November 27 visual revision uses native-width Helvetica vector PDFs in the PDF report, PNGs in HTML, and at least 9 pt actual figure text. Supplementary figures follow the same style. Complete AIC and both nested LRT tables appear in the supplement. See `planning/visual_revision_2026-11-27/VALIDATION.md`. No statistical model was added or refitted for this revision.

The November 28 editorial revision focuses the main question on whether frequent use implies trust and reassurance about work. No models or held-out predictions were refitted. `scripts/prepare_presentation.R` derives four frustration probability contrasts from the saved experience fit and checks their means and standard errors independently. Main figures use portrait layouts and a shared probability-difference scale for tasks/frustrations; complex-task ratings and experience interactions are in the separate supplement. See `planning/focused_report_2026-11-28/VALIDATION.md`.
