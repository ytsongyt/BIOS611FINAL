source('scripts/extension_plot_utils.R')
d <- rd_ext('fig03_data')
d$group <- factor(d$group,levels=rev(USE_LEVELS));d$response <- factor(d$response,levels=TRUST_DISPLAY)
ns <- distinct(d,group,denominator)
ylabs <- setNames(paste0(ns$group,'  (n=',fmt_n(ns$denominator),')'),ns$group)
pat <- rd_ext('joint_response_patterns') %>% filter(pattern_id=='daily_distrust')
a <- ggplot(d,aes(pct,group,fill=response))+
 geom_col(position=position_stack(reverse=TRUE),width=.64,colour='white',linewidth=.25)+
 geom_text(aes(label=ifelse(pct>=7,sprintf('%.1f',pct),''),colour=response %in% TRUST_DISPLAY[c(1,5)],group=response),
  position=position_stack(vjust=.5,reverse=TRUE),size=pt_size(),show.legend=FALSE)+
 scale_colour_manual(values=c('FALSE'=INK,'TRUE'='white'))+
 scale_fill_manual(values=accuracy_cols,labels=c('Highly distrust','Somewhat distrust','Neutral','Somewhat trust','Highly trust'))+
 scale_y_discrete(labels=ylabs)+scale_x_continuous(breaks=seq(0,100,25),labels=function(x)paste0(x,'%'),expand=expansion(mult=0))+
 coord_cartesian(xlim=c(0,100))+
 guides(fill=guide_legend(nrow=1,byrow=TRUE))+
 labs(title='A  Observed five-level accuracy trust',
 subtitle=sprintf('%.1f%% of daily users explicitly distrust AI accuracy',100*pat$estimate),x=NULL,y=NULL)+
 theme_visual()+theme(plot.subtitle=element_text(colour=WINE,face='bold',size=9),legend.margin=margin(2,0,0,0),legend.location='plot',legend.key.spacing.x=grid::unit(3,'pt'))
d <- rd_ext('trust_interaction_probabilities')
d$use_frequency <- factor(d$use_frequency,levels=USE_LEVELS);d$coding_exp_group <- factor(d$coding_exp_group,levels=EXP_LEVELS)
b <- ggplot(d,aes(use_frequency,estimate,colour=coding_exp_group,group=coding_exp_group,shape=coding_exp_group))+
 geom_line(linewidth=.45,position=position_dodge(width=.25))+
 geom_errorbar(aes(ymin=lower,ymax=upper),width=.055,linewidth=.45,position=position_dodge(width=.25))+
 geom_point(size=1.25,stroke=.35,fill=NA,position=position_dodge(width=.25))+
 scale_colour_manual(values=experience_cols,labels=paste(EXP_LEVELS,'years'))+
 scale_shape_manual(values=c(21,22,24,23),labels=paste(EXP_LEVELS,'years'))+
 scale_y_continuous(labels=scales::label_percent(accuracy=1),breaks=seq(0,.6,.2))+
 coord_cartesian(ylim=c(0,.65))+
 scale_x_discrete(labels=c('Monthly /\ninfrequent','Weekly','Daily'))+
 labs(title='B  Adjusted trust probability',subtitle='By coding experience',x=NULL,y='Probability of accuracy trust')+
 theme_visual()+theme(panel.grid.major.y=element_line(colour='#E9EDF0',linewidth=.25),panel.grid.major.x=element_blank())+
 guides(colour=guide_legend(nrow=2,byrow=TRUE),shape=guide_legend(nrow=2,byrow=TRUE))
z <- rd_ext('trust_interaction_contrasts') %>% filter(level=='Daily')
z$coding_exp_group <- factor(z$coding_exp_group,levels=rev(EXP_LEVELS))
c <- ggplot(z,aes(difference_pp,coding_exp_group))+
 geom_vline(xintercept=0,colour='#AAB4BA',linewidth=.4)+
 geom_errorbar(aes(xmin=lower_pp,xmax=upper_pp),orientation='y',width=.10,linewidth=.5,colour='#65757D')+
 geom_point(shape=21,fill=NA,size=1.25,stroke=.45,colour=INK)+
 geom_text(aes(label=sprintf('%.1f',difference_pp)),nudge_y=.24,size=pt_size())+
 scale_x_continuous(breaks=c(0,20,40),expand=expansion(mult=c(.01,.05)))+coord_cartesian(xlim=c(0,41))+
 labs(title='C  Daily - low frequency',subtitle='Difference in trust probability',x='Difference (percentage points)',y='Experience (years)')+
 theme_visual()
p <- (wrap_elements(full=a)/(b+c+plot_layout(widths=c(1.5,1))))+plot_layout(heights=c(1.3,1.65))+
 figure_title('Frequent AI use is associated with greater,\nbut not universal, accuracy trust')
if(sys.nframe()==0L)save_visual_figure(p,'fig01_frequency_experience',height=6.1)
