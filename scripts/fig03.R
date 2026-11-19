source('scripts/plot_utils.R')
d <- read_table('fig03_data.csv');d$group <- factor(d$group,levels=rev(USE_LEVELS));d$response <- factor(d$response,levels=TRUST_DISPLAY)
a <- ggplot(d,aes(pct,group,fill=response))+geom_col(width=.65,position=position_stack(reverse=TRUE))+
 scale_fill_manual(values=trust_cols,breaks=TRUST_DISPLAY,labels=trust_labels)+
 scale_x_continuous(breaks=c(0,25,50,75,100),labels=function(x)paste0(x,'%'))+
 labs(title='A  All five trust responses',subtitle='Observed distribution by use frequency',x='Share within use-frequency group',y=NULL)+theme_project()+theme(legend.text=element_text(size=8))
pred <- read_table('adjusted_probabilities.csv');pred <- pred[pred$model=='trust',]
b <- probability_plot(pred,USE_LEVELS,c('Monthly /\ninfrequently','Weekly','Daily'))+labs(title='B  Adjusted trust probability',subtitle='Somewhat/highly trust vs neutral/distrust')
z <- read_table('adjusted_contrasts.csv');z <- z[z$model=='trust' & z$level=='Daily',]
pat <- read_table('joint_response_patterns.csv');pat <- pat[pat$pattern_id=='daily_distrust',]
p <- (a+b+plot_layout(widths=c(1.1,1.25)))+plot_annotation(title='How does trust vary with AI use frequency?',caption=sprintf('A: D3 n=26,126. Daily users reporting explicit distrust: %.1f%% (%s/%s). B: M1 n=25,852; standardized to the same experience/identity distribution.\nDaily minus monthly/infrequent use: %.1f percentage points (95%% CI %.1f to %.1f). Associations do not establish temporal or causal direction.',100*pat$estimate,format(pat$numerator,big.mark=','),format(pat$denominator,big.mark=','),z$difference_pp,z$lower_pp,z$upper_pp),theme=theme_project())
save_figure(p,'fig03_use_trust',height=5.6)
