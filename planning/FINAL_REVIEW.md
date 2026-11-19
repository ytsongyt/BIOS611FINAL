# Independent review and corrections

A fresh-context reviewer inspected the implementation through `d12150a`, then
its identified issues were corrected in `8d22c82`. This was a read-only review;
no second review agent was dispatched.

## Independently checked

- All eleven analysis-cohort sizes from the raw CSV.
- All three paired numerators and denominators.
- Official Git LFS identity against the CSV hash.
- Finite-difference gradients, primary standardized probabilities, confidence
  limits and probability-difference standard errors.
- Every out-of-fold prediction and training-only baseline.

No critical primary statistical error was found.

## Corrections

1. WorkExp replaces YearsCode in the actual inclusion rule. The new sensitivity
   samples contain 24,292 trust and 18,909 threat-model respondents, including
   eligible respondents who did not answer YearsCode.
2. PDF and HTML rendering use separate intermediate directories and a shared
   renderer lock.
3. CSV/RDS writers preserve unchanged bytes and mtimes during missing-sibling
   recovery. Genuine upstream changes advance stage outputs once, avoiding
   perpetual rebuilds and late invalidation of already-checked consumers.
4. Standalone tests no longer assume a logs directory exists in a fresh clone.
5. Both check JSON and session information are declared Make outputs.
6. Predictor-support tables count only predictors: trust has 72 cells with no
   empty cells; threat has 360 cells with 31 empty cells.
7. The Chinese reading guide derives its estimates and stability statement
   from tables rather than hard-coded values.

Focused tests for replacement selection, stable writes and changed-estimate
summary behavior were observed failing before implementation and passing after.
The entire seven-file behavioral suite passes. Actual final build, recovery,
parallel-render and incremental evidence is recorded by `scripts/acceptance_check.py`
in `logs/build_acceptance.json`; see EXECUTION_LOG.md for the final outcome.

The reviewer left PDF generation, fresh-clone acceptance and page-by-page visual
inspection to the executor. The root report has eight pages, all four figure
images are embedded in the self-contained HTML, and all PDF pages were rendered
for visual inspection. PDF character bounding boxes have no off-page text.
