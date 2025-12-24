---
task_ref: "Task 3.2 - 实现数据模型层"
agent_assignment: "Agent_SwiftDeveloper_Data"
memory_log_path: ".apm/Memory/Phase_03_Swift_App_基础框架/Task_3_2_实现数据模型层.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现数据模型层

## Task Reference
Implementation Plan: **Task 3.2 - 实现数据模型层** assigned to **Agent_SwiftDeveloper_Data**

## Context from Dependencies
基于 Phase 1 的 Task 1.3 中 Agent_DataArchitect 创建的 Swift 数据模型，使用以下关键输出：

**Task 1.3 输出参考：**
- Swift 模型文件已创建：
  - `WordApp/Models/Word.swift` - Word 结构体，实现 Codable
  - `WordApp/Models/Tag.swift` - Tag 结构体，实现 Codable
  - `WordApp/Models/TagTypes.swift` - 标签类型枚举，实现 Codable
  - `WordApp/Models/AnyCodable.swift` - 支持多种类型的 Codable 包装类型
- 所有模型已实现 Codable 协议，支持 JSON 序列化/反序列化
- 模型包含数据库操作辅助方法（fromDatabaseRow, toDatabaseRow）

**集成要点：**
- 模型文件已存在，本任务主要是验证、完善和添加验证逻辑
- 需要确保模型在 Xcode 项目中可以正常编译
- 需要添加模型验证逻辑（validate() 方法）
- 需要确保模型间的关联关系正确实现

## Objective
基于 Phase 1 设计的数据模型，在 Swift App 中验证和完善数据模型层，确保所有模型支持 Codable 协议、数据库操作和模型验证逻辑。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **验证 Word.swift 模型文件：** 
   - 检查 `WordApp/Models/Word.swift` 文件是否存在且完整
   - 验证 Word 结构体包含所有必需字段（word, frequency, tags, pos, meanings, phonetic, examples, is_mastered）
   - 验证 Word 实现 Codable 协议
   - 验证 Word 包含数据库操作辅助方法（fromDatabaseRow, toDatabaseRow）
   - 确保模型在 Xcode 项目中可以正常编译
   - 如果模型文件不完整或有问题，进行修复

2. **验证 Tag.swift 模型文件：** 
   - 检查 `WordApp/Models/Tag.swift` 文件是否存在且完整
   - 验证 Tag 结构体包含 name, type, value 字段
   - 验证 Tag 支持多种值类型（String, Int, Bool）
   - 验证 Tag 实现 Codable 协议
   - 确保模型在 Xcode 项目中可以正常编译
   - 如果模型文件不完整或有问题，进行修复

3. **验证 TagTypes.swift 枚举文件：** 
   - 检查 `WordApp/Models/TagTypes.swift` 文件是否存在且完整
   - 验证 QuestionType 枚举（reading, translation, cloze 等）存在并实现 Codable 和 CaseIterable
   - 验证其他标签类型枚举（Difficulty, TagType 等）存在并实现 Codable
   - 确保所有枚举在 Xcode 项目中可以正常编译
   - 如果枚举文件不完整或有问题，进行修复

4. **实现模型间的关联关系：** 
   - 验证 Word 与 Tag 的关联关系（通过 tags 字典和数据库关联表）
   - 确保 Word 的 tags 字典可以正确存储和检索标签
   - 确保模型支持多对多关系（一个单词可以有多个标签，一个标签可以关联多个单词）
   - 如果需要，添加辅助方法来处理模型间的关联关系

5. **添加模型验证逻辑：** 
   - 为 Word 结构体添加 `validate()` 方法，实现数据完整性检查：
     - 必填字段验证（word, frequency, tags, is_mastered）
     - 类型验证（word 必须是字符串，frequency 必须是正整数等）
     - 范围验证（frequency >= 1，word 不能为空等）
     - 标签验证（tags 字典的键值对格式验证）
   - 为 Tag 结构体添加 `validate()` 方法（如果需要）
   - 验证方法应返回 Bool 或抛出验证错误
   - 添加验证方法的单元测试（可选，但建议）

**重要约束：**
- 模型必须基于 Task 1.3 的设计（Agent_DataArchitect 的输出）
- 必须确保所有模型实现 Codable 协议，支持 JSON 序列化/反序列化
- 模型设计必须考虑数据库操作需求
- 模型验证逻辑必须检查数据完整性
- 所有模型必须在 Xcode 项目中可以正常编译

**注意事项：**
- Task 1.3 已经创建了模型文件，本任务主要是验证和完善
- 如果模型文件已完整且可以编译，重点是添加验证逻辑
- 如果模型文件有问题，需要修复以确保可以正常使用
- 验证逻辑应该全面，覆盖所有重要的数据完整性检查

## Expected Output
- **主要交付物：** 
  - 验证和完善的 Swift 模型文件（`WordApp/Models/Word.swift`, `WordApp/Models/Tag.swift`, `WordApp/Models/TagTypes.swift`）
  - 所有模型实现 Codable 协议
  - 模型验证逻辑（validate() 方法）
- **成功标准：** 
  - 所有模型文件在 Xcode 项目中可以正常编译
  - 所有模型实现 Codable 协议
  - 模型验证逻辑已添加并可以正常工作
  - 模型间的关联关系正确实现
  - 模型可以支持 JSON 序列化/反序列化
- **文件位置：** 
  - `WordApp/Models/Word.swift`
  - `WordApp/Models/Tag.swift`
  - `WordApp/Models/TagTypes.swift`

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_03_Swift_App_基础框架/Task_3_2_实现数据模型层.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

