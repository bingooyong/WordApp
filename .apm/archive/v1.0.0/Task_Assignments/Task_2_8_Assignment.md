---
task_ref: "Task 2.8 - 测试数据生成脚本并生成示例数据"
agent_assignment: "Agent_DataGenerator"
memory_log_path: ".apm/Memory/Phase_02_数据生成脚本开发/Task_2_8_测试数据生成脚本并生成示例数据.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 测试数据生成脚本并生成示例数据

## Task Reference
Implementation Plan: **Task 2.8 - 测试数据生成脚本并生成示例数据** assigned to **Agent_DataGenerator**

## Context from Dependencies
基于 Phase 2 的 Task 2.7 的输出，使用以下关键依赖：

**Task 2.7 输出参考：**
- 主程序文件：`data_generator/generate_word_data.py`
- 可执行的命令行工具，支持从 Markdown 文件生成 JSON 数据

**Phase 1 依赖文件：**
- `docs/data_format_specification.md` - JSON 数据格式规范（用于验证）
- `docs/tag_system_design.md` - 标签体系详细规范（用于验证）

**测试数据：**
- `docs/english/2018.md` - 2018 年真题文件（用于测试）
- 其他年份的真题文件（可选）

**集成要点：**
- 使用现有真题文件（如 `docs/english/2018.md`）进行测试
- JSON 格式验证必须使用 json 模块验证语法，使用 Task 1.1 规范验证结构
- 数据内容验证必须检查单词数量、标签正确性、元数据完整性
- 测试报告应该详细记录测试过程和结果

## Objective
基于 Task 2.7 的主程序，测试数据生成脚本的完整功能，生成示例 JSON 数据文件，验证数据格式和内容的正确性，生成测试报告。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **执行数据生成脚本测试：**
   - 使用现有真题文件（如 `docs/english/2018.md`）运行脚本
   - 执行命令：`python data_generator/generate_word_data.py --input docs/english/2018.md --output docs/english/2018_words.json`
   - 确保脚本能够正常执行
   - 记录执行时间
   - 记录任何错误或警告信息
   - 如果执行失败，分析失败原因并记录

2. **生成示例 JSON 数据文件：**
   - 生成至少一个完整年份的数据（如 2018 年）
   - 输出文件：`docs/english/2018_words.json`（或类似路径）
   - 确保文件格式正确（JSON 语法正确）
   - 确保文件包含完整的单词数据（words 数组）
   - 确保文件包含完整的 metadata 信息

3. **验证 JSON 格式正确性：**
   - 使用 json 模块验证 JSON 语法（`json.load()` 应该成功）
   - 使用 Task 1.1 规范验证结构：
     - 检查根结构：必须包含 `words` 数组和 `metadata` 对象
     - 检查 words 数组：每个元素必须是单词对象
     - 检查单词对象字段：word, frequency, tags, is_mastered（必需字段）
     - 检查可选字段：pos, meanings, phonetic, examples（如果存在）
     - 检查 metadata 对象：generated_at, total_words, tag_schema（必需字段）
   - 实现验证函数或脚本
   - 记录验证结果（通过/失败）

4. **验证数据内容完整性：**
   - 验证单词数量是否合理（与原始文件中的单词数量对比）
   - 验证标签是否正确：
     - 年份标签（year）应该与文件名匹配（如 2018.md → year: [2018]）
     - 题型标签（question_type）应该存在（默认 reading）
   - 验证元数据完整性：
     - generated_at 应该是有效的 ISO 8601 格式时间戳
     - total_words 应该等于 words 数组的长度
     - tag_schema 应该包含完整的标签类型定义
   - 验证熟练掌握标记：
     - 排除词应该标记为 is_mastered: true
     - 非排除词应该标记为 is_mastered: false
   - 记录验证结果（通过/失败）

5. **生成测试报告：**
   - 文件位置：`data_generator/test_report.md`
   - 包含以下内容：
     - **测试概述**：测试目的、测试文件、测试时间
     - **测试结果**：执行结果（成功/失败）、执行时间
     - **数据统计**：
       - 输入文件信息（文件名、大小、单词数）
       - 输出文件信息（文件名、大小、单词数）
       - 生成的单词对象数量
       - 标签统计（年份、题型等）
     - **格式验证结果**：
       - JSON 语法验证（通过/失败）
       - JSON 结构验证（通过/失败）
       - 字段完整性验证（通过/失败）
     - **内容验证结果**：
       - 单词数量验证（通过/失败）
       - 标签正确性验证（通过/失败）
       - 元数据完整性验证（通过/失败）
       - 熟练掌握标记验证（通过/失败）
     - **问题清单**：如有问题，详细记录问题描述、原因、影响、建议
     - **结论**：测试总结、数据质量评估、建议

6. **可选：生成多个年份的示例数据：**
   - 如果时间允许，可以生成多个年份的示例数据（如 2018, 2019, 2020）
   - 验证不同年份的数据生成是否正常
   - 在测试报告中记录多年份测试结果

**重要约束：**
- 必须使用现有真题文件进行测试
- JSON 格式验证必须使用 json 模块验证语法，使用 Task 1.1 规范验证结构
- 数据内容验证必须检查单词数量、标签正确性、元数据完整性
- 测试报告应该详细记录测试过程和结果
- 如果发现问题，必须详细记录问题描述、原因、影响和建议

**注意事项：**
- 测试应该全面，覆盖所有功能点
- 验证应该严格，确保数据格式和内容都正确
- 测试报告应该清晰，便于理解测试结果
- 如果发现问题，应该分析原因并提供建议
- 测试报告应该包含足够的信息，便于后续问题排查

## Expected Output
- **主要交付物：** 
  - 示例 JSON 数据文件：`docs/english/2018_words.json`（或类似路径）
  - 测试报告：`data_generator/test_report.md`
- **成功标准：** 
  - 脚本能够正常执行，生成 JSON 文件
  - JSON 文件格式正确（语法正确、结构符合规范）
  - JSON 文件内容完整（单词数据、metadata 信息）
  - 数据验证通过（格式验证、内容验证）
  - 测试报告详细记录测试过程和结果
  - 如果发现问题，问题清单详细记录问题信息
- **文件位置：** 
  - `docs/english/2018_words.json`（示例数据文件）
  - `data_generator/test_report.md`（测试报告）

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_02_数据生成脚本开发/Task_2_8_测试数据生成脚本并生成示例数据.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

