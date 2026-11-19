"""Apply the user-approved narrative revision to the planning documents only."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
p = ROOT / 'PROJECT_PLAN.md'
s = p.read_text()

def replace(old, new):
    global s
    if old not in s:
        raise ValueError('Missing expected planning passage: ' + old[:100])
    s = s.replace(old, new, 1)

replace('**Goal:** 基于本地 2025 Stack Overflow Developer Survey，完成一个能从新克隆在 Docker 内用 Makefile 重建报告的项目；用四张主图回答 AI 使用、准确性信任和职业威胁感的关联问题。',
'''**Goal:** 基于本地 2025 Stack Overflow Developer Survey，研究开发者的 AI 使用行为、准确性信任和职业后果判断如何组合；用四张主图及预定模型呈现可核验的观察与条件关联，完成能从新克隆在 Docker 内用 Makefile 重建的报告。''')
replace('计划日期：2026-11-18（America/New_York）。', '计划日期：2026-11-18（America/New_York）；已根据用户确认的 story flow 更新。')
replace('## 1. 研究定位与路线选择\n', '## 1. 研究主线与路线选择\n')
replace('对象是本数据文件中的调查受访者。核心问题来自 writeup：谁使用 AI；好感与信任是否不同；使用频率和信任怎样关联；不信任与职业威胁感是否关联。预期方向作为待检验的问题，不预先写成发现。',
'''中心问题：**开发者如何在使用 AI、信任其输出和判断职业后果之间作出不同选择？**

叙事按“行为背景、评价组合、使用强度与评价的关联、职业后果判断”逐步深入。这是报告的阅读顺序，不能画成已经证实的因果链。最有潜力的观察是使用与保留判断在同一受访者身上怎样并存，但不能预先认定这种模式普遍、强烈或具有某一种机制。

| 故事阶段 | 提出的问题 | 需要的证据 | 下一步如何衔接 |
|---|---|---|---|
| 图 1：建立背景 | 谁使用 AI，使用频率如何？ | 回答 AISelect 者的五类分布及经验分层 | 在采用行为之外，继续问使用者怎样评价 AI |
| 图 2：引出张力 | 好感和准确性信任在同一个人身上如何组合？ | 当前使用者的配对回答交叉表；正面态度且明确不信任的比例 | 评价的差异是否也与使用强度有关？ |
| 图 3：检验行为与评价的关系 | 高频使用与更高或更低信任怎样关联？ | 三种频率的完整信任分布、同人组合计数、调整后概率和百分点差异 | 对技术表现的评价怎样关联到对职业后果的判断？ |
| 图 4：扩展到职业判断 | 准确性信任与感知职业威胁如何组合？ | 信任五级 × 威胁三类的交叉表及预定二分类模型 | 讨论不同回答组合、可能机制及不能区分的解释 |

**叙事人群：** 图 1 描述所有回答使用问题的人；图 2–4 的主分析都围绕当前 AI 使用者 U。非使用者和全体信任答卷作为对照/附录。每张图仍按所需题目单独处理缺失，不为追求相同 n 而强制所有分析共用一个 complete-case 样本。限制 U 定义的是目标人群，不能据此推断非使用者的关联，也不声称消除了选择偏差。

最终结论按实际结果组织：使用、信任和威胁感可能呈现不同组合；本研究描述组合并检验条件关联。以下方向均是待检验问题，不能提前写成发现。''')
replace('本计划按推荐路线展开，作为可供审阅的方案；不自动进入正式分析实施。', '用户已确认 R 路线及上述叙事思路。本次更新计划，不自动进入正式分析实施。')
replace('- 不对全部 172 列做全局 complete-case 删除；每张图/模型有自己的入选条件和人数记录。',
'''- 不对全部 172 列做全局 complete-case 删除；每张图/模型有自己的入选条件和人数记录。
- 图 2–4 的主要目标人群统一为当前 AI 使用者；全体答卷/非使用者对照不得与主线分母混用。
- 同一受访者的回答组合必须通过 ResponseId 配对计算，不能由两个总体比例推断其重叠。
- 区分直接观察、模型条件关联和机制假说；不把统计调整、交叉验证或不显著结果当作机制/因果/独立性的证明。''')
replace('| AISent / AIAcc | 非缺失分别为 33,467 / 33,297；两题都回答 33,265 |',
'''| AISent / AIAcc | 非缺失分别为 33,467 / 33,297；全体配对回答 33,265，供对照；当前使用者配对回答 26,102，供图 2 主分析 |''')
replace('| AIAcc / AIThreat | 两题都回答 32,722；AIThreat 本身非缺失 36,078 |',
'''| AIAcc / AIThreat | 全体配对回答 32,722，供对照；当前使用者配对回答 25,857，供图 4A；AIThreat 本身非缺失 36,078 |''')
replace('描述分析可以展示全部实际回答，模型 1 则按研究问题明确限定当前使用者。', '图 2–4 主线按研究问题限定当前使用者，全部实际回答保留作对照，不以“非使用者没有回答资格”为由删除。')
replace('| D2 | AISent 和 AIAcc 均非缺失 | 图 2，33,265；其中排除 AISent=Unsure 后 32,536，作为量表敏感性对照 |',
'''| D2 | U 且 AISent 和 AIAcc 均非缺失 | 图 2 主分析，26,102；排除 AISent=Unsure 的量表对照为 25,814 |
| D2_all | 全体 AISent 和 AIAcc 均非缺失 | 附录/对照，33,265；排除 AISent=Unsure 后 32,536 |''')
replace('| D4 | AIAcc 和 AIThreat 均非缺失 | 图 4A，32,722；另做 U 子集对照 |',
'''| D4 | U 且 AIAcc 和 AIThreat 均非缺失 | 图 4A 主分析，25,857；保留 Yes/No/不确定三类 |
| D4_all | 全体 AIAcc 和 AIThreat 均非缺失 | 附录/对照，32,722 |''')
replace('| M2_allthreat | 与 M2 相同协变量条件，但保留 AIThreat 的 Yes/No/不确定三类 | 仅用于扩展的 outcome 编码敏感性分析，人数重算 |',
'''| M2_allthreat | 与 M2 相同协变量条件，但保留 AIThreat 的 Yes/No/不确定三类 | 扩展 outcome 编码及选择对照，当前候选 25,590 |''')
replace('- `trust_binary`：Somewhat trust / Highly trust 为 1，另外三个明确回答为 0。结果必须写“信任 vs 中立或不信任”，不能把 0 标签写成“不信任”。',
'''- `trust_binary`：Somewhat trust / Highly trust 为 1，另外三个明确回答为 0。结果必须写“信任 vs 中立或不信任”，不能把 0 标签写成“不信任”。
- `distrust_binary`：只将 Somewhat distrust / Highly distrust 标为 1，中立和两级信任标为 0，AIAcc 缺失仍为 NA。用于明确不信任的描述，不能用 `1 - trust_binary` 代替。
- `favorable_binary`：Favorable / Very favorable 标为 1；Unsure 仍为一个明确的原回答类别，主图保留；不把它当量表中点。该二分指标仅用于预定的正面态度组合比例。''')
start=s.index('## 5. 四张主图：')
end=s.index('## 6. 课堂方法与模型验收')
s=s[:start]+'''## 5. 四张主图与同一受访者的回答组合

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

''' + s[end:]
replace('- 系数通过 `broom` 导出，OR 用 `exp(beta)`；95% Wald CI 用 `exp(beta ± 1.96 * SE)`，确保所用区间方法写入表注。',
'''- 系数通过 `broom` 导出，OR 用 `exp(beta)`；95% Wald CI 用 `exp(beta ± 1.96 * SE)`，确保所用区间方法写入表注。OR 为完整补充结果，不直接解释成概率倍数或百分点变化。
- **主图以调整后预测概率和百分点差异呈现：** 对模型 1 的每个使用频率类别，保持同一个 M1 人群的其他协变量分布，逐人预测后取等权平均。模型 2 对每个信任等级在固定的 M2 分布上做相同计算。不同类别使用相同标准化人群，不拿各自不同协变量构成的子组预测平均值冒充调整后比较。
- 主比较预定为模型 1 的 daily vs monthly/infrequently；weekly 为次要比较。模型 2 预定比较四个非中立信任等级与中立参考组，全部报告，不能仅选最显著的对比。结果先陈列，实际方向和大小由数据决定。
- 概率及对比的不确定性使用模型系数协方差的 delta method：平均概率的梯度按个体预测梯度平均；概率区间在 logit 尺度构建再转换，保持在 [0,1]；百分点差异的方差使用两组梯度之差和同一协方差矩阵，不把两组当独立样本。明确为条件于指定模型及经验协变量分布的 95% CI，不解释为因果效应。
- 同步输出 M1/M2 内的原始比例和样本分布，避免把换样本或换 estimand 引起的差异写成“调整解释了某机制”。图 4B 的 Yes 概率始终限定在 Yes/No 确定回答者；其 estimand 与图 4A 包含不确定者的 Yes 比例不同，不能直接相减。
- 检查频率/信任等级与经验、身份组合的样本支持；稀疏格和外推风险写明，不为得到有趣结果增加复杂交互。''')
replace('### 方法二：固定的 5-fold cross validation\n\n只为模型 1 增加小规模预测检验，避免把项目扩大成算法竞赛。',
'''### 方法二：固定的 5-fold cross validation（辅助评价）

只为模型 1 增加小规模预测检验，不将 CV 设为故事高潮。它衡量这些变量对未参与该折拟合者的信任回答有多少样本内来源下的预测能力；不能证明机制、消除混杂或修正自选调查的代表性。''')
anchor='## 7. 文件结构与依赖关系（下面是计划结构）'
s=s.replace(anchor,'''### 观察、条件关联和机制解释的写作规则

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

''' + anchor,1)
replace('  scripts/fit_models.R            # 待创建：两个模型和诊断', '  scripts/fit_models.R            # 待创建：模型、诊断、标准化预测和对比')
replace('  D --> E[各图汇总表]', '  D --> E[各图及同人回答组合汇总表]')
replace('  D --> F[两个 logistic 模型与诊断]', '  D --> F[logistic 模型、诊断与调整后概率]')
replace('3. 多个人群混用分母：各图表带 cohort ID；模型样本流失能对回原始 ResponseId。',
'''3. 多个人群/estimand 混用：图 2–4 主线为 U；同人组合、三类威胁与 Yes/No 模型分别标记分母，模型样本流失能对回原始 ResponseId。''')
replace('**接口：** 输入 clean/cohorts；输出各图 `tables/figNN_data.csv`（至少 cohort、group、response、n、denominator、pct）和前两张 PNG。',
'''**接口：** 输入 clean/cohorts；输出各图 `tables/figNN_data.csv`（至少 cohort、group、response、n、denominator、pct）、`tables/joint_response_patterns.csv`（pattern_id、cohort、numerator、denominator、estimate、lower、upper、ci_method、joint_n、joint_denominator、joint_pct）和前两张 PNG。预定组合定义见第 5 节，三项均须输出。''')
replace('- [ ] 生成每个人群入选/排除人数及主变量分布，核对与源数据预检差异。',
'''- [ ] 生成每个人群入选/排除人数及主变量分布，核对与源数据预检差异；图 2–4 主线 cohort 必须是 U 的子集，D2_all/D4_all 独立标记为对照。
- [ ] 比较 D2/D3/D4 与其来源 U 的经验、身份和使用频率分布；比较 M1/M2 入选及排除者的对应分布，输出 `tables/selection_comparison.csv`（source_cohort、included/excluded、variable、level、n、pct）。该表用于识别可见的样本选择变化，不能证明缺失可忽略。''')
replace('- [ ] 校验每个分组百分比和为 100%（允许数值舍入误差）；热图按行归一化，计数与 cohort 对得上。',
'''- [ ] 校验互斥且穷尽的类别分组百分比和为 100%（允许舍入误差）；热图按行归一化，计数与 cohort 对得上。三项条件组合比例不相加；检查分子 ID 是分母 ID 的子集、分母正确，零分母标不可估计。
- [ ] 用小型配对 fixture 检查：保持两个题目的边际分布不变、改变 ID 配对时，同人组合计数能够变化，避免仅凭边际比例计算重叠。''')
replace('- [ ] 生成图 1 与图 2；同一 paired sample 比较 sentiment/trust，显示 AISent 的 Unsure 行。',
'''- [ ] 生成图 1 与图 2；图 2 使用 U 内 paired sample，显示 AISent 的 Unsure 行，展示 favorable_distrust 的实际分子/分母和区间；D2_all 保留作附录对照。''')
replace('**接口：** 输入 cohorts/config；输出 `models/trust_glm.rds`、`models/threat_glm.rds`、`tables/model_coefficients.csv`（model、term、reference、OR、CI、n）、`tables/model_diagnostics.csv`、`tables/cv_metrics.csv`、`derived_data/oof_predictions.csv`、后两张图及敏感性摘要表。',
'''**接口：** 输入 cohorts/config；输出 `models/trust_glm.rds`、`models/threat_glm.rds`、`tables/model_coefficients.csv`（model、term、reference、OR、CI、n）、`tables/model_diagnostics.csv`、`tables/model_sample_descriptives.csv`、`tables/adjusted_probabilities.csv`（model、cohort、outcome、conditioning、exposure、level、estimate、lower、upper、n、interval_method）、`tables/adjusted_contrasts.csv`（同一标准化 cohort、比较类别、reference、百分点差异及 CI）、`tables/cv_metrics.csv`、`derived_data/oof_predictions.csv`、后两张图及敏感性摘要表。''')
replace('- [ ] 拟合两个预定模型，保存模型对象与诊断；遇分离/稀疏警告先检查编码和交叉表。',
'''- [ ] 拟合两个预定模型，保存模型对象与诊断；遇分离/稀疏警告先检查编码和交叉表；输出两个人群内原始分布和协变量组合支持人数。
- [ ] 在固定的 M1/M2 标准化分布上生成平均预测概率及预定百分点对比，按第 6 节 delta method 构建区间；检查概率和区间在 [0,1]、估计/SE 有限，参考类别自比较差为 0，直接逐行预测平均值与输出一致。M2 输出显式标记条件于 Yes/No 确定回答者。''')
replace('- [ ] 生成图 3/4；明确 A/B panel 的人群和样本数不同。',
'''- [ ] 生成图 3/4：A 展示完整类别分布及预定同人组合，B 展示调整后概率与区间，图注给出预定百分点差异。说明 A/B 样本数与 estimand；OR 放补充表，CV 放辅助表；D4_all 保留作附录对照。''')
replace('- [ ] 做第 6 节预定敏感性分析，报告结论是否随样本限制/编码变化；如剩余时间不足，先保留职业开发者子集和 YearsCode>60 排除，其余明确标记未做。',
'''- [ ] 完成职业开发者子集（MainBranch 变成常数，公式移除该项）及排除 YearsCode>60 两项核心敏感性分析。Age、WorkExp、M2_allthreat outcome 编码为扩展；报告实际做了哪些、各自人群与结论变化，不只保留支持主叙事的结果。''')
replace('- [ ] 完成正文和图注，约 6–8 页可作为排版目标（非课程硬要求）；引用原始数据及方法来源。',
'''- [ ] 完成正文和图注，约 6–8 页可作为排版目标（非课程硬要求）；引用原始数据及方法来源。逐段区分观察、条件关联与机制假说，核对正文组合比例、百分点差异和区间与对应表格一致；不使用未经验证的心理标签。''')
start=s.index('## 10. 报告正文结构')
end=s.index('## 11. 建议日程与优先级')
s=s[:start]+'''## 10. 报告正文结构与叙事衔接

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

''' + s[end:]
replace('- [ ] 四张主图逐一回答 PDF 的四个问题，解释与数据一致。',
'''- [ ] 四张主图形成行为背景、评价组合、使用强度与信任、职业后果判断的故事；图 2–4 主线为当前使用者，全体答卷对照单独标记。
- [ ] 三项同人回答组合从配对 ID 计算，条件比例与联合比例分母清楚；不由总体边际比例推断重叠。
- [ ] 主模型图报告调整后概率、百分点差异及区间；OR、CV 为完整辅助结果，未混淆概率与 odds。
- [ ] 观察、条件关联和机制假说分层写作；预定分析完整报告，探索性分析另行标记。''')
p.write_text(s)

p=ROOT/'planning/collect_evidence.py'
s=p.read_text()
old="        'current_users_trust': int((users & df.AIAcc.notna()).sum()),"
new=old+"\n        'current_users_paired_sentiment_trust': int((users & df.AISent.notna() & df.AIAcc.notna()).sum()),\n        'current_users_paired_sentiment_trust_without_unsure': int((users & df.AISent.notna() & df.AIAcc.notna() & df.AISent.ne('Unsure')).sum()),\n        'current_users_paired_trust_threat': int((users & df.AIAcc.notna() & df.AIThreat.notna()).sum()),\n        'M2_allthreat_current_users_with_experience': int((users & df.AIAcc.notna() & df.AIThreat.isin(['Yes', 'No', \"I'm not sure\"]) & df.YearsCode.between(0,100) & df.YearsCode.mod(1).eq(0) & df.MainBranch.notna()).sum()),"
assert s.count(old)==1
p.write_text(s.replace(old,new))

p=ROOT/'planning/verify_plan.py'
s=p.read_text()
old="'paired_trust_threat':32722}"
new="'paired_trust_threat':32722,'current_users_paired_sentiment_trust':26102,'current_users_paired_sentiment_trust_without_unsure':25814,'current_users_paired_trust_threat':25857,'M2_allthreat_current_users_with_experience':25590}"
assert s.count(old)==1
p.write_text(s.replace(old,new))

p=ROOT/'planning/README.md'
s=p.read_text()
s=s.replace('- [项目计划](../PROJECT_PLAN.md)', '- [项目计划](../PROJECT_PLAN.md)：按已确认叙事更新；图 2–4 主线限定当前使用者，新增同人回答组合、调整后概率及解释边界。')
p.write_text(s)
print('Updated narrative, cohorts, figures, statistical presentation, tasks and report flow.')
