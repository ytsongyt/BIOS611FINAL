source('scripts/extension_plot_utils.R')
z <- rd_ext('threat_multinomial_probabilities');z$level <- factor(z$level,levels=TRUST_DISPLAY);z$outcome <- factor(z$outcome,levels=THREAT3_LEVELS)
a <- ggplot(z,aes(level,estimate,colour=outcome,group=outcome,shape=outcome))+
 geom_line(linewidth=.55,position=position_dodge(width=.10))+
 geom_errorbar(aes(ymin=lower,ymax=upper),width=.055,linewidth=.45,position=position_dodge(width=.10))+
 geom_point(fill=NA,size=1.25,stroke=.45,position=position_dodge(width=.10))+
 geom_text(data=z[z$level=='Highly trust',],aes(label=sprintf('%.1f%%',100*estimate)),nudge_x=.20,hjust=0,size=pt_size(),show.legend=FALSE)+
 scale_colour_manual(values=career_cols,labels=c('No','Unsure','Yes'))+
 scale_shape_manual(values=c(21,22,24),labels=c('No','Unsure','Yes'))+
 scale_y_continuous(breaks=seq(0,.8,.2),labels=scales::label_percent(accuracy=1))+
 coord_cartesian(ylim=c(0,.8),clip='off')+
 scale_x_discrete(labels=c('Highly\ndistrust','Somewhat\ndistrust','Neutral','Somewhat\ntrust','Highly\ntrust'),expand=expansion(add=c(.28,.8)))+
 labs(title='A  Adjusted career-threat responses',x=NULL,y='Standardized probability')+theme_visual()+
 theme(panel.grid.major.y=element_line(colour='#E9EDF0',linewidth=.25),panel.grid.major.x=element_blank(),legend.margin=margin(0,0,0,0))
z <- rd_ext('threat_multinomial_contrasts') %>% filter(level!=reference)
z$level <- factor(z$level,levels=rev(TRUST_DISPLAY[c(1,2,4,5)]));z$outcome <- factor(z$outcome,levels=THREAT3_LEVELS)
z$highlight <- (z$level=='Highly trust' & z$outcome=='Yes') | (z$level %in% c('Highly distrust','Highly trust') & z$outcome=="I'm not sure")
z$weight <- ifelse(z$highlight,'bold','plain')
b <- ggplot(z,aes(difference_pp,level,colour=outcome,alpha=highlight))+
 geom_vline(xintercept=0,colour='#AAB4BA',linewidth=.4)+
 geom_errorbar(aes(xmin=lower_pp,xmax=upper_pp),orientation='y',width=.12,linewidth=.5)+
 geom_point(shape=21,fill=NA,size=1.25,stroke=.45)+
 geom_text(aes(label=sprintf('%+.1f',difference_pp),fontface=weight),nudge_y=.24,size=pt_size(),show.legend=FALSE)+
 facet_grid(.~outcome,labeller=labeller(outcome=c('No'='No',"I'm not sure"='Unsure','Yes'='Yes')))+
 scale_colour_manual(values=career_cols,guide='none')+scale_alpha_manual(values=c('FALSE'=.45,'TRUE'=1),guide='none')+
 scale_y_discrete(labels=setNames(trust_short,TRUST_DISPLAY))+
 scale_x_continuous(breaks=seq(-20,20,10))+coord_cartesian(xlim=c(-20,20))+
 labs(title='B  Differences from neutral accuracy trust',x='Probability difference (percentage points)',y=NULL)+
 theme_visual()+theme(panel.spacing=grid::unit(12,'pt'),strip.text=element_text(size=9,face='bold'))
p <- (a/b)+plot_layout(heights=c(1.15,1))
if(sys.nframe()==0L)save_visual_figure(p,'fig03_threat_multinomial',height=5.8)
