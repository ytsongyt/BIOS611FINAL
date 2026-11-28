source('scripts/summary_utils.R')
rd <- function(x)readr::read_csv(paste0('tables/',x,'.csv'),show_col_types=FALSE)
p <- rd('threat_multinomial_probabilities');ct <- rd('threat_multinomial_contrasts');daily <- rd('extension_coefficients')
fp <- rd('daily_frustration_contrasts');fb <- fp[fp$variable=='frust_debug_time',]
f <- rd('extension_cohort_flow');cv <- rd('extension_cv_comparisons');it <- rd('extension_nested_tests')
getp <- function(lev,outcome)100*p$estimate[p$level==lev & p$outcome==outcome]
getd <- function(outcome)ct[ct$level=='Highly trust' & ct$outcome==outcome,]
n <- function(k)format(f$n[f$cohort==k],big.mark=',',trim=TRUE)
x <- getd('Yes');u <- getd("I'm not sure")
a <- cv[cv$outcome=='Threat (3 categories)' & cv$reference=='Baseline' & cv$model=='M3',]
b <- cv[cv$outcome=='Accuracy trust (binary)' & cv$reference=='Full' & cv$model=='Interaction',]
y <- daily[daily$model=='daily_tasks' & daily$term=='task_debug',]
lines <- c('# 扩展分析结果阅读指南','',
 '本轮扩展在查看原有结果后提出，属于探索性分析；解释均限于调查回答之间的关联。',
 '','## 三分类职业威胁',
 sprintf('主要模型保留 No、Unsure 和 Yes，n=%s。高度信任者的调整后 Yes 概率为 %.1f%%，中立者为 %.1f%%。',n('threat'),getp('Highly trust','Yes'),getp('Neither trust nor distrust','Yes')),
 sprintf('高度信任相对中立的 Yes 概率差为 %.1f 个百分点（95%% CI %.1f 至 %.1f）；Unsure 概率差为 %.1f（%.1f 至 %.1f）。',x$difference_pp,x$lower_pp,x$upper_pp,u$difference_pp,u$lower_pp,u$upper_pp),
 '','## 每日使用者的异质性',
 sprintf('任务模型 n=%s；体验模型 n=%s。当前在调试/修复任务中使用 AI，与较低的明确不信任 odds 相关：aOR %.2f（95%% CI %.2f–%.2f）。',n('daily_tasks'),n('daily_experience'),y$OR,y$lower,y$upper),
 sprintf('报告调试负担与不信任概率高 %.1f 个百分点相关（95%% CI %.1f–%.1f）；来自既有体验模型的标准化结果。',fb$difference_pp,fb$lower_pp,fb$upper_pp),
 '任务使用、挫折体验与准确性评价在同一时间测量，不能据此确定原因或中介机制。未回答任务不等于不使用；未来计划不算当前使用。',
 '','## 经验交互与样本外信息',
 sprintf('职业威胁完整模型相对 prevalence-only baseline 的五折 OOF log loss 改善 %.2f%%；相同样本和划分下比较所有变量块。',a$relative_log_loss_pct),
 sprintf('信任交互模型相对完整加性模型的 OOF log loss 改善为 %.2f%%（低于0.04%%）。整体交互检验与预测增益回答不同的问题。',b$relative_log_loss_pct),
 '','## 报告与复现',
 '四张主图依次为频率/信任、配对流向与每日任务及挫折体验、三分类职业威胁、交叉验证比较。基础采用率及原二分类分析保留为补充。',
 '英文正文见 report.pdf / report.html；独立补充材料见 supplement.pdf / supplement.html。数据、模型、CV、图表均由 Makefile 在固定 Docker/R 环境中重建。')
writeLines(enc2utf8(lines),'RESULTS_SUMMARY_ZH.md',useBytes=TRUE)
