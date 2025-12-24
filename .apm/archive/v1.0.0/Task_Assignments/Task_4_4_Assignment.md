---
task_ref: "Task 4.4 - 测试数据导入功能"
agent_assignment: "Agent_IntegrationEngineer"
memory_log_path: ".apm/Memory/Phase_04_数据导入功能/Task_4_4_测试数据导入功能.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 测试数据导入功能

## Task Reference
Implementation Plan: **Task 4.4 - 测试数据导入功能** assigned to **Agent_IntegrationEngineer**

## Context from Dependencies
基于 Task 4.3 的导入用户界面输出，使用以下关键资源：

**Task 4.3 输出参考：**
- ImportView：`WordApp/Views/ImportView.swift`（660+ 行）
- 文件选择功能（NSOpenPanel）
- 导入进度显示（ProgressView）
- 导入结果展示（统计、错误、警告、冲突）
- 导入历史记录功能（UserDefaults）

**Task 4.1 和 4.2 输出参考：**
- JSONImportService：`WordApp/Services/JSONImportService.swift`
- DatabaseImportService：`WordApp/Services/DatabaseImportService.swift`
- 测试 JSON 文件：`WordApp/Data/test_words.json`（Task 4.1 创建）

**测试数据说明：**
- Phase 2 被跳过，但可以使用以下测试数据：
  - `WordApp/Data/test_words.json` - Task 4.1 创建的测试数据（5 个单词）
  - `docs/english/2019_words.json` - Phase 2 可能已生成的 JSON 数据（如果存在）
  - 可以创建更多测试 JSON 文件用于测试

**集成要点：**
- 测试应该覆盖完整的导入流程（JSON 解析 → 数据库导入）
- 需要验证数据完整性、标签关联、错误处理
- 测试报告应该详细记录测试过程和结果

## Objective
全面测试数据导入功能，验证 JSON 解析、数据库导入、标签关联和错误处理的正确性，生成测试报告。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **测试 JSON 解析：** 
   - 使用测试 JSON 数据测试 JSON 解析功能：
     - 使用 `WordApp/Data/test_words.json`（Task 4.1 创建的测试数据）
     - 如果存在，使用 `docs/english/2019_words.json` 或其他 Phase 2 生成的数据
   - 验证解析正确性：
     - 检查解析的单词数量是否与 JSON 中的单词数量一致
     - 检查每个单词的字段完整性（word, frequency, tags, pos, meanings, phonetic, examples, is_mastered）
     - 验证标签解析（tags 字典是否正确解析）
     - 验证 metadata 解析（generated_at, total_words, tag_schema）
   - 测试各种 JSON 格式：
     - 正常格式的 JSON
     - 包含可选字段的 JSON
     - 不包含可选字段的 JSON
     - 包含多个标签的 JSON

2. **测试数据库导入：** 
   - 测试数据库导入功能：
     - 使用 JSONImportService 解析 JSON
     - 使用 DatabaseImportService 导入到数据库
     - 验证导入结果（ImportResult）
   - 验证数据完整性：
     - 检查导入的单词数量是否与 JSON 中的单词数量一致
     - 检查数据库中的单词字段是否正确（word, frequency, pos, meanings, phonetic, examples, is_mastered）
     - 检查数组字段的 JSON 序列化是否正确（pos, meanings, examples）
     - 检查时间戳字段是否正确（created_at, updated_at）
   - 检查数据库中的数据：
     - 使用 DatabaseService 或 WordRepository 查询导入的单词
     - 验证单词数据与 JSON 数据一致
     - 验证单词 ID 是否正确生成

3. **测试标签关联：** 
   - 验证多标签正确关联：
     - 测试一个单词关联多个标签（如 year: [2018, 2019], question_type: ["reading", "translation"]）
     - 检查 word_tags 关联表的数据：
       - 使用 SQL 查询或 DatabaseService 查询 word_tags 表
       - 验证每个单词的每个标签都正确关联
       - 验证标签值（value 字段）是否正确存储
     - 验证标签查询功能：
       - 使用 WordRepository.getWordsByYear() 查询特定年份的单词
       - 使用 WordRepository.getWordsByQuestionType() 查询特定题型的单词
       - 使用 WordRepository.getWordsByTags() 查询多维度标签筛选
       - 验证查询结果是否正确

4. **测试错误处理：** 
   - 测试错误处理场景：
     - **无效 JSON：** 创建格式错误的 JSON 文件（语法错误、缺少引号等）
     - **缺失字段：** 创建缺少必填字段的 JSON（缺少 word, frequency 等）
     - **格式错误：** 创建不符合规范的 JSON（字段类型错误、值格式错误等）
     - **文件不存在：** 测试文件路径不存在的情况
     - **编码错误：** 测试非 UTF-8 编码的文件
   - 验证错误提示是否友好：
     - 检查错误信息是否为中文
     - 检查错误信息是否清晰易懂
     - 检查错误信息是否包含解决建议
   - 测试边界情况：
     - 空 JSON 文件
     - 非常大的 JSON 文件（性能测试）
     - 包含特殊字符的单词
     - 包含空数组的标签

5. **测试冲突处理：** 
   - 测试导入冲突处理：
     - **更新模式：** 导入已存在的单词，验证是否正确更新
     - **跳过模式：** 导入已存在的单词，验证是否正确跳过
     - 验证标签合并逻辑（合并 year 数组、question_type 数组等）
     - 验证频率合并逻辑（保留最高频率）
   - 验证冲突信息记录：
     - 检查 ImportResult 中的 conflicts 数组
     - 检查冲突信息是否详细（单词名称、冲突类型等）

6. **生成导入功能测试报告：** 
   - 在 `WordApp/Tests/` 目录下创建 `ImportTestReport.md` 文件
   - 生成详细的测试报告，包含：
     - **测试概述：** 测试目的、测试范围、测试环境
     - **测试结果：** 
       - JSON 解析测试结果（通过/失败）
       - 数据库导入测试结果（通过/失败）
       - 标签关联测试结果（通过/失败）
       - 错误处理测试结果（通过/失败）
       - 冲突处理测试结果（通过/失败）
     - **数据统计：** 
       - 测试的单词数量
       - 测试的 JSON 文件数量
       - 测试的错误场景数量
     - **问题清单：** 如有问题，详细列出问题描述、复现步骤、预期行为、实际行为
     - **测试时间和环境：** 记录测试时间、Xcode 版本、macOS 版本等
     - **建议和改进：** 测试过程中发现的问题和改进建议

**重要约束：**
- 必须验证数据完整性（单词数量、字段完整性）
- 必须验证标签关联正确性（多标签正确关联）
- 必须测试错误处理（无效 JSON、缺失字段、格式错误）
- 测试报告必须详细记录测试过程和结果

**测试数据来源：**
- `WordApp/Data/test_words.json` - Task 4.1 创建的测试数据
- `docs/english/2019_words.json` - Phase 2 可能已生成的数据（如果存在）
- 可以创建额外的测试 JSON 文件用于特定测试场景

## Expected Output
- **主要交付物：** 
  - 测试报告（`WordApp/Tests/ImportTestReport.md`）
  - 测试结果确认功能正确性
  - 问题清单（如有问题）
- **成功标准：** 
  - 测试报告包含所有测试场景的结果
  - JSON 解析测试通过（数据完整性验证）
  - 数据库导入测试通过（数据正确导入）
  - 标签关联测试通过（多标签正确关联）
  - 错误处理测试通过（友好的错误提示）
  - 冲突处理测试通过（更新和跳过策略正确）
  - 所有测试结果详细记录在测试报告中
- **文件位置：** `WordApp/Tests/ImportTestReport.md`

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_04_数据导入功能/Task_4_4_测试数据导入功能.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

