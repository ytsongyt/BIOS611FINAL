source('scripts/extension_plot_utils.R')
e <- new.env(parent=globalenv());sys.source('scripts/paired_flow_data.R',envir=e)
r <- e$ribbons;r$fill[r$fill==e$rust] <- WINE;r$fill[r$fill==e$teal] <- TEAL;r$fill[r$fill==e$neutral] <- '#D8D9DD'
ln <- e$ln;rn <- e$rn
ln$display <- paste0(ln$label,'  ',sprintf('%.1f%%',100*ln$height));rn$display <- paste0(rn$label,'\n',sprintf('%.1f%%',100*rn$height))
cols <- c('Explicit distrust'=WINE,'Neutral'='#D8D9DD','Trust'=TEAL)
highlight <- r[r$highlight,];nearest <- highlight[which.min(abs(highlight$x-.5)),]
mid <- (nearest$ymin+nearest$ymax)/2
# The annotation points to the pairing, not to a temporal transition.
a <- ggplot()+
 geom_ribbon(data=r,aes(x=x,ymin=ymin,ymax=ymax,group=id,fill=fill,alpha=alpha),colour=NA)+
 geom_rect(data=ln,aes(xmin=.025,xmax=.055,ymin=ymin,ymax=ymax),fill='#B9C2C8',colour='white',linewidth=.3)+
 geom_rect(data=rn,aes(xmin=.945,xmax=.975,ymin=ymin,ymax=ymax,fill=label),colour='white',linewidth=.3)+
 geom_text(data=ln,aes(x=-.015,y=ymid,label=display),hjust=1,size=pt_size())+
 geom_text(data=rn,aes(x=1.015,y=ymid,label=display),hjust=0,size=pt_size(),lineheight=1.05)+
 annotate('text',x=-.015,y=1.22,label='Attitude',hjust=1,fontface='bold',size=pt_size())+
 annotate('text',x=1.015,y=1.22,label='Accuracy trust',hjust=0,fontface='bold',size=pt_size())+
 annotate('segment',x=.5,xend=.5,y=-.04,yend=mid,colour=WINE,linewidth=.35)+
 annotate('text',x=.5,y=-.15,label='25.0% of favorable users',fontface='bold',colour=WINE,size=pt_size(9.5))+
 scale_fill_manual(values=c(cols,setNames(unname(cols),unname(cols))),guide='none')+scale_alpha_identity()+
 coord_cartesian(xlim=c(-.48,1.46),ylim=c(-.25,1.3),clip='off')+
 labs(title='A  Paired responses among current AI users')+theme_visual()+
 theme(axis.title=element_blank(),axis.text=element_blank(),axis.ticks=element_blank(),panel.grid.major.x=element_blank(),panel.grid.major.y=element_blank(),plot.margin=margin(4,5,0,5))
t <- rd_ext('daily_task_contrasts') %>% rename(variable=task)
order <- c('task_debug','task_write','task_document','task_test')
t$label <- c('Debugging / fixing','Writing','Documenting','Testing')[match(t$variable,order)];t$domain <- 'Current AI task use (n = 13,773)'
f <- rd_ext('daily_frustration_contrasts');f$domain <- 'Reported frustrations (n = 13,170)'
z <- bind_rows(t,f);z$domain <- factor(z$domain,levels=c(t$domain[1],f$domain[1]))
z$label <- factor(z$label,levels=rev(c(c('Debugging / fixing','Writing','Documenting','Testing'),f$label)))
z$colour <- ifelse(z$variable=='task_debug',TEAL,ifelse(z$variable=='frust_debug_time',WINE,'#718089'))
limit <- max(10,ceiling(max(abs(c(z$lower_pp,z$upper_pp)))/5)*5)
b <- ggplot(z,aes(difference_pp,label,colour=colour))+
 geom_vline(xintercept=0,colour='#AAB4BA',linewidth=.4)+
 geom_errorbar(aes(xmin=lower_pp,xmax=upper_pp),orientation='y',width=.10,linewidth=.5)+
 geom_point(shape=21,fill=NA,size=1.5,stroke=.4)+
 geom_text(aes(label=sprintf('%+.1f',difference_pp)),nudge_y=.19,vjust=0,size=pt_size(),show.legend=FALSE)+
 facet_wrap(~domain,ncol=1,scales='free_y')+
 scale_colour_identity()+scale_x_continuous(breaks=seq(-limit,limit,5))+coord_cartesian(xlim=c(-limit,limit))+
 labs(title='B  Adjusted associations among daily users',x='Difference in explicit-distrust probability (percentage points)',y=NULL)+
 theme_visual()+theme(strip.text=element_text(hjust=0,size=9,face='bold'),panel.spacing=grid::unit(10,'pt'))
p <- wrap_elements(full=a)/b+plot_layout(heights=c(.9,1.2))
if(sys.nframe()==0L)save_visual_figure(p,'fig02_paired_daily',height=6.0)
