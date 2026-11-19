# BIOS 611 final project：要求与 rubric 核对

核对日期：2026-11-18（America/New_York）。本文区分课程明确要求、根据文字计算出的信息和本计划的实施建议。

## 1. 权威来源与版本

- 课程仓库：[vincent-toups/outer-planets](https://gitlab.com/vincent-toups/outer-planets)。通过 GitLab API 读取 main，核对到 commit `4176f439cfe6223508469ff9404164304148d250`，提交时间 2026-11-09，标题 `Add chapter 17 transformer background`。
- 核心评分文件：[project/rubric.md（固定版本）](https://gitlab.com/vincent-toups/outer-planets/-/blob/4176f439cfe6223508469ff9404164304148d250/project/rubric.md)；[本地原文](planning/sources/outer-planets/project/rubric.md)。
- 日期及课程成绩占比：[01-course-orientation-and-setup/01-start.md](https://gitlab.com/vincent-toups/outer-planets/-/blob/4176f439cfe6223508469ff9404164304148d250/01-course-orientation-and-setup/01-start.md)；[本地原文](planning/sources/outer-planets/01-course-orientation-and-setup/01-start.md)。
- 工程实践：[12-project-organization](https://gitlab.com/vincent-toups/outer-planets/-/tree/4176f439cfe6223508469ff9404164304148d250/12-project-organization)，重点是小脚本、输入输出依赖、README、数据来源和 Docker。
- 用户本次提供的作业说明：git repository、Dockerfile、可生成报告和中间产物的 Makefile、约四张有趣的图及解释文字，最好使用课堂方法。

本机旧 checkout `/Users/ariasyt/Documents/phd/26fall/BIOS611/outer-planets` 停在 2026-08-19，因此这里的最终核对使用远端固定版本。未改动旧 checkout。下载清单及 SHA-256 见 [course_sources_manifest.json](planning/sources/course_sources_manifest.json)。

## 2. 评分结构：不要把估计写成官方权重

Rubric 总分 **100 分**。技术部分末尾注明合计 **50 分**；前三项列出了近似分数。数据科学部分没有逐项分值。

| 项目 | 原文明确的信息 | 为满足要求应提交的证据 |
|---|---|---|
| Git repository | 约 5 分；不能只有一次把所有内容加入的操作；配置适合开发环境的 `.gitignore` | 可克隆仓库、有意义的小提交、忽略生成物和本机文件 |
| README.md | 约 15 分；项目介绍、容器构建与运行、报告构建、开发者说明、数据获取 | 按 README 可从新克隆构建项目；明确 Makefile 组织方式 |
| Makefile | 约 15 分；phony `clean`、合理拆分任务、正确追踪依赖、报告目标 | `.PHONY: clean`；`make report.pdf` 或等效 HTML 目标；增量重建正确 |
| Dockerfile | 工作实际能在容器运行；确实安装所需包；技术部分合计 50 分 | 全新 image 中可运行整条构建链，无需交互安装软件 |
| 数据介绍 | 较深入地介绍 dataset | 来源、观测单位、字段类型、样本量、缺失、清洗和局限 |
| 图 | **4–6 张**，反映对数据提出的问题 | 四张主图及图注；每张有问题、方法、分母和解释 |
| 方法 | **1–2 种课堂方法** | 本计划选 logistic regression，辅以课堂交叉验证 |
| 结尾 | 结论与可能的未来方向 | 回答研究问题，说明局限和后续数据/方法 |

说明：按前三项 5 + 15 + 15 和技术部分合计 50 计算，Docker 对应的余额约 15；这是推算，rubric 没有单独写“Docker 15 分”。总分扣除技术部分后剩余 50，但数据科学各项如何分配没有明示，本文不自行赋分。源文件的分数使用约数。

“约四张图”与 rubric 的“4–6 张”兼容：计划保留 **四张编号主图**，一张图可以有服务于同一问题的 A/B panels。

Rubric 也说明可以用多个数据集、分析不必构成单一叙事；本计划仍推荐围绕一个 AI 主题展开，以控制范围。

## 3. 时间与提交事项

仓库课程首页注明：

- **Final project 截止：2026-12-03。** 未注明当天的具体时刻和提交入口。
- Project presentations：2026-11-30、2026-12-02。
- Final project 占课程总评 **50%**；课堂参与 25%、homework 25%。这与“project 内部的技术部分占 50 分”是两个不同概念。

具体展示场次、提交链接、截止时区/时刻以老师后续公告或 LMS 为准；本次没有访问 LMS。计划以 12 月 2 日前完成可提交版本为内部目标。

## 4. 老师可能怎样验收

Rubric 给出的验收顺序是新克隆 → `docker build` → `docker run` → 在环境里 `make report.pdf`，并建议自己在新目录里重复一次。

因此本计划将以下列为交付门槛：

- [x] 新克隆可按 README 获得数据，并核对数据版本/校验和。
- [x] `docker build . -t bios611-ai-survey` 成功。
- [x] 容器中 `make clean` 后 `make report.pdf` 从原始数据生成中间文件、四张图和报告。
- [x] 再次 `make report.pdf` 不无故重跑；修改上游输入会触发所需下游任务。
- [x] `make clean` 只删除可重建产物，保留原始数据、代码和来源资料。
- [x] 报告打开后图、文字、图注正常，数字与生成的汇总表一致。

上述本地技术验收现已完成；[执行记录](EXECUTION_LOG.md) 保存实际结果。课程提交/展示未执行，不将本地分析完成等同于已提交作业。

## 5. 已核实的课堂方法与示例

- [Logistic regression 章节](https://gitlab.com/vincent-toups/outer-planets/-/blob/4176f439cfe6223508469ff9404164304148d250/13-regression-and-classification/06_motivate_log.md)：二分类、logit link 和 Bernoulli likelihood。
- [Cross validation 章节](https://gitlab.com/vincent-toups/outer-planets/-/blob/4176f439cfe6223508469ff9404164304148d250/13-regression-and-classification/14_cross_validation.md)：train/test、k-fold CV 和预测随解释变量变化的分析。
- [Makefile 示例](planning/sources/outer-planets/my-project/Makefile.md)、[Dockerfile 示例](planning/sources/outer-planets/my-project/Dockerfile.md)。远端 `my-project/Makefile` / `Dockerfile` 本身是指向 `.md` 的链接记录，因此同时保存了对应 `.md` 内容。

不把 Shiny、PCA、聚类、深度学习、额外年份数据或多数据集列为必做项：rubric 没有要求它们。
