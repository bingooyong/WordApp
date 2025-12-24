---
task_ref: "Task 2.6 - 实现 JSON 输出生成"
agent_assignment: "Agent_DataGenerator"
memory_log_path: ".apm/Memory/Phase_02_数据生成脚本开发/Task_2_6_实现_JSON_输出生成.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现 JSON 输出生成

## Task Reference
Implementation Plan: **Task 2.6 - 实现 JSON 输出生成** assigned to **Agent_DataGenerator**

## Context from Dependencies
基于 Phase 2 的 Task 2.2、Task 2.3、Task 2.4、Task 2.5 的输出，使用以下关键依赖：

**Task 2.2 输出参考：**
- 架构设计文档：`data_generator/architecture_design.md`（909 行）
- 架构设计包含 json_generator.py 模块的接口规范（第 4.3 节）

**Task 2.3 输出参考：**
- 标签提取模块：`data_generator/tag_extractor.py`
- 提供 `get_default_tag_schema()` 函数（用于生成 metadata.tag_schema）

**Task 2.4 输出参考：**
- 单词处理模块：`data_generator/word_processor.py`
- 提供单词对象列表（包含 word, frequency, tags, pos, meanings, is_mastered 等字段）

**Task 2.5 输出参考：**
- 更新的单词处理模块：`data_generator/word_processor.py`
- 包含熟练掌握标记功能（is_mastered 字段）

**Phase 1 依赖文件：**
- `docs/data_format_specification.md` - JSON 数据格式规范（完整的 JSON 结构定义）
- `docs/tag_system_design.md` - 标签体系详细规范（tag_schema 格式）

**集成要点：**
- JSON 格式必须完全符合 Task 1.1 的格式规范
- 必须使用 UTF-8 编码，确保中文正确显示
- metadata 必须包含 generated_at, total_words, tag_schema
- JSON 输出应该格式化（indent=2），便于阅读和调试
- 必须遵循架构设计文档中定义的接口规范

## Objective
基于 Task 2.2 的架构设计和 Task 2.3-2.5 的模块输出，实现 JSON 生成模块（json_generator.py），将处理后的单词数据转换为标准 JSON 格式并输出，确保数据格式符合规范，包含完整的 metadata 信息。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **阅读依赖文档：**
   - 阅读 `data_generator/architecture_design.md` 中关于 json_generator.py 的接口规范（第 4.3 节）
   - 阅读 `docs/data_format_specification.md` 了解完整的 JSON 格式规范
   - 阅读 `docs/tag_system_design.md` 了解 tag_schema 的格式要求
   - 阅读 `data_generator/tag_extractor.py` 了解 `get_default_tag_schema()` 函数的实现

2. **实现 metadata 生成：**
   - 生成 metadata 对象，包含：
     - `generated_at`：ISO 8601 格式时间戳（UTC 时间）
     - `total_words`：单词总数（必须等于 words 数组长度）
     - `tag_schema`：标签模式定义（使用 tag_extractor.py 的 `get_default_tag_schema()` 函数）
   - 实现函数：`generate_metadata(total_words: int, tags: Dict[str, any], tag_schema_config: Optional[Dict] = None) -> Dict[str, Any]`
   - 验证 total_words 必须等于 words 数组长度
   - 使用 datetime 模块生成 ISO 8601 格式时间戳

3. **实现 JSON 根结构构建：**
   - 构建包含 words 数组和 metadata 对象的 JSON 根结构
   - 确保结构完整：`{"words": [...], "metadata": {...}}`
   - 验证 words 数组和 metadata 对象都存在
   - 实现函数：`build_json_structure(words: List[Dict[str, Any]], metadata: Dict[str, Any]) -> Dict[str, Any]`

4. **实现 JSON 结构验证：**
   - 验证 JSON 结构是否符合规范
   - 检查必需字段（words, metadata）
   - 检查 words 数组中的单词对象格式
   - 检查 metadata 对象的格式
   - 实现函数：`validate_json_structure(data: Dict[str, Any]) -> bool`
   - 如果结构不符合规范，抛出 ValueError 异常

5. **实现 JSON 序列化和格式化：**
   - 使用 json 模块进行序列化
   - 确保 UTF-8 编码（`ensure_ascii=False`）
   - 格式化输出（`indent=2`）
   - 处理特殊字符和中文
   - 实现函数：`serialize_json(data: Dict[str, Any], indent: int = 2) -> str`

6. **实现 JSON 文件输出：**
   - 将 JSON 字符串写入文件
   - 使用 UTF-8 编码
   - 处理文件写入错误
   - 实现函数：`save_json(data: Dict[str, Any], output_path: str, indent: int = 2) -> None`
   - 如果文件写入失败，抛出 IOError 异常

7. **实现完整 JSON 生成流程：**
   - 整合所有步骤：单词对象列表 → metadata 生成 → JSON 结构构建 → 验证 → 序列化 → 文件输出
   - 实现函数：`generate_json_output(words: List[Dict[str, Any]], metadata: Dict[str, Any], output_path: str, indent: int = 2) -> None`
   - 验证 total_words 必须等于 words 数组长度
   - 如果验证失败，抛出 ValueError 异常
   - 如果文件写入失败，抛出 IOError 异常

8. **创建 json_generator.py 模块：**
   - 文件位置：`data_generator/json_generator.py`
   - 实现所有必需的函数（使用 Python 类型提示）
   - 添加完整的文档注释（docstrings）
   - 添加错误处理和边界情况处理
   - 导出所有公共函数（使用 `__all__`）
   - 添加必要的导入语句（typing, json, datetime, os 等）
   - 从 tag_extractor 导入 `get_default_tag_schema` 函数（或重新实现）

9. **测试和验证：**
   - 测试 metadata 生成功能（时间戳格式、total_words 计算、tag_schema 生成）
   - 测试 JSON 结构构建功能（根结构、字段完整性）
   - 测试 JSON 结构验证功能（有效结构、无效结构）
   - 测试 JSON 序列化功能（UTF-8 编码、格式化、特殊字符处理）
   - 测试 JSON 文件输出功能（文件写入、错误处理）
   - 测试完整流程（从单词对象列表到 JSON 文件）

**重要约束：**
- 必须严格遵循架构设计文档中定义的接口规范
- JSON 格式必须完全符合 Task 1.1 的格式规范
- 必须使用 UTF-8 编码，确保中文正确显示
- metadata 必须包含 generated_at, total_words, tag_schema
- JSON 输出应该格式化（indent=2），便于阅读和调试
- 所有函数必须使用 Python 类型提示
- 必须添加完整的文档注释
- 必须验证 total_words 等于 words 数组长度

**注意事项：**
- metadata.tag_schema 应该使用 tag_extractor.py 的 `get_default_tag_schema()` 函数，或者重新实现相同的逻辑
- generated_at 应该使用 UTC 时间，ISO 8601 格式（如 "2024-01-15T10:30:00Z"）
- total_words 必须等于 words 数组的长度，否则应该抛出异常
- JSON 序列化时使用 `ensure_ascii=False` 确保中文正确显示
- JSON 格式化使用 `indent=2` 便于阅读和调试
- 错误处理应该优雅，提供详细的错误信息

## Expected Output
- **主要交付物：** 
  - `data_generator/json_generator.py` 模块文件，包含：
    - `generate_metadata()` - 生成 metadata 对象
    - `build_json_structure()` - 构建 JSON 根结构
    - `validate_json_structure()` - 验证 JSON 结构
    - `serialize_json()` - JSON 序列化和格式化
    - `save_json()` - JSON 文件输出
    - `generate_json_output()` - 完整 JSON 生成流程
    - 所有函数使用 Python 类型提示
    - 完整的文档注释
    - 错误处理和边界情况处理
- **成功标准：** 
  - 模块文件创建成功，可以正常导入
  - 所有函数实现完整，符合接口规范
  - metadata 生成功能正常工作（时间戳、total_words、tag_schema）
  - JSON 结构构建功能正常工作
  - JSON 结构验证功能正常工作
  - JSON 序列化功能正常工作（UTF-8 编码、格式化）
  - JSON 文件输出功能正常工作
  - 完整流程正常工作，生成的 JSON 文件符合格式规范
  - 代码包含完整的类型提示和文档注释
  - 错误处理完善，不会因异常情况而崩溃
- **文件位置：** 
  - `data_generator/json_generator.py`

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_02_数据生成脚本开发/Task_2_6_实现_JSON_输出生成.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

