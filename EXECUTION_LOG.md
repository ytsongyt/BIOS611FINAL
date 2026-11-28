# Analysis execution record

Plan: PROJECT_PLAN.md. All work stays in this project directory.

- Ruling: This directory was not a Git repository. Initialize a dedicated local repository on analysis/ai-trust here, rather than create a separate worktree outside the user-specified directory. No remote publication is authorized or performed.
- Pre-flight: verify_data -> clean_data -> cohorts -> summaries/models/CV -> figures/report; preserve all documented cohort definitions and exact input hashes. Figure 4 descriptive and model probabilities have different denominators and are labelled separately.
- Ruling: Use the supplied, checksum-locked Kaggle release. The published 49,009-response count differs from its 49,191 rows; retain and disclose the discrepancy unless a source comparison establishes its cause. Never delete 182 arbitrary rows.
- Ruling: Host Make is 3.81. Prefer portable per-artifact rules and validated single-output stages over GNU grouped targets, so local and container builds share the same interface. Test parallel and missing-output rebuilding explicitly.
- Pending: Tasks 1-5; local/container build, tests, fresh-clone verification, figure/PDF inspection, final independent review.
- Source finding: the official StackExchange/Survey Git LFS pointer has SHA-256 2d1f65308877282edfb4470520eabbc08cb499118432a3dcec6a66c086aa2baa, exactly matching the supplied CSV. File equivalence is now established; the official-results count discrepancy is still unexplained. Evidence: source_data/upstream_comparison.json.
- Ruling: use the cached official rocker/verse digest as the canonical Linux/amd64 R 4.6.1 environment, with renv.lock freezing R package versions. Host R 4.3.3 is used for interim checks; final artifacts and acceptance are rebuilt in the canonical container. AMD64 emulation on this ARM Mac costs runtime but avoids an unverified alternative image.
- Task 2 complete: clean/cohort tests RED->GREEN; all 11 cohort counts agree with the plan.
- Task 3 numerical summaries complete: paired-pattern tests RED->GREEN; four figure PNGs inspected.
- Task 4 computations complete: model prediction/fold tests RED->GREEN; both primary and ten sensitivity fits converged; fixed five-fold OOF completed. Container confirmation and report integration pending.
- Build finding: the cached rocker/verse TeX installation omitted Pandoc/knitr template dependencies (amssymb/framed). Dockerfile now installs the required TeX packages at image build, after updating its 2026 package manager as directed. TeX packages use the documented live TeX Live 2026 repository; unlike the base digest and R lock, that repository is not a historical snapshot. Statistical computation is locked; exact future PDF bytes can differ with TeX updates.
- Final review: independent reviewer verified the paired counts, all 11 cohort sizes, finite-difference probability/CI gradients, and every OOF prediction against independent recomputation. No critical primary statistical error found.
- Final: fixed WorkExp replacement selection — now starts from D3/D4 and uses the replacement model's actual variables; missing YearsCode is allowed. Focused test observed RED -> GREEN.
- Final: fixed multi-output recovery — content-aware CSV/RDS writes preserve unchanged sibling mtimes; actual prerequisite changes advance all stage outputs once. Test observed RED -> GREEN; acceptance checks missing sibling then immediate make -q.
- Final: fixed parallel report collision — separate intermediate directories plus serialized renderer access; acceptance uses make -j2 all.
- Final: regraded fresh-clone make test failure as Important because it breaks a documented standalone command; default temp directory fixes it (fresh-clone RED reproduced).
- Final: regraded omitted runtime-record target as Important for missing-artifact reproducibility; both JSON and session record are declared check outputs.
- Final: regraded predictor-support diagnostic as Important for statistical interpretation; trust support now counts actual predictors, without treating trust outcome as a predictor. Threat retains its five-level trust predictor.
- Final: regraded hard-coded reading-guide estimates as Important because changing model inputs could contradict generated results; summary now derives estimates and sensitivity direction from tables, with a changed-estimate test RED -> GREEN.
- Final review declined-to-judge items: final container PDF, new-clone and page-by-page acceptance remain assigned to the active executor and are checked below. No review item is silently deferred.
- Ruling: the whole-branch review's nominally Minor items were regraded by their actual effects on documented commands, diagnostics and regenerated text. All were corrected; no deferred review findings remain. Exact acceptance evidence follows in logs/build_acceptance.json.
- TeX build detail: a broad recommended collection triggered an unrelated mptopdf format-manager mismatch. The final image instead installs the complete package list read from the actual Pandoc/knitr template, asserting amssymb, framed and caption availability. No failed TeX command is ignored.
- Task 5 complete: final pinned container produced report.pdf (8 pages) and self-contained report.html with four PNGs. Every PDF page was rendered and inspected; no off-page text was found. Chinese result guide and all model/diagnostic/selection/CV tables are present.
- Acceptance PASS: 20 command checks in a fresh clone, including clean source extraction, standalone 7-file test suite, make -j2 all, immediate make -q, missing non-figure sibling recovery, deleted session record, deleted figure, changed configuration and changed one-figure script. Changing one figure left unrelated graphics unchanged. Evidence: logs/build_acceptance.json; script: scripts/acceptance_check.py.
- Acceptance environment note: the first host-side deletion test encountered transient guest filesystem visibility. Mutations were moved into Docker's own filesystem view; same-environment deletion/recovery and immediate incremental checks all passed without further production-code changes.
- Final review disposition: all material findings corrected, 7/7 behavioral test files GREEN, 20/20 fresh-clone command checks GREEN; no deferred minor issues. Local report artifacts are preserved. Course remote submission/presentation was not performed.
- Completion decisions: preserve the local analysis/ai-trust branch in the exact user-requested project directory; use the official-byte-identical supplied ZIP with explicit raw/displayed-count caveat; canonical AMD64 R4.6.1 image and renv lock; portable Make with stage locks/content-preserving recovery. Main practical limits are AMD64 emulation time, live TeX-package retrieval at build time, and the survey's non-causal/non-representative scope.

## November 19, 2026: requested report and figure revision

- Report reorganized into Background, Methods, Results and Discussion. Interpretive mechanisms and limitations are now concentrated in Discussion; statistical definitions and result values are retained.
- Figure 2B's former zero-to-estimate guide was replaced by actual individual 95% Wilson intervals. Figure 3B/4B retain their existing delta-method intervals. B panels now have greater width, zoomed labelled axes, small hollow points, endpoint caps and estimate/interval labels.
- Verification: fixed-container rebuild of both report formats, seven behavioural test files and immediate incremental check passed. All 25 existing statistical CSV/model files have unchanged SHA-256 hashes. All eight updated PDF pages and three revised figure PNGs were visually inspected; no off-page text or obscured interval bars remain.
- Evidence: planning/report_layout_revision_2026-11-19/REVISION.md and logs/layout_revision_validation.json. The earlier 20-command full fresh-clone acceptance remains recorded as the preceding analysis baseline; this presentation revision did not rerun that entire battery.

## November 19, 2026: scientific editorial rewrite

- Rewrote the English report around the association between accuracy trust and perceived job threat, followed by paired evidence that favorable attitudes or daily use can coexist with explicit distrust. Retained the four requested main sections and separated observations, adjusted associations and hypotheses.
- Reordered the report figures by narrative priority: career threat, paired attitudes/trust, frequency/trust, then adoption context. Pipeline filenames are preserved; report Figures 1-4 map to fig04, fig02, fig03 and fig01.
- Fixed-container PDF/HTML build and immediate incremental check passed. All eight pages were rendered and inspected; the final PDF has no off-page text, and HTML includes four embedded figures.
- All 25 statistical CSV/model artifacts and four graphics are byte-identical to their pre-edit versions. No analytical code, cohort definitions or uncertainty calculations changed. Prior seven-file tests and 20-command fresh-clone acceptance were not repeated for this editorial-only revision.
- Evidence: planning/editorial_rewrite_2026-11-19/REVISION.md and logs/editorial_rewrite_validation.json. Earlier source and rendered reports are preserved in the ignored before/ directory.

## November 19, 2026: adopted paired-flow Figure 2

- User selected candidate 01. Replaced the formal Figure 2 presentation with a count-preserving paired flow, retaining the 26,102-person cohort and the 4,732/18,948 explicit-distrust proportion with its original Wilson CI.
- Integrated the figure into scripts/fig02.R and existing Makefile dependencies, without requiring the exploratory folder or any new package. Updated Methods and the figure caption for the grouped display and removed the obsolete marginal-interval-panel description.
- Verification passed: fixed-container PDF/HTML build, immediate incremental check, all seven existing behavioural test files, unchanged hashes for all 25 statistical artifacts and the other three figures. The eight-page report was rendered and visually checked; no off-page text was detected. The HTML embeds the selected Figure 2 exactly.
- Evidence: planning/paired_flow_adoption_2026-11-19/REVISION.md and logs/paired_flow_adoption_validation.json. Prior report and Figure 2 versions are preserved in ignored before/.


## November 27, 2026: approved scientific extension

- Added main No/unsure/Yes multinomial threat analysis, daily-user task/experience models, frequency-by-experience interaction, conditional aOR/RRR tables, full-covariance standardized probabilities and matched five-fold model comparisons.
- Revised the English Background/Methods/Results/Discussion report around engagement with reservations, more definite career expectations and the distinction between association and prediction. Final report is 12 pages, with four main and two supplementary figures; the adopted paired flow is retained.
- Independent review reproduced probabilities/contrast SEs and every OOF score. Fixed five findings in one pass: none/other frustration conflicts, descriptive-sibling dependencies, omitted supplementary binary figure, duplicate imported OOF IDs and dirty-checkout acceptance reuse. Final experience samples are 13,170 and 12,952; broader task/threat/trust samples are unchanged.
- All 11 behavioural test files and integrated checks pass. All 12 PDF pages were rendered and inspected; six HTML graphics exactly match PNGs, with no off-page words. All 29 original statistical/model/figure hashes remain unchanged. Fifty statistical tables and OOF files exactly match the clean-clone recomputation.
- Acceptance: 26 successful command checks covering fresh build, standalone tests, parallel reports, immediate incremental checks, data/model/CV/runtime/figure recovery and one-figure source changes. A Docker EOF/125 interruption was separately retained, its source-verified checkout resumed after engine recovery, and the failed step successfully retried. No uninterrupted-run claim is made.
- Current analysis spec/plan, independent review/disposition and detailed validation are in planning/analysis_extension_2026-11-27/. Earlier versions, historical prototypes and acceptance evidence are preserved. The local analysis/ai-trust branch is retained; no merge, push, publication or course submission was performed.


## November 27, 2026: visual and editorial revision

- Implemented the user-provided four-figure design using existing results only: frequency distributions + experience probabilities/contrasts; paired flow + task probability differences + grouped experience ORs; adjusted career-threat probabilities + shared-scale contrasts; and log-loss lollipops with fold points. Brier remains supplementary.
- Reworked Results and captions to match every panel, distinguish the broader paired cohort from daily-user models, and retain non-causal interpretation. Added all four AICs and both same-sample nested LRTs to the supplement.
- Main and supplementary graphics now have native-width Helvetica vector PDFs and PNG counterparts. Actual final figure text is at least9pt. Figure2 uses one landscape page; the report remains12pages. All pages were rendered and inspected.
- Eleven existing test files pass; actual-geometry checks preserve all saved interval endpoints and correct stacked-label positioning. Six HTML images match their PNGs. A missing vector output recovered with14unrelated figure mtimes unchanged; immediate make-q all returned0.
- All56saved statistical/model/data artifacts remain byte-identical. No project model or CV producer was scheduled or rerun. The earlier26-command analysis acceptance remains historical; no repeat is claimed for this presentation-only revision.
- Detailed design, immutable before hashes and current validation are in planning/visual_revision_2026-11-27/. Prior report/assets and historical prototypes are preserved. Native PDF drawing avoids font-size loss from raster downscaling. Docker now declares the landscape TeX dependency.

## November 28: focused report and separate supplement

Reorganized the report around engagement, trust, perceived job threat and
predictive information. The final main PDF is six portrait pages; a separate
eight-page supplement retains coding details, full estimates, original analyses,
and model comparisons. Figure 2 now presents tasks and frustrations on a shared
probability-difference scale. The four frustration contrasts were derived from
the saved fit, without refitting any project model. All 56 prior analytical
artifacts remain byte-identical. Docker builds, 11 behavioural test files,
statistical/geometry checks, final incremental check, and all-page visual review
passed. See planning/focused_report_2026-11-28/VALIDATION.md for evidence.
