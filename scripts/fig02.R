source('scripts/plot_utils.R'); source('scripts/summary_utils.R')
d <- read_table('fig02_data.csv');m <- read_table('attitude_trust_marginals.csv');pat <- read_table('joint_response_patterns.csv')
a <- heatmap_plot(d,SENT_LEVELS,TRUST_DISPLAY,trust_labels)+labs(title='A  Paired attitudes and trust',subtitle='Row percentages among current users')
intervals <- t(vapply(seq_len(nrow(m)),function(i)wilson_interval(m$n[i],m$denominator[i]),numeric(2)))
m$estimate <- m$n/m$denominator; m$lower <- intervals[,1]; m$upper <- intervals[,2]
m$level <- as.character(m$measure)
b <- probability_plot(m,c('Favorable / very favorable','Somewhat / highly trust'),
 c('Favorable /\nvery favorable','Somewhat /\nhighly trust'),axis_label='Share of paired respondents')+
 labs(title='B  Two distinct evaluations',subtitle='Same paired sample; 95% Wilson intervals')
z <- pat[pat$pattern_id=='favorable_distrust',]
p <- (a+b+plot_layout(widths=c(1.7,1.5)))+plot_annotation(title='How do favorable attitudes and accuracy trust overlap?',caption=sprintf('D2: n=26,102 current users answering both questions. Among favorable/very favorable respondents, %.1f%% explicitly distrust accuracy (%s/%s).\nB: individual 95%% Wilson intervals on a zoomed axis. The questions measure different evaluations; paired differences are not inferred from interval overlap.',100*z$estimate,format(z$numerator,big.mark=','),format(z$denominator,big.mark=',')),theme=theme_project())
save_figure(p,'fig02_sentiment_trust',width=11.5,height=5.8)
