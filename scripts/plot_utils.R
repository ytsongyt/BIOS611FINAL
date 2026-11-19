library(ggplot2);library(patchwork)
source('config/analysis.R')
trust_cols <- c('Highly distrust'='#B74D39','Somewhat distrust'='#E4A484','Neither trust nor distrust'='#DADDE1','Somewhat trust'='#6DA6B0','Highly trust'='#216778')
trust_labels <- c('Highly\ndistrust','Somewhat\ndistrust','Neither trust\nnor distrust','Somewhat\ntrust','Highly\ntrust')
theme_project <- function() theme_minimal(base_size=11,base_family='sans') +
 theme(panel.grid.minor=element_blank(),panel.grid.major.y=element_blank(),plot.title=element_text(face='bold',size=14,color='#172B3A'),
 plot.subtitle=element_text(size=10,color='#435362'),axis.title=element_text(size=10),legend.title=element_blank(),legend.position='bottom',
 plot.caption=element_text(hjust=0,size=9,color='#435362'),plot.title.position='plot',plot.margin=margin(10,12,10,10))
read_table <- function(name)readr::read_csv(file.path('tables',name),show_col_types=FALSE)
save_figure <- function(p,name,width=10.8,height=5.6) {
 dir.create('figures',showWarnings=FALSE)
 ggsave(file.path('figures',paste0(name,'.png')),p,width=width,height=height,dpi=300,bg='white')
}
heatmap_plot <- function(d,groups,responses,xlabels=responses) {
 d$group <- factor(d$group,levels=rev(groups));d$response <- factor(d$response,levels=responses)
 labs_n <- dplyr::distinct(d,group,denominator)
 ylabels <- setNames(paste0(as.character(labs_n$group),'  (n=',format(labs_n$denominator,big.mark=','),')'),as.character(labs_n$group))
 ggplot(d,aes(response,group,fill=pct))+geom_tile(color='white',linewidth=1)+
 geom_text(aes(label=sprintf('%.1f%%',pct),color=pct>42),size=3.2,show.legend=FALSE)+
 scale_color_manual(values=c('FALSE'='#233848','TRUE'='white'))+
 scale_fill_gradient(low='#F1F5F5',high='#216778',limits=c(0,100),name='Row %')+
 scale_x_discrete(labels=xlabels)+scale_y_discrete(labels=ylabels)+labs(x=NULL,y=NULL)+theme_project()+
 theme(panel.grid=element_blank(),legend.position='none',axis.text.x=element_text(size=9))
}
probability_plot <- function(d,order,labels=order) {
 d$level <- factor(d$level,levels=rev(order))
 ggplot(d,aes(estimate,level))+
 geom_segment(aes(x=lower,xend=upper,yend=level),color='#216778',linewidth=1)+
 geom_point(size=3,color='#216778')+
 geom_text(aes(label=sprintf('%.1f%%',100*estimate)),nudge_y=.22,size=3,color='#172B3A')+
 scale_y_discrete(labels=setNames(labels,order))+
 scale_x_continuous(labels=scales::label_percent(accuracy=1),limits=c(0,max(.55,max(d$upper)+.05)))+
 labs(x='Adjusted probability (95% CI)',y=NULL)+theme_project()
}
