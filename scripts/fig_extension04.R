source('scripts/extension_plot_utils.R')
make_gain <- function(tab,order,labels,title) {
 base <- tab %>% filter(model=='Baseline') %>% select(fold,base_ll=log_loss,base_b=brier)
 z <- tab %>% filter(model!='Baseline') %>% left_join(base,by='fold') %>%
 mutate(`Log loss`=100*(base_ll-log_loss)/base_ll,`Brier score`=100*(base_b-brier)/base_b) %>%
 pivot_longer(c('Log loss','Brier score'),names_to='Metric',values_to='gain')
 z$model <- factor(z$model,levels=rev(order));z$Metric <- factor(z$Metric,levels=c('Log loss','Brier score'))
 pooled <- z %>% filter(fold=='OOF pooled');fold <- z %>% filter(fold!='OOF pooled')
 ggplot(pooled,aes(gain,model))+geom_vline(xintercept=0,colour='#9CABB4',linewidth=.45)+
 geom_col(fill='#78A7AF',width=.48,alpha=.7)+
 geom_point(data=fold,aes(gain,model),shape=124,size=3.8,colour='#64747E',alpha=.7)+
 geom_point(shape=21,size=1.7,fill='#216778',colour='#216778')+
 geom_text(aes(label=sprintf('%.2f%%',gain)),hjust=-.15,size=3.2,colour='#243746')+
 facet_wrap(~Metric,nrow=1,scales='free_x')+
 scale_x_continuous(expand=expansion(mult=c(.04,.30)))+scale_y_discrete(labels=setNames(labels,order))+
 labs(title=title,subtitle='Bars: pooled out-of-fold improvement; ticks: each held-out fold',x='Reduction in loss relative to prevalence-only baseline (%)',y=NULL)+
 theme_project()+theme(strip.text=element_text(face='bold',size=10),plot.title=element_text(size=12,face='bold'),plot.subtitle=element_text(size=9))
}
a <- make_gain(rd_ext('cv_threat_multinomial'),c('M0','M1','M2','M3'),
 c('M0: Background','M1: + frequency','M2: + trust','M3: Both'),'A  Three-category career-threat judgment (n = 25,590)')
b <- make_gain(rd_ext('cv_trust_comparison'),c('Background','Frequency','Full','Interaction'),
 c('Background','Frequency only','Full additive','Full + interaction'),'B  Binary accuracy trust (n = 25,852)')
p <- (a/b)+plot_annotation(title='Additional variables improve prediction by different amounts',
 caption='All models for a given outcome use the same respondents and identical five-fold splits. Baselines use each training fold only.\nMulticlass Brier = mean summed squared class errors (0-2); binary Brier = mean squared error (0-1). Outcomes are evaluated separately.\nFold ticks show descriptive variation, not confidence intervals or independent replications. Higher reduction means better held-out performance.',theme=theme_project())
save_figure(p,'fig04_model_comparison',width=12.8,height=8.7)
