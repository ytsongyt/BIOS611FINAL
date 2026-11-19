# Report and confidence-interval presentation revision

Requested changes: use Background, Methods, Results and Discussion; improve
Figure 2B/3B/4B proportions so point markers do not cover confidence intervals.

- Reorganized the four main report sections. Candidate mechanisms, limitations
  and future directions are in Discussion; Results reports observations and
  model estimates without asserting mechanisms.
- Figure 2B previously had a zero-to-estimate guide segment, not a confidence
  interval. It now shows individual 95% Wilson intervals for its two marginal
  proportions within the same paired sample. This is not a paired-difference test.
- All B panels have more width, zoomed and explicitly labelled probability axes,
  small hollow points, capped interval bars and numeric estimate/interval labels.
  Figure 3B/4B retain the original model-based delta-method intervals exactly.
- Container rebuild of PDF and self-contained HTML passed; seven behavioural
  test files passed; immediate `make -q all` passed.
- All 25 pre-existing CSV/model artifacts retained identical SHA-256 hashes.
- The latest eight PDF pages and standalone figure PNGs were visually inspected;
  there is no off-page text. Previous renderings are preserved in ignored before/.

Detailed checks: logs/layout_revision_validation.json and
logs/layout_revision_tests.log.
