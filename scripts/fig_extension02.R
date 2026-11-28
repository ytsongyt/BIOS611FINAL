source('scripts/extension_plot_utils.R')
e <- new.env(parent=globalenv());sys.source('scripts/fig02.R',envir=e)
a <- e$p+labs(title='A  Favorability and accuracy trust',subtitle='Paired current users: n = 26,102',caption=NULL)+
 theme(plot.title=element_text(size=12,face='bold'),plot.subtitle=element_text(size=9))
# Wrap headings at the narrower composite-panel width. Preserve node/ribbon data.
a$layers <- a$layers[1:5]
a <- a+annotate('text',x=.04,y=1.23,label='Attitude toward\nAI use',hjust=0,fontface='bold',size=4.2,colour='#243746')+
 annotate('text',x=.96,y=1.23,label='Accuracy\ntrust',hjust=1,fontface='bold',size=4.2,colour='#243746')
z <- rd_ext('extension_coefficients') %>% filter(model=='daily_tasks',term %in% names(TASK_ITEMS))
z$term <- factor(z$term,levels=rev(names(TASK_ITEMS)))
b <- ggplot(z,aes(OR,term))+
 geom_vline(xintercept=1,colour='#A6B5BD',linetype='dashed',linewidth=.5)+
 geom_errorbar(aes(xmin=lower,xmax=upper),orientation='y',width=.14,linewidth=.7,colour='#B6593C')+
 geom_point(shape=21,fill='white',size=1.25,stroke=.4,colour='#B6593C')+
 geom_text(aes(label=sprintf('%.2f [%.2f, %.2f]',OR,lower,upper)),nudge_y=.25,size=3.2,colour='#243746')+
 scale_y_discrete(labels=setNames(c('Writing','Debugging / fixing','Documenting','Testing'),names(TASK_ITEMS)))+
 scale_x_log10(limits=c(.5,1.25),breaks=c(.5,.75,1,1.25),labels=c('0.50','0.75','1.00','1.25'))+
 labs(title='B  Explicit distrust among daily users',subtitle='Current task use versus observed non-current use',
 x='Adjusted odds ratio of explicit distrust (95% CI)',y=NULL)+theme_project()+
 theme(plot.title=element_text(size=12,face='bold'),plot.subtitle=element_text(size=9))
p <- (a+b+plot_layout(widths=c(1.55,1)))+plot_annotation(title='AI engagement and accuracy reservations are not mutually exclusive',
 caption='A: ribbon widths encode paired respondent counts; highlighted favorable-to-distrust pairing = 25.0% of favorable respondents (95% CI 24.4-25.6%).\nB: n = 13,773 daily users with four observed task answers; adjusted for experience, employment, fixed role group and the other three tasks.\nFuture plans do not count as current use; unanswered tasks are missing. Panels describe different populations. Odds ratios are conditional associations.',theme=theme_project())
save_figure(p,'fig02_paired_daily',width=13.4,height=9.0)
