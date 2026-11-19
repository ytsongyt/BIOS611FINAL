# Scientific editorial revision

The report retains Background, Methods, Results and Discussion and is rewritten
for researchers outside the survey's immediate field. The leading finding is the
positive association between strong accuracy trust and perceived job threat.
Paired favorability/distrust and daily-use/distrust observations provide the
second thread; adoption proportions supply context rather than the opening result.
Interpretive mechanisms are explicitly hypothetical, and conditional model
estimates remain distinct from all-response descriptive percentages.

Report figure order is now career threat, paired favorability/trust,
frequency/trust, then adoption (Figures 1-4). The existing pipeline filenames
fig04, fig02, fig03 and fig01 are preserved. All four graphics, including the
previously revised interval bars, retain their exact bytes.

Verification:

- Fixed-container `make -j2 all` and immediate `make -q all` passed.
- The PDF has eight pages; the self-contained HTML embeds four graphics.
- All 25 statistical CSV/model artifacts and all four figure PNGs have unchanged
  SHA-256 hashes relative to the pre-edit record.
- Every PDF page was visually inspected, including reinspection of the final
  changed pages. No off-page text was detected.
- Analysis code and estimands are unchanged. The preceding seven-file test suite
  and 20-command fresh-clone acceptance remain the analysis baseline; they were
  not rerun for this editorial revision.

Detailed evidence is in logs/editorial_rewrite_validation.json. Previous source,
PDF and HTML versions are preserved in the ignored before/ directory.
