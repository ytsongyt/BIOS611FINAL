source('scripts/extension_plot_utils.R')
d <- rd_ext('fig03_data');d$group <- factor(d$group,levels=rev(USE_LEVELS));d$response <- factor(d$response,levels=TRUST_DISPLAY)
ns <- distinct(d,group,denominator);labs <- setNames(paste0(c('Daily','Weekly','Infrequent')[match(ns$group,rev(USE_LEVELS))],' (n=',fmt_n(ns$denominator),')'),ns$group)
pat <- rd_ext('joint_response_patterns') %>% filter(pattern_id=='daily_distrust')
a <- ggplot(d,aes(pct,group,fill=response))+
 geom_col(position=position_stack(reverse=TRUE),width=.68,colour='white',linewidth=.25)+
 geom_text(aes(label=ifelse(pct>=7,sprintf('%.1f',pct),''),colour=response %in% TRUST_DISPLAY[c(1,5)],group=response),position=position_stack(vjust=.5,reverse=TRUE),size=pt_size(),show.legend=FALSE)+
 scale_colour_manual(values=c('FALSE'=INK,'TRUE'='white'))+
 scale_fill_manual(values=accuracy_cols,labels=trust_short)+
 scale_y_discrete(labels=labs)+scale_x_continuous(breaks=seq(0,100,25),labels=function(x)paste0(x,'%'),expand=expansion(mult=0))+
 coord_cartesian(xlim=c(0,100))+guides(fill=guide_legend(nrow=1,byrow=TRUE))+
 labs(title='A  Observed accuracy trust',subtitle=sprintf('%.1f%% of daily users explicitly distrust accuracy',100*pat$estimate),x=NULL,y=NULL)+
 theme_visual()+theme(plot.subtitle=element_text(size=9,colour=WINE,face='bold'),legend.location='plot',legend.key.spacing.x=grid::unit(3,'pt'))
z <- rd_ext('adjusted_probabilities') %>% filter(model=='trust');z$level <- factor(z$level,levels=USE_LEVELS)
b <- ggplot(z,aes(level,estimate,group=1))+
 geom_line(colour=TEAL,linewidth=.55)+
 geom_errorbar(aes(ymin=lower,ymax=upper),width=.06,linewidth=.45,colour=TEAL)+
 geom_point(shape=21,fill=NA,size=1.5,stroke=.4,colour=TEAL)+
 geom_text(aes(label=sprintf('%.1f%%',100*estimate)),nudge_y=.035,size=pt_size(),fontface='bold',colour=TEAL)+
 scale_x_discrete(labels=c('Infrequent','Weekly','Daily'))+
 scale_y_continuous(breaks=seq(0,.6,.2),labels=scales::label_percent(accuracy=1))+
 coord_cartesian(ylim=c(0,.6))+
 labs(title='B  Adjusted accuracy trust',x=NULL,y='Adjusted probability of trust')+theme_visual()+
 theme(panel.grid.major.y=element_line(colour='#E9EDF0',linewidth=.25),panel.grid.major.x=element_blank())
p <- wrap_elements(full=a)/b+plot_layout(heights=c(1,1.1))
if(sys.nframe()==0L)save_visual_figure(p,'fig01_frequency_experience',height=5.4)
