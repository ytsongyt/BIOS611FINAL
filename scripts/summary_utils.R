wilson_interval <- function(k,n) {
  if(n==0) return(c(lower=NA_real_,upper=NA_real_))
  z <- qnorm(.975); p <- k/n; den <- 1+z*z/n
  ctr <- (p+z*z/(2*n))/den; half <- z*sqrt(p*(1-p)/n+z*z/(4*n*n))/den
  c(lower=max(0,ctr-half),upper=min(1,ctr+half))
}
pattern_summary <- function(d,pattern_id,cohort,condition,outcome) {
  stopifnot(length(condition)==nrow(d),length(outcome)==nrow(d),!anyNA(condition),!anyNA(outcome),!anyDuplicated(d$ResponseId))
  den <- sum(condition); k <- sum(condition & outcome); ci <- wilson_interval(k,den)
  data.frame(pattern_id=pattern_id,cohort=cohort,numerator=k,denominator=den,
    estimate=if(den)k/den else NA_real_,lower=ci[1],upper=ci[2],ci_method='95% Wilson',
    joint_n=k,joint_denominator=nrow(d),joint_pct=if(nrow(d))100*k/nrow(d) else NA_real_)
}
response_table <- function(d,group,response,cohort,levels) {
  x <- data.frame(group=ifelse(is.na(group),'Missing',as.character(group)),response=as.character(response))
  if(anyNA(x$response)) stop('Response table requires observed responses')
  x <- dplyr::count(x,group,response,name='n')
  x <- tidyr::complete(x,group,response=levels,fill=list(n=0))
  x <- dplyr::group_by(x,group)
  x <- dplyr::mutate(x,denominator=sum(n),pct=100*n/denominator,cohort=cohort)
  dplyr::ungroup(x)
}
chinese_summary <- function(t) {
  getp <- function(model,level)t$probabilities$estimate[t$probabilities$model==model & t$probabilities$level==level]
  getc <- function(model,level)t$contrasts[t$contrasts$model==model & t$contrasts$level==level,,drop=FALSE]
  n <- function(id)t$cohorts$n[t$cohorts$cohort==id]
  getpattern <- function(id)t$patterns[t$patterns$pattern_id==id,,drop=FALSE]
  f <- getpattern('favorable_distrust');d <- getpattern('daily_distrust');q <- getpattern('trusting_threat_yes')
  x <- getc('trust','Daily');y <- getc('threat','Highly trust');cv <- t$cv[t$cv$fold=='OOF pooled',]
  current <- sum(t$adoption$pct[t$adoption$response %in% c('Daily','Weekly','Monthly / infrequently')])
  daily <- t$adoption$pct[t$adoption$response=='Daily']
  favorable <- t$marginals$pct[t$marginals$measure=='Favorable / very favorable']
  trust <- t$marginals$pct[t$marginals$measure=='Somewhat / highly trust']
  s <- t$sensitivities
  focal <- s[grepl('(professional|experience_le60|plus_age|work_experience)$',s$model) & ((grepl('^trust_',s$model)&s$level=='Daily') | (grepl('^threat_',s$model)&s$level=='Highly trust')),]
  stability <- if(nrow(focal)>0 && all(focal$difference_pp>0)) '已实施的同目标敏感性分析中，两项主要关联方向保持正向。' else '敏感性分析的方向并非全部保持正向；应结合各自人群与区间解释，不能只保留支持主线的结果。'
  c('# 分析结果阅读指南','',
  '主线：采用行为、准确性信任与职业后果判断在同一受访者身上如何组合。完整图文见 [英文报告](report.pdf) 或 [HTML](report.html)。','',
  '## 四个主要观察','',
  sprintf('1. 在回答 AISelect 的 %s 人中，%.1f%% 当前使用 AI，%.1f%% 每日使用。另有 %s 人未回答该题，不能计为非使用者。',n('D1'),current,daily,n('D0')-n('D1')),
  sprintf('2. 在同一批 %s 名当前使用者中，%.1f%% 持正面态度，%.1f%% 信任准确性；正面态度者中 %.1f%% 明确不信任（%s/%s，95%% Wilson 区间 %.1f%%-%.1f%%）。',n('D2'),favorable,trust,100*f$estimate,f$numerator,f$denominator,100*f$lower,100*f$upper),
  sprintf('3. 每日使用者中 %.1f%% 明确不信任（%s/%s）。模型调整后每日使用者信任概率为 %.1f%%，低频者为 %.1f%%，差 %.1f 个百分点（95%% CI %.1f-%.1f；M1 n=%s）。使用频率与信任是条件关联，不能据此确定时间或因果方向。',100*d$estimate,d$numerator,d$denominator,100*getp('trust','Daily'),100*getp('trust','Monthly / infrequently'),x$difference_pp,x$lower_pp,x$upper_pp,n('M1')),
  sprintf('4. 信任准确性且回答威胁题的人中，%.1f%% 认为 AI 威胁当前工作（%s/%s；分母包括不确定回答）。在明确回答 Yes/No 者中，高度信任者的调整后威胁概率为 %.1f%%，中立者为 %.1f%%，差 %.1f 个百分点（95%% CI %.1f-%.1f；M2 n=%s）。',100*q$estimate,q$numerator,q$denominator,100*getp('threat','Highly trust'),100*getp('threat','Neither trust nor distrust'),y$difference_pp,y$lower_pp,y$upper_pp,n('M2')),'',
  '## 解释与证据边界','',
  '这些回答组合允许讨论实用评价、可靠性判断和职业后果判断的区别，但不能据此认定稳定心理类型。当前横断面数据无法区分熟悉度、反向选择、任务/工具差异等机制；职业威胁题测量感知，不是实际失业风险。',
  '图4完整三类回答与 Yes/No 模型的目标不同，不能直接相减。中立、不确定、缺失及非使用者均单独处理。所有结果仅描述此自选调查样本，不作全球开发者总体外推。','',stability,
  sprintf('五折 OOF AUC=%.3f，Brier=%.3f，对照基线=%.3f；预测评价与组间条件关联是不同问题。',cv$auc,cv$brier,cv$baseline_brier),'',
  '## 数据来源与复现','',
  sprintf('本地 CSV 的 SHA-256 与 Stack Overflow 官方 Git LFS 对象一致。原始文件 %s 行与官方结果页 49,009 人的差异原因仍未查明，没有为匹配人数而任意删行。',n('D0')),
  'R 代码、Makefile、Dockerfile、版本锁定和表格均在本项目目录；验收记录见 EXECUTION_LOG.md。')
}
