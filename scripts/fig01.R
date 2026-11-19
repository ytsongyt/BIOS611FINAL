source('scripts/plot_utils.R')
d <- read_table('fig01_data.csv');o <- read_table('adoption_overall.csv')
lev <- c('Daily','Weekly','Monthly / infrequently','Plan to use','No plans')
cols <- c('Daily'='#216778','Weekly'='#5B9CA6','Monthly / infrequently'='#A9CBCD','Plan to use'='#E6C683','No plans'='#BCC3CA')
o$response <- factor(o$response,levels=rev(lev))
a <- ggplot(o,aes(pct,response,fill=response))+geom_col(width=.65)+
 geom_text(aes(label=sprintf('%.1f%%',pct)),hjust=-.15,size=3.2)+scale_fill_manual(values=cols)+
 scale_x_continuous(limits=c(0,60),breaks=c(0,20,40,60),labels=function(x)paste0(x,'%'))+
 labs(title='A  Overall AI use',subtitle='Among respondents answering AISelect',x='Share of valid answers',y=NULL)+theme_project()+theme(legend.position='none')
d$group <- factor(d$group,levels=rev(c(EXP_LEVELS,'Missing')));d$response <- factor(d$response,levels=lev)
n <- dplyr::distinct(d,group,denominator)
ylab <- setNames(paste0(as.character(n$group),' years  (n=',format(n$denominator,big.mark=','),')'),as.character(n$group));ylab['Missing'] <- paste0('Experience missing  (n=',format(n$denominator[n$group=='Missing'],big.mark=','),')')
b <- ggplot(d,aes(pct,group,fill=response))+geom_col(width=.66,position=position_stack(reverse=TRUE))+
 scale_fill_manual(values=cols,breaks=lev)+scale_y_discrete(labels=ylab)+
 scale_x_continuous(breaks=c(0,25,50,75,100),labels=function(x)paste0(x,'%'))+
 labs(title='B  Coding experience',subtitle='YearsCode; each row totals 100%',x='Share within experience group',y=NULL)+theme_project()+theme(legend.position='bottom',legend.text=element_text(size=8))
p <- (a+b+plot_layout(widths=c(1,1.65)))+plot_annotation(title='AI use across coding experience',caption='D1: n=33,720 valid AISelect answers. Another 15,471 records did not answer AISelect and are not coded as non-users.\nCurrent use includes daily, weekly and monthly/infrequent use. Experience missingness is shown separately.',theme=theme_project())
save_figure(p,'fig01_ai_use',height=5.5)
