source('scripts/plot_utils.R')
d <- read_table('fig04_data.csv')
a <- heatmap_plot(d,TRUST_DISPLAY,THREAT_LEVELS,c('No','Not sure','Yes'))+labs(title='A  All three threat responses',subtitle='Row percentages among current users')
pred <- read_table('adjusted_probabilities.csv');pred <- pred[pred$model=='threat',]
b <- probability_plot(pred,TRUST_DISPLAY,c('Highly distrust','Somewhat distrust','Neutral','Somewhat trust','Highly trust'))+
 labs(title='B  Adjusted threat probability',subtitle='Among definitive Yes/No respondents only')
z <- read_table('adjusted_contrasts.csv');z <- z[z$model=='threat' & z$level=='Highly trust',]
p <- (a+b+plot_layout(widths=c(1.15,1.25)))+plot_annotation(title='How does accuracy trust relate to perceived job threat?',caption=sprintf('A: D4 n=25,857, including unsure answers. B: M2 n=20,028, restricted to Yes/No answers; adjusted for use frequency, experience and identity.\nHighly trust minus neutral: %.1f percentage points (95%% CI %.1f to %.1f), conditional on a definitive answer. Panels A and B have different estimands.',z$difference_pp,z$lower_pp,z$upper_pp),theme=theme_project())
save_figure(p,'fig04_trust_threat',width=11.2,height=5.9)
