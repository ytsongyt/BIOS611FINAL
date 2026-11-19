# Adopted paired-flow Figure 2

The user selected candidate 01. Figure 2 now presents the paired attitude/trust
responses as a count-preserving alluvial flow, with favorable attitudes paired
with explicit accuracy distrust highlighted. The paired cohort remains 26,102;
the focal proportion remains 4,732/18,948 = 25.0% (95% Wilson CI 24.4%-25.6%).

The production implementation is scripts/fig02.R and uses existing locked
packages. It is independent of the exploratory candidate folder. The Makefile
rebuilds the selected figure and report directly from the existing tables.
Methods and the Figure 2 caption explain the display aggregation and remove
obsolete references to the previous marginal-interval panel. Other substantive
report prose and numerical results are unchanged.

Verification: fixed-container PDF/HTML build, immediate incremental check and
all seven existing behavioural test files passed. All 25 statistical CSV/model
artifacts and the other three figures are byte-identical. The eight-page PDF
was rendered; the new figure and page 4 were inspected at full size, and all
pages were reviewed together. No off-page text was detected. The HTML's second
embedded graphic exactly matches the selected Figure 2 PNG.

Evidence: logs/paired_flow_adoption_validation.json. Previous versions are in
ignored before/. The earlier full fresh-clone acceptance remains historical;
that entire battery was not repeated for this figure revision.
