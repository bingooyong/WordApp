---
task_ref: "Task 10.3 - 实现智能复习计划可视化"
agent_assignment: "Agent_AlgorithmEngineer_Core"
memory_log_path: ".apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_3_实现智能复习计划可视化.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现智能复习计划可视化

## Task Reference
Implementation Plan: **Task 10.3 - 实现智能复习计划可视化** assigned to **Agent_AlgorithmEngineer_Core**

## Context from Dependencies
This task depends on Task 10.2 Output (学习进度追踪系统) implemented by Agent_SwiftDeveloper_Data and Task 6.2 Output (复习调度系统) implemented by Agent_AlgorithmEngineer_Core:

**Integration Steps (complete in one response):**
1. Read `WordApp/Models/WordLearningRecord.swift` to understand the WordLearningRecord data model and memoryLevel calculation
2. Review `WordApp/Services/WordLearningRecordService.swift` to understand how to query learning records and calculate memory levels
3. Examine `WordApp/Services/ReviewScheduler.swift` to understand how review queues are generated and how next_review_time is used
4. Study `WordApp/Models/Word.swift` to understand the next_review_time field and how it relates to review scheduling
5. Review `WordApp/Models/LearningTask.swift` to understand the LearningTask structure and how it relates to review planning

**Producer Output Summary:**
- **WordLearningRecord (Task 10.2):** Learning progress tracking system:
  - `WordLearningRecord` model: wordId, deckId, familiarityLevel, memoryLevel, lastReviewedAt, reviewCount, isMastered
  - `WordLearningRecordService`: create, update, query learning records
  - Memory level calculation: memoryLevel = (familiarityLevel / 5) * 100 (0-100 range)
  - Database table: `word_learning_records` (database version 7)
  - Learning records are associated with words and decks
- **ReviewScheduler (Task 6.2):** Review scheduling system:
  - `generateReviewQueue(beforeDate:)` - Generate review queue based on next_review_time
  - `sortByPriority(_:)` - Sort words by urgency and familiarity
  - `getReviewStatistics()` - Get review statistics (pending count, average familiarity)
  - Uses next_review_time field in Word model to determine which words need review

**Integration Requirements:**
- Create ReviewPlan data model to represent review plans for multiple days
- Use WordLearningRecordService to get memory levels for words
- Use ReviewScheduler to get words that need review (based on next_review_time)
- Categorize words by memory level: ≥80 (green), 60-79 (yellow), <60 (red)
- Calculate review counts per day for the next 5 days
- Display review plan using bar charts or similar visualization

**User Clarification Protocol:**
If the integration with review scheduling is ambiguous after completing integration steps, ask User about:
- How to handle words that need review but don't have WordLearningRecord yet
- Whether to show review plan for all decks or only active learning task
- Preferred visualization style (bar chart vs list vs calendar)

## Objective
实现智能复习计划可视化系统，显示未来几天的复习计划，按记忆度分类显示，提供复习建议。

## Detailed Instructions
完成以下所有子任务：

1. **创建复习计划数据模型：**
   - 创建 `WordApp/Models/ReviewPlan.swift` 文件
   - 定义 `ReviewPlan` 结构体（Codable）：
     - `taskId: Int` - 学习任务 ID
     - `dailyPlans: [DailyReviewPlan]` - 每日复习计划列表
     - `totalReviewCount: Int` - 今日待复习总数
   - 定义 `DailyReviewPlan` 结构体（Codable）：
     - `date: String` - 日期（ISO 8601 格式，YYYY-MM-DD）
     - `totalCount: Int` - 总复习数量
     - `highMemoryCount: Int` - 记忆度≥80的数量（绿色，基本认识）
     - `mediumMemoryCount: Int` - 60≤记忆度<80的数量（黄色，即将遗忘）
     - `lowMemoryCount: Int` - 记忆度<60的数量（红色，经常出错/复习逾期）
   - 实现 `Codable` 协议，支持 JSON 序列化/反序列化

2. **实现复习计划服务：**
   - 创建 `WordApp/Services/ReviewPlanService.swift` 文件
   - 实现 `ReviewPlanServiceProtocol` 协议：
     - `generateReviewPlan(taskId:days:)` - 生成未来 N 天的复习计划（默认 5 天）
     - `getTodayReviewCount(taskId:)` - 获取今日待复习总数
     - `categorizeWordsByMemoryLevel(wordIds:)` - 将单词按记忆度分为三类
   - 使用单例模式或依赖注入
   - 使用 `@MainActor` 确保主线程操作
   - 注入 WordLearningRecordService 和 ReviewScheduler 依赖

3. **实现复习数量计算：**
   - 在 `generateReviewPlan()` 方法中：
     - 获取学习任务关联的词书（从 LearningTask.deckId）
     - 对于未来 N 天的每一天：
       - 查询需要复习的单词（使用 ReviewScheduler.generateReviewQueue(beforeDate:)）
       - 筛选出属于该词书的单词
       - 获取每个单词的记忆度（使用 WordLearningRecordService）
       - 按记忆度分类统计数量
       - 创建 DailyReviewPlan 对象
   - 计算今日待复习总数：
     - 查询 next_review_time <= today 的单词
     - 统计总数

4. **实现记忆度分类：**
   - 实现 `categorizeWordsByMemoryLevel(wordIds:)` 方法：
     - 输入：单词 ID 列表
     - 查询每个单词的学习记录（使用 WordLearningRecordService）
     - 获取 memoryLevel（如果没有记录，默认为 0）
     - 分类：
       - 记忆度≥80：highMemoryCount（绿色，基本认识）
       - 60≤记忆度<80：mediumMemoryCount（黄色，即将遗忘）
       - 记忆度<60：lowMemoryCount（红色，经常出错/复习逾期）
     - 返回分类结果（三个数组或结构体）

5. **创建复习计划视图：**
   - 创建 `WordApp/Views/ReviewPlanView.swift` 文件
   - 实现复习计划视图布局：
     - **今日待复习总数：**
       - 显示大号数字和说明文字
       - 使用醒目的样式
     - **未来 5 天复习计划：**
       - 使用柱状图或列表显示每天需要复习的单词数量
       - 按颜色分类显示（绿色、黄色、红色）
       - 显示日期和数量
     - **复习建议：**
       - 显示"马上复习第一轮50个词"按钮
       - 点击进入复习界面（导航到 ReviewRoundView）
   - 使用 CardView 组织界面元素
   - 使用 Theme 系统确保样式一致性
   - 支持深色模式

6. **实现复习建议：**
   - 显示今日待复习总数（从 ReviewPlan.totalReviewCount 获取）
   - 提供"马上复习第一轮50个词"按钮：
     - 点击时，调用 ReviewRoundService 创建第一轮复习任务
     - 导航到 ReviewRoundView 开始复习
   - 显示复习建议文字（如"建议今天复习 50 个词"）

**重要设计注意事项：**
- **术语统一：** 统一使用"词书"（Deck），不使用"单词本"
- **记忆度分类：** 记忆度≥80（绿色）、60-79（黄色）、<60（红色）
- **复习数量计算：** 基于 next_review_time 和记忆度，计算每天需要复习的单词数量
- **可视化：** 使用柱状图或列表显示，按颜色分类显示

## Expected Output
- **主要文件：**
  - `WordApp/Models/ReviewPlan.swift` - 复习计划数据模型
  - `WordApp/Services/ReviewPlanService.swift` - 复习计划服务
  - `WordApp/Views/ReviewPlanView.swift` - 复习计划视图
- **功能特性：**
  - 生成未来 5 天复习计划功能
  - 复习数量计算功能（按日期和记忆度分类）
  - 记忆度分类功能（三类：高、中、低）
  - 复习计划可视化功能（柱状图或列表显示）
  - 复习建议功能（今日待复习总数、马上复习按钮）
- **成功标准：**
  - 代码可以编译运行
  - 可以生成未来 5 天的复习计划
  - 复习数量计算正确（基于 next_review_time 和记忆度）
  - 记忆度分类正确（三类分类）
  - 复习计划视图正确显示，用户体验良好

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_3_实现智能复习计划可视化.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

