---
task_ref: "Task 10.9 - 实现每日学习记录系统"
agent_assignment: "Agent_SwiftDeveloper_Data"
memory_log_path: ".apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_9_实现每日学习记录系统.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现每日学习记录系统

## Task Reference
Implementation Plan: **Task 10.9 - 实现每日学习记录系统** assigned to **Agent_SwiftDeveloper_Data**

## Context from Dependencies
This task depends on Task 10.1 Output (学习任务管理) implemented by Agent_SwiftDeveloper_UI and Task 5.2 Output (自评机制) implemented by Agent_SwiftDeveloper_UI:

**Integration Steps (complete in one response):**
1. Read `WordApp/Models/LearningTask.swift` to understand the LearningTask data model structure
2. Review `WordApp/Services/LearningTaskService.swift` to understand how learning tasks are managed
3. Examine `WordApp/Services/UserFeedbackService.swift` to understand how user feedback is recorded
4. Study `WordApp/Models/UserFeedback.swift` to understand the feedback data structure
5. Review `WordApp/Views/LearningView.swift` to understand where to integrate automatic recording

**Producer Output Summary:**
- **LearningTask (Task 10.1):** Learning task management system:
  - `LearningTask` model: id, deckId, dailyNewWordGoal, dailyReviewGoal, startDate, currentProgress, totalWords, isActive
  - `LearningTaskService`: create, update, delete, query learning tasks
  - Database table: `learning_tasks` (database version 6)
  - Learning tasks are associated with decks and track learning progress
- **UserFeedback (Task 5.2):** User feedback mechanism:
  - `UserFeedback` model: wordId, feedbackType (known/fuzzy/unknown), timestamp
  - `UserFeedbackService`: save, query user feedback
  - Database table: `user_feedback` (database version 2)
  - Feedback is recorded when user rates words during learning

**Integration Requirements:**
- Create `DailyLearningRecord` model to track daily learning data per learning task
- DailyLearningRecord must be associated with LearningTask (taskId)
- Automatically record newWordCount when new words are learned
- Automatically record reviewWordCount when words are reviewed
- Record study duration (minutes) based on learning start and end time
- Support querying learning records by date and date range
- Support querying word lists for a specific date (new words and review words)

**User Clarification Protocol:**
If the integration with learning flow is ambiguous after completing integration steps, ask User about:
- Whether to record study duration automatically or require manual start/stop
- How to handle learning sessions that span multiple days
- Whether to create a new record for each day or update existing record

## Objective
实现每日学习记录系统，自动记录每天的学习数据，包括新学单词数量、复习单词数量和学习时长。

## Detailed Instructions
完成以下所有子任务：

1. **创建每日学习记录数据模型：**
   - 创建 `WordApp/Models/DailyLearningRecord.swift` 文件
   - 定义 `DailyLearningRecord` 结构体（Codable, Identifiable, Equatable）
   - 包含以下字段：
     - `id: Int?` - 记录 ID（数据库主键）
     - `date: String` - 日期（ISO 8601 格式，YYYY-MM-DD）
     - `taskId: Int` - 学习任务 ID（外键，关联到 learning_tasks.id）
     - `newWordCount: Int` - 新学单词数量（默认 0）
     - `reviewWordCount: Int` - 复习单词数量（默认 0）
     - `studyDuration: Int` - 学习时长（分钟，默认 0）
     - `isCheckedIn: Bool` - 是否已打卡（默认 false）
     - `achievements: [String]` - 成就列表（JSON 格式存储，可选）
     - `createdAt: String` - 创建时间（ISO 8601 格式）
     - `updatedAt: String` - 更新时间（ISO 8601 格式）
   - 实现 `Codable` 协议，支持 JSON 序列化/反序列化
   - 实现数据库操作方法：
     - `toDatabaseRow() -> [String: Any]` - 转换为数据库行
     - `init(fromDatabaseRow:)` - 从数据库行创建

2. **扩展数据库 Schema：**
   - 在 `WordApp/Services/DatabaseService.swift` 中添加 `daily_learning_records` 表的创建逻辑
   - 表结构：
     - `id` INTEGER PRIMARY KEY AUTOINCREMENT
     - `date` TEXT NOT NULL（格式：YYYY-MM-DD）
     - `task_id` INTEGER NOT NULL（外键，关联到 learning_tasks.id）
     - `new_word_count` INTEGER NOT NULL DEFAULT 0
     - `review_word_count` INTEGER NOT NULL DEFAULT 0
     - `study_duration` INTEGER NOT NULL DEFAULT 0（分钟）
     - `is_checked_in` INTEGER NOT NULL DEFAULT 0（0=false, 1=true）
     - `achievements` TEXT（JSON 格式存储成就列表）
     - `created_at` TEXT NOT NULL
     - `updated_at` TEXT NOT NULL
   - 创建外键约束（关联到 learning_tasks.id）
   - 创建复合索引优化查询：`(date, task_id)`, `(task_id, date)`
   - **重要：更新数据库版本到版本 8**（当前版本是 7，参考审计报告）
   - 在迁移逻辑中添加版本 7 到 8 的迁移

3. **实现每日学习记录服务：**
   - 创建 `WordApp/Services/DailyLearningRecordService.swift` 文件
   - 实现 `DailyLearningRecordServiceProtocol` 协议：
     - `createOrUpdateRecord(date:taskId:newWordCount:reviewWordCount:studyDuration:)` - 创建或更新学习记录
     - `getRecord(date:taskId:)` - 获取指定日期的学习记录
     - `getRecords(taskId:startDate:endDate:)` - 获取日期范围内的学习记录
     - `getNewWords(date:taskId:)` - 获取某一天新学的单词列表
     - `getReviewWords(date:taskId:)` - 获取某一天复习的单词列表
     - `updateCheckInStatus(date:taskId:isCheckedIn:)` - 更新打卡状态
   - 使用单例模式或依赖注入
   - 使用 `@MainActor` 确保主线程操作
   - 使用 DatabaseService 执行数据库操作
   - 使用事务确保数据一致性

4. **实现自动记录功能：**
   - 在学习新词时，自动增加当天的 newWordCount：
     - 在 LearningView 中，当用户学习新词时，调用 `createOrUpdateRecord()` 方法
     - 增加 newWordCount（+1）
     - 使用 UPSERT 逻辑（如果记录存在则更新，否则创建）
   - 在复习时，自动增加当天的 reviewWordCount：
     - 在 ReviewRoundView 或 LearningView 中，当用户复习单词时，调用 `createOrUpdateRecord()` 方法
     - 增加 reviewWordCount（+1）
     - 使用 UPSERT 逻辑

5. **实现学习时长记录：**
   - 记录学习开始时间：
     - 在 LearningView 的 `onAppear` 中记录开始时间（使用 Date）
     - 存储开始时间到状态变量
   - 记录学习结束时间：
     - 在 LearningView 的 `onDisappear` 或学习完成时记录结束时间
     - 计算学习时长（分钟）：`studyDuration = (endTime - startTime) / 60`
     - 调用 `createOrUpdateRecord()` 更新 studyDuration
   - 处理学习会话中断：
     - 如果学习会话被中断，保存已记录的时长
     - 下次继续学习时，累加时长

6. **实现单词列表查询：**
   - 实现 `getNewWords(date:taskId:)` 方法：
     - 查询指定日期新学的单词
     - 使用 UserFeedback 表查询（timestamp 匹配日期，feedbackType 为首次反馈）
     - 返回单词列表（Word 数组）
   - 实现 `getReviewWords(date:taskId:)` 方法：
     - 查询指定日期复习的单词
     - 使用 UserFeedback 表查询（timestamp 匹配日期，feedbackType 为复习反馈）
     - 返回单词列表（Word 数组）

7. **集成到学习流程：**
   - 在 `LearningView` 中集成自动记录功能：
     - 在 `onAppear` 中记录学习开始时间
     - 在学习新词时（自评后），调用 `createOrUpdateRecord()` 增加 newWordCount
     - 在 `onDisappear` 中记录学习结束时间并更新 studyDuration
   - 在 `ReviewRoundView` 中集成自动记录功能：
     - 在复习单词时（自评后），调用 `createOrUpdateRecord()` 增加 reviewWordCount
     - 记录复习时长

**重要设计注意事项：**
- **术语统一：** 统一使用"词书"（Deck），不使用"单词本"
- **数据库版本：** 严格按照审计报告，使用数据库版本 8
- **日期格式：** 使用 ISO 8601 格式（YYYY-MM-DD）存储日期
- **自动记录：** 在学习新词和复习时自动创建或更新学习记录
- **学习时长：** 基于学习开始和结束时间计算，单位：分钟

## Expected Output
- **主要文件：**
  - `WordApp/Models/DailyLearningRecord.swift` - 每日学习记录数据模型
  - `WordApp/Services/DailyLearningRecordService.swift` - 每日学习记录服务
  - 更新了 `WordApp/Services/DatabaseService.swift` - 添加 daily_learning_records 表和迁移逻辑
  - 更新了 `WordApp/Views/LearningView.swift` - 集成自动记录功能
  - 更新了 `WordApp/Views/ReviewRoundView.swift` - 集成自动记录功能（如果已创建）
- **数据库 Schema 更新：**
  - `daily_learning_records` 表（包含所有必要字段、外键约束和复合索引）
  - 数据库版本升级：从版本 7 升级到版本 8
- **功能特性：**
  - 创建或更新学习记录功能
  - 自动记录新学单词数量
  - 自动记录复习单词数量
  - 学习时长记录功能
  - 单词列表查询功能（新学单词、复习单词）
  - 集成到学习流程（自动记录）
- **成功标准：**
  - 代码可以编译运行
  - 可以自动创建和更新学习记录
  - 新学单词和复习单词数量正确记录
  - 学习时长正确计算和记录
  - 可以查询指定日期的学习记录和单词列表

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_9_实现每日学习记录系统.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

