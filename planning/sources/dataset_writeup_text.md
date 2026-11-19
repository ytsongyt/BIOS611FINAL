## Page 1

DATASET_WRITEUP
2025 Stack Overflow Developer Survey
The dataset
I'm using the public results release of the 2025 Stack Overflow Annual Developer Survey
(https://www.kaggle.com/datasets/aliaslam25/stack-overflow-developer-survey-2025?
resource=download) — the 15th annual edition of Stack Overflow's survey of the global
software-development community. It was fielded in five topical blocks (Learning & Career,
Tech & Tech Culture, Community, AI, and Final Thoughts), and this year's edition added a
substantially expanded AI section.
The response-level file has 49,191 rows (one per respondent) and 172 columns.
ResponseId  is a clean, unique respondent key. Almost every other question was optional,
so missingness is high and uneven across columns (roughly 0%–99% depending on the
column) — but it's mostly a byproduct of survey skip logic and voluntary non-response,
not random data loss. Many columns are only shown to respondents who matched some
earlier answer — for example, employment-related questions only go to people who are
employed, and a whole sub-block on AI coding agents only appears for respondents who
said they use them.
Columns fall into a few structural types:
The full survey has far more columns than are useful to list here, so the table below covers
the ones I expect to actually work with:
Column Type What it holds
ResponseId numeric ID unique respondent identifier (49,191 
distinct, no duplicates)
MainBranch categorical, 6 
levels
professional developer / hobbyist / 
student / etc.
Single-select (multiple choice) — most demographic and attitude questions; stored
as one text column per question.
Multi-select — "which tools did you use this year," etc.; stored as one column per
question, with selected options joined by semicolons.
Rank-order — e.g., "rank these job-satisfaction factors from most to least important";
stored as one column per item, where the cell value is that item's rank position.
Free text — open-ended answers, e.g. "what skills do you think stay valuable" or a
written description of AI coding habits.

## Page 2

Column Type What it holds
Age categorical, 
ordered bins (7 
levels)
age bracket, e.g. "25-34 years old"
EdLevel categorical, 8 
levels
highest level of formal education 
completed
Employment categorical, 6 
levels
current employment status
WorkExp numeric years of professional work experience
YearsCode numeric total years spent coding, including 
education
DevType categorical, 32 raw 
levels
current job role/title
Country categorical, 177 
levels
country of residence
AISelect categorical, 5 
levels
how often the respondent uses AI tools 
(daily / weekly / monthly / no plans to / 
planning to)
AISent categorical, 6 
levels
general favorability toward using AI 
tools
AIAcc ordinal, 5 levels trust in the accuracy of AI tool output, 
from highly distrust to highly trust
AIComplex categorical, 6 
levels
how well AI tools handle complex tasks, 
per the respondent
AIFrustration multi-select, 
semicolon-
delimited
specific frustrations encountered using 
AI tools (select all that apply)
AIThreat categorical, 3 
levels
whether AI is seen as a threat to the 
respondent's current job (Yes / No / Not 
sure)
AIExplain free text whether/how "vibe coding" is part of 
their work, in their own words
ConvertedCompYearly numeric self-reported annual compensation, 
converted to USD by Stack Overflow
A few data-quality issues I'll need to handle before any of this is analysis-ready: skipped
questions are encoded as the literal string "NA"  rather than a blank cell, so the file has to
be read with that specified explicitly or every skipped question silently becomes its own
category; several free-text fields contain embedded newlines and commas, so the file
needs a real quote-aware CSV parser rather than a naive line/comma split; and a few
columns that are conceptually numeric (YearsCode, WorkExp, ConvertedCompYearly,
and the rank-order columns) are stored as text and need explicit numeric conversion, with

## Page 3

self-reported compensation in particular containing extreme fat-finger outliers that need
capping before use.
What I expect to find / want to look for
The angle I'm most interested in: developers have adopted AI coding tools very fast, but
adoption isn't the same thing as trust, and distrust of AI's output may be tangled up with
fear of what AI means for one's own job. Concretely, I want to look at (some of ) these
questions:
Because this is an opt-in, cross-sectional survey of people who chose to respond (not a
random sample of all developers), I'm treating all of this as descriptive/associational — I
won't be able to claim that AI use causes changes in trust or threat perception, only that
they're correlated within this sample.
•. How widespread is AI use, and does that vary by experience level, job role, or age —
is adoption uniformly high across developers, or concentrated in certain groups?
•. Do developers actually trust the output, once you ask a sharper question than
general favorability? I expect general favorability toward AI tools to look rosier than
trust in their accuracy specifically — liking a technology and trusting it to be correct
don't seem like the same attitude.
•. Does heavier use predict more or less trust? This is genuinely open to me — more
exposure could build trust through familiarity, or erode it by surfacing more mistakes.
I'd also expect years of coding experience to matter here, possibly cutting in either
direction: a more experienced developer may be better positioned to catch AI's
mistakes, which could make them either warier or more calibrated in their trust.
•. Does distrust track with feeling threatened by AI? My working expectation is that
people who distrust AI's output aren't necessarily the same people who feel
threatened by it — trust in a tool's correctness and fear of the tool replacing you feel
like they could be separate axes, and I want to see whether the data supports treating
them as linked or independent.