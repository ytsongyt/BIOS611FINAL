# Scientific Analysis Extension Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [x]`) syntax for tracking.

**Goal:** Deepen the approved AI-survey research questions and deliver a rebuilt, verified English technical report.

**Architecture:** Add separate feature, model and CV stages, consuming the immutable archive and original cohorts. Preserve all old statistical artifacts and integrate new outputs into the existing Make pipeline; report generation reads results without fitting models.

**Tech Stack:** R, nnet multinomial logistic regression, ggplot2, portable Make, pinned Docker, R Markdown/XeLaTeX.

**Spec:** planning/analysis_extension_2026-11-27/SPEC.md

## Global Constraints

- All work stays in the existing final project directory; no remote publication.
- English report retains Background, Methods, Results and Discussion and four main figures.
- Original source, cohorts, numerical tables and fitted binary models remain unchanged.
- Exploratory extensions carry no causal, mediation or preregistration claims.
- Same-sample model comparison and training-only CV preprocessing are required.

## Review Focus

- Missing multi-select/task answers must not become false/zero.
- Category-probability gradients and contrasts must use the correct flattened multinomial coefficient order.
- Structurally inconsistent frustration answers require transparent eligibility rules.
- Sparse held-out factor levels and duplicate respondent IDs must fail clearly, with no leakage.
- Stable Make recovery must restore a missing sibling without invalidating unchanged artifacts forever.

---

### Task 1: Extension cohorts and feature coding

**Files:** Create config/extension.R, scripts/extension_data_utils.R, scripts/prepare_extension.R, tests/test_extension_data.R; modify renv.lock.

**Interfaces:** Consumes original cohorts.rds and selected archive columns. Produces derived_data/extension_cohorts.rds with daily_background, daily_tasks and daily_experience, plus feature availability, cohort flow, QC and descriptive tables. Helpers parse_workflow_items(), code_frustrations(), add_extension_features().

- [x] Write tests asserting unanswered tasks stay NA, future plans are not current use, conflicting statuses fail, no-problems and skipped/contradictory frustration answers differ.
- [x] Run tests before implementation. Expected: FAIL with missing extension helper.
- [x] Implement fixed coding and role grouping; build cohorts with unique ResponseId and explicit exclusions.
- [x] Run test and data stage. Expected: GREEN; original daily/trust and all-threat counts match recorded audit, with experience-QC exclusions separately counted.
- [x] Commit Task 1 with the ledger's dependency/eligibility rulings.

### Task 2: Association models and standardized estimates

**Files:** Create scripts/extension_model_utils.R, scripts/fit_extension_models.R, tests/test_extension_models.R.

**Interfaces:** Consumes both cohort objects; outputs multinomial/binary fitted RDS models, coefficients, standardized probabilities/contrasts, support diagnostics, nested tests, daily block and sensitivity estimates. Helpers fit_multinomial_checked(), multinomial_standardize(), binary_scenarios(), nested_comparison().

- [x] Write tests against finite-difference gradients of a three-class model and paired contrasts; include a binary two-scenario check and reject non-nested/different-sample LRTs.
- [x] Run before helper implementation. Expected: FAIL for missing helpers.
- [x] Implement covariance-aware estimators, fit all specified models and save stable artifacts; no feature selection.
- [x] Run tests and model stage. Expected: GREEN; probabilities sum to one, contrasts sum to zero across outcomes, all fits converge, eligible cohort Ns match Task 1.
- [x] Commit Task 2.

### Task 3: Matched cross-validation comparisons

**Files:** Create scripts/extension_cv_utils.R, scripts/cross_validate_extension.R, tests/test_extension_cv.R.

**Interfaces:** Consumes fixed cohort/feature definitions and formulas; produces one OOF row per respondent/model, fold assignments, model metrics and paired improvements. Helpers stratify_multiclass(), score_probabilities(), cross_validate_models().

- [x] Write tests for three-class Brier/log loss, fixed/disjoint folds, training-only baseline, and same-ID coverage across models.
- [x] Run before implementation. Expected: FAIL for missing helpers.
- [x] Implement identical-fold multinomial and binary comparisons with no tuning or outcome-driven preprocessing.
- [x] Run tests and CV stage. Expected: GREEN; each model has exactly one held-out prediction per ID, probabilities valid, baseline uses training labels only.
- [x] Commit Task 3.

### Task 4: Four main figures and English report

**Files:** Create scripts/fig_extension*.R and scripts/write_extension_summary.R; modify report.Rmd, Makefile, README.md, scripts/check_extension.R and scripts/run_checks.R as needed.

**Interfaces:** Consumes completed Task 1-3 artifacts; produces four main figures plus labelled supplementary legacy figures, PDF, HTML, Chinese guide and integrated checks.

- [x] Integrate stages with explicit output groups, stage locks and stable writers; preserve old targets.
- [x] Draw all four figures; keep adopted flow and explicit figure-specific Ns. Review chart labels, intervals and legends.
- [x] Write findings-led prose using actual estimates and all stated interpretation limits; remove obsolete primary-binary claims.
- [x] Build in Docker and run complete test/artifact checks. Expected: GREEN and four embedded main graphics.
- [x] Render PDF and inspect every page. Expected: no clipped/overlapping text or hidden intervals. Commit Task 4.

### Task 5: Reproducibility, final review and delivery

**Files:** Update scripts/acceptance_check.py, EXECUTION_LOG.md and planning/analysis_extension_2026-11-27/VALIDATION.md.

**Interfaces:** Consumes completed branch; produces fresh-clone acceptance, independent numerical review, final report and validation evidence.

- [x] Rebuild image, test a fresh clone and recover representative new sibling outputs. Expected: standalone tests, make -j2 all and immediate make -q pass.
- [x] Verify original statistical hashes and prior source identity. Expected: no change to legacy numerical artifacts.
- [x] Obtain one fresh whole-branch statistical/code review; resolve material findings with focused reproductions and full checks.
- [x] Record actual results, scope limitations and artifact links. Commit final corrections and deliver without remote publication.
