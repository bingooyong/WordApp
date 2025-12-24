---
task_ref: "Task 4.1 - 实现 JSON 解析服务"
agent_assignment: "Agent_IntegrationEngineer"
memory_log_path: ".apm/Memory/Phase_04_数据导入功能/Task_4_1_实现_JSON_解析服务.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现 JSON 解析服务

## Task Reference
Implementation Plan: **Task 4.1 - 实现 JSON 解析服务** assigned to **Agent_IntegrationEngineer**

## Context from Dependencies
基于 Phase 1 和 Phase 3 的输出，使用以下关键资源：

**Task 1.1 输出参考（Agent_DataArchitect）：**
- JSON 格式规范文档：`docs/data_format_specification.md`
- JSON 根结构：words 数组 + metadata 对象
- 单词对象字段：word, frequency, tags, pos, meanings, phonetic, examples, is_mastered
- 标签体系结构：tags 对象采用键值对形式，键为标签类型，值为标签值数组
- Metadata 结构：generated_at, total_words, tag_schema
- 完整的示例 JSON 在格式规范文档中（第 200-250 行左右）

**Task 3.2 输出参考（Agent_SwiftDeveloper_Data）：**
- Swift 数据模型：`WordApp/Models/Word.swift`, `WordApp/Models/Tag.swift`, `WordApp/Models/TagTypes.swift`
- 所有模型实现 Codable 协议，支持 JSON 序列化/反序列化
- 模型包含验证逻辑（validate() 方法）

**重要说明：**
- Phase 2（数据生成脚本）已被跳过，目前没有实际的 JSON 数据文件
- 可以使用 `docs/data_format_specification.md` 中的示例 JSON 创建测试数据文件
- 或者创建一个简单的测试 JSON 文件用于开发和测试

## Objective
实现 JSON 文件解析服务，支持从符合 Task 1.1 规范的 JSON 文件中读取和解析单词数据，转换为 Swift 模型。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **创建 JSONImportService.swift：** 
   - 在 `WordApp/Services/` 目录下创建 `JSONImportService.swift` 文件
   - 创建 JSONImportService 类，实现 JSON 文件读取和解析功能
   - 使用 FileManager 读取文件（`FileManager.default.contents(atPath:)` 或 `Data(contentsOf:)`）
   - 添加必要的导入语句（Foundation）
   - 定义错误类型（ImportError 枚举），包含文件读取错误、JSON 解析错误、格式验证错误等

2. **实现 JSON 到 Swift 模型转换：** 
   - 定义 JSON 根结构模型（WordImportData）：
     ```swift
     struct WordImportData: Codable {
         let words: [Word]
         let metadata: Metadata
     }
     
     struct Metadata: Codable {
         let generated_at: String
         let total_words: Int
         let tag_schema: [String: Any]?
     }
     ```
   - 使用 Codable 解码 JSON 数据，转换为 Word 数组
   - 处理解码错误（DecodingError）：
     - 类型不匹配错误
     - 缺失键错误
     - 数据损坏错误
   - 将解码错误转换为友好的错误信息
   - 返回 Result<[Word], ImportError> 类型

3. **实现数据验证：** 
   - 实现格式验证（检查 JSON 结构）：
     - 检查根对象是否包含 words 和 metadata
     - 检查 words 是否为数组
     - 检查 metadata 是否包含必需字段
   - 实现必填字段检查（word, frequency 等）：
     - 遍历所有单词，检查必填字段是否存在
     - 使用 Word.validate() 方法验证每个单词
     - 收集所有验证错误
   - 验证失败时返回错误：
     - 返回 ImportError.validationFailed，包含错误详情
     - 提供详细的错误信息（哪些单词、哪些字段验证失败）

4. **实现错误处理：** 
   - 实现解析错误处理：
     - JSON 语法错误（使用 JSONDecoder 捕获）
     - 格式错误（结构不符合规范）
     - 编码错误（UTF-8 编码问题）
   - 提供友好的错误提示：
     - 将技术错误转换为用户友好的中文错误信息
     - 提供错误位置信息（行号、字段名）
     - 提供错误解决建议
   - 使用 Result 类型返回结果：
     - `Result<[Word], ImportError>`
     - 成功时返回 Word 数组
     - 失败时返回 ImportError

5. **添加进度回调：** 
   - 实现进度回调机制：
     - 定义进度回调类型：`typealias ProgressCallback = (Double, String) -> Void`
     - 参数：进度百分比（0.0-1.0）和当前状态描述（"读取文件中"、"解析 JSON"、"验证数据"等）
   - 支持大文件导入时显示进度：
     - 文件读取进度（基于文件大小）
     - JSON 解析进度（基于单词数量）
     - 数据验证进度（基于验证的单词数量）
   - 使用闭包或 Combine 实现进度回调
   - 计算文件读取和解析进度：
     - 文件读取：基于已读取字节数 / 总字节数
     - JSON 解析：基于已解析单词数 / 总单词数
     - 数据验证：基于已验证单词数 / 总单词数

**重要约束：**
- JSON 格式必须符合 Task 1.1 的规范（Agent_DataArchitect 设计）
- 必须使用 Codable 协议进行解码
- 数据验证必须检查必填字段和格式
- 错误处理必须友好，提供清晰的错误信息
- 大文件导入必须支持进度回调

**测试数据说明：**
- 由于 Phase 2 被跳过，可以创建一个简单的测试 JSON 文件用于开发
- 测试 JSON 文件应包含 3-5 个单词示例，符合 Task 1.1 的格式规范
- 可以参考 `docs/data_format_specification.md` 中的示例 JSON（第 200-250 行）
- 测试文件可以保存在 `WordApp/Data/test_words.json` 或项目根目录

## Expected Output
- **主要交付物：** 
  - `WordApp/Services/JSONImportService.swift` 文件
  - JSON 解析功能，支持 Codable 解码
  - 数据验证和错误处理
  - 进度回调支持
- **成功标准：** 
  - JSONImportService 类可以成功读取和解析 JSON 文件
  - 可以正确解码符合 Task 1.1 规范的 JSON 数据
  - 数据验证功能可以检查必填字段和格式
  - 错误处理提供友好的中文错误信息
  - 进度回调可以正确报告导入进度
  - 所有功能在 Xcode 项目中可以正常编译
- **文件位置：** `WordApp/Services/JSONImportService.swift`

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_04_数据导入功能/Task_4_1_实现_JSON_解析服务.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

