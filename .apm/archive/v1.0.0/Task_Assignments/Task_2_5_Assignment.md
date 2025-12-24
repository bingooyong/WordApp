---
task_ref: "Task 2.5 - 实现排除词库集成与熟练掌握标记"
agent_assignment: "Agent_DataGenerator"
memory_log_path: ".apm/Memory/Phase_02_数据生成脚本开发/Task_2_5_实现排除词库集成与熟练掌握标记.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现排除词库集成与熟练掌握标记

## Task Reference
Implementation Plan: **Task 2.5 - 实现排除词库集成与熟练掌握标记** assigned to **Agent_DataGenerator**

## Context from Dependencies
基于 Phase 2 的 Task 2.2、Task 2.4 的输出，使用以下关键依赖：

**Task 2.2 输出参考：**
- 架构设计文档：`data_generator/architecture_design.md`（909 行）
- 架构设计包含数据流和模块结构设计

**Task 2.4 输出参考：**
- 单词处理模块：`data_generator/word_processor.py`
- 包含 `load_excluded_words()` 函数（排除词库加载）
- 包含 `count_words_in_text()` 函数（支持排除词过滤）

**Phase 1 依赖文件：**
- `docs/data_format_specification.md` - JSON 数据格式规范（is_mastered 字段规范）
- `docs/tag_system_design.md` - 标签体系详细规范

**现有资源：**
- `docs/english/excluded_words.json` - 排除词库文件（11 个类别）
- `docs/generate_word_stats.py` - 现有脚本（排除词库加载逻辑已分析）

**集成要点：**
- 排除词库加载已在 Task 2.4 的 word_processor.py 中实现
- 本任务重点是熟练掌握标记逻辑（is_mastered: true）
- 排除词必须自动标记 is_mastered: true
- 熟练掌握标记必须符合 Task 1.1 的 JSON 格式规范
- 必须支持数据验证，确保标记数据正确

## Objective
基于 Task 2.4 的单词处理模块，实现排除词库的熟练掌握标记功能，确保排除词在数据生成时自动标记为 is_mastered: true，并集成到数据处理流程中。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **阅读依赖文档：**
   - 阅读 `data_generator/word_processor.py` 了解排除词库加载的实现
   - 阅读 `docs/data_format_specification.md` 了解 is_mastered 字段的规范
   - 阅读 `docs/english/excluded_words.json` 了解排除词库的结构
   - 理解熟练掌握标记在数据流中的位置和作用

2. **实现熟练掌握标记逻辑：**
   - 从排除词库中识别单词，自动标记 is_mastered: true
   - 在数据模型转换阶段应用标记
   - 确保标记数据写入 JSON 输出
   - 实现函数：`mark_mastered_words(words: List[Dict[str, any]], excluded_words: Set[str]) -> List[Dict[str, any]]`
   - 函数功能：
     - 遍历单词对象列表
     - 如果单词在排除词库中，设置 is_mastered: true
     - 如果单词不在排除词库中，保持 is_mastered: false（或默认值）
     - 返回更新后的单词对象列表

3. **集成到数据处理流程：**
   - 在 word_processor.py 的 `convert_counter_to_word_objects()` 函数中集成标记逻辑
   - 或者在 `process_text_to_words()` 函数中集成标记逻辑
   - 确保排除词库加载和标记逻辑协同工作
   - 标记应该在数据模型转换阶段完成，确保所有单词对象都包含 is_mastered 字段

4. **实现数据验证：**
   - 验证 is_mastered 字段是否存在
   - 验证 is_mastered 字段类型（必须是布尔值）
   - 验证排除词是否都被正确标记
   - 实现函数：`validate_mastered_markers(words: List[Dict[str, any]], excluded_words: Set[str]) -> Tuple[bool, List[str]]`
   - 返回验证结果和警告列表
   - 记录验证错误和警告信息

5. **更新 word_processor.py 模块：**
   - 在 `word_processor.py` 中添加熟练掌握标记功能
   - 更新 `convert_counter_to_word_objects()` 函数，添加 excluded_words 参数和标记逻辑
   - 更新 `process_text_to_words()` 函数，集成标记逻辑
   - 添加 `mark_mastered_words()` 函数（如果作为独立函数）
   - 添加 `validate_mastered_markers()` 函数
   - 确保所有函数使用 Python 类型提示
   - 添加完整的文档注释

6. **测试和验证：**
   - 测试排除词是否正确标记为 is_mastered: true
   - 测试非排除词是否正确标记为 is_mastered: false
   - 测试数据验证功能是否正常工作
   - 测试标记逻辑在完整数据处理流程中的集成

**重要约束：**
- 排除词必须自动标记 is_mastered: true
- 熟练掌握标记必须符合 Task 1.1 的 JSON 格式规范（is_mastered 必须是布尔值）
- 必须支持数据验证，确保标记数据正确
- 所有函数必须使用 Python 类型提示
- 必须添加完整的文档注释
- 标记逻辑必须集成到数据处理流程中

**注意事项：**
- 排除词库加载已在 Task 2.4 中实现，本任务重点是标记逻辑
- 标记应该在数据模型转换阶段完成，确保所有单词对象都包含 is_mastered 字段
- 如果单词对象中没有 is_mastered 字段，应该添加并设置为 false（默认值）
- 如果单词在排除词库中，应该设置 is_mastered: true
- 数据验证应该检查所有排除词是否都被正确标记
- 错误处理应该优雅，避免因标记失败而中断整个流程

## Expected Output
- **主要交付物：** 
  - 更新的 `data_generator/word_processor.py` 模块文件，包含：
    - 熟练掌握标记逻辑（集成到现有函数或作为独立函数）
    - `mark_mastered_words()` 函数（如果作为独立函数）
    - `validate_mastered_markers()` 函数
    - 更新的 `convert_counter_to_word_objects()` 函数（集成标记逻辑）
    - 更新的 `process_text_to_words()` 函数（集成标记逻辑）
    - 所有函数使用 Python 类型提示
    - 完整的文档注释
    - 错误处理和边界情况处理
- **成功标准：** 
  - 排除词正确标记为 is_mastered: true
  - 非排除词正确标记为 is_mastered: false
  - 标记逻辑集成到数据处理流程中
  - 数据验证功能正常工作
  - 所有单词对象都包含 is_mastered 字段
  - 代码包含完整的类型提示和文档注释
  - 错误处理完善，不会因异常情况而崩溃
- **文件位置：** 
  - `data_generator/word_processor.py`（更新现有文件）

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_02_数据生成脚本开发/Task_2_5_实现排除词库集成与熟练掌握标记.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

