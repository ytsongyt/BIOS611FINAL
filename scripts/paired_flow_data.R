source('scripts/plot_utils.R')
library(dplyr)

# Prepare paired-response counts and ribbon coordinates for main Figure 2.
# Heights encode observed counts; the diagram has no temporal interpretation.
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
