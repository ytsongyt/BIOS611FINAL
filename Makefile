.DEFAULT_GOAL := all
RSCRIPT ?= Rscript
export RSCRIPT
export LC_ALL = en_US.UTF-8

COHORT_OUTPUTS := derived_data/cohorts.rds tables/cohort_flow.csv tables/variable_dictionary.csv tables/selection_comparison.csv
SUMMARY_OUTPUTS := tables/fig01_data.csv tables/adoption_overall.csv tables/fig02_data.csv tables/fig03_data.csv tables/fig04_data.csv tables/fig02_all_data.csv tables/fig04_all_data.csv tables/joint_response_patterns.csv tables/attitude_trust_marginals.csv
MODEL_OUTPUTS := models/trust_glm.rds models/threat_glm.rds tables/model_coefficients.csv tables/adjusted_probabilities.csv tables/adjusted_contrasts.csv tables/model_diagnostics.csv tables/model_sample_descriptives.csv tables/model_support_counts.csv tables/sensitivity_probabilities.csv tables/sensitivity_contrasts.csv tables/sensitivity_diagnostics.csv tables/sensitivity_coefficients.csv
CV_OUTPUTS := derived_data/oof_predictions.csv tables/cv_metrics.csv
FIGURES := figures/fig01_ai_use.png figures/fig02_sentiment_trust.png figures/fig03_use_trust.png figures/fig04_trust_threat.png
DATA_FILES := archive/survey_results_public.csv archive/survey_results_schema.csv archive/2025_Developer_Survey_Tool.pdf
CHECK_OUTPUTS := logs/check_artifacts.json logs/session_info.txt
TEST_FILES := $(wildcard tests/test_*.R) tests/run_all.R

.PHONY: all clean check test data-check figures models
all: report.pdf report.html RESULTS_SUMMARY_ZH.md

data-check: logs/data_validation.json

$(DATA_FILES):
	@bash scripts/run_stage.sh verify "$@" scripts/verify_data.R

logs/data_validation.json: $(DATA_FILES) archive.zip source_data/manifest.json scripts/verify_data.R scripts/data_utils.R scripts/run_stage.sh
	@bash scripts/run_stage.sh verify "$@" scripts/verify_data.R $^

derived_data/survey_clean.rds: $(DATA_FILES) logs/data_validation.json scripts/clean_data.R scripts/data_utils.R config/analysis.R
	@$(RSCRIPT) --vanilla scripts/clean_data.R
	@touch "$@"

$(COHORT_OUTPUTS): derived_data/survey_clean.rds scripts/make_cohorts.R scripts/data_utils.R config/analysis.R scripts/run_stage.sh
	@STAGE_OUTPUTS="$(COHORT_OUTPUTS)" bash scripts/run_stage.sh cohorts "$@" scripts/make_cohorts.R $^

$(SUMMARY_OUTPUTS): derived_data/cohorts.rds scripts/summarize.R scripts/summary_utils.R config/analysis.R scripts/run_stage.sh
	@STAGE_OUTPUTS="$(SUMMARY_OUTPUTS)" bash scripts/run_stage.sh summarize "$@" scripts/summarize.R $^

$(MODEL_OUTPUTS): derived_data/cohorts.rds scripts/fit_models.R scripts/model_utils.R scripts/summary_utils.R config/analysis.R scripts/run_stage.sh
	@STAGE_OUTPUTS="$(MODEL_OUTPUTS)" bash scripts/run_stage.sh models "$@" scripts/fit_models.R $^

$(CV_OUTPUTS): derived_data/cohorts.rds scripts/cross_validate.R scripts/model_utils.R config/analysis.R scripts/run_stage.sh
	@STAGE_OUTPUTS="$(CV_OUTPUTS)" bash scripts/run_stage.sh cv "$@" scripts/cross_validate.R $^

figures/fig01_ai_use.png: tables/fig01_data.csv tables/adoption_overall.csv scripts/fig01.R scripts/plot_utils.R config/analysis.R
	@$(RSCRIPT) --vanilla scripts/fig01.R
figures/fig02_sentiment_trust.png: tables/fig02_data.csv tables/attitude_trust_marginals.csv tables/joint_response_patterns.csv scripts/fig02.R scripts/plot_utils.R scripts/summary_utils.R config/analysis.R
	@$(RSCRIPT) --vanilla scripts/fig02.R
figures/fig03_use_trust.png: tables/fig03_data.csv tables/adjusted_probabilities.csv tables/adjusted_contrasts.csv tables/joint_response_patterns.csv scripts/fig03.R scripts/plot_utils.R config/analysis.R
	@$(RSCRIPT) --vanilla scripts/fig03.R
figures/fig04_trust_threat.png: tables/fig04_data.csv tables/adjusted_probabilities.csv tables/adjusted_contrasts.csv scripts/fig04.R scripts/plot_utils.R config/analysis.R
	@$(RSCRIPT) --vanilla scripts/fig04.R

models: $(MODEL_OUTPUTS)
figures: $(FIGURES)
test:
	@$(RSCRIPT) --vanilla tests/run_all.R

$(CHECK_OUTPUTS): $(COHORT_OUTPUTS) $(SUMMARY_OUTPUTS) $(MODEL_OUTPUTS) $(CV_OUTPUTS) scripts/check_artifacts.R scripts/run_checks.R scripts/run_stage.sh $(TEST_FILES) scripts/data_utils.R scripts/model_utils.R scripts/summary_utils.R
	@STAGE_OUTPUTS="$(CHECK_OUTPUTS)" bash scripts/run_stage.sh checks "$@" scripts/run_checks.R $^
check: $(CHECK_OUTPUTS)

report.pdf: report.Rmd scripts/render_report.R $(FIGURES) $(COHORT_OUTPUTS) $(SUMMARY_OUTPUTS) $(MODEL_OUTPUTS) $(CV_OUTPUTS) $(CHECK_OUTPUTS) source_data/upstream_comparison.json
	@$(RSCRIPT) --vanilla scripts/render_report.R pdf
report.html: report.Rmd scripts/render_report.R $(FIGURES) $(COHORT_OUTPUTS) $(SUMMARY_OUTPUTS) $(MODEL_OUTPUTS) $(CV_OUTPUTS) $(CHECK_OUTPUTS) source_data/upstream_comparison.json
	@$(RSCRIPT) --vanilla scripts/render_report.R html

RESULTS_SUMMARY_ZH.md: scripts/write_summary.R scripts/summary_utils.R tables/joint_response_patterns.csv tables/adjusted_probabilities.csv tables/adjusted_contrasts.csv tables/cv_metrics.csv tables/adoption_overall.csv tables/attitude_trust_marginals.csv tables/cohort_flow.csv tables/sensitivity_contrasts.csv
	@$(RSCRIPT) --vanilla scripts/write_summary.R

clean:
	rm -rf derived_data tables models figures logs report.pdf report.html report_files report_cache report.tex report.log report.knit.md RESULTS_SUMMARY_ZH.md
