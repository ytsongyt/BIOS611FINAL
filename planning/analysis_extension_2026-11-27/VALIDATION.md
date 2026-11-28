# Analysis extension validation — November 27, 2026

**PASS:** analysis, report, fresh-clone build and all recovery checks completed.
All 26 required command checks ultimately exited 0. One Docker interruption
(exit 125) was retained separately and successfully retried after source validation.

## Delivered scope

The English report retains Background, Methods, Results and Discussion. Its
12 pages contain four main figures and two supplementary figures. The adopted
paired-flow display remains count-preserving. Main analyses add multinomial
career-threat regression, daily-user distrust characterization, a frequency by
coding-experience interaction and matched five-fold model comparisons.

All source and outputs stay in the requested final project directory. Code is
on the local analysis/ai-trust branch; nothing was published remotely. Earlier
report versions and figures are preserved under before/. Historical figure
prototypes remain untouched in potential_figures/.

## Data and populations

The immutable public CSV has 49,191 unique IDs and 172 variables. Its SHA-256
matches the official published Git LFS object. The displayed official count
difference remains disclosed; no arbitrary records were removed.

| Population | N |
| --- | ---: |
| Original accuracy-trust model | 25,852 |
| Primary three-category career-threat model | 25,590 |
| Daily users with observed accuracy trust | 15,662 |
| Daily background model | 15,480 |
| Daily task model | 13,773 |
| Daily experience/common block-comparison sample | 13,170 |
| Experience sensitivity excluding nonregular answers | 12,952 |

There are 311 daily respondents selecting both no problems and a problem,
including write-in other, and 119 selecting only the nonregular-use option.
These responses do not define observed frustration flags. The 10 additional
none/other conflicts found in independent review are excluded only from the
experience/common-comparison sample, with background/task eligibility intact.
No skipped task is coded non-use; future plans are not current use.

## Main numerical checks

Highly trusting versus neutral respondents have standardized threat
probabilities of 26.4414% versus 12.6676%, a difference of 13.7739 percentage
points (95% CI 10.8523 to 16.6954). Their unsure contrast is -8.7386 points
(95% CI -11.3040 to -6.1732). Every three-category scenario sums to one and
its three contrasts sum to zero. Full coefficient covariance is used.

In the 13,773-person task model, debugging/fixing use is associated with
explicit distrust at aOR 0.694006 (95% CI 0.636645 to 0.756534), with a
standardized difference of -7.3019 points (95% CI -9.0561 to -5.5477).
The corrected secondary experience model has very-poor complex-task aOR
19.3695 (95% CI 16.7887 to 22.3470) and debugging-burden aOR 1.66254
(95% CI 1.51741 to 1.82156). These are concurrent subjective associations,
not independent mechanisms, mediators, or causal effects.

Threat full-model OOF log loss is 0.893554275 versus 0.904341299 for the
training-only baseline: 1.1928% improvement. Multiclass Brier is 0.523024758
versus 0.528935847. Trust interaction versus additive OOF log loss is
0.627983312 versus 0.628201763, a 0.034774% improvement. This distinguishes
detectable statistical heterogeneity from useful individual prediction.

## Tests, independent review and document QA

- Eleven R behavioural test files pass in the canonical Docker environment,
  including Python standard-library Make-graph and fresh-allocation tests.
- Independent finite-difference gradients verify multinomial coefficient order,
  scenario standard errors and covariance-aware paired contrasts. Nested tests
  reject changed respondents/outcomes and non-nested formulas.
- CV checks establish one prediction per respondent/model, common IDs/folds,
  training-only prevalence, correct binary/multiclass score definitions and
  original Full trust OOF equivalence. Duplicate/missing imported IDs and
  unseen held-out levels fail explicitly.
- All 11 fitted extension models converge. An independent reviewer reproduced
  the primary probabilities, contrasts/SEs and every row-level OOF score.
  Five findings were resolved in one fix pass with observed RED-to-GREEN
  checks and a green full suite. No finding is deferred. See REVIEW.md.
- All 12 final PDF pages were rendered and visually inspected; no clipped
  labels, overlap, hidden confidence bars or off-page words were found.
  The six HTML PNG embeddings match the saved figure bytes exactly.
- All 29 original numerical/model/figure hashes match baseline_hashes.json.

Evidence: logs/extension_review_suite.log, extension_postreview_build.log,
check_artifacts.json, check_extension.json, extension_document_validation.json,
and extension_pdf_final/. The initial 11-page draft and interrupted earlier
acceptance runs are historical only; they are not evidence of the final release.

## Final clean-clone acceptance

The executed production-code revision is `2aa6878ca227d06f2a62473410da6345d09556c5`.
Final following changes are documentation and the regenerated Chinese guide;
production code remains identical. The new checkout completed standalone tests,
parallel PDF/HTML generation and an immediate `make -q all`.

Actual deletion/recovery checks passed for a descriptive data sibling, legacy
model sibling, new multinomial-model sibling, CV fold sibling, runtime record
and new figure. Touching one figure script rebuilt that figure and reports,
with unrelated figure mtimes unchanged. Descriptive-sibling recovery preserved
model, OOF and all four main figure mtimes. All recoveries passed an immediate
incremental check. Fifty statistical CSV/OOF files exactly match independent
clean-clone recomputation; all 29 original snapshot hashes remain unchanged.

During new-model recovery Docker exited unexpectedly with EOF/125. Application,
backend processes and socket were absent; an updater installation was then
observed. The exact initial exit trigger remains unconfirmed. After the engine
returned (29.7.2 linux), the interrupted checkout was verified against the
committed production source, allowing only the regenerated guide that matched
the canonical output, with no untracked source inputs. With no running producer,
its empty stale lock was removed and the still-missing contrast was regenerated.
All remaining recovery checks completed. This is a fresh build followed by
source-verified continuation, not a claim of an uninterrupted run.

Evidence: logs/build_acceptance.json, extension_acceptance_final.log,
extension_acceptance_resume.log, accept_missing_extension_model_sibling_interrupted.log,
acceptance_resume_preflight.json, docker_recovery.json and
extension_recomputed_hashes.json. The full acceptance harness always allocates
new empty checkouts; the narrow continuation script is preserved under logs/.

## Decisions and their limits

1. Work remains in the existing dedicated branch and requested directory.
   This honors the destination constraint; isolation relies on local Git
   commits and preserved snapshots rather than a second worktree.
2. The user's explicit approval covers the saved extension specification and
   execution. No additional design-approval gate was introduced; the cost is
   that routine implementation choices are made by the executor and recorded.
3. Daily background adjustment uses fixed experience/employment/role groups;
   subjective experience remains a secondary block. This limits causal
   interpretation and compresses heterogeneous roles; it cannot remove
   unmeasured selection or confounding.
4. Contradictory/skipped frustration responses affect only the experience
   block. A separate nonregular sensitivity changes its target population.
   Its estimates should not be treated as interchangeable with the broader
   task model. Review expanded the conflict rule to include write-in other.
5. Preserve older acceptance copies rather than overwrite modified generated
   content. Each full acceptance invocation uses a new empty directory; the cost is extra
   local disk usage under the ignored _repro_check/ directory.
6. Per-fold integer and CSV double values are compared by value, retaining
   strict ID/outcome/probability checks. Manual CV output mtimes were advanced
   once after an observed complete rerun during development; final acceptance
   uses the ordinary Make stage wrapper from a new checkout.
7. Final image, clone and PDF verification remain the executor's responsibility
   rather than being inferred from the review. Base/R dependencies are locked;
   the live TeX Live 2026 repository limits future PDF byte identity.
8. Keep the local branch and completed files in place. Merging or publishing is
   outside this task's scope; this release does not constitute course submission.

9. Continue the already-built fresh checkout after the external Docker exit,
   only after verifying immutable production source and generated-guide identity.
   The limit is that recovery acceptance spans an engine restart; the original
   fresh full build, all 26 successful checks, interruption evidence and exact
   numerical reproduction are recorded separately rather than conflated.

All extensions were proposed after original findings and are exploratory.
Pointwise intervals do not correct multiple comparisons or survey selection.

The delivery image rebuilt successfully from the final source. Final machine-readable
verification and report hashes are in logs/final_validation.json; image build evidence
is logs/extension_image_delivery.log. Source code is identical to the accepted revision.
