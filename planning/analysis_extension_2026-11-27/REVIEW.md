# Independent whole-branch review and disposition

Reviewed November 27, 2026 by a fresh-context reviewer, read-only, covering
79238d6..6641928 and follow-up 915d90f. No reviewer edited the checkout.
The initial verdict was ready with fixes, with no critical findings.

## Independent numerical checks

The reviewer independently recomputed all row-level OOF log losses and Brier
scores, matching held-out IDs/folds/labels and training-only baselines.
Separate scenario aggregation, finite-difference gradients and full nnet
covariance reproduced all 15 threat probabilities and paired contrasts/SEs
within 1e-7 percentage points. The task-debugging aOR was reproduced as
0.694006 [0.636645, 0.756534]. These primary analyses were unaffected by the
experience-only coding correction below.

## Findings and one fix pass

1. **Experience eligibility:** other/write-in plus no problems was incorrectly
   treated as four observed zero flags. Ten daily users were affected; all had
   non-distrust outcomes. Include other in the conflict rule, normalize blank
   responses, retain these respondents in background/task samples, and refit
   common-sample experience comparisons. Conflict count becomes 311; experience
   and nonregular-excluded populations become 13,170 and 12,952. The baseline
   helper failed the none/other fixture before the corrected helper passed.
2. **Dependency recovery:** deleting an independent descriptive sibling caused
   unnecessary complete model/CV refits. Heavy stages now depend on their
   consumed cohort RDS. The actual Make graph test failed before the change
   and passed afterward; full acceptance also checks model/OOF/figure mtimes.
3. **Promised supplementary figure:** the original binary threat figure was
   built but omitted from the report. Its absence was reproduced, then the
   original figure was included with separate descriptive and definitive-answer
   model denominators. Main report still has four figures.
4. **Imported fold duplicates:** reviewer labelled Minor; executor regraded
   Important because the documented standalone extension command could falsely
   succeed. Validate the untouched source IDs/folds before match, fitting or
   writes, and verify all Full predictions before saving either outcome.
   Duplicate/missing IDs and genuinely unseen held-out levels have negative
   regression tests; valid numeric/integer fold values remain equivalent.
5. **Acceptance checkout reuse:** reviewer labelled Minor; executor regraded
   Important because source edits could be certified as a fresh clone. Every
   invocation now allocates a unique empty clone directory. A test first failed
   for the missing allocator, then verified two invocations preserve an edited
   earlier copy while using a different empty directory.

The full Docker suite passed all 11 R test files, including the Python
standard-library pipeline checks. Full revised builds, PDF inspection and
fresh-clone acceptance evidence are recorded separately in VALIDATION.md.
No finding is deferred; no second reviewer pass was requested.

## Declined-to-judge items

The reviewer assigned actual fresh-clone execution, final container build and
PDF visual inspection to the executor. Those require observed execution and
are recorded in VALIDATION.md. Exact future TeX byte identity is outside the
locked statistical environment and is disclosed in README/report; no claim
of bitwise-identical future PDFs is made.
