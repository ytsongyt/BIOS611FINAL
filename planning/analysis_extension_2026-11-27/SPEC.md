# Approved scientific analysis extension

Approval: user approved modification on November 27, 2026 after read-only
assessment. Keep all work in the existing final project directory. Preserve
Background, Methods, Results and Discussion, English scientific prose, four
main figures, and the adopted paired-flow presentation. No remote publication.

## Scientific scope

Primary question: How do AI use, favorability, accuracy trust and perceived job
threat combine within respondents, and which characteristics and reported
experiences are associated with these combinations?

1. Primary threat outcome is now No / unsure / Yes, using the existing
   complete-covariate all-threat cohort (25,590). Retain old binary analyses
   as explicitly labelled supplementary analyses; never replace their estimand.
2. Characterize explicit distrust among daily users. Background includes coding
   experience, employment and a fixed, outcome-blind six-group mapping of job
   roles. Task predictors are current use for writing, debugging, documenting,
   and testing code. Experience predictors are nominal complex-task evaluation
   and four prespecified frustration flags. Compare blocks on a common cohort.
3. Add use-frequency by coding-experience interaction to the trust model, with
   an overall test and probabilities/contrasts standardized to a common
   MainBranch distribution. Do not infer an interaction from subgroup p-values.
4. Compare threat background, +frequency, +trust and full multinomial models
   on the same sample, with nested LRTs and AIC. Compare held-out log loss and
   Brier against a training-fold prevalence baseline using identical stratified
   five-fold splits. Also compare frequency-only, background-only, full and
   interaction trust models on the unchanged 25,852-person trust cohort.
5. Report binary aORs and multinomial relative-risk ratios (category-probability
   ratios relative to No), with pointwise 95% CIs; emphasize standardized
   probabilities and percentage-point contrasts in the main narrative.

## Data rules

- Never change raw source or original analysis cohorts/tables/model objects.
- Missing task at all five status columns means unanswered, not non-use.
  Future plans are not current use. Reject multiple statuses for the same item.
- Unanswered frustration remains missing. Explicit no-problems alone means
  no selected specific problems. No-problems plus a specific problem is flagged
  and excluded from the experience block, not from task/background analyses.
  Nonregular-use-only answers do not establish absence of frustrations.
  Daily-but-nonregular answers are flagged, retained where interpretable, and
  excluded in a labelled sensitivity. Complex-task non-use/unknown is a
  separate category. No outcome-based merging or feature selection.
- Select no covariates or narrative based on significance. All block models,
  task estimates, interaction contrasts and QA flags are retained.
- Extensions were proposed after reviewing original findings; describe them
  as exploratory, not preregistered. No causal/mediation interpretations.
- Multiclass Brier is mean sum of squared class errors (range 0-2); binary
  Brier is mean squared error (range 0-1). Never compare across outcomes.
- Use delta-method full coefficient covariance for standardized multinomial
  probabilities and paired contrasts; check gradients independently.

## Presentation

Figure 1: frequency/experience trust probabilities and heterogeneity contrasts.
Figure 2: adopted paired-flow plus daily-user task characterization, each with
its own cohort/denominator. Figure 3: all-three threat distributions and adjusted
three-category probabilities. Figure 4: held-out model-comparison gains.
Original adoption overview and binary threat plot remain supplementary.

## Reproducibility

Keep digest-pinned Docker/R environment and lock multinomial dependency.
Integrate all new stages into existing portable Make/lock/stable-write pattern.
New clone can make all outputs, recover missing sibling outputs and stop on
an immediate make -q. Preserve earlier report in ignored before/ directory.
