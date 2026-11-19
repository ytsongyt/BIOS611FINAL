source('scripts/plot_utils.R')
d <- read_table('fig02_data.csv');m <- read_table('attitude_trust_marginals.csv');pat <- read_table('joint_response_patterns.csv')
a <- heatmap_plot(d,SENT_LEVELS,TRUST_DISPLAY,trust_labels)+labs(title='A  Paired attitudes and trust',subtitle='Row percentages among current users')
m$measure <- factor(m$measure,levels=rev(m$measure))
b <- ggplot(m,aes(pct,measure))+geom_segment(aes(x=0,xend=pct,yend=measure),color='#D7E2E4',linewidth=4)+
 geom_point(color='#216778',size=3)+geom_text(aes(label=sprintf('%.1f%%',pct)),nudge_y=.2,size=3.5)+
 scale_y_discrete(labels=c('Somewhat / highly trust'='Somewhat /\nhighly trust','Favorable / very favorable'='Favorable /\nvery favorable'))+
 scale_x_continuous(limits=c(0,100),labels=function(x)paste0(x,'%'))+
 labs(title='B  Two distinct evaluations',subtitle='Same paired-answer sample',x='Share of paired respondents',y=NULL)+theme_project()
z <- pat[pat$pattern_id=='favorable_distrust',]
p <- (a+b+plot_layout(widths=c(2.6,1)))+plot_annotation(title='How do favorable attitudes and accuracy trust overlap?',caption=sprintf('D2: n=26,102 current users answering both questions. Among favorable/very favorable respondents, %.1f%% explicitly distrust accuracy (%s/%s).\nThe two questions have different meanings; their numeric scores are not subtracted. Unsure sentiment is retained.',100*z$estimate,format(z$numerator,big.mark=','),format(z$denominator,big.mark=',')),theme=theme_project())
save_figure(p,'fig02_sentiment_trust',width=11.5,height=5.8)
