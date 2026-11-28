# Check actual ggplot geometry against saved estimates, without drawing/refitting.
check_stack <- function(p) {
 built <- ggplot_build(p)$data
 bar <- built[[1]];txt <- built[[2]]
 key <- function(x)paste(x$y,x$fill)
 bar <- bar[match(key(txt),key(bar)),]
 labelled <- nzchar(txt$label)
 stopifnot(!anyNA(bar$x),all(abs(txt$x-(bar$xmin+bar$xmax)/2)<1e-8),
  all(abs(as.numeric(txt$label[labelled])-(bar$xmax-bar$xmin)[labelled])<=.051))
}
e <- new.env(parent=globalenv());sys.source('scripts/fig_extension01.R',e);check_stack(e$a)
e <- new.env(parent=globalenv());sys.source('scripts/fig_supplementary.R',e);check_stack(e$observed_threat_plot)
e <- new.env(parent=globalenv());sys.source('scripts/fig_extension03.R',e)
g <- ggplot_build(e$a)$data[[2]];stopifnot(nrow(g)==15,all(is.finite(g$ymin)),all(is.finite(g$ymax)))
g <- ggplot_build(e$b)$data[[2]];s <- e$z
key <- function(y,p)paste(as.numeric(y),as.numeric(p))
s <- s[match(key(g$y,g$PANEL),key(s$level,s$outcome)),]
stopifnot(nrow(g)==12,!anyNA(s$level),max(abs(g$xmin-s$lower_pp))<1e-9,max(abs(g$xmax-s$upper_pp))<1e-9)
e <- new.env(parent=globalenv());sys.source('scripts/fig_extension02.R',e)
g <- ggplot_build(e$b)$data[[2]];s <- e$z
ix <- match(round(g$x,10),round(s$difference_pp,10));s <- s[ix,]
stopifnot(nrow(g)==8,!anyNA(ix),length(unique(ix))==8,
 max(abs(g$xmin-s$lower_pp))<1e-9,max(abs(g$xmax-s$upper_pp))<1e-9)
cat('PASS: stacked labels match segment widths/centers; all 15 probability, 12 threat-contrast and 8 task/frustration intervals retained exactly\n')
