source('scripts/extension_plot_utils.R')
make_gain <- function(tab,order,labels,title,limit,breaks) {
 base <- tab %>% filter(model=='Baseline') %>% select(fold,baseline=log_loss)
 z <- tab %>% filter(model!='Baseline') %>% left_join(base,by='fold') %>% mutate(gain=100*(baseline-log_loss)/baseline)
 z$y <- length(order)+1-match(z$model,order)
 pooled <- z %>% filter(fold=='OOF pooled');fold <- z %>% filter(fold!='OOF pooled');fold$yj <- fold$y+(as.numeric(fold$fold)-3)*.05
 ggplot(pooled,aes(gain,y))+
 geom_vline(xintercept=0,colour='#AAB4BA',linewidth=.4)+
 geom_segment(aes(x=0,xend=gain,yend=y),colour='#B3BDC3',linewidth=.5)+
 geom_point(data=fold,aes(gain,yj),inherit.aes=FALSE,size=.9,colour='#B5BDC2',alpha=.8)+
 geom_point(shape=21,fill=INK,colour=INK,size=1.8,stroke=.3)+
 geom_text(aes(label=sprintf('%.2f%%',gain)),nudge_y=.2,vjust=0,size=pt_size(),fontface='bold')+
 scale_y_continuous(breaks=seq_along(order),labels=rev(labels),expand=expansion(add=c(.3,.6)))+
 scale_x_continuous(breaks=breaks)+coord_cartesian(xlim=c(0,limit))+
 labs(title=title,x='Log-loss improvement (%)',y=NULL)+theme_visual()
}
a <- make_gain(rd_ext('cv_threat_multinomial'),c('M0','M1','M2','M3'),c('Background','+ AI-use frequency','+ Accuracy trust','+ Frequency and trust'),'A  Perceived job threat',1.7,c(0,.5,1,1.5))
b <- make_gain(rd_ext('cv_trust_comparison'),c('Background','Frequency','Full','Interaction'),c('Background','Frequency only','Full additive','Full + interaction'),'B  Accuracy trust',8,c(0,2,4,6,8))
p <- a/b
if(sys.nframe()==0L)save_visual_figure(p,'fig04_model_comparison',height=4.5)
