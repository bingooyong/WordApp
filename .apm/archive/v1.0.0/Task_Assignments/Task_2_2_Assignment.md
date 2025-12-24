---
task_ref: "Task 2.2 - 设计数据生成脚本架构"
agent_assignment: "Agent_DataGenerator"
memory_log_path: ".apm/Memory/Phase_02_数据生成脚本开发/Task_2_2_设计数据生成脚本架构.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 设计数据生成脚本架构

## Task Reference
Implementation Plan: **Task 2.2 - 设计数据生成脚本架构** assigned to **Agent_DataGenerator**

## Context from Dependencies
基于 Phase 2 的 Task 2.1 中 Agent_DataGenerator 创建的脚本分析文档，使用以下关键输出：

**Task 2.1 输出参考：**
- 脚本分析文档：`data_generator/script_analysis.md`（656 行）
- 分析内容包含：
  - 现有脚本功能清单（generate_word_stats.py 和 word_manager.py 的所有功能模块）
  - 数据流分析（完整的输入-处理-输出流程）
  - 需要保留的功能列表（4 个核心功能：单词统计 Counter 逻辑、排除词库 JSON 加载、翻译缓存 JSON 机制、NLTK 词性提取）
  - 需要重构的部分清单（4 个重构部分：输出格式从 Markdown 改为 JSON、新增标签提取功能、数据模型转换、元数据生成）
  - 可复用代码片段（单词统计逻辑、排除词库加载、翻译缓存机制、NLTK 词性提取）
  - 架构设计建议（模块化设计、数据流设计、性能优化建议）

**Phase 1 依赖文件：**
- `docs/data_format_specification.md` - JSON 数据格式规范（390 行）
- `docs/tag_system_design.md` - 标签体系详细规范（855 行）

**集成要点：**
- 新架构必须基于 Task 2.1 的分析结果
- 必须复用现有脚本中已识别的可复用代码
- 必须遵循 Phase 1 定义的 JSON 数据格式规范和标签体系规范
- 架构设计必须支持模块化，便于后续任务实现各个模块

## Objective
基于 Task 2.1 的脚本分析结果和 Phase 1 的数据格式规范，设计新的数据生成脚本架构，定义模块结构、数据流、接口规范和实现计划，为后续模块实现提供清晰的架构蓝图。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **阅读和分析依赖文档：**
   - 阅读 `data_generator/script_analysis.md` 了解现有脚本分析结果
   - 阅读 `docs/data_format_specification.md` 了解 JSON 数据格式规范
   - 阅读 `docs/tag_system_design.md` 了解标签体系规范
   - 理解需要保留的功能和需要重构的部分

2. **设计模块结构：**
   - 定义数据生成脚本的模块划分（建议模块：tag_extractor.py, word_processor.py, json_generator.py, main.py）
   - 为每个模块定义职责和功能范围
   - 定义模块之间的依赖关系
   - 确定需要复用的现有代码位置

3. **设计数据流：**
   - 定义从输入文件（Markdown 真题文件）到输出文件（JSON 数据文件）的完整数据流
   - 定义每个处理阶段的数据格式转换
   - 定义数据在各个模块之间的传递方式
   - 确保数据流符合 JSON 数据格式规范

4. **定义接口规范：**
   - 为每个模块定义函数接口（函数签名、参数、返回值）
   - 定义模块之间的调用接口
   - 定义数据结构的接口规范（使用 Python 类型提示）
   - 确保接口设计支持后续任务的实现

5. **设计标签提取模块（tag_extractor.py）：**
   - 定义标签提取的输入（文件名、文件内容）
   - 定义标签提取的输出（标签字典，符合 tag_system_design.md 规范）
   - 定义标签提取的规则（从文件名提取年份、从文件名或内容推断题型等）
   - 设计标签提取的函数接口

6. **设计单词处理模块（word_processor.py）：**
   - 定义单词统计逻辑（复用现有 Counter 逻辑）
   - 定义排除词过滤逻辑（复用现有排除词库加载）
   - 定义词性提取逻辑（复用现有 NLTK 词性提取）
   - 定义翻译获取逻辑（复用现有翻译缓存机制）
   - 定义数据模型转换逻辑（将 Counter 数据转换为符合 JSON 格式的单词对象列表）
   - 设计单词处理的函数接口

7. **设计 JSON 生成模块（json_generator.py）：**
   - 定义 JSON 输出的结构（符合 data_format_specification.md）
   - 定义元数据生成逻辑（generated_at, total_words, tag_schema）
   - 定义 JSON 序列化逻辑
   - 定义文件输出逻辑
   - 设计 JSON 生成的函数接口

8. **设计主程序模块（main.py）：**
   - 定义命令行参数解析
   - 定义文件处理流程（单个文件或批量处理）
   - 定义模块调用顺序
   - 定义错误处理和日志记录
   - 设计主程序的入口函数

9. **创建架构设计文档：**
   - 文件位置：`data_generator/architecture_design.md`
   - 包含以下完整内容：
     - **模块结构图**：展示所有模块及其职责
     - **数据流图**：展示从输入到输出的完整数据流
     - **模块接口规范**：每个模块的函数接口定义（使用 Python 类型提示）
     - **数据结构定义**：所有数据结构的定义（使用 Python 类型提示或数据类）
     - **实现计划**：每个模块的实现步骤和依赖关系
     - **可复用代码映射**：现有代码与新架构模块的映射关系
     - **性能优化考虑**：基于 Task 2.1 分析中的性能优化建议

**重要约束：**
- 架构设计必须基于 Task 2.1 的分析结果
- 必须复用现有脚本中已识别的可复用代码
- 必须遵循 Phase 1 定义的 JSON 数据格式规范和标签体系规范
- 架构设计必须支持模块化，便于后续任务实现各个模块
- 所有接口定义必须使用 Python 类型提示
- 架构设计必须考虑性能优化（翻译缓存、批量处理等）

**注意事项：**
- Task 2.1 已经识别了需要保留的功能和需要重构的部分，架构设计应该直接基于这些分析结果
- 现有脚本中的可复用代码可以直接在新架构中复用，但需要适配新的数据格式
- 标签提取功能是新增的，需要根据 tag_system_design.md 设计完整的提取逻辑
- JSON 输出格式必须严格遵循 data_format_specification.md 的规范

## Expected Output
- **主要交付物：** 
  - 架构设计文档（`data_generator/architecture_design.md`），包含：
    - 模块结构图
    - 数据流图
    - 模块接口规范（使用 Python 类型提示）
    - 数据结构定义
    - 实现计划
    - 可复用代码映射
    - 性能优化考虑
- **成功标准：** 
  - 架构设计文档完整，包含所有必需内容
  - 模块结构清晰，职责明确
  - 数据流设计符合 JSON 数据格式规范
  - 接口规范完整，支持后续任务实现
  - 可复用代码映射清晰，便于后续任务复用现有代码
  - 架构设计考虑了性能优化
- **文件位置：** 
  - `data_generator/architecture_design.md`

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_02_数据生成脚本开发/Task_2_2_设计数据生成脚本架构.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

