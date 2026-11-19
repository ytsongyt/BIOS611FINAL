# Analysis execution record

Plan: PROJECT_PLAN.md. All work stays in this project directory.

- Ruling: This directory was not a Git repository. Initialize a dedicated local repository on analysis/ai-trust here, rather than create a separate worktree outside the user-specified directory. No remote publication is authorized or performed.
- Pre-flight: verify_data -> clean_data -> cohorts -> summaries/models/CV -> figures/report; preserve all documented cohort definitions and exact input hashes. Figure 4 descriptive and model probabilities have different denominators and are labelled separately.
- Ruling: Use the supplied, checksum-locked Kaggle release. The published 49,009-response count differs from its 49,191 rows; retain and disclose the discrepancy unless a source comparison establishes its cause. Never delete 182 arbitrary rows.
- Ruling: Host Make is 3.81. Prefer portable per-artifact rules and validated single-output stages over GNU grouped targets, so local and container builds share the same interface. Test parallel and missing-output rebuilding explicitly.
- Pending: Tasks 1-5; local/container build, tests, fresh-clone verification, figure/PDF inspection, final independent review.
