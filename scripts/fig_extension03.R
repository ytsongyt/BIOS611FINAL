source('scripts/extension_plot_utils.R')
cols <- c('No'='#AABEC6',"I'm not sure"='#DBC792','Yes'='#B6593C')
d <- rd_ext('fig04_data')
d$group <- factor(d$group,levels=rev(TRUST_DISPLAY));d$response <- factor(d$response,levels=THREAT3_LEVELS)
stopifnot(all(abs(tapply(d$pct,d$group,sum)-100)<1e-8))
a <- ggplot(d,aes(pct,group,fill=response))+geom_col(position=position_stack(reverse=TRUE),width=.66,colour='white',linewidth=.3)+
 scale_fill_manual(values=cols,guide='none')+scale_y_discrete(labels=setNames(trust_short,TRUST_DISPLAY))+
 scale_x_continuous(breaks=seq(0,100,25),labels=function(x)paste0(x,'%'))+
 coord_cartesian(xlim=c(0,100))+
 labs(title='A  All three observed responses',subtitle='25,857 current users with paired answers',x='Share within accuracy-trust group',y=NULL)+theme_project()
z <- rd_ext('threat_multinomial_probabilities');z$level <- factor(z$level,levels=TRUST_DISPLAY);z$outcome <- factor(z$outcome,levels=THREAT3_LEVELS)
b <- ggplot(z,aes(level,estimate,colour=outcome,group=outcome))+
 geom_line(linewidth=.75,position=position_dodge(width=.12))+
 geom_errorbar(aes(ymin=lower,ymax=upper),width=.08,linewidth=.55,position=position_dodge(width=.12))+
 geom_point(shape=21,fill='white',size=1.5,stroke=.45,position=position_dodge(width=.12))+
 scale_colour_manual(values=cols,labels=c('No threat','Unsure','Threat'))+
 scale_y_continuous(limits=c(0,.8),breaks=seq(0,.8,.2),labels=scales::label_percent(accuracy=1))+
 scale_x_discrete(labels=c('Highly\ndistrust','Somewhat\ndistrust','Neutral','Somewhat\ntrust','Highly\ntrust'))+
 labs(title='B  Three-category adjusted probabilities',subtitle='Multinomial model; n = 25,590 complete covariates',x='Accuracy trust',y='Adjusted response probability')+
 theme_project()+theme(legend.position='bottom',axis.text.x=element_text(size=8.5),panel.grid.major.y=element_line(colour='#EEF1F3'))
p <- (a+b+plot_layout(widths=c(1,1.35)))+plot_annotation(title='Accuracy trust relates to both perceived threat and uncertainty',
 caption='The multinomial model retains No, unsure and Yes; adjusted for use frequency, coding experience and developer category.\nProbabilities are standardized over the same 25,590 respondents and sum to one within each accuracy-trust level. Error bars are pointwise 95% CIs.\nThe descriptive and model samples differ because the model requires complete covariates. Lines join nominal-category estimates, not a linear trust score.',theme=theme_project())
save_figure(p,'fig03_threat_multinomial',width=13.2,height=6.8)
