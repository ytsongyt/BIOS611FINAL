# Focused report revision — November 28, 2026

PASS. The main report is six portrait pages with Background, Methods, Results,
Discussion and references. The separate supplement is eight portrait pages.
Both also have self-contained HTML versions. All final pages were rendered and
visually reviewed; the supplementary population table is kept together, and
Discussion begins its own main-report page.

## Narrative and visual requirements

The central question is whether frequent AI engagement implies accuracy trust
and reassurance about work. Results connect engagement, daily-user experiences,
perceived job threat, and held-out predictive information. Unsure remains an
observed response category, without being equated with psychological certainty.

- Main Figure 1 emphasizes the overall additive frequency association and the
  26.5% observed daily-distrust proportion. Experience-specific estimates are
  in Supplementary Figure 2 and receive a single consistency sentence in Results.
- Figure 2 is portrait: paired responses above task/frustration probability
  contrasts. The favorable-to-distrust ribbon is highlighted and labelled 25.0%.
  The distinct current-user and daily-user samples/models are stated explicitly.
  Complex-task ORs appear only in the supplementary estimates.
- Figure 3 retains three-category probabilities and common-scale contrasts,
  highlighting highly-trust Yes (+13.8 pp) and both focal Unsure differences.
  Blue/amber/orange mappings and thin intervals are consistent throughout.
- Figure 4 labels each pooled loss improvement directly, retaining five faint
  fold values. Different panel ranges and outcome-specific baselines are explicit.
  Raw losses and Brier scores are supplementary. Incremental interaction gain
  is described as less than 0.04%, avoiding unnecessary precision.

The unnumbered source-response flow precedes a five-row main population table.
There are exactly four numbered main figures. No landscape pages remain.
Main figure text is native Helvetica vector text, with an actual minimum size
of 9.26 pt; supplementary figure text has a minimum of 9.00 pt. HTML embeds five
main PNGs (including the flow) and two supplementary PNGs; all seven match their
saved source images by SHA-256.

## Statistical integrity and post-estimation

All 56 pre-existing files under tables/, models/ and derived_data/ remain
byte-identical to baseline d87b8a1e2bb3cd0c46e3d9708cb1beb93483e820. No project
model, CV prediction, eligibility rule, feature configuration or analysis producer
was changed or refitted. The pre-change manifest is baseline_hashes.json.

Two new presentation tables contain standardized frustration probabilities and
four paired contrasts from the saved daily_experience fit and its original
13,170 respondents. Direct model prediction and independent finite-difference
full-covariance standard errors agree with the analytic calculation. For reporting
a debugging burden versus not selecting it, the difference is +7.8411 pp
(95% CI 6.4228 to 9.2593); the report displays +7.8 (6.4 to 9.3).

The actual ggplot geometry check confirms stacked labels against segment widths
and centers, all 15 multinomial probability intervals, 12 threat contrasts, and
8 task/frustration intervals against their saved endpoints. Transparent markers
leave the intervals visible.

## Reproducible build and checks

Observed in the fixed bios611-ai-survey Docker image:

- `make -j2 all` completed with exit 0, producing both PDFs and both HTML files.
- The existing 11-file behavioural suite, integrated analytical checks, and
  extension artifact/model-comparison checks passed. Fixture fits in the tests
  are separate from the unchanged project models.
- Final `make -q all` exited 0: no task needs rebuilding.
- The dry-run schedule before building contained no project data preparation,
  model-fitting or cross-validation producer.
- `git diff --check` passed. All 14 final pages were visually inspected, and the
  PDF audit found no near-empty pages or text outside the page bounds.

The first compile identified an unavailable, newly requested title macro package;
it was removed in favor of the existing LaTeX title settings. No package or image
change was required. The remaining LaTeX release-date warning is nonfatal.

Evidence: deliverable_audit.json and verify_deliverables.py; logs/
focused_postestimation.log, focused_make_dryrun.txt, focused_build.log,
focused_build_final.log, focused_supplement_layout.log, focused_delivery_check.log,
check_visual_geometry.txt and focused_pdf_preview/. Main and supplementary PDF/HTML
SHA-256 values are in deliverable_audit.json. Rendering with the bundled fontconfig
file avoids a host Poppler configuration warning.

Prior source/report files are preserved in the ignored before/ directory.
Historical potential_figures/ assets are untouched. Changes remain local on
analysis/ai-trust; no remote publication was performed.
