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
