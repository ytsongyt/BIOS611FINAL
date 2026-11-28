source('scripts/extension_plot_utils.R')
d <- rd_ext('trust_interaction_probabilities')
d$use_frequency <- factor(d$use_frequency,levels=USE_LEVELS)
d$coding_exp_group <- factor(d$coding_exp_group,levels=EXP_LEVELS)
a <- ggplot(d,aes(use_frequency,estimate,colour=coding_exp_group,group=coding_exp_group))+
 geom_line(linewidth=.6,position=position_dodge(width=.25))+
 geom_errorbar(aes(ymin=lower,ymax=upper),width=.06,linewidth=.55,position=position_dodge(width=.25))+
 geom_point(size=1.7,position=position_dodge(width=.25))+
 scale_colour_manual(values=experience_cols,labels=paste(EXP_LEVELS,'years'))+
 scale_y_continuous(labels=scales::label_percent(accuracy=1),limits=c(0,.7),breaks=seq(0,.7,.1))+
 scale_x_discrete(labels=c('Monthly /\ninfrequent','Weekly','Daily'))+
 labs(title='A  Trust within experience groups',subtitle='Interaction model; common developer-category distribution',x=NULL,y='Adjusted probability of accuracy trust')+
 theme_project()+theme(legend.position='bottom',panel.grid.major.y=element_line(colour='#EEF1F3'))
z <- rd_ext('trust_interaction_contrasts') %>% filter(level=='Daily')
z$coding_exp_group <- factor(z$coding_exp_group,levels=rev(EXP_LEVELS))
b <- ggplot(z,aes(difference_pp,coding_exp_group,colour=coding_exp_group))+
 geom_vline(xintercept=0,colour='#B6C1C7',linewidth=.45)+
 geom_errorbar(aes(xmin=lower_pp,xmax=upper_pp),orientation='y',width=.14,linewidth=.7)+
 geom_point(shape=21,fill='white',size=1.3,stroke=.4)+
 geom_text(aes(label=sprintf('%.1f [%.1f, %.1f]',difference_pp,lower_pp,upper_pp)),nudge_y=.23,colour='#243746',size=3.2)+
 scale_colour_manual(values=experience_cols,guide='none')+
 scale_x_continuous(limits=c(0,41),breaks=seq(0,40,10))+
 labs(title='B  Daily versus low-frequency use',subtitle='Probability differences with pointwise 95% CIs',x='Difference in trust probability (percentage points)',y='Coding experience (years)')+theme_project()
lt <- rd_ext('extension_nested_tests') %>% filter(large=='trust_interaction')
p <- (a+b+plot_layout(widths=c(1.25,1)))+plot_annotation(title='Frequent use accompanies greater trust across experience groups',
 caption=sprintf('Current users, n = 25,852. Trust = somewhat/highly trust; neutral and distrust are the comparison outcome.\nAll estimates use the same observed MainBranch distribution. Overall interaction: likelihood-ratio chi-squared = %.2f, df = %s, p = %.5f.\nLines join categorical estimates; the frequency categories are not equally spaced durations. Intervals are pointwise and model-based.',lt$statistic,lt$df,lt$p_value),theme=theme_project())
save_figure(p,'fig01_frequency_experience',width=12.8,height=6.9)
