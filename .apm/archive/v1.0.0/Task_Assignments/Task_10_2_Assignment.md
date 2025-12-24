---
task_ref: "Task 10.2 - 实现学习进度追踪系统"
agent_assignment: "Agent_SwiftDeveloper_Data"
memory_log_path: ".apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_2_实现学习进度追踪系统.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现学习进度追踪系统

## Task Reference
Implementation Plan: **Task 10.2 - 实现学习进度追踪系统** assigned to **Agent_SwiftDeveloper_Data**

## Context from Dependencies
This task depends on Task 10.1 Output (学习任务管理) implemented by Agent_SwiftDeveloper_UI and Task 6.1 Output (SM-2 算法) implemented by Agent_AlgorithmEngineer_Core:

**Integration Steps (complete in one response):**
1. Read `WordApp/Models/LearningTask.swift` to understand the LearningTask data model structure
2. Review `WordApp/Services/LearningTaskService.swift` to understand how learning tasks are managed
3. Examine `WordApp/Services/DatabaseService.swift` to understand the database structure and how to create new tables
4. Study `WordApp/Services/SM2Algorithm.swift` to understand how familiarityLevel is calculated and updated
5. Review `WordApp/Models/Word.swift` to understand the familiarityLevel field in Word model

**Producer Output Summary:**
- **LearningTask (Task 10.1):** Learning task management system:
  - `LearningTask` model: id, deckId, dailyNewWordGoal, dailyReviewGoal, startDate, currentProgress, totalWords, isActive, createdAt, updatedAt
  - `LearningTaskService`: create, update, delete, query learning tasks
  - Database table: `learning_tasks` (database version 6)
  - Learning tasks are associated with decks (Deck)
- **SM-2 Algorithm (Task 6.1):** SM-2 algorithm implementation:
  - `familiarityLevel: Int` (0-5) - stored in Word model
  - `SM2Algorithm.updateWordAfterReview(word:feedback:)` - updates familiarityLevel based on user feedback
  - Familiarity level calculation: known (+1), fuzzy (+0), unknown (-1)
  - Algorithm updates Word.familiarityLevel in database

**Integration Requirements:**
- Create `WordLearningRecord` model to track learning progress per word per deck
- WordLearningRecord must be associated with both word (Word) and deck (Deck)
- Calculate memoryLevel from familiarityLevel: memoryLevel = (familiarityLevel / 5) * 100
- Create `word_learning_records` table in database (version 7)
- Integrate with SM-2 algorithm to update familiarityLevel when words are reviewed
- Support learning progress statistics: words learned count, words mastered count, total words count

**User Clarification Protocol:**
If the integration with SM-2 algorithm is ambiguous after completing integration steps, ask User about:
- Whether to update WordLearningRecord.familiarityLevel directly or use Word.familiarityLevel
- How to handle cases where a word has different familiarityLevel in different decks
- Whether to create WordLearningRecord automatically when a word is first learned in a deck

## Objective
实现单词学习记录系统，追踪每个单词在特定词书中的学习状态、记忆度和复习历史。

## Detailed Instructions
完成以下所有子任务：

1. **创建单词学习记录数据模型：**
   - 创建 `WordApp/Models/WordLearningRecord.swift` 文件
   - 定义 `WordLearningRecord` 结构体（Codable, Identifiable, Equatable）
   - 包含以下字段：
     - `id: Int?` - 记录 ID（数据库主键）
     - `wordId: Int` - 单词 ID（外键，关联到 words.id）
     - `deckId: Int` - 词书 ID（外键，关联到 decks.id）
     - `familiarityLevel: Int` - 熟悉度等级（0-5，默认 0）
     - `memoryLevel: Int` - 记忆度（0-100，基于 familiarityLevel 计算）
     - `lastReviewedAt: String?` - 最后复习时间（ISO 8601 格式，可选）
     - `reviewCount: Int` - 复习次数（默认 0）
     - `isMastered: Bool` - 是否已掌握（默认 false）
     - `createdAt: String` - 创建时间（ISO 8601 格式）
     - `updatedAt: String` - 更新时间（ISO 8601 格式）
   - 实现 `Codable` 协议，支持 JSON 序列化/反序列化
   - 实现数据库操作方法：
     - `toDatabaseRow() -> [String: Any]` - 转换为数据库行
     - `init(fromDatabaseRow:)` - 从数据库行创建

2. **扩展数据库 Schema：**
   - 在 `WordApp/Services/DatabaseService.swift` 中添加 `word_learning_records` 表的创建逻辑
   - 表结构：
     - `id` INTEGER PRIMARY KEY AUTOINCREMENT
     - `word_id` INTEGER NOT NULL（外键，关联到 words.id）
     - `deck_id` INTEGER NOT NULL（外键，关联到 decks.id）
     - `familiarity_level` INTEGER NOT NULL DEFAULT 0
     - `memory_level` INTEGER NOT NULL DEFAULT 0
     - `last_reviewed_at` TEXT
     - `review_count` INTEGER NOT NULL DEFAULT 0
     - `is_mastered` INTEGER NOT NULL DEFAULT 0（0=false, 1=true）
     - `created_at` TEXT NOT NULL
     - `updated_at` TEXT NOT NULL
   - 创建外键约束（关联到 words.id 和 decks.id）
   - 创建复合索引优化查询：`(word_id, deck_id)`, `(deck_id, familiarity_level)`, `(deck_id, memory_level)`
   - **重要：更新数据库版本到版本 7**（当前版本是 6，参考审计报告）
   - 在迁移逻辑中添加版本 6 到 7 的迁移

3. **实现单词学习记录服务：**
   - 创建 `WordApp/Services/WordLearningRecordService.swift` 文件
   - 实现 `WordLearningRecordServiceProtocol` 协议：
     - `createLearningRecord(wordId:deckId:)` - 创建学习记录
     - `updateLearningRecord(_:)` - 更新学习记录
     - `getLearningRecord(wordId:deckId:)` - 获取指定单词在指定词书中的学习记录
     - `getLearningRecords(deckId:)` - 获取词书中所有单词的学习记录
     - `getLearningRecords(wordId:)` - 获取单词在所有词书中的学习记录
     - `deleteLearningRecord(id:)` - 删除学习记录
   - 使用单例模式或依赖注入
   - 使用 `@MainActor` 确保主线程操作
   - 使用 DatabaseService 执行数据库操作
   - 使用事务确保数据一致性

4. **实现记忆度计算：**
   - 在 `WordLearningRecordService` 中实现记忆度计算逻辑
   - 实现 `calculateMemoryLevel(familiarityLevel:)` 方法：
     - 输入：熟悉度等级（0-5）
     - 计算：memoryLevel = (familiarityLevel / 5) * 100
     - 返回：记忆度（0-100）
   - 在创建或更新学习记录时，自动计算并更新 memoryLevel
   - **术语说明：** "记忆度"（memoryLevel, 0-100）基于"熟悉度"（familiarityLevel, 0-5）计算

5. **实现学习进度统计：**
   - 在 `WordLearningRecordService` 中实现统计功能：
     - `getWordsLearnedCount(deckId:)` - 计算已背单词数（有学习记录的单词数量）
     - `getWordsMasteredCount(deckId:)` - 计算已掌握单词数（isMastered = true 的数量）
     - `getTotalWordsCount(deckId:)` - 获取总单词数（从 DeckService 获取）
     - `getLearningProgress(deckId:)` - 获取学习进度（返回结构体包含已背、已掌握、总数）
   - 使用数据库查询统计，优化查询性能（使用索引）
   - 支持按词书统计

6. **集成到学习流程：**
   - 在学习新词时，自动创建学习记录：
     - 调用 `createLearningRecord(wordId:deckId:)` 方法
     - 设置 familiarityLevel = 0（初始值）
     - 设置 memoryLevel = 0（初始值）
   - 在复习时，自动更新学习记录：
     - 调用 SM-2 算法更新 familiarityLevel（使用 `SM2Algorithm.updateWordAfterReview()`）
     - 从 Word 模型获取更新后的 familiarityLevel
     - 计算 memoryLevel = (familiarityLevel / 5) * 100
     - 更新 lastReviewedAt 和 reviewCount
     - 如果 familiarityLevel >= 5，设置 isMastered = true
     - 调用 `updateLearningRecord(_:)` 方法保存
   - 集成到 LearningView 和 ReviewRoundView（在自评后调用更新逻辑）

**重要设计注意事项：**
- **术语统一：** 统一使用"词书"（Deck），不使用"单词本"
- **数据库版本：** 严格按照审计报告，使用数据库版本 7
- **记忆度计算：** memoryLevel = (familiarityLevel / 5) * 100，范围 0-100
- **数据模型：** WordLearningRecord 关联到 word 和 deck，支持一个单词在多个词书中有不同的学习记录
- **集成 SM-2：** 使用 SM2Algorithm 更新 familiarityLevel，然后计算 memoryLevel

## Expected Output
- **主要文件：**
  - `WordApp/Models/WordLearningRecord.swift` - 单词学习记录数据模型
  - `WordApp/Services/WordLearningRecordService.swift` - 单词学习记录服务
  - 更新了 `WordApp/Services/DatabaseService.swift` - 添加 word_learning_records 表和迁移逻辑
- **数据库 Schema 更新：**
  - `word_learning_records` 表（包含所有必要字段、外键约束和复合索引）
  - 数据库版本升级：从版本 6 升级到版本 7
- **功能特性：**
  - 创建学习记录功能
  - 更新学习记录功能（集成 SM-2 算法）
  - 记忆度计算功能（基于熟悉度等级）
  - 学习进度统计功能（已背单词数、已掌握单词数、总单词数）
  - 集成到学习流程（自动创建和更新学习记录）
- **成功标准：**
  - 代码可以编译运行
  - 可以创建和更新学习记录
  - 记忆度计算正确（基于熟悉度等级）
  - 学习进度统计正确
  - 集成到学习流程后，学习记录自动更新

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_2_实现学习进度追踪系统.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

