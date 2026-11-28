source('scripts/extension_plot_utils.R')
cv <- rd_ext('extension_cv_comparisons')
make_gain <- function(tab,order,labels,title,subtitle,limit,breaks,caption) {
 base <- tab %>% filter(model=='Baseline') %>% select(fold,base_ll=log_loss)
 z <- tab %>% filter(model!='Baseline') %>% left_join(base,by='fold') %>% mutate(gain=100*(base_ll-log_loss)/base_ll)
 z$y <- length(order)+1-match(z$model,order)
 pooled <- z %>% filter(fold=='OOF pooled');fold <- z %>% filter(fold!='OOF pooled')
 fold$yj <- fold$y+(as.numeric(fold$fold)-3)*.055
 ggplot(pooled,aes(gain,y))+
 geom_vline(xintercept=0,colour='#AAB4BA',linewidth=.4)+
 geom_segment(aes(x=0,xend=gain,yend=y),colour='#A9B4BA',linewidth=.6)+
 geom_point(data=fold,aes(gain,yj),inherit.aes=FALSE,size=1.0,colour='#B5BDC2',alpha=.8)+
 geom_point(shape=21,fill=INK,colour=INK,size=1.9,stroke=.3)+
 geom_text(aes(x=limit,label=sprintf('%.2f%%',gain)),hjust=1,size=pt_size(9),fontface='bold')+
 scale_y_continuous(breaks=seq_along(order),labels=rev(labels),expand=expansion(add=.45))+
 scale_x_continuous(breaks=breaks)+coord_cartesian(xlim=c(0,limit))+
 labs(title=title,subtitle=subtitle,x='Reduction in out-of-fold log loss (%)',y=NULL,caption=caption)+
 theme_visual()+theme(plot.margin=margin(7,7,4,5),plot.caption=element_text(size=9,margin=margin(t=7)))
}
gt <- cv %>% filter(outcome=='Threat (3 categories)',reference=='Baseline',model=='M3')
at <- cv %>% filter(outcome=='Threat (3 categories)',reference=='M1',model=='M3')
gi <- cv %>% filter(outcome=='Accuracy trust (binary)',reference=='Full',model=='Interaction')
a <- make_gain(rd_ext('cv_threat_multinomial'),c('M0','M1','M2','M3'),
 c('Background','Background + frequency','Background + trust','Background + both'),
 'A  Career-threat prediction',sprintf('Full model: %.2f%% improvement over prevalence-only baseline',gt$relative_log_loss_pct),1.85,c(0,.5,1,1.5),
 sprintf('Adding trust to frequency/background reduces loss by a further %.2f%%, relative to that model.',at$relative_log_loss_pct))
b <- make_gain(rd_ext('cv_trust_comparison'),c('Background','Frequency','Full','Interaction'),
 c('Background','Frequency only','Full additive','Full + interaction'),
 'B  Accuracy-trust prediction',sprintf('Interaction adds only %.3f%% beyond the full additive model',gi$relative_log_loss_pct),8.1,c(0,2,4,6,8),
 'Frequency alone captures most of the improvement; gray dots are the five held-out folds.')
p <- (a/b)+figure_title('Statistically significant associations yield\nmodest predictive gains')
if(sys.nframe()==0L)save_visual_figure(p,'fig04_model_comparison',height=5.4)
