---
task_ref: "Task 10.6 - 实现复习数量智能计算"
agent_assignment: "Agent_AlgorithmEngineer_Core"
memory_log_path: ".apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_6_实现复习数量智能计算.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现复习数量智能计算

## Task Reference
Implementation Plan: **Task 10.6 - 实现复习数量智能计算** assigned to **Agent_AlgorithmEngineer_Core**

## Context from Dependencies
This task depends on Task 10.2 Output (学习进度追踪系统) implemented by Agent_SwiftDeveloper_Data and Task 6.2 Output (复习调度系统) implemented by Agent_AlgorithmEngineer_Core:

**Integration Steps (complete in one response):**
1. Read `WordApp/Services/WordLearningRecordService.swift` to understand how learning records are queried and how memory levels are calculated
2. Review `WordApp/Models/WordLearningRecord.swift` to understand the data model structure
3. Examine `WordApp/Services/ReviewScheduler.swift` to understand the current review queue generation logic
4. Study `WordApp/Models/Word.swift` to understand the next_review_time field and how it's used for review scheduling
5. Review `WordApp/Models/LearningTask.swift` to understand the LearningTask structure and where to add dailyReviewLimit field

**Producer Output Summary:**
- **WordLearningRecord (Task 10.2):** Learning progress tracking system:
  - `WordLearningRecord` model: wordId, deckId, familiarityLevel, memoryLevel, lastReviewedAt, reviewCount, isMastered
  - `WordLearningRecordService`: query learning records by deck, calculate memory levels
  - Database table: `word_learning_records` (database version 7)
  - Learning records track learning progress per word per deck
- **ReviewScheduler (Task 6.2):** Review scheduling system:
  - `generateReviewQueue(beforeDate:)` - Generate review queue based on next_review_time
  - `sortByPriority(_:)` - Sort words by urgency and familiarity
  - Current implementation queries words where next_review_time <= beforeDate

**Integration Requirements:**
- Optimize `getTodayReviewCount()` method in ReviewScheduler to dynamically calculate review count
- Implement `predictReviewCount(taskId:date:)` method to predict review count for future dates
- Add `dailyReviewLimit` field to LearningTask model
- Implement review task allocation logic when review count exceeds daily limit
- Update ReviewPlanService to use prediction functionality

**User Clarification Protocol:**
If the review count calculation logic is ambiguous after completing integration steps, ask User about:
- How to handle words that need review but exceed daily limit (postpone to next day vs show warning)
- Whether dailyReviewLimit should be per learning task or global setting
- How to prioritize words when allocating limited review slots

## Objective
优化复习调度系统，实现复习数量的智能计算和预测，支持每日复习上限设置。

## Detailed Instructions
完成以下所有子任务：

1. **优化复习数量计算：**
   - 在 `WordApp/Services/ReviewScheduler.swift` 中优化 `getTodayReviewCount()` 方法
   - 方法签名：`func getTodayReviewCount(taskId: Int?) throws -> Int`
   - 根据 next_review_time 动态计算今日待复习数量：
     - 获取学习任务关联的词书（从 LearningTask.deckId）
     - 查询所有 next_review_time <= today 的单词
     - 筛选出属于该词书的单词
     - 排除已掌握的单词（isMastered = true 或 familiarityLevel >= 5）
     - 统计数量
   - 使用 WordRepository 和 WordLearningRecordService 查询
   - 优化查询性能（使用索引）

2. **实现复习数量预测：**
   - 实现 `predictReviewCount(taskId:date:)` 方法：
     - 方法签名：`func predictReviewCount(taskId: Int?, date: Date) throws -> Int`
     - 预测指定日期需要复习的单词数量：
       - 获取学习任务关联的词书
       - 查询所有 next_review_time <= date 的单词
       - 筛选出属于该词书的单词
       - 排除已掌握的单词
       - 统计数量
   - 支持预测未来 N 天的复习数量
   - 使用异步查询（async/await）

3. **实现每日复习上限：**
   - 在 `WordApp/Models/LearningTask.swift` 中添加 `dailyReviewLimit` 字段：
     - `dailyReviewLimit: Int?` - 每日复习上限（可选，默认 nil 表示无限制）
   - 更新数据库 Schema：
     - 在 `learning_tasks` 表中添加 `daily_review_limit` 字段（INTEGER，可选）
     - 更新数据库版本（如果 LearningTask 表在版本 6 创建，需要添加迁移逻辑）
   - 更新 LearningTaskService 支持 dailyReviewLimit 字段的创建和更新

4. **实现复习任务分配：**
   - 在 `ReviewScheduler` 中实现 `allocateReviewTasks(taskId:limit:)` 方法：
     - 输入：学习任务 ID、每日复习上限
     - 获取今日待复习单词列表（使用 generateReviewQueue）
     - 如果数量超过上限：
       - 按优先级排序（使用 sortByPriority）
       - 分配前 limit 个单词到今日复习队列
       - 剩余的单词推迟到明天（更新 next_review_time = tomorrow）
     - 如果数量未超过上限：
       - 返回所有单词
     - 返回分配的单词列表

5. **优化复习队列生成：**
   - 更新 `generateReviewQueue(beforeDate:)` 方法：
     - 添加 `taskId` 和 `limit` 参数（可选）
     - 如果提供了 limit，调用 `allocateReviewTasks()` 方法
     - 确保生成的队列不超过 limit
   - 在生成复习队列时，考虑每日复习上限
   - 确保不超过限制

6. **更新复习计划服务：**
   - 在 `WordApp/Services/ReviewPlanService.swift` 中使用预测功能：
     - 更新 `generateReviewPlan(taskId:days:)` 方法
     - 使用 `ReviewScheduler.predictReviewCount()` 预测未来几天的复习数量
     - 考虑每日复习上限（从 LearningTask.dailyReviewLimit 获取）
     - 生成更准确的复习计划

**重要设计注意事项：**
- **术语统一：** 统一使用"词书"（Deck），不使用"单词本"
- **复习数量计算：** 基于 next_review_time 动态计算，不是固定值
- **每日复习上限：** 可选字段，nil 表示无限制
- **任务分配：** 如果超过上限，按优先级分配，剩余的推迟到明天

## Expected Output
- **主要文件：**
  - 更新了 `WordApp/Services/ReviewScheduler.swift` - 优化的复习调度服务
  - 更新了 `WordApp/Models/LearningTask.swift` - 添加 dailyReviewLimit 字段
  - 更新了 `WordApp/Services/LearningTaskService.swift` - 支持 dailyReviewLimit 字段
  - 更新了 `WordApp/Services/DatabaseService.swift` - 添加 daily_review_limit 字段和迁移逻辑
  - 更新了 `WordApp/Services/ReviewPlanService.swift` - 使用预测功能
- **功能特性：**
  - 优化的复习数量计算功能（动态计算）
  - 复习数量预测功能（预测未来几天的复习数量）
  - 每日复习上限配置功能
  - 复习任务分配功能（超过上限时按优先级分配）
  - 优化的复习队列生成功能（考虑每日上限）
- **成功标准：**
  - 代码可以编译运行
  - 可以动态计算今日待复习数量
  - 可以预测未来几天的复习数量
  - 可以设置每日复习上限
  - 超过上限时，按优先级分配任务，剩余的推迟到明天

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_6_实现复习数量智能计算.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

