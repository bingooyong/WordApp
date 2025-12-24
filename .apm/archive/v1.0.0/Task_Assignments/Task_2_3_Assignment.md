---
task_ref: "Task 2.3 - 实现标签提取逻辑"
agent_assignment: "Agent_DataGenerator"
memory_log_path: ".apm/Memory/Phase_02_数据生成脚本开发/Task_2_3_实现标签提取逻辑.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现标签提取逻辑

## Task Reference
Implementation Plan: **Task 2.3 - 实现标签提取逻辑** assigned to **Agent_DataGenerator**

## Context from Dependencies
基于 Phase 2 的 Task 2.2 中 Agent_DataGenerator 创建的架构设计文档，使用以下关键输出：

**Task 2.2 输出参考：**
- 架构设计文档：`data_generator/architecture_design.md`（909 行）
- 架构设计包含：
  - 模块结构设计（tag_extractor.py 模块定义）
  - 数据流设计（标签提取在数据流中的位置和作用）
  - 模块接口规范（tag_extractor.py 的完整函数接口定义，使用 Python 类型提示）
  - 数据结构定义（TagsDict 类型定义）
  - 可复用代码映射（标签提取为新增功能）
  - 实现计划（Task 2.3 实现 tag_extractor.py）

**Phase 1 依赖文件：**
- `docs/data_format_specification.md` - JSON 数据格式规范（标签体系部分）
- `docs/tag_system_design.md` - 标签体系详细规范（855 行，包含年份标签、题型标签的详细规范）

**架构设计中的接口规范：**
- `extract_tags_from_filename(filename: str) -> Dict[str, any]` - 从文件名提取标签
- `extract_tags_from_content(content: str, filename: str) -> Dict[str, any]` - 从文件内容推断标签（可选）
- `validate_tags(tags: Dict[str, any]) -> Tuple[bool, List[str]]` - 验证标签值
- `get_default_tag_schema() -> Dict[str, any]` - 获取默认标签模式定义

**集成要点：**
- 标签提取模块必须遵循架构设计文档中定义的接口规范
- 标签格式必须符合 Phase 1 定义的 JSON 数据格式规范和标签体系规范
- 年份提取使用正则表达式匹配文件名中的年份（2010-2025+）
- 题型推断默认 reading，支持通过配置扩展其他题型
- 标签验证必须参考 tag_system_design.md 中的验证规则

## Objective
基于 Task 2.2 的架构设计，实现标签提取模块（tag_extractor.py），支持从文件名提取年份标签、从文件名或内容推断题型标签，并提供标签验证功能，为数据生成流程提供标签信息。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **阅读依赖文档：**
   - 阅读 `data_generator/architecture_design.md` 中关于 tag_extractor.py 的接口规范（第 4.1 节）
   - 阅读 `docs/tag_system_design.md` 了解标签体系的详细规范（年份标签、题型标签的规范）
   - 阅读 `docs/data_format_specification.md` 了解标签在 JSON 格式中的结构要求
   - 理解标签提取在数据流中的位置和作用

2. **实现年份标签提取：**
   - 使用正则表达式从文件名提取年份（如 "2018.md" → year: [2018]）
   - 支持多年份文件（如 "2018_2019.md" → year: [2018, 2019]）
   - 年份范围验证：2010-2025 及未来年份（支持到 2035）
   - 返回整数列表格式：`[2018]` 或 `[2018, 2019]`
   - 如果无法提取年份，返回空列表 `[]`
   - 实现函数：`extract_year_from_filename(filename: str) -> List[int]`

3. **实现题型标签推断：**
   - 默认题型为 `["reading"]`（阅读理解）
   - 支持从文件名推断题型（如文件名包含 "translation" → `["translation"]`）
   - 支持从文件内容推断题型（可选，通过关键词匹配）
   - 支持多种题型组合（如 `["reading", "translation"]`）
   - 题型枚举值：`"reading"`, `"translation"`, `"cloze"` 等
   - 返回字符串列表格式：`["reading"]` 或 `["reading", "translation"]`
   - 实现函数：`infer_question_type(filename: str, content: str = None) -> List[str]`

4. **实现标签组合逻辑：**
   - 将年份、题型等标签组合成符合 JSON 格式的 tags 对象
   - 标签对象格式：`{"year": [2018], "question_type": ["reading"]}`
   - 支持空标签值（空数组 `[]` 表示该标签类型未应用）
   - 确保标签对象符合 TagsDict 类型定义
   - 实现函数：`extract_tags_from_filename(filename: str) -> Dict[str, any]`
   - 可选实现：`extract_tags_from_content(content: str, filename: str) -> Dict[str, any]`（用于从内容推断题型）

5. **实现标签验证：**
   - 验证年份标签：范围检查（2010-2035）、类型检查（整数数组）
   - 验证题型标签：枚举值检查、类型检查（字符串数组）
   - 验证标签对象结构：键名检查、值类型检查
   - 不符合规范的标签应记录警告信息
   - 返回验证结果和警告列表：`(is_valid: bool, warnings: List[str])`
   - 实现函数：`validate_tags(tags: Dict[str, any]) -> Tuple[bool, List[str]]`

6. **实现默认标签模式定义：**
   - 生成符合 tag_schema 格式的默认标签模式定义
   - 包含 year 和 question_type 的标签模式定义
   - 支持未来扩展新标签类型
   - 实现函数：`get_default_tag_schema() -> Dict[str, any]`

7. **创建 tag_extractor.py 模块：**
   - 文件位置：`data_generator/tag_extractor.py`
   - 实现所有必需的函数（使用 Python 类型提示）
   - 添加完整的文档注释（docstrings）
   - 添加错误处理和边界情况处理
   - 导出所有公共函数（使用 `__all__` 或直接导出）
   - 添加必要的导入语句（typing, re 等）

8. **添加单元测试（可选但推荐）：**
   - 测试年份提取功能（单个年份、多个年份、无效文件名）
   - 测试题型推断功能（默认题型、文件名推断、内容推断）
   - 测试标签组合逻辑（正常情况、边界情况）
   - 测试标签验证功能（有效标签、无效标签、警告情况）

**重要约束：**
- 必须严格遵循架构设计文档中定义的接口规范
- 标签格式必须符合 Phase 1 定义的 JSON 数据格式规范和标签体系规范
- 年份提取必须使用正则表达式，支持 2010-2035 范围
- 题型推断默认 reading，支持扩展
- 标签验证必须参考 tag_system_design.md 中的验证规则
- 所有函数必须使用 Python 类型提示
- 必须添加完整的文档注释

**注意事项：**
- 标签提取是新增功能，没有现有代码可复用
- 必须参考 tag_system_design.md 中的详细规范实现验证逻辑
- 标签对象必须符合 TagsDict 类型定义（在架构设计文档中定义）
- 错误处理应该优雅，避免因单个文件标签提取失败而中断整个流程

## Expected Output
- **主要交付物：** 
  - `data_generator/tag_extractor.py` 模块文件，包含：
    - `extract_tags_from_filename(filename: str) -> Dict[str, any]` - 从文件名提取标签
    - `extract_tags_from_content(content: str, filename: str) -> Dict[str, any]` - 从文件内容推断标签（可选）
    - `validate_tags(tags: Dict[str, any]) -> Tuple[bool, List[str]]` - 验证标签值
    - `get_default_tag_schema() -> Dict[str, any]` - 获取默认标签模式定义
    - 所有函数使用 Python 类型提示
    - 完整的文档注释
    - 错误处理和边界情况处理
- **成功标准：** 
  - 模块文件创建成功，可以正常导入
  - 所有函数实现完整，符合接口规范
  - 年份提取功能正常工作（支持单个和多个年份）
  - 题型推断功能正常工作（默认 reading，支持扩展）
  - 标签组合逻辑正确，符合 JSON 格式规范
  - 标签验证功能完整，能够检测无效标签并记录警告
  - 代码包含完整的类型提示和文档注释
  - 错误处理完善，不会因异常情况而崩溃
- **文件位置：** 
  - `data_generator/tag_extractor.py`

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_02_数据生成脚本开发/Task_2_3_实现标签提取逻辑.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

