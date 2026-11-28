# Visual/editorial revision validation — November 27, 2026

**PASS.** This revision changes narration, visual presentation and page layout.
No model, feature coding, eligibility rule, prediction or statistical estimate
was added or changed. All 56 saved files under tables/, models/ and derived_data/
are byte-identical to the pre-revision snapshot. Analysis producer scripts,
configuration and renv.lock are unchanged.

## Final design

- Figure 1: observed five-level accuracy-trust distributions, the direct 26.5%
  daily-distrust callout, experience-specific adjusted probabilities and muted
  daily-minus-low-frequency probability contrasts. A single-row legend and
  taller distribution bars keep the percentages readable.
- Figure 2: the adopted count-preserving flow, daily-task probability differences
  and a grouped log-scale experience aOR forest. A is current-user context;
  B/C refer to daily users with distinct eligible Ns. Debugging use and reported
  debugging burden are highlighted as different measurements, not causal effects.
  One landscape page provides sufficient physical width for all three panels.
- Figure 3: adjusted No/unsure/Yes probabilities and three shared-scale contrast
  facets against neutral accuracy trust. Descriptive distributions move to the
  supplement, retaining their original denominators and separate binary model.
- Figure 4: pooled log-loss lollipops with five faint held-out-fold points.
  Incremental reductions identify the smaller-model denominator explicitly.
  Brier scores remain in the supplementary table.

All six graphics have native vector PDF and 300 dpi PNG outputs. The PDF report
uses standard Helvetica/Helvetica-Bold vector text. Actual final-page minimum
figure text is 9.00 pt on portrait pages and 9.11 pt on the landscape page,
measured from glyph geometry with axis rotation accounted for. HTML embeds
six complete PNGs. Shared variable palettes, small transparent markers and
thin solid interval bars are used throughout.

The supplement now lists all four career-threat AICs and both nested LRTs:
M1 to M3, LR=240.97 on 8 df, p=1.41e-47, AIC 45959.41 to 45734.44;
M2 to M3, LR=89.09 on 4 df, p=2.06e-18, AIC 45815.53 to 45734.44.
These values are read from existing completed output tables on the same
25,590 respondents. M0 AIC is 46125.89. No comparisons were refitted.

## Observed checks

- The existing 11-file behavioural test suite passed in Docker.
- Actual ggplot geometry verifies stacked percentage labels against their
  segments and centers. This caught and corrected a label-order issue caused
  by a text-color aesthetic. All 15 threat-probability intervals, 12 threat
  contrasts and nine log-scale experience OR intervals retain their exact
  saved endpoints. This check is an explicit report prerequisite.
- All 12 final PDF pages were rendered and visually inspected, including the
  landscape page, enlarged main figures and the complete supplementary tables.
  No off-page words or clipped labels were found. All informative figure text
  exceeds the requested 8 pt minimum at its final page size.
- HTML contains six complete image embeddings, each matching its saved PNG.
- A deliberately missing Figure 1 vector file was restored. Fourteen unrelated
  PNG/PDF file mtimes stayed unchanged. Immediate `make -q all` exited 0.
- The pre-change snapshot verifies all 56 analytical artifacts unchanged;
  the dry-run schedule contains no project data preparation, model fitting or
  cross-validation producer. Existing fixture tests are the only toy fits.

## Build and history

Make declares paired PNG/PDF outputs with the existing stage locks. A geometry
check target prevents inconsistent graphs from reaching report rendering.
Docker explicitly installs pdflscape for the landscape page; R dependencies
and statistical code remain fixed. Absolute image paths during rendering fix
HTML resource lookup while final image bytes are embedded in the HTML.

This is the visual revision of the previously validated analysis release,
not a rerun of its 26-command statistical acceptance campaign. That earlier
record remains in planning/analysis_extension_2026-11-27/. Earlier report and
figure versions are preserved under this revision's ignored before/ folder.
Historical potential_figures/ files are untouched. Work remains on the local
analysis/ai-trust branch; no remote publication was performed.

Evidence: logs/visual_revision_audit.json, visual_revision_validation.log,
visual_revision_tests.log, check_visual_geometry.txt,
visual_revision_delivery_build.log and visual_report_final/. The pre-change
manifest is analysis_hashes_before.json; design choices are in DESIGN.md.
