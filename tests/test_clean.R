# Catches NA recoding, ordered-factor contrast mistakes and over-broad complete cases.
if(file.exists('scripts/data_utils.R')) source('scripts/data_utils.R')
if(file.exists('config/analysis.R')) source('config/analysis.R')
stopifnot(exists('clean_survey'),exists('make_cohorts'))
f <- data.frame(ResponseId=1:4, MainBranch=rep('I am a developer by profession',4),
 Age=rep('25-34 years old',4),YearsCode=c(2,NA,100,8),WorkExp=c(NA,3,40,5),
 AISelect=c('Yes, I use AI tools daily',NA,'No, and I don\'t plan to','Yes, I use AI tools weekly'),
 AISent=c('Favorable','Unsure','Unfavorable','Indifferent'),
 AIAcc=c('Neither trust nor distrust',NA,'Highly distrust','Somewhat trust'),
 AIThreat=c('I\'m not sure','No','Yes','Yes'),stringsAsFactors=FALSE)
d <- clean_survey(f)
stopifnot(is.na(d$trust_binary[2]),d$trust_binary[1]==0,d$distrust_binary[1]==0,
 d$distrust_binary[3]==1,is.na(d$WorkExp[1]),is.na(d$current_user[2]),!d$current_user[3],
 d$AIAcc[3]=='Highly distrust',as.character(d$AISent[2])=='Unsure',is.na(d$threat_binary[1]),
 !is.ordered(d$trust_level),levels(d$trust_level)[1]=='Neither trust nor distrust')
c <- make_cohorts(d)
stopifnot(identical(c$D2$ResponseId,c(1L,4L)),identical(c$M2$ResponseId,4L),nrow(c$D2_all)==3)
bad <- f;bad$AIAcc[1] <- 'unrecognised answer'
stopifnot(inherits(tryCatch(clean_survey(bad),error=identity),'error'))
cat('PASS: NA, neutral/uncertain responses, experience and cohort boundaries\n')
