.DEFAULT_GOAL := all
RSCRIPT ?= Rscript
export RSCRIPT
export LC_ALL = en_US.UTF-8

COHORT_OUTPUTS := derived_data/cohorts.rds tables/cohort_flow.csv tables/variable_dictionary.csv tables/selection_comparison.csv
SUMMARY_OUTPUTS := tables/fig01_data.csv tables/adoption_overall.csv tables/fig02_data.csv tables/fig03_data.csv tables/fig04_data.csv tables/fig02_all_data.csv tables/fig04_all_data.csv tables/joint_response_patterns.csv tables/attitude_trust_marginals.csv
MODEL_OUTPUTS := models/trust_glm.rds models/threat_glm.rds tables/model_coefficients.csv tables/adjusted_probabilities.csv tables/adjusted_contrasts.csv tables/model_diagnostics.csv tables/model_sample_descriptives.csv tables/model_support_counts.csv tables/sensitivity_probabilities.csv tables/sensitivity_contrasts.csv tables/sensitivity_diagnostics.csv tables/sensitivity_coefficients.csv
CV_OUTPUTS := derived_data/oof_predictions.csv tables/cv_metrics.csv
LEGACY_FIGURES := figures/fig01_ai_use.png figures/fig02_sentiment_trust.png figures/fig03_use_trust.png figures/fig04_trust_threat.png
FIGURES := figures/fig01_frequency_experience.png figures/fig01_frequency_experience.pdf figures/fig02_paired_daily.png figures/fig02_paired_daily.pdf figures/fig03_threat_multinomial.png figures/fig03_threat_multinomial.pdf figures/fig04_model_comparison.png figures/fig04_model_comparison.pdf
SUPPLEMENT_FIGURES := figures/supp01_original_threat.png figures/supp01_original_threat.pdf figures/supp02_experience.png figures/supp02_experience.pdf
FLOW_FIGURES := figures/sample_flow.png figures/sample_flow.pdf
PRESENTATION_OUTPUTS := tables/daily_frustration_probabilities.csv tables/daily_frustration_contrasts.csv
EXT_DATA_OUTPUTS := derived_data/extension_cohorts.rds tables/extension_cohort_flow.csv tables/extension_availability.csv tables/extension_response_flags.csv tables/extension_qc_summary.csv tables/daily_descriptives.csv tables/extension_selection.csv tables/daily_threat_descriptives.csv
EXT_MODEL_OUTPUTS := models/extension_models.rds tables/threat_multinomial_probabilities.csv tables/threat_multinomial_contrasts.csv tables/threat_frequency_probabilities.csv tables/threat_frequency_contrasts.csv tables/daily_task_probabilities.csv tables/daily_task_contrasts.csv tables/trust_interaction_probabilities.csv tables/trust_interaction_contrasts.csv tables/extension_coefficients.csv tables/extension_model_diagnostics.csv tables/extension_nested_tests.csv tables/threat_multinomial_support.csv
EXT_CV_OUTPUTS := derived_data/oof_threat_multinomial.csv tables/cv_threat_multinomial.csv tables/folds_threat_multinomial.csv derived_data/oof_trust_comparison.csv tables/cv_trust_comparison.csv tables/folds_trust_comparison.csv tables/extension_cv_comparisons.csv
DATA_FILES := archive/survey_results_public.csv archive/survey_results_schema.csv archive/2025_Developer_Survey_Tool.pdf
CHECK_OUTPUTS := logs/check_artifacts.json logs/session_info.txt logs/check_extension.json
TEST_FILES := $(wildcard tests/test_*.R) $(wildcard tests/test_*.py) tests/run_all.R scripts/acceptance_utils.py

.PHONY: all clean check test data-check figures models extensions
all: report.pdf report.html supplement.pdf supplement.html RESULTS_SUMMARY_ZH.md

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
figures/fig02_sentiment_trust.png: tables/fig02_data.csv tables/joint_response_patterns.csv scripts/fig02.R scripts/plot_utils.R config/analysis.R
	@$(RSCRIPT) --vanilla scripts/fig02.R
figures/fig03_use_trust.png: tables/fig03_data.csv tables/adjusted_probabilities.csv tables/adjusted_contrasts.csv tables/joint_response_patterns.csv scripts/fig03.R scripts/plot_utils.R config/analysis.R
	@$(RSCRIPT) --vanilla scripts/fig03.R
figures/fig04_trust_threat.png: tables/fig04_data.csv tables/adjusted_probabilities.csv tables/adjusted_contrasts.csv scripts/fig04.R scripts/plot_utils.R config/analysis.R
	@$(RSCRIPT) --vanilla scripts/fig04.R

$(EXT_DATA_OUTPUTS): derived_data/cohorts.rds archive/survey_results_public.csv config/extension.R scripts/extension_data_utils.R scripts/prepare_extension.R scripts/data_utils.R scripts/run_stage.sh
	@STAGE_OUTPUTS="$(EXT_DATA_OUTPUTS)" bash scripts/run_stage.sh extension-data "$@" scripts/prepare_extension.R $^

$(EXT_MODEL_OUTPUTS): derived_data/extension_cohorts.rds models/trust_glm.rds config/analysis.R config/extension.R scripts/extension_model_utils.R scripts/fit_extension_models.R scripts/model_utils.R scripts/data_utils.R scripts/run_stage.sh
	@STAGE_OUTPUTS="$(EXT_MODEL_OUTPUTS)" bash scripts/run_stage.sh extension-models "$@" scripts/fit_extension_models.R $^

$(EXT_CV_OUTPUTS): derived_data/extension_cohorts.rds derived_data/oof_predictions.csv config/analysis.R config/extension.R scripts/extension_model_utils.R scripts/extension_cv_utils.R scripts/cross_validate_extension.R scripts/model_utils.R scripts/data_utils.R scripts/run_stage.sh
	@STAGE_OUTPUTS="$(EXT_CV_OUTPUTS)" bash scripts/run_stage.sh extension-cv "$@" scripts/cross_validate_extension.R $^

$(PRESENTATION_OUTPUTS): models/extension_models.rds derived_data/extension_cohorts.rds scripts/prepare_presentation.R scripts/extension_model_utils.R scripts/model_utils.R scripts/data_utils.R config/analysis.R config/extension.R scripts/run_stage.sh
	@STAGE_OUTPUTS="$(PRESENTATION_OUTPUTS)" bash scripts/run_stage.sh presentation "$@" scripts/prepare_presentation.R $^

figures/fig01_frequency_experience.png figures/fig01_frequency_experience.pdf: tables/fig03_data.csv tables/joint_response_patterns.csv tables/adjusted_probabilities.csv scripts/fig_extension01.R scripts/extension_plot_utils.R scripts/plot_utils.R config/extension.R scripts/run_stage.sh
	@STAGE_OUTPUTS="figures/fig01_frequency_experience.png figures/fig01_frequency_experience.pdf" bash scripts/run_stage.sh visual-fig01 "$@" scripts/fig_extension01.R $^

figures/fig02_paired_daily.png figures/fig02_paired_daily.pdf: tables/fig02_data.csv tables/joint_response_patterns.csv $(PRESENTATION_OUTPUTS) tables/daily_task_contrasts.csv scripts/fig02.R scripts/fig_extension02.R scripts/extension_plot_utils.R scripts/plot_utils.R config/extension.R scripts/run_stage.sh
	@STAGE_OUTPUTS="figures/fig02_paired_daily.png figures/fig02_paired_daily.pdf" bash scripts/run_stage.sh visual-fig02 "$@" scripts/fig_extension02.R $^

figures/fig03_threat_multinomial.png figures/fig03_threat_multinomial.pdf: tables/threat_multinomial_probabilities.csv tables/threat_multinomial_contrasts.csv scripts/fig_extension03.R scripts/extension_plot_utils.R scripts/plot_utils.R config/extension.R scripts/run_stage.sh
	@STAGE_OUTPUTS="figures/fig03_threat_multinomial.png figures/fig03_threat_multinomial.pdf" bash scripts/run_stage.sh visual-fig03 "$@" scripts/fig_extension03.R $^

figures/fig04_model_comparison.png figures/fig04_model_comparison.pdf: tables/cv_threat_multinomial.csv tables/cv_trust_comparison.csv tables/extension_cv_comparisons.csv scripts/fig_extension04.R scripts/extension_plot_utils.R scripts/plot_utils.R config/extension.R scripts/run_stage.sh
	@STAGE_OUTPUTS="figures/fig04_model_comparison.png figures/fig04_model_comparison.pdf" bash scripts/run_stage.sh visual-fig04 "$@" scripts/fig_extension04.R $^

figures/supp01_original_threat.png figures/supp01_original_threat.pdf: tables/fig04_data.csv tables/adjusted_probabilities.csv scripts/fig_supplementary.R scripts/extension_plot_utils.R scripts/plot_utils.R config/extension.R scripts/run_stage.sh
	@STAGE_OUTPUTS="figures/supp01_original_threat.png figures/supp01_original_threat.pdf" bash scripts/run_stage.sh visual-supplement "$@" scripts/fig_supplementary.R $^

figures/supp02_experience.png figures/supp02_experience.pdf: tables/trust_interaction_probabilities.csv tables/trust_interaction_contrasts.csv scripts/fig_supp_interaction.R scripts/extension_plot_utils.R scripts/plot_utils.R config/extension.R scripts/run_stage.sh
	@STAGE_OUTPUTS="figures/supp02_experience.png figures/supp02_experience.pdf" bash scripts/run_stage.sh visual-interaction "$@" scripts/fig_supp_interaction.R $^

$(FLOW_FIGURES): tables/cohort_flow.csv scripts/fig_sample_flow.R scripts/extension_plot_utils.R scripts/plot_utils.R config/extension.R scripts/run_stage.sh
	@STAGE_OUTPUTS="$(FLOW_FIGURES)" bash scripts/run_stage.sh visual-flow "$@" scripts/fig_sample_flow.R $^

models: $(MODEL_OUTPUTS) $(EXT_MODEL_OUTPUTS)
extensions: $(EXT_DATA_OUTPUTS) $(EXT_MODEL_OUTPUTS) $(EXT_CV_OUTPUTS)
figures: $(FIGURES) $(SUPPLEMENT_FIGURES) $(FLOW_FIGURES) $(LEGACY_FIGURES)
test:
	@$(RSCRIPT) --vanilla tests/run_all.R

$(CHECK_OUTPUTS): $(EXT_DATA_OUTPUTS) $(EXT_MODEL_OUTPUTS) $(EXT_CV_OUTPUTS) scripts/check_extension.R scripts/extension_cv_utils.R scripts/extension_model_utils.R scripts/extension_data_utils.R config/extension.R $(COHORT_OUTPUTS) $(SUMMARY_OUTPUTS) $(MODEL_OUTPUTS) $(CV_OUTPUTS) scripts/check_artifacts.R scripts/run_checks.R scripts/run_stage.sh $(TEST_FILES) scripts/data_utils.R scripts/model_utils.R scripts/summary_utils.R
	@STAGE_OUTPUTS="$(CHECK_OUTPUTS)" bash scripts/run_stage.sh checks "$@" scripts/run_checks.R $^
check: $(CHECK_OUTPUTS)

logs/check_visual_geometry.txt: $(FIGURES) $(SUPPLEMENT_FIGURES) $(FLOW_FIGURES) $(PRESENTATION_OUTPUTS) scripts/check_visual_figures.R
	@$(RSCRIPT) --vanilla scripts/check_visual_figures.R > "$@.tmp" 2>&1 && mv "$@.tmp" "$@"

report.pdf: report.Rmd scripts/report_setup.R scripts/render_report.R $(FLOW_FIGURES) $(PRESENTATION_OUTPUTS) logs/check_visual_geometry.txt $(FIGURES) $(SUPPLEMENT_FIGURES) $(EXT_DATA_OUTPUTS) $(EXT_MODEL_OUTPUTS) $(EXT_CV_OUTPUTS) $(COHORT_OUTPUTS) $(SUMMARY_OUTPUTS) $(MODEL_OUTPUTS) $(CV_OUTPUTS) $(CHECK_OUTPUTS) source_data/upstream_comparison.json
	@$(RSCRIPT) --vanilla scripts/render_report.R pdf
report.html: report.Rmd scripts/report_setup.R scripts/render_report.R $(FLOW_FIGURES) $(PRESENTATION_OUTPUTS) logs/check_visual_geometry.txt $(FIGURES) $(SUPPLEMENT_FIGURES) $(EXT_DATA_OUTPUTS) $(EXT_MODEL_OUTPUTS) $(EXT_CV_OUTPUTS) $(COHORT_OUTPUTS) $(SUMMARY_OUTPUTS) $(MODEL_OUTPUTS) $(CV_OUTPUTS) $(CHECK_OUTPUTS) source_data/upstream_comparison.json
	@$(RSCRIPT) --vanilla scripts/render_report.R html

REPORT_INPUTS := scripts/report_setup.R scripts/render_report.R logs/check_visual_geometry.txt $(SUPPLEMENT_FIGURES) $(PRESENTATION_OUTPUTS) $(EXT_DATA_OUTPUTS) $(EXT_MODEL_OUTPUTS) $(EXT_CV_OUTPUTS) $(COHORT_OUTPUTS) $(SUMMARY_OUTPUTS) $(MODEL_OUTPUTS) $(CV_OUTPUTS) $(CHECK_OUTPUTS) source_data/upstream_comparison.json
supplement.pdf: supplement.Rmd $(REPORT_INPUTS)
	@$(RSCRIPT) --vanilla scripts/render_report.R pdf supplement
supplement.html: supplement.Rmd $(REPORT_INPUTS)
	@$(RSCRIPT) --vanilla scripts/render_report.R html supplement

RESULTS_SUMMARY_ZH.md: scripts/write_extension_summary.R scripts/summary_utils.R $(PRESENTATION_OUTPUTS) $(EXT_DATA_OUTPUTS) $(EXT_MODEL_OUTPUTS) $(EXT_CV_OUTPUTS)
	@$(RSCRIPT) --vanilla scripts/write_extension_summary.R

clean:
	rm -rf derived_data tables models figures logs report.pdf report.html report_files report_cache report.tex report.log report.knit.md supplement.pdf supplement.html supplement.tex supplement.log supplement.knit.md supplement_files supplement_cache RESULTS_SUMMARY_ZH.md
