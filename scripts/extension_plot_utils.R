source('scripts/plot_utils.R');source('config/extension.R')
library(dplyr);library(tidyr)
rd_ext <- function(n)read_table(paste0(n,'.csv'))
trust_short <- c('Highly distrust','Somewhat distrust','Neutral','Somewhat trust','Highly trust')
# Separate mappings preserve each variable's meaning throughout the report.
accuracy_cols <- setNames(c('#A35063','#D79EAA','#D8D9DD','#84B9BC','#1B6970'),TRUST_DISPLAY)
career_cols <- c('No'='#234F68',"I'm not sure"='#A4935F','Yes'='#C75635')
experience_cols <- c('0-4'='#7C858B','5-9'='#324B57','10-19'='#96A2A7','20+'='#5C6E75')
FAMILY <- 'Helvetica';INK <- '#253643';MUTED <- '#5E6B74';TEAL <- '#1B6970';WINE <- '#A35063'
TEXT_PT <- 9
pt_size <- function(pt=TEXT_PT)pt/ggplot2::.pt
fmt_n <- function(x)format(x,big.mark=',',trim=TRUE,scientific=FALSE)
update_geom_defaults('text',list(family=FAMILY,size=pt_size()))
theme_visual <- function()theme_minimal(base_size=9,base_family=FAMILY)+
 theme(text=element_text(colour=INK),axis.text=element_text(size=9,colour=INK),
 axis.title=element_text(size=9),plot.title=element_text(size=10,face='bold',colour=INK),
 plot.subtitle=element_text(size=9,colour=MUTED,margin=margin(b=6)),
 plot.title.position='plot',plot.caption=element_text(size=9,hjust=0,colour=MUTED),
 legend.title=element_blank(),legend.text=element_text(size=9),legend.position='bottom',
 legend.key.width=grid::unit(13,'pt'),legend.key.height=grid::unit(9,'pt'),
 panel.grid.minor=element_blank(),panel.grid.major.y=element_blank(),
 panel.grid.major.x=element_line(colour='#E9EDF0',linewidth=.25),
 strip.text=element_text(size=9,face='bold'),plot.margin=margin(7,6,5,5))
figure_title <- function(title)plot_annotation(title=title,theme=theme_visual()+
 theme(plot.title=element_text(size=11,face='bold',margin=margin(b=8)),plot.margin=margin(4,5,4,5)))
save_visual_figure <- function(p,name,width=7,height=6) {
 dir.create('figures',showWarnings=FALSE)
 # Native-width vector figures retain real Helvetica text in the final PDF.
 ggsave(file.path('figures',paste0(name,'.pdf')),p,device=grDevices::pdf,
  family=FAMILY,useDingbats=FALSE,width=width,height=height,bg='white')
 ggsave(file.path('figures',paste0(name,'.png')),p,device=ragg::agg_png,
  width=width,height=height,dpi=300,bg='white')
}
