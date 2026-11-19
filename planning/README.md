# 计划资料索引

本目录保存 2026-11-18 为 final-project 计划收集的证据，所有内容位于用户指定的 `final project` 内。

- [项目计划](../PROJECT_PLAN.md)：按已确认叙事更新；图 2–4 主线限定当前使用者，新增同人回答组合、调整后概率及解释边界。
- [要求、rubric 与时间核对](../REQUIREMENTS_AND_RUBRIC.md)
- [课程 rubric 原文](sources/outer-planets/project/rubric.md)
- [课程来源清单及校验和](sources/course_sources_manifest.json)
- [输入文件及 ZIP entries 校验和](sources/input_manifest.json)：压缩包三个条目与现有 archive/ 内容一致。
- [数据预检](sources/dataset_profile.json)：聚合计数、缺失、类别和 schema 题干；未复制受访者自由文本。
- [Writeup 提取文字](sources/dataset_writeup_text.md)、[PDF annotations](sources/pdf_annotations.json)、[逐页预览](pdf_preview/)：三页均已目视检查；未读到教师文字批注。
- `collect_evidence.py`：辅助核对脚本；不是正式项目分析流水线。依赖 pandas、pypdf。
- `update_story_plan.py`：本次叙事修订的一次性变更记录，不是日常复跑入口；后续编辑直接维护项目计划。
- [验证记录](validation.json)：计划链接、来源哈希、输入完整性及人群计数的核对结果。

以本机已提供的 bundled Python 重跑本地预检：

```bash
'/Users/ariasyt/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/bin/python3' \
  '/Users/ariasyt/Documents/phd/26fall/BIOS611/final project/planning/collect_evidence.py'
```

追加 `--online` 将重新读取当前课程 main 并下载固定 commit 的来源快照，**会更新清单**；用于复核本计划版本时应保留现有 manifest 所记 commit。一般 Python 环境安装 pandas、pypdf 后也可运行脚本；bundle 绝对路径只供本次本机核对，不是未来 Docker 项目的依赖。

额外的外部依据：[Stack Overflow 2025 官方方法页](https://survey.stackoverflow.co/2025/methodology)，核对日期 2026-11-18：官方分析 49,009 人；本地文件 49,191 行，差异原因尚未核实。官方页说明招募渠道和调查时间，本计划未下载另一份完整原始数据来替换现有文件。

正式项目现已执行：Git、Docker、R 分析及 PDF/HTML 报告均已生成并验证。本目录的来源预检资料保留为历史依据；正式流水线请使用项目根目录 Makefile。另见 [独立复核记录](FINAL_REVIEW.md) 和 [实际执行记录](../EXECUTION_LOG.md)。
