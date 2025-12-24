---
task_ref: "Task 1.1 - 设计 JSON 数据格式规范"
agent_assignment: "Agent_DataArchitect"
memory_log_path: ".apm/Memory/Phase_01_数据架构与模型设计/Task_1_1_设计_JSON_数据格式规范.md"
execution_type: "single-step"
dependency_context: false
ad_hoc_delegation: false
---

# APM Task Assignment: 设计 JSON 数据格式规范

## Task Reference
Implementation Plan: **Task 1.1 - 设计 JSON 数据格式规范** assigned to **Agent_DataArchitect**

## Objective
设计标准化的 JSON 数据格式规范，支持单词数据、标签体系和元数据的完整表达，为数据生成脚本和 App 导入功能提供统一的数据交换格式。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **定义 JSON 根结构：** 设计包含 `words` 数组和 `metadata` 对象的根结构。`words` 数组包含所有单词对象，`metadata` 对象包含生成时间、总单词数和标签模式定义。

2. **定义单词对象字段：** 为每个单词对象定义以下字段：
   - `word` (String, 必需): 单词本身
   - `frequency` (Integer, 必需): 单词出现频率
   - `tags` (Object, 必需): 标签对象，支持多维度标签（年份、题型等）
   - `pos` (Array<String>, 可选): 词性数组
   - `meanings` (Array<String>, 可选): 中文释义数组
   - `phonetic` (String, 可选): 音标
   - `examples` (Array<String>, 可选): 例句数组
   - `is_mastered` (Boolean, 必需, 默认 false): 熟练掌握标记

3. **定义标签体系基础结构：** 设计 `tags` 对象的基本格式，支持多维度标签。标签对象采用键值对形式，键为标签类型（如 "year", "question_type"），值为标签值数组（如 `[2018, 2019]` 或 `["reading"]`）。确保结构支持未来扩展新标签类型。

4. **定义 metadata 对象：** 设计 `metadata` 对象，包含：
   - `generated_at` (String, ISO 8601 格式): 数据生成时间
   - `total_words` (Integer): 单词总数
   - `tag_schema` (Object): 标签模式定义，描述所有标签类型的定义和约束

5. **创建 JSON 格式规范文档：** 在 `docs/data_format_specification.md` 创建完整的格式规范文档，包含：
   - 完整的 JSON 结构定义（根结构、单词对象、metadata 对象）
   - 所有字段的类型和约束说明（必需/可选、数据类型、默认值、取值范围）
   - 完整的示例 JSON（至少包含 3-5 个单词示例，展示不同标签组合）
   - 字段验证规则（格式验证、范围验证、必填字段检查）

**重要约束：**
- 格式必须支持灵活的标签体系（tags 对象），允许未来扩展新标签类型
- 必须包含 `is_mastered` 字段以支持熟练掌握标记功能
- `metadata` 对象必须包含 `tag_schema` 以描述标签类型定义
- 参考现有 Python 脚本的数据结构（`docs/word_manager.py` 和统计文件格式），确保兼容性
- 使用 UTF-8 编码，确保中文支持
- 标签值可以是数组（如年份数组 `[2018, 2019]`），支持一个单词关联多个标签值

## Expected Output
- **主要交付物：** JSON 格式规范文档（`docs/data_format_specification.md`）
- **成功标准：** 
  - 文档包含完整的 JSON 结构定义
  - 所有字段都有详细的类型和约束说明
  - 包含至少 3-5 个单词的完整示例 JSON
  - 包含字段验证规则
  - 格式支持灵活的标签体系扩展
  - 包含 `is_mastered` 字段定义
  - `metadata` 包含 `tag_schema` 定义
- **文件位置：** `docs/data_format_specification.md`

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_01_数据架构与模型设计/Task_1_1_设计_JSON_数据格式规范.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

