---
task_ref: "Task 2.1 - 分析现有 Python 脚本结构"
agent_assignment: "Agent_DataGenerator"
memory_log_path: ".apm/Memory/Phase_02_数据生成脚本开发/Task_2_1_分析现有_Python_脚本结构.md"
execution_type: "single-step"
dependency_context: false
ad_hoc_delegation: false
---

# APM Task Assignment: 分析现有 Python 脚本结构

## Task Reference
Implementation Plan: **Task 2.1 - 分析现有 Python 脚本结构** assigned to **Agent_DataGenerator**

## Objective
分析现有 Python 脚本的功能、结构和数据流，识别需要保留的核心功能和需要重构的部分，为新的数据生成脚本架构设计提供基础。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **分析 `generate_word_stats.py` 的核心功能：** 
   - 仔细阅读 `docs/generate_word_stats.py` 文件
   - 分析单词统计逻辑（如何提取单词、如何统计频率）
   - 分析 NLTK 词性提取功能（如何使用 NLTK 提取词性）
   - 分析翻译获取功能（如何获取中文释义）
   - 分析 Markdown 生成功能（如何生成统计报告）
   - 记录每个功能模块的代码位置和实现方式

2. **分析 `word_manager.py` 的功能模块：** 
   - 仔细阅读 `docs/word_manager.py` 文件
   - 分析排除词库加载机制（如何加载 excluded_words.json）
   - 分析文件处理流程（如何处理多个 Markdown 文件）
   - 分析统计报告生成（如何生成统计报告）
   - 记录每个功能模块的代码位置和实现方式

3. **识别需要保留的功能：** 
   - **单词统计 Counter 逻辑：** 识别核心的单词统计代码，这些代码需要保留
   - **排除词库 JSON 加载：** 识别排除词库的加载逻辑，需要保留
   - **翻译缓存 JSON 机制：** 识别翻译缓存的加载和保存逻辑，需要保留
   - 为每个需要保留的功能提供代码位置和简要说明

4. **识别需要重构的部分：** 
   - **输出格式从 Markdown 改为 JSON：** 识别所有生成 Markdown 输出的代码，这些需要改为 JSON 输出
   - **新增标签提取功能：** 识别需要添加标签提取的位置（从文件名提取年份、从内容推断题型等）
   - **数据模型转换：** 识别需要将现有数据模型转换为新 JSON 格式的代码位置
   - 为每个需要重构的部分提供代码位置和重构建议

5. **创建脚本分析文档：** 
   - 在 `data_generator/script_analysis.md` 创建完整的分析文档
   - 包含以下内容：
     - **现有脚本功能清单：** 列出所有功能模块及其用途
     - **数据流分析：** 描述数据从输入到输出的完整流程
     - **需要保留的功能列表：** 详细列出需要保留的功能及其代码位置
     - **需要重构的部分清单：** 详细列出需要重构的部分及其重构建议
     - **可复用代码片段：** 识别可以复用的代码片段及其位置

**重要约束：**
- 必须仔细分析两个脚本文件，确保不遗漏重要功能
- 必须保留的功能：单词统计逻辑、排除词库处理、翻译缓存机制
- 需要重构的部分：输出格式（从 Markdown 改为 JSON）、标签提取逻辑、数据模型
- 分析时注意识别可复用的代码片段

**参考文件：**
- `docs/generate_word_stats.py` - 单词统计脚本
- `docs/word_manager.py` - 单词管理工具
- `docs/english/excluded_words.json` - 排除词库文件
- `docs/translation_cache.json` - 翻译缓存文件（如果存在）
- Phase 1 的输出：`docs/data_format_specification.md` - JSON 格式规范

## Expected Output
- **主要交付物：** 脚本分析文档（`data_generator/script_analysis.md`），包含：
  - 现有脚本功能清单
  - 数据流分析
  - 需要保留的功能列表
  - 需要重构的部分清单
- **成功标准：** 
  - 文档包含对两个脚本的完整分析
  - 所有功能模块都已识别和记录
  - 数据流清晰描述
  - 需要保留和重构的部分都已明确列出
  - 可复用代码片段已识别
- **文件位置：** `data_generator/script_analysis.md`

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_02_数据生成脚本开发/Task_2_1_分析现有_Python_脚本结构.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

