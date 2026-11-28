# Exploratory extension agreed after viewing the original results, 2026-11-27.
THREAT3_LEVELS <- c('No',"I'm not sure",'Yes')
WORKFLOW_COLUMNS <- c('AIToolCurrently partially AI','AIToolCurrently mostly AI',
 "AIToolDon't plan to use AI for this task",'AIToolPlan to partially use AI','AIToolPlan to mostly use AI')
TASK_ITEMS <- c(task_write='Writing code',task_debug='Debugging or fixing code',
 task_document='Documenting code',task_test='Testing code')
TASK_LABELS <- c(task_write='Writing code',task_debug='Debugging / fixing',task_document='Documenting code',task_test='Testing code')
FRUSTRATION_OPTIONS <- c(frust_almost_right='AI solutions that are almost right, but not quite',
 frust_debug_time='Debugging AI-generated code is more time-consuming',
 frust_understanding='It\u2019s hard to understand how or why the code works',
 frust_confidence='I\u2019ve become less confident in my own problem-solving')
FRUSTRATION_NONE <- 'I haven\u2019t encountered any problems'
FRUSTRATION_NONREGULAR <- 'I don\u2019t use AI tools regularly'
COMPLEX_LEVELS <- c('Good, but not great at handling complex tasks','Very well at handling complex tasks',
 'Neither good or bad at handling complex tasks','Bad at handling complex tasks','Very poor at handling complex tasks',
 "I don't use AI tools for complex tasks / I don't know")
EMPLOYMENT_LEVELS <- c('Employed','Independent contractor, freelancer, or self-employed','Student','Not employed','Retired','I prefer not to say')
ROLE_LEVELS <- c('Software development','Data / AI','Infrastructure / security','Architecture / leadership','Research / student','Other roles')
ROLE_GROUPS <- list(
 'Data / AI'=c('Data engineer','Data scientist','AI/ML engineer','Applied scientist','Data or business analyst','Financial analyst or engineer','Database administrator or engineer'),
 'Infrastructure / security'=c('Cybersecurity or InfoSec professional','Cloud infrastructure engineer','DevOps engineer or professional','Support engineer or analyst','System administrator'),
 'Architecture / leadership'=c('Architect, software or solutions','Engineering manager','Senior executive (C-suite, VP, etc.)','Founder, technology or otherwise','Product manager','Project manager'),
 'Research / student'=c('Academic researcher','Student'),
 'Other roles'=c('Other (please specify):','Retired','UX, Research Ops or UI design professional'))
DAILY_BACKGROUND <- distrust_binary ~ coding_exp_group + Employment + role_group
DAILY_TASK_FORMULA <- update(DAILY_BACKGROUND,.~.+task_write+task_debug+task_document+task_test)
DAILY_EXPERIENCE_FORMULA <- update(DAILY_TASK_FORMULA,.~.+AIComplex+frust_almost_right+frust_debug_time+frust_understanding+frust_confidence)
TRUST_INTERACTION_FORMULA <- trust_binary ~ use_frequency*coding_exp_group+MainBranch
THREAT_FORMULAS <- list(M0=AIThreat~coding_exp_group+MainBranch,
 M1=AIThreat~coding_exp_group+MainBranch+use_frequency,
 M2=AIThreat~coding_exp_group+MainBranch+trust_level,
 M3=AIThreat~coding_exp_group+MainBranch+use_frequency+trust_level)
TRUST_CV_FORMULAS <- list(Frequency=trust_binary~use_frequency,Background=trust_binary~coding_exp_group+MainBranch,
 Full=FORMULA_TRUST,Interaction=TRUST_INTERACTION_FORMULA)
