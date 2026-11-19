source('scripts/summary_utils.R')
stopifnot(exists('chinese_summary'))
t <- list(
 patterns=data.frame(pattern_id=c('daily_distrust','favorable_distrust','trusting_threat_yes'),numerator=c(3,2,1),denominator=c(10,5,2),estimate=c(.3,.4,.5),lower=c(.2,.3,.4),upper=c(.4,.5,.6)),
 probabilities=data.frame(model=c('trust','trust','threat','threat'),level=c('Daily','Monthly / infrequently','Highly trust','Neither trust nor distrust'),estimate=c(.6,.2,.4,.1)),
 contrasts=data.frame(model=c('trust','threat'),level=c('Daily','Highly trust'),difference_pp=c(40,30),lower_pp=c(30,20),upper_pp=c(50,40)),
 cv=data.frame(fold='OOF pooled',auc=.7,brier=.2,baseline_brier=.24),
 adoption=data.frame(response=c('Daily','Weekly','Monthly / infrequently','Plan to use','No plans'),pct=c(60,20,10,5,5)),
 marginals=data.frame(measure=c('Favorable / very favorable','Somewhat / highly trust'),pct=c(60,30)),
 cohorts=data.frame(cohort=c('D0','D1','D2','M1','M2'),n=c(200,100,80,70,60)),
 sensitivities=data.frame(model=c('trust_professional','threat_professional'),level=c('Daily','Highly trust'),difference_pp=c(20,-3)))
x <- paste(chinese_summary(t),collapse='\n')
stopifnot(grepl('60.0%',x,fixed=TRUE),grepl('20.0%',x,fixed=TRUE),grepl('40.0 个百分点',x,fixed=TRUE),grepl('方向并非全部保持正向',x,fixed=TRUE))
cat('PASS: reading guide follows changed estimates and sensitivity direction\n')
