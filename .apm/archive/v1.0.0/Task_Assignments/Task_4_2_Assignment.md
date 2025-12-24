---
task_ref: "Task 4.2 - 实现数据库导入逻辑"
agent_assignment: "Agent_IntegrationEngineer"
memory_log_path: ".apm/Memory/Phase_04_数据导入功能/Task_4_2_实现数据库导入逻辑.md"
execution_type: "multi-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现数据库导入逻辑

## Task Reference
Implementation Plan: **Task 4.2 - 实现数据库导入逻辑** assigned to **Agent_IntegrationEngineer**

## Context from Dependencies
This task depends on Task 4.1 Output (JSON parsing service) and Task 3.3 Output by Agent_SwiftDeveloper_Data (database service layer):

**Integration Steps (complete in one response):**
1. Read and review `WordApp/Services/JSONImportService.swift` to understand the JSON parsing service implementation, including the import methods, error handling, and progress callback mechanism
2. Study and analyze `WordApp/Services/DatabaseService.swift` to understand the database service layer, including CRUD operations, transaction handling, and tag association methods
3. Examine `WordApp/Services/WordRepository.swift` to understand the Repository pattern implementation and how it wraps DatabaseService
4. Review the database schema in `.apm/Data/schema.sql` to understand the table structure (words, tags, word_tags) and relationships

**Task 4.1 Output Summary:**
- **JSONImportService class**: Located at `WordApp/Services/JSONImportService.swift`
- **Key functionality**: 
  - `importFromFile(filePath:progressCallback:)` - Import from file path, returns `Result<[Word], ImportError>`
  - `importFromURL(url:progressCallback:)` - Import from URL
  - `importFromData(data:progressCallback:)` - Import from Data
  - Progress callback: `(Double, String) -> Void` - Progress percentage (0.0-1.0) and status description
- **Error handling**: ImportError enum with user-friendly Chinese error messages
- **Data validation**: Uses Word.validate() method to validate each word
- **Output format**: Returns Result<[Word], ImportError>, providing type-safe result handling

**Task 3.3 Output Summary:**
- **DatabaseService class**: Located at `WordApp/Services/DatabaseService.swift`
- **Key functionality**:
  - `insertWord(_ word: Word) throws -> Int64` - Insert word, returns word ID
  - `getWord(id: Int64) throws -> Word?` - Get word by ID
  - `getAllWords() throws -> [Word]` - Get all words
  - `updateWord(_ word: Word) throws` - Update word
  - `deleteWord(id: Int64) throws` - Delete word
  - `getWordsByTag(type: String, value: String) throws -> [Word]` - Query by tag
  - `getWordsByTags(tags: [String: [String]]) throws -> [Word]` - Multi-dimensional tag query
- **Transaction support**: All operations use transactions (`try connection.transaction { ... }`)
- **Tag association**: `insertWordTags()` and `deleteWordTags()` helper methods
- **Error handling**: DatabaseError enum, all methods use throws

**Integration Requirements:**
- Database import logic should integrate JSONImportService and DatabaseService/WordRepository
- Must use transactions to ensure data consistency during batch operations
- Batch insert size: 100-500 records for performance optimization
- Data deduplication: Merge same words (by word field), merge tags, keep highest frequency
- Tag association: Correctly insert into word_tags association table
- Conflict handling: Update existing data or skip, with conflict information recording
- Import result statistics: Success count, failure count, warning messages

**Usage Patterns:**
- Call JSONImportService to parse JSON and get Word array
- Use WordRepository.insertWord() or DatabaseService.insertWord() to insert words
- Use transactions for batch operations
- Handle errors from both JSONImportService and DatabaseService
- Provide progress updates during import process

**Constraints/Limitations:**
- DatabaseService uses throws for error handling, JSONImportService uses Result type
- Need to convert between Result and throws error handling patterns
- Batch operations must be optimized for performance (100-500 records per batch)
- Tag association requires inserting into word_tags table for each word's tags

**User Clarification Protocol:**
If the integration approach between JSONImportService (Result type) and DatabaseService (throws) is ambiguous, ask User about the preferred error handling pattern (convert Result to throws or vice versa).

## Objective
实现将解析后的 JSON 数据导入到 SQLite 数据库的逻辑，支持批量插入、去重、标签关联和冲突处理。

## Detailed Instructions
完成以下步骤，按顺序执行。**AWAIT USER CONFIRMATION** before proceeding to each subsequent step.

1. **实现批量插入逻辑：** 
   - 在 JSONImportService 中添加 `importToDatabase(words: [Word], repository: WordRepository, progressCallback: ProgressCallback?)` 方法
   - 或创建独立的 `DatabaseImportService.swift` 文件
   - 实现批量插入逻辑：
     - 将单词数组分批处理（每批 100-500 条）
     - 使用事务处理（通过 DatabaseService 或 WordRepository）
     - 对每批单词调用 `repository.insertWord()` 或 `databaseService.insertWord()`
     - 处理插入错误（记录失败单词，继续处理其他单词）
   - 优化性能：
     - 使用批量事务（一次事务处理多个单词）
     - 减少数据库往返次数
     - 使用进度回调报告批量插入进度
   - 处理插入错误：
     - 捕获并记录每个单词的插入错误
     - 继续处理其他单词，不因单个错误而停止
     - 返回详细的错误信息

2. **实现数据去重逻辑：** 
   - 实现相同单词合并逻辑（按 word 字段去重）：
     - 在导入前，查询数据库中已存在的单词（使用 `repository.getWord(id:)` 或按 word 查询）
     - 对于重复的单词，合并标签（合并 tags 字典）
     - 保留最高频率数据（比较 frequency，保留较大的值）
     - 合并其他字段（pos, meanings, examples 等）
   - 实现去重策略：
     - 在内存中先对导入的单词数组去重（相同 word 的单词合并）
     - 然后与数据库中的单词去重（查询已存在的单词）
   - 合并标签逻辑：
     - 对于 year 标签：合并年份数组（去重后合并）
     - 对于 question_type 标签：合并题型数组（去重后合并）
     - 对于其他数组标签：类似处理
     - 对于布尔标签（is_high_frequency）：保留 true 值（如果任一为 true）

3. **实现标签关联导入：** 
   - 实现 word_tags 关联表数据插入：
     - 对于每个单词的每个标签，创建关联记录
     - 使用 DatabaseService 的 `insertWordTags()` 方法（如果存在）
     - 或直接使用 SQL 插入 word_tags 表
   - 标签关联逻辑：
     - 遍历每个单词的 tags 字典
     - 对于每个标签类型（如 year, question_type），遍历标签值数组
     - 为每个标签值创建 word_tags 记录（word_id, tag_id, value）
     - 需要先查询或创建 tags 表中的标签记录（获取 tag_id）
   - 使用事务确保一致性：
     - 标签关联插入与单词插入在同一事务中
     - 如果标签关联失败，回滚整个单词的插入

4. **实现导入冲突处理：** 
   - 实现已存在数据的更新策略：
     - 检测冲突：查询数据库中是否已存在相同 word 的单词
     - 更新策略选项：
       - **更新模式**：更新已存在单词的频率、标签等信息
       - **跳过模式**：跳过已存在的单词，不更新
     - 提供冲突处理选项参数（如 `conflictResolution: ConflictResolution` 枚举）
   - 实现更新逻辑：
     - 如果选择更新：调用 `repository.updateWord()` 更新单词信息
     - 合并标签（使用去重逻辑）
     - 更新频率（保留最高值）
     - 更新其他字段（pos, meanings, examples 等）
   - 记录冲突信息：
     - 记录每个冲突的单词和冲突类型
     - 在导入结果中返回冲突信息

5. **实现导入结果统计：** 
   - 创建 ImportResult 结构体：
     ```swift
     struct ImportResult {
         let totalWords: Int
         let successCount: Int
         let failureCount: Int
         let skippedCount: Int
         let updatedCount: Int
         let errors: [ImportError]
         let warnings: [String]
         let conflicts: [WordConflict]
     }
     ```
   - 实现导入结果统计：
     - 统计成功导入的单词数量
     - 统计失败的单词数量（插入错误）
     - 统计跳过的单词数量（冲突处理选择跳过）
     - 统计更新的单词数量（冲突处理选择更新）
     - 收集所有错误信息
     - 收集警告信息（如标签合并、频率更新等）
     - 收集冲突信息
   - 返回 ImportResult 结构体，包含详细的统计信息

**重要约束：**
- 必须使用事务处理，确保数据一致性
- 批量插入必须优化性能（批量大小：100-500 条）
- 数据去重必须合并相同单词，合并标签
- 标签关联必须正确插入 word_tags 关联表
- 导入冲突处理策略：更新已存在数据或跳过
- 需要处理 JSONImportService（Result 类型）和 DatabaseService（throws）之间的错误处理转换

**技术提示：**
- 可以使用 WordRepository 或直接使用 DatabaseService
- 使用事务确保批量操作的原子性
- 对于去重，可以先在内存中处理，减少数据库查询
- 标签关联需要先查询 tags 表获取 tag_id
- 进度回调应该报告批量插入、去重、标签关联等各个阶段的进度

## Expected Output
- **主要交付物：** 
  - 数据库导入功能（集成到 JSONImportService 或独立的 DatabaseImportService）
  - 批量插入、去重、标签关联和冲突处理逻辑
  - 导入结果统计功能
- **成功标准：** 
  - 批量插入逻辑可以高效处理大量单词（100-500 条/批）
  - 数据去重逻辑可以正确合并相同单词和标签
  - 标签关联可以正确插入 word_tags 关联表
  - 导入冲突处理支持更新和跳过两种策略
  - 导入结果统计提供详细的统计信息
  - 所有操作使用事务，确保数据一致性
- **文件位置：** 
  - `WordApp/Services/JSONImportService.swift`（扩展）或 `WordApp/Services/DatabaseImportService.swift`（新建）

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_04_数据导入功能/Task_4_2_实现数据库导入逻辑.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

