source('scripts/extension_plot_utils.R')
f <- rd_ext('cohort_flow');n <- function(key)f$n[f$cohort==key]
nodes <- data.frame(x=c(.5,1.75,3),label=paste0(c('All survey records\n','AI-use question answered\n','Current AI users\n'),fmt_n(c(n('D0'),n('D1'),n('U')))))
p <- ggplot()+geom_rect(data=nodes,aes(xmin=x-.49,xmax=x+.49,ymin=.35,ymax=1.05),fill='#F2F5F6',colour='#ACBAC3',linewidth=.4)+
 geom_text(data=nodes,aes(x=x,y=.7,label=label),size=pt_size(),lineheight=1.12)+
 annotate('segment',x=.99,xend=1.24,y=.7,yend=.7,linewidth=.45,colour=MUTED,arrow=grid::arrow(length=grid::unit(4,'pt')))+
 annotate('segment',x=2.24,xend=2.49,y=.7,yend=.7,linewidth=.45,colour=MUTED,arrow=grid::arrow(length=grid::unit(4,'pt')))+
 annotate('text',x=1.12,y=.08,label=paste0(fmt_n(n('D0')-n('D1')),' unanswered'),size=pt_size(),colour=MUTED)+
 annotate('text',x=2.37,y=.08,label=paste0(fmt_n(n('D1')-n('U')),' not currently using'),size=pt_size(),colour=MUTED)+
 coord_cartesian(xlim=c(0,3.5),ylim=c(-.08,1.12),clip='off')+theme_void(base_family=FAMILY)+theme(plot.margin=margin(0,6,0,6))
if(sys.nframe()==0L)save_visual_figure(p,'sample_flow',height=.85)
