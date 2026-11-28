# AI 使用、信任与职业威胁感：BIOS 611 Project Implementation Plan

> **Current analysis (November 27, 2026):** The user approved an exploratory extension after the original results. The current specification and completed implementation plan are [SPEC.md](planning/analysis_extension_2026-11-27/SPEC.md) and [PLAN.md](planning/analysis_extension_2026-11-27/PLAN.md). The main threat model now retains No/unsure/Yes; daily-user characterization, experience interaction and matched model comparison form the four main figures. Original binary models remain supplementary. [VALIDATION.md](planning/analysis_extension_2026-11-27/VALIDATION.md) records current verification. The original plan and its historical completion figures below are preserved to distinguish initial choices from later exploratory work.

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [x]`) syntax for tracking.

**Goal:** 基于本地 2025 Stack Overflow Developer Survey，研究开发者的 AI 使用行为、准确性信任和职业后果判断如何组合；用四张主图及预定模型呈现可核验的观察与条件关联，完成能从新克隆在 Docker 内用 Makefile 重建的报告。

**Architecture:** 原始数据保持只读；短 R 脚本依次生成清洗数据、分析人群、汇总表、模型和图。Makefile 追踪真实文件依赖，R Markdown 汇集现成产物生成英文报告 PDF，HTML 作为便于阅读的附加输出。

**Tech Stack:** 用户已确认采用 R，沿用课程示例中的 tidyverse / ggplot2 和 logistic regression 路线。配套工具建议为 readr/dplyr/tidyr、broom、rmarkdown/knitr、pROC、GNU Make、Docker、Git；依赖版本在实施时锁定。

**Spec:** [REQUIREMENTS_AND_RUBRIC.md](REQUIREMENTS_AND_RUBRIC.md)、[annotated-DATASET_WRITEUP.pdf](annotated-DATASET_WRITEUP.pdf)（尤其第 3 页四个问题）、[课程 rubric 原文](planning/sources/outer-planets/project/rubric.md)。

计划日期：2026-11-18（America/New_York）；已根据用户确认的 story flow 更新。**执行状态：用户已授权执行，R 分析、四张主图、8 页 PDF / HTML 报告、Dockerfile 和 Makefile 均已生成。7 组行为测试及 20 项新克隆/重建验收通过，详见 [执行记录](EXECUTION_LOG.md) 和 [独立复核记录](planning/FINAL_REVIEW.md)。课程提交与展示另按老师安排。**

## 1. 研究主线与路线选择

建议英文标题：**Using AI, Trusting AI, and Feeling Threatened: Evidence from the 2025 Stack Overflow Developer Survey**。

中心问题：**开发者如何在使用 AI、信任其输出和判断职业后果之间作出不同选择？**

叙事按“行为背景、评价组合、使用强度与评价的关联、职业后果判断”逐步深入。这是报告的阅读顺序，不能画成已经证实的因果链。最有潜力的观察是使用与保留判断在同一受访者身上怎样并存，但不能预先认定这种模式普遍、强烈或具有某一种机制。

| 故事阶段 | 提出的问题 | 需要的证据 | 下一步如何衔接 |
|---|---|---|---|
| 图 1：建立背景 | 谁使用 AI，使用频率如何？ | 回答 AISelect 者的五类分布及经验分层 | 在采用行为之外，继续问使用者怎样评价 AI |
| 图 2：引出张力 | 好感和准确性信任在同一个人身上如何组合？ | 当前使用者的配对回答交叉表；正面态度且明确不信任的比例 | 评价的差异是否也与使用强度有关？ |
| 图 3：检验行为与评价的关系 | 高频使用与更高或更低信任怎样关联？ | 三种频率的完整信任分布、同人组合计数、调整后概率和百分点差异 | 对技术表现的评价怎样关联到对职业后果的判断？ |
| 图 4：扩展到职业判断 | 准确性信任与感知职业威胁如何组合？ | 信任五级 × 威胁三类的交叉表及预定二分类模型 | 讨论不同回答组合、可能机制及不能区分的解释 |

**叙事人群：** 图 1 描述所有回答使用问题的人；图 2–4 的主分析都围绕当前 AI 使用者 U。非使用者和全体信任答卷作为对照/附录。每张图仍按所需题目单独处理缺失，不为追求相同 n 而强制所有分析共用一个 complete-case 样本。限制 U 定义的是目标人群，不能据此推断非使用者的关联，也不声称消除了选择偏差。

最终结论按实际结果组织：使用、信任和威胁感可能呈现不同组合；本研究描述组合并检验条件关联。以下方向均是待检验问题，不能提前写成发现。

可行路线：

| 路线 | 收益与代价 | 本计划建议 |
|---|---|---|
| 仅描述统计与四张图 | 最省时，能展示分布；对条件关联的回答较弱，也较难清楚体现 rubric 的课堂建模方法 | 仅作时间不足时的部分草稿 |
| 描述分析 + 两个 logistic 模型 + 小规模 CV | 直接对应四个问题；有可解释的方法和可验收的工程链 | **推荐主线** |
| 再增加聚类、PCA、文本分析或 Shiny | 会扩大清洗和解释工作；核心变量大多为分类/有序量，不宜直接当连续数值做 PCA | 暂不纳入核心交付 |

用户已确认 R 路线及上述叙事思路，并随后授权执行分析。以下保留方案与验收约定，执行结果见报告及记录。

### 范围

- 必做：来源核对、字段/缺失审计、四张主图、logistic regression、结论、可复现构建。
- 建议第二项课堂方法：对模型 1 做固定的 5-fold CV，以区分拟合关联与样本内预测能力。
- 附加而非必做：AIFrustration 多选题补充图。职业开发者子集和排除极端经验值属于核心敏感性分析。
- 不做：因果效应、所有开发者的总体患病率式推断、跨年“增长”结论、薪资主线、开放文本模型。一个 2025 横断面文件不能证明采用速度或变化趋势。

## 2. Global Constraints

- 全部文件、代码及未来 Git 根目录：`/Users/ariasyt/Documents/phd/26fall/BIOS611/final project/`。
- 项目交付：git repository、Dockerfile、Makefile、报告；rubric 要求 4–6 张图及 1–2 种课堂方法；本计划选择四张主图。
- 课程仓库注明截止日 **2026-12-03**，展示日 11 月 30 日 / 12 月 2 日；具体个人场次和提交时间待课程公告核对。
- 只读保留 `annotated-DATASET_WRITEUP.pdf`、`archive.zip`、`archive/`；不覆盖或就地清洗原数据。
- 不把未答题、`Unsure` / `I'm not sure`、中立态度和未使用 AI 相互替代。
- 不对全部 172 列做全局 complete-case 删除；每张图/模型有自己的入选条件和人数记录。
- 图 2–4 的主要目标人群统一为当前 AI 使用者；全体答卷/非使用者对照不得与主线分母混用。
- 同一受访者的回答组合必须通过 ResponseId 配对计算，不能由两个总体比例推断其重叠。
- 区分直接观察、模型条件关联和机制假说；不把统计调整、交叉验证或不显著结果当作机制/因果/独立性的证明。
- 所有结论限定为该自选调查样本中的描述或关联；区间为模型条件下的不确定性，不代表已经修正自选样本偏差。
- 不依赖宿主机 R 包、未记录的手动安装、全局工作区或绝对本机路径；项目内代码使用相对路径。
- 固定随机种子 `20261118`；正式锁定数据版本后记录 SHA-256 和各分析人群人数。

## 3. 已核实的数据情况及优先解决的问题

以下是本次对当前本地文件的预检结果，**不是正式模型或最终科学结论**。细节见 [dataset_profile.json](planning/sources/dataset_profile.json)。

| 核查项 | 本地结果 / 对计划的影响 |
|---|---|
| 数据规模 | 49,191 行 × 172 列；ResponseId 唯一，重复数为 0 |
| AISelect | 33,720 人回答；其中当前使用者 26,469；未回答 15,471，不应计为“不使用” |
| AISent / AIAcc | 非缺失分别为 33,467 / 33,297；全体配对回答 33,265，供对照；当前使用者配对回答 26,102，供图 2 主分析 |
| AIAcc / AIThreat | 全体配对回答 32,722，供对照；当前使用者配对回答 25,857，供图 4A；AIThreat 本身非缺失 36,078 |
| 当前使用者且回答 AIAcc | 26,126；再要求 YearsCode 非缺失，暂计 25,852 |
| 模型 2 的候选人群 | 当前使用者、AIAcc 和 YearsCode 非缺失且 AIThreat 明确 Yes/No，暂计 20,028 |
| 原始 ZIP 一致性 | 三个 ZIP entries 均与 archive/ 的对应文件逐项 SHA-256 一致 |
| 原始 CSV | 140,893,245 bytes，约 134.4 MiB；不直接塞入普通 Git 提交 |
| 官方与本地人数 | 官方方法页写 49,009 份分析答卷，本地为 49,191；相差 182，原因尚未核实 |

### 必须记录的纠正与不确定性

1. **原始文件与官方结果人数差异。** 已核实：本地 CSV 与官方 StackExchange/Survey 2025 Git LFS 对象的 SHA-256 完全一致（见 `source_data/upstream_comparison.json`）。因此原始文件等同性已确认；49,191 原始行与官网 49,009 分析人数的差异原因仍未确认。下列原计划要求保留为来源处理原则： 本地来自 writeup 指向的 Kaggle 下载；先记录 URL、下载时间（若可追溯）、ZIP/CSV 校验和。核对官方当前发布与本地文件是否为不同 release 或有不同筛选。不能任意删除 182 行来匹配官方人数，也不能直接宣称本地文件等同于官方分析样本。若差异仍不明，明确命名为“本地 Kaggle release”，全篇使用本地分母并披露差异；需要换版本时先更新人数及计划，不混用结果。参考 [官方方法页](https://survey.stackoverflow.co/2025/methodology)。
2. **未使用者也有信任回答。** AISelect 为“不使用且无计划”的 5,454 人中，5,380 人回答 AIAcc；不能把非使用者的信任回答误删为结构性缺失。图 2–4 主线按研究问题限定当前使用者，全部实际回答保留作对照，不以“非使用者没有回答资格”为由删除。
3. **WorkExp 空白不全等于普通 non-response。** schema 和问卷第 6 页明确要求专业工作经验为 0 的人留空。保留 NA，不能把所有空白填 0，也不能把这些人当作随机丢失。主模型使用 YearsCode；WorkExp 作为敏感性变量。
4. **当前 CSV 的 YearsCode / WorkExp 可解析为数值。** writeup 所说“存为文本”应改成“读取后显式核对并转换”，不能机械套用其他年份的字符串编码。预检最大值均为 100：标记异常/极端值，先不随意 winsorize。
5. **AISelect 是五个类别。** 不将“计划使用”和“无计划”编码为频率的两个最低连续等级；当前使用者的 daily / weekly / monthly-or-infrequently 也作为 factor 处理。
6. **AISent 有 `Unsure` 第六类，AIThreat 有 `I'm not sure`。** 它们是明确回答，不是 NA；AISent 的 Unsure 也不是量表中点。
7. **缺失原因只能部分确认。** 跳题与主动未答可能同时存在；对无法从问卷核实的缺失写“原因未区分”，不把所有 NA 都标成 skip logic。
8. **不沿用薪资必须 capping 的假定。** 薪资不进入主分析；自报极值不必然是录入错误。未来若用薪资，需另行给出清洗/敏感性依据。
9. **批注检查结果。** 对指定 PDF 已提取文字、枚举 annotations，并逐页查看三页预览；只找到两个链接 annotation，没有读到教师文字评论。计划依据 PDF 正文，不将文件名中的 annotated 当成额外评分意见。

官方方法页还说明该调查主要通过 Stack Overflow 自有渠道招募，调查时间为 2025-05-29 至 2025-06-23。因此不能将样本比例直接外推到全球开发者，也不能自行构造调查权重。

## 4. 分析人群与变量约定

人数在正式锁定数据版本和校验后重算。当前数字用作预检参照，不在代码里为了匹配预期而硬裁样本。

| 人群 ID | 入选条件 | 用途 / 当前人数 |
|---|---|---|
| D0 | 全部合法 ResponseId | 数据概况，49,191 |
| D1 | AISelect 非缺失 | 图 1，33,720 |
| U | AISelect 是三种 Yes 类别之一 | 当前使用者，26,469 |
| D2 | U 且 AISent 和 AIAcc 均非缺失 | 图 2 主分析，26,102；排除 AISent=Unsure 的量表对照为 25,814 |
| D2_all | 全体 AISent 和 AIAcc 均非缺失 | 附录/对照，33,265；排除 AISent=Unsure 后 32,536 |
| D3 | U 且 AIAcc 非缺失 | 图 3A，26,126 |
| M1 | D3 且 YearsCode 为合法数值；MainBranch 非缺失 | 图 3B / 模型 1，当前候选 25,852 |
| D4 | U 且 AIAcc 和 AIThreat 均非缺失 | 图 4A 主分析，25,857；保留 Yes/No/不确定三类 |
| D4_all | 全体 AIAcc 和 AIThreat 均非缺失 | 附录/对照，32,722 |
| M2 | U、AIAcc、YearsCode、MainBranch 完整；AIThreat 仅 Yes/No | 图 4B / 模型 2，当前候选 20,028 |
| M2_allthreat | 与 M2 相同协变量条件，但保留 AIThreat 的 Yes/No/不确定三类 | 扩展 outcome 编码及选择对照，当前候选 25,590 |

变量处理：

- `coding_exp_group`：YearsCode 的 0–4、5–9、10–19、20+ 年；图 1 可以另显示“未答经验”，模型不把未知经验当真实等级。合法范围暂为 0–100 的整数；范围外设为分析缺失并记录。大于 60 的回答保留并标记，在敏感性分析中排除，避免未经证实的自动截尾。
- `use_frequency`：只在 U 中生成，levels 为 monthly/infrequently、weekly、daily；monthly/infrequently 为参考组。
- `trust_level`：Highly distrust、Somewhat distrust、Neither trust nor distrust、Somewhat trust、Highly trust。展示按此排序；进入模型 2 时是 treatment-coded factor，参考组为 Neither trust nor distrust，不使用有序 factor 的默认多项式 contrasts。
- `trust_binary`：Somewhat trust / Highly trust 为 1，另外三个明确回答为 0。结果必须写“信任 vs 中立或不信任”，不能把 0 标签写成“不信任”。
- `distrust_binary`：只将 Somewhat distrust / Highly distrust 标为 1，中立和两级信任标为 0，AIAcc 缺失仍为 NA。用于明确不信任的描述，不能用 `1 - trust_binary` 代替。
- `favorable_binary`：Favorable / Very favorable 标为 1；Unsure 仍为一个明确的原回答类别，主图保留；不把它当量表中点。该二分指标仅用于预定的正面态度组合比例。
- `threat_binary`：AIThreat=Yes 为 1，No 为 0；I'm not sure 仅从此二分类模型排除，在图 4A 保留并单独报告排除人数。
- `MainBranch`：六类；固定以 professional developer 为参考组，不把身份类别编码为数值分数。
- `Age`：仅敏感性分析；保留原年龄组，Prefer not to say 单列或在对应模型中排除并说明。
- `Country` 缺失约 27.96%；不列为必需协变量，以免扩大主分析删失。`DevType`、EdLevel 作为拓展，不纳入默认主模型。

`NA` / 空白用 CSV parser 处理；显式类型、UTF-8 和 CSV 引号规则；不按物理行数数受访者。AIFrustration 如启用，按分号拆分为 respondent-option 对并去重，比例分母是有效回答的不同受访者，不是拆分后的总行数。

## 5. 四张主图与同一受访者的回答组合

所有图记录人群 ID、有效 n、缺失/排除数和百分比分母，采用一致的可辨色板及类别顺序。标题先写成中性研究问题，待分析结束后才可改成数据支持的陈述，不预先写“使用越多越信任”或“不信任也离不开 AI”。

| 图 | 研究问题和设计 | 数据 / 分母 | 对应产物 |
|---|---|---|---|
| **1. Who uses AI?** | 按经验分组的 100% stacked bars，保留 AISelect 五类；附整体分布。只作为采用行为背景，不用一个年份声称增长 | D1=33,720；每个经验组实际回答 AISelect 的人数为分母；未知经验单列，另报 D0 的 AISelect 缺失 | `figures/fig01_ai_use.png`、`tables/fig01_data.csv` |
| **2. How do favorable attitudes and accuracy trust overlap?** | 好感六类 × 信任五类的热图，行内百分比与 n；标出正面态度者中明确不信任的比例。同一 paired sample 可并列列出正面好感与正向信任比例；Unsure 行保留 | D2=26,102 当前使用者；paired sample 上描述两题；D2_all 放附录作对照 | `figures/fig02_sentiment_trust.png`、`tables/fig02_data.csv`、组合比例表 |
| **3. How does trust vary with use frequency?** | A：当前使用者三种频率的五级信任分布，标出每日使用者中明确不信任的比例；B：模型 1 的调整后信任概率及 95% CI，报告 daily 相对 monthly 的百分点差异，weekly 为次要比较 | A 用 D3=26,126；B 用 M1=25,852。两 panel 人数不同，说明协变量缺失；完整 OR 表放表格/附录 | `figures/fig03_use_trust.png`、`tables/fig03_data.csv`、调整后预测/对比表 |
| **4. How does accuracy trust relate to perceived job threat?** | A：五级信任对应 Yes/No/不确定的行内百分比热图，展示“信任且有威胁感”等实际组合；B：模型 2 中各信任等级的调整后 Yes 概率及 95% CI，并与中立参考组作百分点比较 | A 用 D4=25,857 当前使用者；B 用 M2=20,028 当前使用且回答明确 Yes/No 者。B 的概率明确条件于威胁回答确定者，不能标成所有使用者的威胁比例；D4_all 为附录对照 | `figures/fig04_trust_threat.png`、`tables/fig04_data.csv`、调整后预测/对比表 |

### 预定的同人回答组合

`tables/joint_response_patterns.csv` 固定输出以下三项。先用 ResponseId 确认同一人回答，再形成计数、条件比例和 95% Wilson 区间。区间只描述当前回答样本下的模型/二项计数不确定性，不表示自选样本具有总体代表性。

| pattern_id | 分子 | 分母 | 用途 |
|---|---|---|---|
| daily_distrust | D3 中每日使用且明确不信任准确性的人数 | D3 中每日使用且回答 AIAcc 的人数 | 图 3：直接检验频繁使用与不信任是否并存 |
| favorable_distrust | D2 中态度正面且明确不信任准确性的人数 | D2 中 AISent 为 Favorable/Very favorable 的人数 | 图 2：同一个人的好感与准确性信任是否不同 |
| trusting_threat_yes | D4 中两级信任且 AIThreat=Yes 的人数 | D4 中两级信任且回答 AIThreat 三类之一的人数，包含不确定者 | 图 4：信任与职业威胁感如何组合 |

这些条件比例的分母不同，不能相加，也不直接用数值高低比较哪种模式更常见。同步保存各项的联合计数及在所属 D2/D3/D4 有效人群中的联合比例；不能将其称为全部 U 的无条件比例。分母为零时标为不可估计，不填 0%。

两道题的正向比例定义不同，差值只能描述题项所呈现的差异，不能当成同一心理量尺上的分差。主交付不计算 1–5 分相减；若另行报告 paired proportion difference，必须按 ResponseId 保持配对。

不能从“总体使用比例高”和“总体不信任比例高”推断很多人同时如此；也不能将观察到的组合直接命名为人格、心理机制或客观判断能力。图 4 无明确关联时，报告区间允许的关联范围，不据此宣布两个概念独立。

## 6. 课堂方法与模型验收

### 方法一：二项 logistic regression

使用 `stats::glm(..., family = binomial())`。两种 outcome 都是问卷回答的编码，不是开发者实际能力或真实失业事件。

模型 1，在 M1 内估计：

```r
trust_binary ~ use_frequency + coding_exp_group + MainBranch
```

模型 2，在 M2 内估计：

```r
threat_binary ~ trust_level + use_frequency + coding_exp_group + MainBranch
```

- 系数通过 `broom` 导出，OR 用 `exp(beta)`；95% Wald CI 用 `exp(beta ± 1.96 * SE)`，确保所用区间方法写入表注。OR 为完整补充结果，不直接解释成概率倍数或百分点变化。
- **主图以调整后预测概率和百分点差异呈现：** 对模型 1 的每个使用频率类别，保持同一个 M1 人群的其他协变量分布，逐人预测后取等权平均。模型 2 对每个信任等级在固定的 M2 分布上做相同计算。不同类别使用相同标准化人群，不拿各自不同协变量构成的子组预测平均值冒充调整后比较。
- 主比较预定为模型 1 的 daily vs monthly/infrequently；weekly 为次要比较。模型 2 预定比较四个非中立信任等级与中立参考组，全部报告，不能仅选最显著的对比。结果先陈列，实际方向和大小由数据决定。
- 概率及对比的不确定性使用模型系数协方差的 delta method：平均概率的梯度按个体预测梯度平均；概率区间在 logit 尺度构建再转换，保持在 [0,1]；百分点差异的方差使用两组梯度之差和同一协方差矩阵，不把两组当独立样本。明确为条件于指定模型及经验协变量分布的 95% CI，不解释为因果效应。
- 同步输出 M1/M2 内的原始比例和样本分布，避免把换样本或换 estimand 引起的差异写成“调整解释了某机制”。图 4B 的 Yes 概率始终限定在 Yes/No 确定回答者；其 estimand 与图 4A 包含不确定者的 Yes 比例不同，不能直接相减。
- 检查频率/信任等级与经验、身份组合的样本支持；稀疏格和外推风险写明，不为得到有趣结果增加复杂交互。
- 信任五级都用于描述图；二分只服务于模型 1，解释中说明信息压缩。
- 保留 factor 参考组，不把 AISelect 或 trust_level 当线性连续分数。
- 检查非收敛、极大 SE、完全/近完全分离、空的 factor levels；若触发，暂停该模型结果解释，先检查编码和稀疏列联表。不能静默删除警告或直接报告无限 OR。
- 主模型在全体该分析人群上拟合以描述条件关联；不要把所有 OR 称作因果效应。
- 报告效果大小、区间和样本数；不靠大样本下的 p 值星号支撑故事。

核心敏感性分析：职业开发者子集（此时 MainBranch 变成常数，拟合公式移除该项）；排除 YearsCode>60。扩展分析（时间允许时）：模型加 Age；在单独的 **M2_allthreat** 人群中，将结局分别定义为“明确 Yes vs 其他已答”以及“明确 No vs 其他已答”，给出各自正确标签和人数。它们不能在已经排除 uncertain 的 M2 内实施。这两种是不同 estimand，不能把 uncertain 默认改成 No。WorkExp 可替换经验变量作补充，但必须再次说明零年留空和人群变化。

### 方法二：固定的 5-fold cross validation（辅助评价）

只为模型 1 增加小规模预测检验，不将 CV 设为故事高潮。它衡量这些变量对未参与该折拟合者的信任回答有多少样本内来源下的预测能力；不能证明机制、消除混杂或修正自选调查的代表性。

- 以 ResponseId 为单位，按二分类 outcome 分层，固定种子 `20261118`，每人恰好在一个 test fold。
- 使用预先约定的公式；不按 CV 结果不断挑变量。若未来引入依赖数据的 imputation / pooling，只能在训练 fold 拟合后应用于 test fold。
- 输出每个 fold 的 AUC、Brier score；与仅用训练集 outcome prevalence 的常数预测 baseline 比较。OOF 预测表每人一行；不要把训练集指标标成泛化结果。
- 报告五折结果及 OOF 汇总；不把五折当五个独立调查样本，也不将折间范围直接称为总体 95% CI。
- CV 表进正文或附录即可，不占四张主图名额。模型区分度低仍是有效发现，不为追求高 AUC 改变研究问题。

课程依据：[logistic regression](planning/sources/outer-planets/13-regression-and-classification/06_motivate_log.md)、[cross validation](planning/sources/outer-planets/13-regression-and-classification/14_cross_validation.md)。

### 观察、条件关联和机制解释的写作规则

每个结果段按以下顺序写，使用实际估计值，不先填预期方向：

1. **观察：** 明确人群、同人回答组合、分子/分母和比例；完整类别分布先于二分摘要。
2. **条件关联：** 明确模型、调整变量、目标概率、百分点差异和区间；不把“调整后仍有关联”改写为已排除所有混杂。
3. **可能机制与替代解释：** 至少指出一种同样能产生该模式的替代过程，并交代横断面数据无法区分的时间顺序。

| 实际可能出现的结果 | 可以提出的解释假说 | 同时保留的替代解释 / 不能推断的结论 |
|---|---|---|
| 高频使用者更信任 | 熟悉工具可能与信任建立有关 | 原本更信任者更愿意使用；任务和工具不同也可能共同关联两者，不能判断使用导致信任 |
| 高频使用者更不信任 | 频繁接触可能伴随更多错误体验 | 需要核验的任务更多、使用者选择、反向关联等也可能产生该模式，不能直接宣布“使用使人清醒” |
| 好感正面但准确性不信任 | 实用价值和可靠性可能是不同评价方面 | 问卷题目没有直接测量全部使用动机，不能认定这些人已经客观校准或形成稳定心理类型 |
| 信任较高且威胁感较强 | 对工具能力的评价可能与职业替代担忧一致 | 职业环境、技术态度、任务性质等也可能共同作用；不代表工具真实具备替代能力 |
| 不信任较高且威胁感较强 | 对职业后果的担忧可能不依赖准确性认可 | 不能从这种共现推断情绪、身份焦虑或担忧的原因 |
| 关联弱或区间较宽 | 当前数据/模型支持的关联程度有限或不精确 | 不显著不证明独立；报告估计和区间，讨论缺失、信息压缩及模型限制 |

预先限定关键比较，完整报告全部预定结果；后加的职业、年龄、国家分析或交互必须标为探索性。经验为主要预定分层变量；不遍历所有亚组后挑选最漂亮的结果。若需要增加使用频率 × 经验交互，应在看交互结果前写入配置和修订记录，并报告完整对比，不作为核心交付。

AIFrustration 可作为附加的问卷内容对照，不能因其与不信任同时出现，就把它当成已经验证的中介机制或客观工具错误率。

## 7. 文件结构与依赖关系（下面是计划结构）

```text
final project/
  PROJECT_PLAN.md                 # 本计划，已创建
  REQUIREMENTS_AND_RUBRIC.md       # 课程要求核对，已创建
  annotated-DATASET_WRITEUP.pdf    # 已有，保留
  archive.zip                     # 已有原始压缩包，保留
  archive/                        # 已有原始 CSV/schema/问卷，保留
  planning/                       # 本次来源快照、预检脚本及记录
  README.md                       # 已创建：项目与复现说明
  Dockerfile                      # 已创建
  Makefile                        # 已创建
  .gitignore / .dockerignore      # 已创建
  renv.lock                       # 已创建：R 依赖版本
  config/analysis.R               # 已创建：字段映射、参考组、种子
  source_data/README.md           # 已创建：来源、版本、数据获取方式
  source_data/manifest.json       # 已创建：文件哈希和锁定状态
  scripts/verify_data.R           # 已创建：数据可用性、哈希、schema 检查
  scripts/clean_data.R            # 已创建：清洗数据和字典
  scripts/make_cohorts.R          # 已创建：各图/模型人群和流失统计
  scripts/summarize.R             # 已创建：图表汇总数据
  scripts/fit_models.R            # 已创建：模型、诊断、标准化预测和对比
  scripts/cross_validate.R        # 已创建：模型 1 的 OOF 预测与指标
  scripts/fig01.R ... fig04.R     # 已创建：每个脚本生成一张主图
  scripts/check_artifacts.R       # 已创建：数字、比例、人群一致性
  report.Rmd                     # 已创建：不重复运行整条分析链
  derived_data/ models/ tables/ figures/ logs/  # 已生成
  report.pdf / report.html        # 已生成
```

依赖图：

```mermaid
flowchart TD
  A[archive 中的 CSV 与 schema] --> B[数据校验和清洗]
  C[config/analysis.R] --> B
  B --> D[人群定义与人数流失记录]
  D --> E[各图及同人回答组合汇总表]
  D --> F[logistic 模型、诊断与调整后概率]
  D --> G[模型 1 交叉验证]
  E --> H[四张图]
  F --> H
  H --> R[report.pdf / report.html]
  E --> R
  F --> R
  G --> R
  I[report.Rmd 和参考文献] --> R
```

### Makefile 设计约定

- 提供 `all`（默认报告）、`data-check`、`figures`、`models`、`check`、`report.pdf`、`report.html`、`clean` 等入口；只有真实聚合入口和 clean 为 phony。
- `archive.zip` 作为已跟踪的压缩源文件；三个解压目标依赖 ZIP，解压前验证整体和逐项哈希；现有 archive/ 文件一致则复用，不一致时明确报错，不静默覆盖。原始文件、schema、相关脚本及 `config/analysis.R` 都列为对应规则的 prerequisites。`report.pdf` 依赖四张图及正文引用的真实表格、模型汇总、CV 表和 report.Rmd。
- 生成文件不能只藏在 phony 任务中；同一脚本的多个输出采用容器内 GNU Make grouped targets（实施时确认 GNU Make>=4.3），以免 `make -j` 重复执行同一写入。依赖列表显式列出，不用“仅 wildcard 当前已存在文件”漏掉首次构建依赖。
- 不在 `report.Rmd` 再清洗/拟合一遍；它只读取生成的表、图和摘要。
- `clean` 删除 derived_data、models、tables、figures、生成日志和报告；保留 archive、source_data 来源说明、代码、planning 资料和本计划。

### Docker 与数据获取

- 默认建议使用有固定版本及 digest 的 R/R Markdown 基础镜像；实施时确认 `linux/arm64` / `linux/amd64` 的实际可用性。Rubric 提及的 `amoselb/rstudio-m1` 是课程示例，未发现必须采用该 image 的规定。
- Dockerfile 中装好 R 包、GNU Make、Pandoc 和生成 PDF 所需 LaTeX；版本进入 lockfile。不要在报告 render 时联网自动安装。
- 使用固定容器工作目录 `/project`，路径在 shell 中正确引用。推荐评阅命令形状为：

```bash
cd '/Users/ariasyt/Documents/phd/26fall/BIOS611/final project'
docker build . -t bios611-ai-survey
docker run --rm -v "$PWD":/project -w /project bios611-ai-survey make report.pdf
```

这些命令已在固定镜像及新克隆目录运行验证；AMD64 镜像在本机 ARM Docker 上使用仿真。

- **推荐数据交付方式：将现有 archive.zip（17,790,333 bytes，约 17.0 MiB）作为压缩源文件一次性纳入 Git**，同时提交来源说明、ZIP 及其三个 entries 的校验和。解压后的约 134.4 MiB CSV、其他解压输入和派生产物由 `.gitignore` 排除；不重复提交 ZIP 与完整 CSV。报告中归属 Stack Overflow，并说明 Kaggle release 来源。
- 新克隆的默认入口是 Git 内的 `archive.zip`，Makefile 校验并解压得到 archive/，因此不依赖 Kaggle 登录或不稳定下载链接。README 仍提供上游来源以满足 rubric。若仓库文件政策不允许约 17 MiB ZIP，才切换为明确固定版本的外部下载方案并重新做新克隆验收。本次不执行任何远端发布。
- Docker 的 `.dockerignore` 排除 raw data/大体积生成物；运行时挂载已获取的数据，构建 image 不依赖本地 archive 恰好存在。

## 8. Review Focus

这五类失败必须在所属任务中检验：

1. 数据版本/人数与官方页面不同：记录来源和哈希，所有结果使用同一锁定版本。
2. NA、未使用、中立和不确定回答混淆：逐项编码并校验人数，不能静默合并。
3. 多个人群/estimand 混用：图 2–4 主线为 U；同人组合、三类威胁与 Yes/No 模型分别标记分母，模型样本流失能对回原始 ResponseId。
4. 重建或并行构建漏依赖：干净构建、增量构建、删除单个输出后重建都正确。
5. CV 泄漏或未见 factor level：train/test ID 不重叠，预处理限于训练数据；测试 fold 的合法类别可被处理，不能静默生成 NA 预测。

## 9. 分阶段任务、接口与验收

下列工时为工作量估计，不是课程规定，也不是对自动执行时间的保证；总量约 28–37 小时。

### Task 1：锁定数据与可获得性（约 3–4 小时；最高优先级）

**文件：** `source_data/README.md`、`source_data/manifest.json`、`scripts/verify_data.R`、README 数据部分、Git 忽略规则。

**接口：** 输入 archive 原文件和 schema；输出 `logs/data_validation.json`（来源、SHA-256、rows、columns、unique IDs、required columns、版本状态）。后续任务必须以这里锁定的版本为准。

- [x] 核对本地 49,191 与官方 49,009 的 release/筛选差异；记录可核实事实和剩余不确定性。
- [x] 选择并记录新克隆获取相同数据的可执行步骤；若换 release，同步更新本计划中的预检人数。
- [x] 加入校验：重复或缺失 ID、缺必需字段、哈希不同均明确失败并提示原因；用临时小型 fixture 或临时输入副本验证这些失败路径，保持 archive 只读。
- [x] 运行数据校验，人工确认输出与当前源文件一致；建立有意义的初始提交（不加入大 CSV）。

**完成标准：** 数据来源、版本、分发/获取方式和样本分母可以解释；新目录不依赖本机隐含文件。

### Task 2：清洗与定义分析人群（约 4–5 小时）

**文件：** `config/analysis.R`、`scripts/clean_data.R`、`scripts/make_cohorts.R`。

**接口：** 输入锁定 CSV/schema/config；输出 `derived_data/survey_clean.rds`（一人一行）、`derived_data/cohorts.rds`（各 cohort 的 ID/变量）、`tables/cohort_flow.csv`、`tables/variable_dictionary.csv`、`tables/selection_comparison.csv`。

- [x] 先写针对真实风险的少量断言/fixture：NA 不变成 No；Unsure 保留；中立不被标作 distrust；WorkExp 空白不填 0；非使用者的 AIAcc 不被误删。
- [x] 实施第 4 节映射和 factor 参考组；记录任何未知新标签，未知标签不得被静默改成 NA。
- [x] 生成每个人群入选/排除人数及主变量分布，核对与源数据预检差异；图 2–4 主线 cohort 必须是 U 的子集，D2_all/D4_all 独立标记为对照。
- [x] 比较 D2/D3/D4 与其来源 U 的经验、身份和使用频率分布；比较 M1/M2 入选及排除者的对应分布，输出 `tables/selection_comparison.csv`（source_cohort、included/excluded、variable、level、n、pct）。该表用于识别可见的样本选择变化，不能证明缺失可忽略。
- [x] 运行检查；字典解释每个清洗变量和原始列关系；提交这一个完整阶段。

**完成标准：** 所有人群人数能追溯到原始 ID；四张图不共用一个错误的“全表删缺失样本”。

### Task 3：描述表及图 1、图 2（约 4–5 小时）

**文件：** `scripts/summarize.R`、`scripts/fig01.R`、`scripts/fig02.R`。

**接口：** 输入 clean/cohorts；输出各图 `tables/figNN_data.csv`（至少 cohort、group、response、n、denominator、pct）、`tables/joint_response_patterns.csv`（pattern_id、cohort、numerator、denominator、estimate、lower、upper、ci_method、joint_n、joint_denominator、joint_pct）和前两张 PNG。预定组合定义见第 5 节，三项均须输出。

- [x] 校验互斥且穷尽的类别分组百分比和为 100%（允许舍入误差）；热图按行归一化，计数与 cohort 对得上。三项条件组合比例不相加；检查分子 ID 是分母 ID 的子集、分母正确，零分母标不可估计。
- [x] 用小型配对 fixture 检查：保持两个题目的边际分布不变、改变 ID 配对时，同人组合计数能够变化，避免仅凭边际比例计算重叠。
- [x] 生成图 1 与图 2；图 2 使用 U 内 paired sample，显示 AISent 的 Unsure 行，展示 favorable_distrust 的实际分子/分母和区间；D2_all 保留作附录对照。
- [x] 查看实际图形；修正拥挤标签、颜色、图例和图注，不依据结果方向重定义样本。
- [x] 将两张图及来源分母说明接入报告草稿；提交阶段代码。

**完成标准：** 两图能被没有看过原始数据的人读懂，表内数字可重算。

### Task 4：模型、调整后预测、CV 与图 3、图 4（约 8–11 小时）

**文件：** `scripts/fit_models.R`、`scripts/cross_validate.R`、`scripts/fig03.R`、`scripts/fig04.R`。

**接口：** 输入 cohorts/config；输出 `models/trust_glm.rds`、`models/threat_glm.rds`、`tables/model_coefficients.csv`（model、term、reference、OR、CI、n）、`tables/model_diagnostics.csv`、`tables/model_sample_descriptives.csv`、`tables/adjusted_probabilities.csv`（model、cohort、outcome、conditioning、exposure、level、estimate、lower、upper、n、interval_method）、`tables/adjusted_contrasts.csv`（同一标准化 cohort、比较类别、reference、百分点差异及 CI）、`tables/cv_metrics.csv`、`derived_data/oof_predictions.csv`、后两张图及敏感性摘要表。

- [x] 校验模型 outcome 和因子参考组；检查 outcome 两类都存在、模型收敛、估计有限且预测在 [0,1]。
- [x] 拟合两个预定模型，保存模型对象与诊断；遇分离/稀疏警告先检查编码和交叉表；输出两个人群内原始分布和协变量组合支持人数。
- [x] 在固定的 M1/M2 标准化分布上生成平均预测概率及预定百分点对比，按第 6 节 delta method 构建区间；检查概率和区间在 [0,1]、估计/SE 有限，参考类别自比较差为 0，直接逐行预测平均值与输出一致。M2 输出显式标记条件于 Yes/No 确定回答者。
- [x] 完成五折 CV：每个 ID 恰好一次 OOF、每折训练和测试 ID 无交集；测试 factor levels 预先可识别，合法输入不产生 NA 预测。baseline 只用对应训练折 prevalence。
- [x] 生成图 3/4：A 展示完整类别分布及预定同人组合，B 展示调整后概率与区间，图注给出预定百分点差异。说明 A/B 样本数与 estimand；OR 放补充表，CV 放辅助表；D4_all 保留作附录对照。
- [x] 完成职业开发者子集（MainBranch 变成常数，公式移除该项）及排除 YearsCode>60 两项核心敏感性分析。Age、WorkExp、M2_allthreat outcome 编码为扩展；报告实际做了哪些、各自人群与结论变化，不只保留支持主叙事的结果。
- [x] 运行分析检查并提交模型阶段代码；不把预测指标较弱当成需要不断换算法的理由。

**完成标准：** 每项模型结论有相应数据、人群、编码、诊断和图/表支撑；CV 没有数据泄漏。

### Task 5：报告与可重现工程交付（约 6–8 小时；从 Task 1 就持续维护）

**文件：** `README.md`、`Dockerfile`、`Makefile`、`renv.lock`、`.dockerignore`、`report.Rmd`、`scripts/check_artifacts.R`。

**接口：** 前面任务的真实文件作为依赖；输出 `report.pdf`、`report.html` 和 `logs/build_validation.md`。Makefile 的目标和依赖遵循第 7 节。

- [x] README 写清项目、data acquisition、build/run、report、developer workflow 和每个目录的职责。
- [x] 构建依赖完整的容器；第一次端到端构建尽量在 Task 2 就启动，避免最后发现 PDF 工具链缺失。
- [x] 完成正文和图注，约 6–8 页可作为排版目标（非课程硬要求）；引用原始数据及方法来源。逐段区分观察、条件关联与机制假说，核对正文组合比例、百分点差异和区间与对应表格一致；不使用未经验证的心理标签。
- [x] 在指定目录内创建全新验收子目录 `_repro_check/`（忽略其自身），从项目 Git 克隆，按 README 获取数据并在容器内 `make clean` → `make check` → `make report.pdf`。
- [x] 第二次 make 不重复构建；修改 config 会触发相关下游，修改单个 figure 脚本只重建相关图与报告；删除一个生成输出后可以恢复；`make -j2 report.pdf` 无重复写入。记录命令和 exit code。
- [x] 视觉检查最终 PDF 的全部页面，核对四张主图、图注、数字、引用和结尾；`make clean` 不删除原始资料。
- [ ] 按老师实际提交入口交付远端 Git URL/报告并完成展示；本地提交历史和 `.gitignore` 已核验，远端发布待用户后续安排。

**完成标准：** 满足 [rubric 对照清单](REQUIREMENTS_AND_RUBRIC.md)；新克隆可复现；报告结论与实际分析一致。

## 10. 报告正文结构与叙事衔接

1. **Introduction / central question：** 提出使用、准确性信任与职业后果判断如何组合，说明这三类回答分别测量什么；不预设高采用必然意味着高信任。
2. **Data and target population：** 来源/version、招募、观测单位、版本人数差异、缺失处理；明确图 1 的全体回答者及图 2–4 的当前使用者主线，附样本流失与 selection comparison。
3. **Adoption as context（图 1）：** 描述采用及频率的分布和预定经验分层。衔接句意为“使用行为之外，使用者如何评价输出？”
4. **Attitudes and accuracy judgments（图 2）：** 展示同一使用者的 paired responses 和 favorable_distrust 组合；说明两题不同量尺及 Unsure 保留。衔接为“这些评价与使用强度有什么关系？”
5. **Frequency and trust（图 3）：** 完整信任分布、daily_distrust 组合、模型 1 调整后概率/百分点差异和区间；CV 仅为辅助表。并列提出熟悉度、反向选择、任务差异等可能解释，避免认定方向。
6. **Accuracy trust and perceived career consequences（图 4）：** 三类威胁回答、trusting_threat_yes 组合与模型 2；明确 Yes/No 条件人群。说明技术可靠性判断与职业后果判断可能有多种组合，不声称统计独立或实际替代风险。
7. **Discussion：** 根据实际结果回答中心问题，完整报告支持或不支持预期的结果；讨论自选样本、反向关联/混杂、跨题样本选择、二分信任和不确定回答排除。未来纵向研究可帮助核对先后顺序，任务/工具级数据可帮助检验候选解释。
8. **Reproducibility / references：** 一条报告构建命令、软件与数据版本、来源归属；附完整 OR、全体答卷对照、敏感性结果及 CV。

每个结果段按“观察 → 条件关联（若适用）→ 可能机制及替代解释”组织；这是写作层次，不是因果链。用实际样本数和估计值填写，不能把讨论中的示例数字写成结果。

叙事收束的预留表述为：**“在这些受访者中，AI 的采用、准确性信任和职业后果判断呈现了〔实际观察到的组合〕；在指定人群和模型下，〔主要条件关联及其区间〕。这些模式与〔候选解释〕一致，但当前调查不能区分〔替代解释〕。”**

无明确关联时，报告效应估计、区间和精度限制，不写成“两个维度已证明独立”；区间很窄且接近零与区间很宽是不同的证据状态。

## 11. 建议日程与优先级

原建议日程如下。分析与本地复现已提前完成；课程最终截止仍为 12 月 3 日，个人展示及提交方式按课程安排确认。

| 日期 | 重点 | 里程碑 |
|---|---|---|
| 11/19–11/20 | Task 1；开始工程环境 | 数据版本/入口明确，Git/README/Docker 初版 |
| 11/21–11/22 | Task 2；第一次容器端到端尝试 | 人群和变量字典，初步报告可 render |
| 11/23–11/24 | Task 3；利用课程 Q&A 核对未明要求 | 图 1/2 及样本流失记录 |
| 11/25–11/27 | Task 4；假期留缓冲 | 图 3/4、模型、CV、主要敏感性结果 |
| 11/28–11/29 | Task 5；形成报告全文 | 若分到 11/30 展示，此时已有可展示版本 |
| 11/30–12/01 | 全新克隆复现、修订图文 | 验收日志、完整 PDF、必要的展示材料 |
| 12/02 | 冻结提交版；按安排展示 | 代码、README、报告相互一致 |
| 12/03 | 按课程指定方式提交 | 提交确认留存；具体截止时刻待公告 |

时间紧时顺序：**数据版本与可复现链 → 四张主图 → 一个可靠 logistic 模型 → 第二模型与 CV → 额外图/交互功能**。不要把 CV 或附加图置于可构建报告之前；如删减，明确更新正文中声称完成的方法。

## 12. 最终逐项自检

- [x] Git 仓库可克隆，提交有阶段意义，`.gitignore` 正确。
- [x] README 五部分齐全：项目、Docker、报告、开发、数据。
- [x] Docker 包含实际所需依赖，Makefile 能构建中间产物和报告。
- [x] phony clean、真实依赖、增量构建和干净重建通过。
- [x] 数据介绍深入且版本差异、缺失机制和有效分母透明。
- [x] 四张主图形成行为背景、评价组合、使用强度与信任、职业后果判断的故事；图 2–4 主线为当前使用者，全体答卷对照单独标记。
- [x] 三项同人回答组合从配对 ID 计算，条件比例与联合比例分母清楚；不由总体边际比例推断重叠。
- [x] 主模型图报告调整后概率、百分点差异及区间；OR、CV 为完整辅助结果，未混淆概率与 odds。
- [x] 观察、条件关联和机制假说分层写作；预定分析完整报告，探索性分析另行标记。
- [x] 清楚使用 1–2 项课堂方法，说明编码、诊断及适用范围。
- [x] 结尾有结论、局限和后续方向；无因果或总体外推越界。
- [x] 在新克隆/容器中得到最终报告并逐页查看。

以上复选框按实际执行状态更新。分析、报告和本地复现已完成；课程远端提交和展示尚未执行。TeX 包来自滚动的 TeX Live 2026 仓库，基础镜像和 R 包版本已锁定，未来 PDF 字节不保证完全一致；具体记录见 EXECUTION_LOG.md。

## 13. 实际执行摘要

- 产物：`report.pdf`（8 页）、`report.html`（内嵌四图）、`RESULTS_SUMMARY_ZH.md`、四张 300 dpi PNG、完整 CSV 表和模型对象。
- 两个主模型与十个预定敏感性模型均收敛；WorkExp 替代模型从实际需要的变量选人，样本分别为 24,292 / 18,909。
- 独立复核重新计算了全部主要人群、配对计数、标准化概率梯度和 OOF 预测；相关问题均已修正，无遗留复核项。
- 新克隆完成压缩包解压、7 组测试、并行 PDF/HTML、缺失同阶段表格与运行记录恢复、单图恢复、配置及单图脚本变化后的增量重建，共 20 项命令检查通过。
- 原始 PDF/ZIP/CSV/schema 未改动；本地 Git 分支 `analysis/ai-trust` 保存阶段提交。
