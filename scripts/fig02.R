source('scripts/plot_utils.R')
library(dplyr)

# Adopted paired-flow design. All heights encode observed counts from the same
# paired cohort; the diagram has no temporal or causal interpretation.
d <- read_table('fig02_data.csv')
pat <- read_table('joint_response_patterns.csv')
fav <- pat[pat$pattern_id=='favorable_distrust',]
stopifnot(nrow(fav)==1,all(d$cohort=='D2'),all(d$response %in% TRUST_DISPLAY))
N <- sum(d$n)
number <- function(x) format(x,big.mark=',',trim=TRUE,scientific=FALSE)
ink <- '#243746';muted <- '#62717C'
rust <- '#B6593C';teal <- '#216F7C';neutral <- '#DCE1E5'
three_cols <- c('Explicit distrust'=rust,'Neutral'=neutral,'Trust'=teal)
left_levels <- c('Favorable','Indifferent','Unfavorable','Unsure')
right_levels <- c('Trust','Neutral','Explicit distrust')
links <- d %>% mutate(
  sentiment=case_when(group %in% c('Favorable','Very favorable')~'Favorable',
    group %in% c('Unfavorable','Very unfavorable')~'Unfavorable',TRUE~group),
  accuracy=case_when(response %in% c('Highly distrust','Somewhat distrust')~'Explicit distrust',
    response=='Neither trust nor distrust'~'Neutral',TRUE~'Trust')) %>%
  group_by(sentiment,accuracy) %>% summarise(n=sum(n),.groups='drop') %>% mutate(h=n/N)
stopifnot(all(links$sentiment %in% left_levels),sum(links$n)==fav$joint_denominator)

layout_nodes <- function(tab,levels,col) {
  z <- tab %>% group_by(.data[[col]]) %>% summarise(n=sum(n),.groups='drop')
  names(z)[1] <- 'label';z <- z[match(levels,z$label),]
  stopifnot(!anyNA(z),sum(z$n)==N)
  z$height <- z$n/N;gap <- .12/(nrow(z)-1)
  z$ymax <- 1.12-c(0,head(cumsum(z$height),-1))-gap*(seq_len(nrow(z))-1)
  z$ymin <- z$ymax-z$height;z$ymid <- (z$ymin+z$ymax)/2
  z$lab <- paste0(z$label,'\n',number(z$n),' (',sprintf('%.1f',100*z$height),'%)')
  z
}
ln <- layout_nodes(links,left_levels,'sentiment')
rn <- layout_nodes(links,right_levels,'accuracy')
links <- links %>% mutate(li=match(sentiment,left_levels),ri=match(accuracy,right_levels)) %>%
  arrange(li,ri) %>% group_by(sentiment) %>%
  mutate(lmax=ln$ymax[match(sentiment,ln$label)]-lag(cumsum(h),default=0),lmin=lmax-h) %>% ungroup() %>%
  arrange(ri,li) %>% group_by(accuracy) %>%
  mutate(rmax=rn$ymax[match(accuracy,rn$label)]-lag(cumsum(h),default=0),rmin=rmax-h) %>% ungroup() %>%
  mutate(highlight=sentiment=='Favorable' & accuracy=='Explicit distrust',id=row_number())
stopifnot(links$n[links$highlight]==fav$numerator,
  ln$n[ln$label=='Favorable']==fav$denominator,
  all(abs(links$lmax-links$lmin-links$n/N)<1e-12),
  all(abs(links$rmax-links$rmin-links$n/N)<1e-12))
ribbons <- bind_rows(lapply(seq_len(nrow(links)),function(i) {
  z <- links[i,];t <- seq(0,1,length.out=140);s <- (1-cos(pi*t))/2
  data.frame(id=z$id,x=.055+.89*t,
    ymin=(1-s)*z$lmin+s*z$rmin,ymax=(1-s)*z$lmax+s*z$rmax,
    fill=if(z$highlight)rust else unname(three_cols[z$accuracy]),
    alpha=if(z$highlight).85 else .22,highlight=z$highlight)
}))
# Draw the highlighted pairing last so crossings do not obscure it.
ribbons$id <- factor(ribbons$id,levels=links$id[order(links$highlight)])
p <- ggplot()+
  geom_ribbon(data=ribbons,aes(x=x,ymin=ymin,ymax=ymax,group=id,fill=fill,alpha=alpha),colour=NA)+
  geom_rect(data=ln,aes(xmin=.025,xmax=.055,ymin=ymin,ymax=ymax),fill='#BAC5CB',colour='white',linewidth=.5)+
  geom_rect(data=rn,aes(xmin=.945,xmax=.975,ymin=ymin,ymax=ymax,fill=label),colour='white',linewidth=.5)+
  geom_text(data=ln,aes(x=-.015,y=ymid,label=lab),hjust=1,size=4.1,colour=ink,lineheight=1.13)+
  geom_text(data=rn,aes(x=1.015,y=ymid,label=lab),hjust=0,size=4.1,colour=ink,lineheight=1.13)+
  annotate('text',x=.04,y=1.23,label='Attitude toward AI use',hjust=0,fontface='bold',size=4.2,colour=ink)+
  annotate('text',x=.96,y=1.23,label='Trust in output accuracy',hjust=1,fontface='bold',size=4.2,colour=ink)+
  scale_fill_manual(values=c(three_cols,setNames(c(rust,teal,neutral),c(rust,teal,neutral))),guide='none')+
  scale_alpha_identity()+coord_cartesian(xlim=c(-.30,1.31),ylim=c(-.07,1.28),clip='off')+
  labs(title='One quarter of favorable users distrusted AI accuracy',
    subtitle=sprintf('Paired responses from %s current AI users; ribbon width represents respondent count',number(N)),
    caption=sprintf('Highlighted pairing: %s / %s favorable users = %.1f%% explicit distrust (95%% Wilson CI %.1f-%.1f%%).\nTrust and distrust each combine two intensity levels; neutral is separate. Ribbons show paired answers, not changes over time.',
      number(fav$numerator),number(fav$denominator),100*fav$estimate,100*fav$lower,100*fav$upper))+
  theme_project()+theme(axis.title=element_blank(),axis.text=element_blank(),axis.ticks=element_blank(),
    panel.grid=element_blank(),plot.title=element_text(size=16,face='bold',colour=ink),
    plot.subtitle=element_text(size=10.5,colour=muted),
    plot.caption=element_text(size=9.3,colour=muted,hjust=0),
    plot.margin=margin(14,20,14,20))
if(sys.nframe()==0L) save_figure(p,'fig02_sentiment_trust',width=12.6,height=8.4)
