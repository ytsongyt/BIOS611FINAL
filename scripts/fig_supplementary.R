source('scripts/extension_plot_utils.R')
d <- rd_ext('fig04_data');d$group <- factor(d$group,levels=rev(TRUST_DISPLAY));d$response <- factor(d$response,levels=THREAT3_LEVELS)
ns <- distinct(d,group,denominator)
ylab <- setNames(paste0(trust_short[match(ns$group,TRUST_DISPLAY)],' (n=',fmt_n(ns$denominator),')'),ns$group)
a <- ggplot(d,aes(pct,group,fill=response))+
 geom_col(position=position_stack(reverse=TRUE),width=.64,colour='white',linewidth=.25)+
 geom_text(aes(label=sprintf('%.1f',pct),colour=response!="I'm not sure",group=response),position=position_stack(vjust=.5,reverse=TRUE),size=pt_size(),show.legend=FALSE)+
 scale_colour_manual(values=c('FALSE'=INK,'TRUE'='white'))+
 scale_fill_manual(values=career_cols,labels=c('No threat','Unsure','Threat'))+
 scale_y_discrete(labels=ylab)+scale_x_continuous(breaks=seq(0,100,25),labels=function(x)paste0(x,'%'),expand=expansion(mult=0))+
 coord_cartesian(xlim=c(0,100))+
 labs(title='A  Observed career-threat answers',x='Share within accuracy-trust group',y=NULL)+theme_visual()
z <- rd_ext('adjusted_probabilities') %>% filter(model=='threat');z$level <- factor(z$level,levels=rev(TRUST_DISPLAY))
b <- ggplot(z,aes(100*estimate,level))+
 geom_errorbar(aes(xmin=100*lower,xmax=100*upper),orientation='y',width=.11,linewidth=.5,colour=career_cols['Yes'])+
 geom_point(shape=21,fill=NA,size=1.25,stroke=.45,colour=career_cols['Yes'])+
 geom_text(aes(x=49,label=sprintf('%.1f%% [%.1f, %.1f]',100*estimate,100*lower,100*upper)),hjust=1,size=pt_size())+
 scale_y_discrete(labels=setNames(trust_short,TRUST_DISPLAY))+
 scale_x_continuous(breaks=c(10,20,30),labels=function(x)paste0(x,'%'))+coord_cartesian(xlim=c(10,50))+
 labs(title='B  Original Yes / No model',subtitle='Conditional on a definitive answer',x='Adjusted probability of Yes',y=NULL)+theme_visual()
observed_threat_plot <- a
p <- (a/b)+plot_layout(heights=c(1,1))
if(sys.nframe()==0L)save_visual_figure(p,'supp01_original_threat',height=5.7)
