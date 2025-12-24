---
task_ref: "Task 1.3 - 定义 Swift 数据模型（Codable）"
agent_assignment: "Agent_DataArchitect"
memory_log_path: ".apm/Memory/Phase_01_数据架构与模型设计/Task_1_3_定义_Swift_数据模型_Codable.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 定义 Swift 数据模型（Codable）

## Task Reference
Implementation Plan: **Task 1.3 - 定义 Swift 数据模型（Codable）** assigned to **Agent_DataArchitect**

## Context from Dependencies
基于你在 Task 1.1 和 Task 1.2 中的工作，使用以下关键输出：

**Task 1.1 输出参考：**
- JSON 格式规范文档：`docs/data_format_specification.md`
- 单词对象字段：word (String), frequency (Integer), tags (Object), pos (Array<String>), meanings (Array<String>), phonetic (String), examples (Array<String>), is_mastered (Boolean)
- 标签体系结构：tags 对象采用键值对形式，键为标签类型（String），值为标签值数组（Array）
- Metadata 结构：generated_at, total_words, tag_schema

**Task 1.2 输出参考：**
- Schema SQL 文件：`.apm/Data/schema.sql`
- Schema 设计文档：`.apm/Data/schema_design.md`
- 数据库表结构：words 表（10 个字段），tags 表（4 个字段），word_tags 关联表（3 个字段）
- 数组字段存储方式：pos, meanings, examples 存储为 JSON 字符串

**集成要点：**
- Swift 模型必须与 Task 1.1 的 JSON 格式完全兼容（支持 Codable 协议）
- 模型设计必须考虑 Task 1.2 的数据库操作需求（如可选字段处理、JSON 字符串解析）
- tags 字典的键为 String（标签类型），值为数组（支持多种值类型）
- 需要处理数组字段的 JSON 序列化/反序列化（pos, meanings, examples）

## Objective
定义与 JSON 格式和数据库 Schema 对应的 Swift Codable 数据模型，支持 JSON 解析、数据库操作和类型安全的数据访问。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **定义 Word 结构体：** 在 `WordApp/Models/Word.swift` 创建 Word 结构体：
   - 包含字段：`word` (String), `frequency` (Int), `tags` (Dictionary<String, [AnyCodable]>), `pos` (Array<String>?), `meanings` (Array<String>?), `phonetic` (String?), `examples` (Array<String>?), `is_mastered` (Bool)
   - 实现 Codable 协议，支持 JSON 序列化/反序列化
   - 为 tags 字典实现自定义 Codable 支持（处理 Any 类型的值数组）
   - 添加完整的文档注释（使用 /// 注释说明每个字段）

2. **定义 Tag 结构体：** 在 `WordApp/Models/Tag.swift` 创建 Tag 结构体：
   - 包含字段：`name` (String), `type` (String), `value` (支持多种值类型：String, Int, Bool)
   - 实现 Codable 协议
   - 考虑使用泛型或枚举来处理不同的值类型
   - 添加文档注释

3. **定义标签体系枚举：** 在 `WordApp/Models/TagTypes.swift` 创建标签类型枚举：
   - 定义 `QuestionType` 枚举（reading, translation, cloze 等），实现 Codable 和 CaseIterable
   - 定义其他标签类型枚举（如 `Difficulty`, `TagType` 等）
   - 所有枚举实现 Codable，便于 JSON 转换
   - 添加文档注释和示例值

4. **实现 JSON 到 Swift 模型的 Codable 映射：** 
   - 为 Word 结构体的 tags 字典实现自定义 CodingKeys（如果需要）
   - 实现自定义 `init(from decoder:)` 方法处理复杂字段（如 tags 字典中的 Any 类型值）
   - 实现自定义 `encode(to encoder:)` 方法确保 JSON 输出正确
   - 处理可选字段的编码/解码（pos, meanings, phonetic, examples）
   - 确保与 Task 1.1 的 JSON 格式完全兼容

5. **创建 Models 目录结构并组织模型文件：** 
   - 在项目根目录下创建 `WordApp/Models/` 目录结构（如果不存在）
   - 将模型文件按功能组织（Word.swift, Tag.swift, TagTypes.swift）
   - 添加必要的导入语句（Foundation, Swift 标准库）
   - 为每个文件添加文件头注释（说明文件用途、创建日期等）
   - 考虑创建 `AnyCodable` 辅助类型来处理 tags 字典中的 Any 类型值（如果需要）

**重要约束：**
- 模型必须与 Task 1.1 的 JSON 格式完全兼容
- 模型设计必须考虑数据库操作需求（如可选字段处理、JSON 字符串解析）
- 使用 Swift 标准类型（String, Int, Bool, Array, Dictionary）
- 标签枚举必须支持 Codable，便于 JSON 转换
- 考虑未来扩展性，使用协议或泛型设计
- tags 字典的值类型需要支持多种类型（String, Int, Bool），考虑使用 AnyCodable 或枚举

**技术提示：**
- 对于 tags 字典中的 Any 类型值，可以使用 `AnyCodable` 包装类型或自定义 Codable 实现
- 可选字段使用 `?` 标记，确保与 JSON 格式的可选字段对应
- 使用 `CodingKeys` 枚举可以自定义 JSON 键名（如果需要）
- 考虑创建扩展（extension）来添加数据库操作相关的辅助方法（如从数据库行创建模型）

## Expected Output
- **主要交付物：** 
  - Swift 模型文件：
    - `WordApp/Models/Word.swift` - Word 结构体，实现 Codable
    - `WordApp/Models/Tag.swift` - Tag 结构体，实现 Codable
    - `WordApp/Models/TagTypes.swift` - 标签类型枚举，实现 Codable
  - 所有模型必须实现 Codable 协议，支持 JSON 序列化/反序列化
  - 模型文件包含完整的文档注释和类型定义
- **成功标准：** 
  - 所有模型文件已创建并实现 Codable 协议
  - Word 结构体包含所有必需字段，与 JSON 格式兼容
  - tags 字典支持多种值类型（String, Int, Bool）
  - 标签枚举已定义并实现 Codable
  - 自定义 Codable 实现正确处理复杂字段（tags 字典）
  - 所有文件包含完整的文档注释
  - 模型可以成功解析 Task 1.1 定义的 JSON 格式
- **文件位置：** 
  - `WordApp/Models/Word.swift`
  - `WordApp/Models/Tag.swift`
  - `WordApp/Models/TagTypes.swift`

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_01_数据架构与模型设计/Task_1_3_定义_Swift_数据模型_Codable.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

