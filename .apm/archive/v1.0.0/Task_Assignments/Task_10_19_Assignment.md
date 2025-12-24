---
task_ref: "Task 10.19 - 实现学习统计服务"
agent_assignment: "Agent_SwiftDeveloper_Data"
memory_log_path: ".apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_19_实现学习统计服务.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现学习统计服务

## Task Reference
Implementation Plan: **Task 10.19 - 实现学习统计服务** assigned to **Agent_SwiftDeveloper_Data**

## Context from Dependencies
This task depends on Task 10.2 Output (学习进度追踪系统) implemented by Agent_SwiftDeveloper_Data, Task 10.10 Output (打卡系统) implemented by Agent_SwiftDeveloper_Data, and Task 5.2 Output (自评机制) implemented by Agent_SwiftDeveloper_UI:

**Integration Steps (complete in one response):**
1. Read `WordApp/Services/WordLearningRecordService.swift` to understand how to query learning records
2. Review `WordApp/Models/WordLearningRecord.swift` to understand the data model and isMastered field
3. Examine `WordApp/Services/CheckInService.swift` to understand how to get consecutive days
4. Study `WordApp/Services/UserFeedbackService.swift` to understand how to query user feedback records
5. Review `WordApp/Models/UserFeedback.swift` to understand the feedback data structure

**Producer Output Summary:**
- **WordLearningRecord (Task 10.2):** Learning progress tracking system:
  - `WordLearningRecord` model: wordId, deckId, familiarityLevel, memoryLevel, isMastered
  - `WordLearningRecordService`: query learning records, get words learned count, get words mastered count
  - Database table: `word_learning_records` (database version 7)
- **CheckInService (Task 10.10):** Check-in system:
  - `getConsecutiveDays(taskId:)` - Get consecutive check-in days (real-time calculation)
  - `getTotalDays(taskId:)` - Get total check-in days
  - Database table: `check_in_records` (database version 8)
- **UserFeedback (Task 5.2):** User feedback mechanism:
  - `UserFeedback` model: wordId, feedbackType, timestamp
  - `UserFeedbackService`: query user feedback records
  - Database table: `user_feedback` (database version 2)

**Integration Requirements:**
- Create LearningStatistics data model with wordsSeenCount, wordsLearnedCount, wordsRememberedCount, consecutiveDays
- Implement statistics methods that query from WordLearningRecord, UserFeedback, and CheckInService
- Support statistics per learning task (if associated with task)
- Real-time calculation based on existing data queries
- Optimize query performance using indexes

**User Clarification Protocol:**
If the statistics calculation logic is ambiguous after completing integration steps, ask User about:
- Whether "见过" should include words with any feedback or only words with learning records
- How to handle words that appear in multiple decks (count once or multiple times)
- Whether statistics should be cached or always calculated in real-time

## Objective
实现学习统计服务，统计见过、学过、记住了的单词数量和坚持天数，为"我的"界面提供数据支持。

## Detailed Instructions
完成以下所有子任务：

1. **创建学习统计数据模型：**
   - 创建 `WordApp/Models/LearningStatistics.swift` 文件
   - 定义 `LearningStatistics` 结构体（Codable, Equatable）：
     - `wordsSeenCount: Int` - 见过(词)数量（有学习记录的单词数量）
     - `wordsLearnedCount: Int` - 学过(词)数量（有自评记录的单词数量）
     - `wordsRememberedCount: Int` - 记住了(词)数量（已掌握的单词数量）
     - `consecutiveDays: Int` - 坚持天数（连续打卡天数）
   - 实现 `Codable` 协议，支持 JSON 序列化/反序列化

2. **实现学习统计服务：**
   - 创建 `WordApp/Services/LearningStatisticsService.swift` 文件
   - 实现 `LearningStatisticsServiceProtocol` 协议：
     - `getWordsSeenCount(taskId:)` - 获取见过词数
     - `getWordsLearnedCount(taskId:)` - 获取学过词数
     - `getWordsRememberedCount(taskId:)` - 获取记住词数
     - `getConsecutiveDays(taskId:)` - 获取坚持天数
     - `getLearningStatistics(taskId:)` - 获取所有统计信息
   - 使用单例模式或依赖注入
   - 使用 `@MainActor` 确保主线程操作
   - 注入 WordLearningRecordService, CheckInService, UserFeedbackService 依赖

3. **实现见过词数统计：**
   - 实现 `getWordsSeenCount(taskId:)` 方法：
     - 查询有学习记录的单词数量
     - 从 WordLearningRecord 或 UserFeedback 查询（有任一记录即算见过）
     - 如果提供了 taskId，只统计该学习任务关联的词书中的单词
     - 去重处理（同一个单词只计数一次）
     - 使用数据库查询统计（使用 COUNT 和 DISTINCT）
     - 返回统计结果

4. **实现学过词数统计：**
   - 实现 `getWordsLearnedCount(taskId:)` 方法：
     - 查询有自评记录的单词数量
     - 从 UserFeedback 查询（有自评记录即算学过）
     - 如果提供了 taskId，只统计该学习任务关联的词书中的单词
     - 去重处理（同一个单词只计数一次）
     - 使用数据库查询统计
     - 返回统计结果

5. **实现记住词数统计：**
   - 实现 `getWordsRememberedCount(taskId:)` 方法：
     - 查询已掌握的单词数量
     - 从 WordLearningRecord 查询（isMastered = true 或 familiarityLevel >= 5）
     - 或从 Word 表查询（is_mastered = true）
     - 如果提供了 taskId，只统计该学习任务关联的词书中的单词
     - 去重处理
     - 使用数据库查询统计
     - 返回统计结果

6. **实现坚持天数统计：**
   - 实现 `getConsecutiveDays(taskId:)` 方法：
     - 从 CheckInService 获取连续打卡天数
     - 调用 `CheckInService.getConsecutiveDays(taskId:)` 方法
     - 返回连续打卡天数

7. **实现综合统计：**
   - 实现 `getLearningStatistics(taskId:)` 方法：
     - 调用所有统计方法：
       - getWordsSeenCount
       - getWordsLearnedCount
       - getWordsRememberedCount
       - getConsecutiveDays
     - 创建 LearningStatistics 对象
     - 返回所有统计信息
   - 使用异步查询（async/await）
   - 可以并行查询多个统计（使用 TaskGroup 或 async let）

8. **优化查询性能：**
   - 使用索引优化统计查询：
     - 确保 word_learning_records 表有适当的索引
     - 确保 user_feedback 表有适当的索引
     - 确保 check_in_records 表有适当的索引
   - 考虑缓存统计结果（可选）：
     - 使用内存缓存（@State 或缓存字典）
     - 设置缓存过期时间（如 1 分钟）
     - 在数据更新时清除缓存

**重要设计注意事项：**
- **术语统一：** 统一使用"词书"（Deck），不使用"单词本"
- **统计定义：**
  - 见过(词)：有学习记录的单词（WordLearningRecord 或 UserFeedback）
  - 学过(词)：有自评记录的单词（UserFeedback）
  - 记住了(词)：已掌握的单词（isMastered = true 或 familiarityLevel >= 5）
  - 坚持天数：连续打卡天数（从 CheckInService 获取）
- **实时计算：** 统计必须实时计算，基于现有数据查询
- **性能优化：** 使用索引和缓存优化查询性能

## Expected Output
- **主要文件：**
  - `WordApp/Models/LearningStatistics.swift` - 学习统计数据模型
  - `WordApp/Services/LearningStatisticsService.swift` - 学习统计服务
- **功能特性：**
  - 见过词数统计功能
  - 学过词数统计功能
  - 记住词数统计功能
  - 坚持天数统计功能
  - 综合统计功能（返回所有统计信息）
  - 查询性能优化（使用索引和缓存）
- **成功标准：**
  - 代码可以编译运行
  - 可以统计见过、学过、记住了的单词数量
  - 可以获取连续打卡天数
  - 统计结果准确（基于实际数据查询）
  - 查询性能满足要求（<100ms）

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_19_实现学习统计服务.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

