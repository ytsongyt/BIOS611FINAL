# Catches the ecological error of inferring pair overlap from unchanged marginals.
if(file.exists('scripts/summary_utils.R')) source('scripts/summary_utils.R')
stopifnot(exists('pattern_summary'))
a <- data.frame(ResponseId=1:4,yes=c(TRUE,TRUE,FALSE,FALSE),bad=c(TRUE,TRUE,FALSE,FALSE))
b <- transform(a,bad=c(FALSE,FALSE,TRUE,TRUE))
p <- pattern_summary(a,'paired','test',a$yes,a$bad)
q <- pattern_summary(b,'paired','test',b$yes,b$bad)
stopifnot(p$numerator==2,p$denominator==2,p$estimate==1,q$numerator==0,q$estimate==0,
 p$joint_pct==50,q$joint_pct==0,p$lower>=0,p$upper<=1)
z <- pattern_summary(a,'empty','test',rep(FALSE,4),a$bad)
stopifnot(is.na(z$estimate),is.na(z$lower),z$denominator==0)
cat('PASS: paired overlap, conditional and joint denominators, zero-denominator handling\n')
