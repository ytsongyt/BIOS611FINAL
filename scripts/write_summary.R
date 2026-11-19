library(readr)
p <- read_csv('tables/joint_response_patterns.csv',show_col_types=FALSE)
a <- read_csv('tables/adjusted_probabilities.csv',show_col_types=FALSE)
c <- read_csv('tables/adjusted_contrasts.csv',show_col_types=FALSE)
cv <- read_csv('tables/cv_metrics.csv',show_col_types=FALSE)
get <- function(model,level)c[c$model==model & c$level==level,,drop=FALSE]
x <- get('trust','Daily'); y <- get('threat','Highly trust')
f <- p[p$pattern_id=='favorable_distrust',];d <- p[p$pattern_id=='daily_distrust',];t <- p[p$pattern_id=='trusting_threat_yes',]
lines <- c('# 分析结果阅读指南','',
'主线：采用行为、准确性信任与职业后果判断在同一受访者身上如何组合。完整解释与图见 [英文报告](report.pdf) 或 [HTML](report.html)。','',
'## 四个主要观察','',
'1. 在回答 AISelect 的 33,720 人中，78.5% 当前使用 AI，47.1% 每日使用。另有 15,471 人未回答该题，不能计为非使用者。',
sprintf('2. 在同一批 26,102 名当前使用者中，72.6%% 持正面态度，39.3%% 信任准确性；正面态度者中 %.1f%% 明确不信任（%s/%s，95%% Wilson 区间 %.1f%%–%.1f%%）。',100*f$estimate,f$numerator,f$denominator,100*f$lower,100*f$upper),
sprintf('3. 每日使用者中 %.1f%% 明确不信任（%s/%s）。与此同时，模型调整后每日使用者信任概率为49.4%%，低频者为17.4%%，差 %.1f 个百分点（95%% CI %.1f–%.1f；M1 n=25,852）。频繁使用与保留信任可以并存。',100*d$estimate,d$numerator,d$denominator,x$difference_pp,x$lower_pp,x$upper_pp),
sprintf('4. 信任准确性且回答威胁题的人中，%.1f%% 认为 AI 威胁当前工作（%s/%s；分母包括不确定回答）。在明确回答 Yes/No 者中，高度信任者的调整后威胁概率为31.1%%，中立者为16.6%%，差 %.1f 个百分点（95%% CI %.1f–%.1f；M2 n=20,028）。',100*t$estimate,t$numerator,t$denominator,y$difference_pp,y$lower_pp,y$upper_pp),'',
'## 解释与证据边界','',
'图2与图3说明使用、好感和准确性信任可以呈现不同组合；图4与“认为工具有能力也可能担心职业后果”的假说一致。但当前横断面数据无法区分熟悉度、反向选择、任务/工具差异等机制；职业威胁题测量感知，不是实际失业风险。',
'图4完整三类回答与 Yes/No 模型的目标不同，不能直接相减。中立、不确定、缺失及非使用者均单独处理。所有结果仅描述此自选调查样本，不作全球开发者总体外推。','',
sprintf('职业开发者子集、排除 YearsCode>60、加年龄及替换专业工作经验后，两项主要关联方向保持正向。五折 OOF AUC=%.3f，Brier=%.3f，对照基线=%.3f；组间关联清楚并不意味着很强的个体预测。',cv$auc[cv$fold=='OOF pooled'],cv$brier[cv$fold=='OOF pooled'],cv$baseline_brier[cv$fold=='OOF pooled']),'',
'## 数据来源','',
'本地 CSV 的 SHA-256 与 Stack Overflow 官方 Git LFS 对象一致。原始文件 49,191 行与官方结果页 49,009 人的差异原因仍未查明，没有为匹配人数而任意删行。','',
'R 代码、Makefile、Dockerfile、版本锁定和全部表格都在本项目目录；验收记录见 EXECUTION_LOG.md。')
writeLines(enc2utf8(lines),'RESULTS_SUMMARY_ZH.md',useBytes=TRUE)
