SEED <- 20261118L
USE_RAW <- c('Yes, I use AI tools monthly or infrequently','Yes, I use AI tools weekly','Yes, I use AI tools daily')
USE_LEVELS <- c('Monthly / infrequently','Weekly','Daily')
AISELECT_LEVELS <- c(USE_RAW,'No, but I plan to soon','No, and I don\'t plan to')
TRUST_DISPLAY <- c('Highly distrust','Somewhat distrust','Neither trust nor distrust','Somewhat trust','Highly trust')
TRUST_MODEL <- c('Neither trust nor distrust','Highly distrust','Somewhat distrust','Somewhat trust','Highly trust')
SENT_LEVELS <- c('Very unfavorable','Unfavorable','Indifferent','Favorable','Very favorable','Unsure')
THREAT_LEVELS <- c('No','I\'m not sure','Yes')
EXP_LEVELS <- c('0-4','5-9','10-19','20+')
BRANCH_LEVELS <- c('I am a developer by profession',
 'I am not primarily a developer, but I write code sometimes as part of my work/studies',
 'I am learning to code','I code primarily as a hobby',
 'I used to be a developer by profession, but no longer am',
 'I work with developers or my work supports developers but am not a developer by profession')
AGE_LEVELS <- c('18-24 years old','25-34 years old','35-44 years old','45-54 years old','55-64 years old','65 years or older','Prefer not to say')
FORMULA_TRUST <- trust_binary ~ use_frequency + coding_exp_group + MainBranch
FORMULA_THREAT <- threat_binary ~ trust_level + use_frequency + coding_exp_group + MainBranch
