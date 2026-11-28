source('scripts/extension_plot_utils.R')
e <- new.env(parent=globalenv());sys.source('scripts/fig02.R',envir=e)
# Reuse the adopted count-conserving node/ribbon coordinates, not a new analysis.
r <- e$ribbons
r$fill[r$fill==e$rust] <- WINE;r$fill[r$fill==e$teal] <- TEAL;r$fill[r$fill==e$neutral] <- '#D8D9DD'
ln <- e$ln;rn <- e$rn
ln$display <- paste0(ln$label,'  ',sprintf('%.1f%%',100*ln$height))
rn$display <- paste0(rn$label,'\n',sprintf('%.1f%%',100*rn$height))
cols <- c('Explicit distrust'=WINE,'Neutral'='#D8D9DD','Trust'=TEAL)
a <- ggplot()+
 geom_ribbon(data=r,aes(x=x,ymin=ymin,ymax=ymax,group=id,fill=fill,alpha=alpha),colour=NA)+
 geom_rect(data=ln,aes(xmin=.025,xmax=.055,ymin=ymin,ymax=ymax),fill='#B9C2C8',colour='white',linewidth=.3)+
 geom_rect(data=rn,aes(xmin=.945,xmax=.975,ymin=ymin,ymax=ymax,fill=label),colour='white',linewidth=.3)+
 geom_text(data=ln,aes(x=-.015,y=ymid,label=display),hjust=1,size=pt_size(),lineheight=1.05)+
 geom_text(data=rn,aes(x=1.015,y=ymid,label=display),hjust=0,size=pt_size(),lineheight=1.05)+
 annotate('text',x=-.015,y=1.215,label='Attitude',hjust=1,fontface='bold',size=pt_size(9))+
 annotate('text',x=1.015,y=1.215,label='Accuracy trust',hjust=0,fontface='bold',size=pt_size(9))+
 scale_fill_manual(values=c(cols,setNames(unname(cols),unname(cols))),guide='none')+scale_alpha_identity()+
 coord_cartesian(xlim=c(-.65,1.65),ylim=c(-.035,1.27),clip='off')+
 labs(title='A  Paired attitudes: current users',subtitle='25.0% of favorable users explicitly distrust accuracy')+
 theme_visual()+theme(axis.title=element_blank(),axis.text=element_blank(),axis.ticks=element_blank(),
 panel.grid=element_blank(),panel.grid.major.x=element_blank(),panel.grid.major.y=element_blank(),plot.subtitle=element_text(size=9,colour=WINE),plot.margin=margin(7,0,5,0))
z <- rd_ext('daily_task_contrasts')
order <- c('task_debug','task_write','task_document','task_test');z$y <- 5-match(z$task,order)
z$colour <- ifelse(z$task=='task_debug',TEAL,'#68777F')
b <- ggplot(z,aes(difference_pp,y,colour=colour))+
 geom_vline(xintercept=0,colour='#AAB4BA',linewidth=.4)+
 geom_errorbar(aes(xmin=lower_pp,xmax=upper_pp),orientation='y',width=.10,linewidth=.5)+
 geom_point(shape=21,fill=NA,size=1.25,stroke=.45)+
 geom_text(aes(x=8.2,label=sprintf('%.1f [%.1f, %.1f]',difference_pp,lower_pp,upper_pp)),hjust=1,size=pt_size(),show.legend=FALSE)+
 scale_colour_identity()+scale_y_continuous(breaks=1:4,labels=rev(c('Debugging / fixing','Writing','Documenting','Testing')),expand=expansion(add=.45))+
 scale_x_continuous(breaks=c(-10,-5,0),expand=expansion(mult=0))+coord_cartesian(xlim=c(-10,8.5))+
 labs(title='B  Tasks: daily users',x='Difference in explicit-distrust probability (pp)',y=NULL)+theme_visual()+
 theme(plot.margin=margin(7,4,1,6))
terms <- c('AIComplexVery well at handling complex tasks','AIComplexNeither good or bad at handling complex tasks',
 'AIComplexBad at handling complex tasks','AIComplexVery poor at handling complex tasks',
 "AIComplexI don't use AI tools for complex tasks / I don't know",names(FRUSTRATION_OPTIONS))
z <- rd_ext('extension_coefficients') %>% filter(model=='daily_experience',grepl('^(AIComplex|frust_)',term))
# Preserve the five nominal complex-task contrasts, including non-use/unknown.
complex <- z %>% filter(grepl('^AIComplex',term))
complex$rank <- match(complex$term,c(grep('Very well',complex$term,value=TRUE),grep('Neither',complex$term,value=TRUE),
 grep('AIComplexBad',complex$term,value=TRUE),grep('Very poor',complex$term,value=TRUE),grep("I don't",complex$term,value=TRUE)))
complex$y <- 12-complex$rank
complex$display <- c('Very well','Neutral','Bad','Very poor','Non-use / unknown')[complex$rank]
frust <- z %>% filter(grepl('^frust_',term));frust$rank <- match(frust$term,names(FRUSTRATION_OPTIONS))
frust$y <- 5-frust$rank;frust$display <- c('Almost-correct outputs','Debugging burden','Difficult to understand','Reduced own confidence')[frust$rank]
z <- bind_rows(complex,frust);stopifnot(nrow(z)==9,!anyNA(z$y))
z$colour <- ifelse(z$term=='frust_debug_time',WINE,'#68777F')
c <- ggplot(z,aes(OR,y,colour=colour))+
 geom_vline(xintercept=1,colour='#AAB4BA',linewidth=.4)+
 geom_errorbar(aes(xmin=lower,xmax=upper),orientation='y',width=.12,linewidth=.5)+
 geom_point(shape=21,fill=NA,size=1.25,stroke=.45)+
 geom_text(aes(x=500,label=sprintf('%.2f [%.2f, %.2f]',OR,lower,upper)),hjust=1,size=pt_size(),show.legend=FALSE)+
 annotate('text',x=.29,y=12,label='Complex-task performance (ref: good, not great)',hjust=0,fontface='bold',size=pt_size(9),colour=INK)+
 annotate('text',x=.29,y=5.3,label='Reported frustrations',hjust=0,fontface='bold',size=pt_size(9),colour=INK)+
 scale_colour_identity()+scale_x_log10(breaks=c(.5,1,2,5,10,20),labels=c('0.5','1','2','5','10','20'))+
 scale_y_continuous(breaks=z$y,labels=z$display,expand=expansion(add=.45))+
 coord_cartesian(xlim=c(.27,550),ylim=c(.5,12.3))+
 labs(title='C  Experiences: daily users',x='Adjusted odds ratio of explicit distrust (log scale)',y=NULL)+theme_visual()+
 theme(plot.margin=margin(5,4,3,6))
p <- (a|(b/c+plot_layout(heights=c(1,1.8))))+plot_layout(widths=c(1,1.34))+
 figure_title('Accuracy distrust varies with AI tasks and reported experiences')
if(sys.nframe()==0L)save_visual_figure(p,'fig02_paired_daily',width=9.4,height=4.65)
