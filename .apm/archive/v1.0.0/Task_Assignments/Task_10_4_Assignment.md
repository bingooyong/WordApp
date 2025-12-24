---
task_ref: "Task 10.4 - 实现分轮复习功能"
agent_assignment: "Agent_AlgorithmEngineer_Core"
memory_log_path: ".apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_4_实现分轮复习功能.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现分轮复习功能

## Task Reference
Implementation Plan: **Task 10.4 - 实现分轮复习功能** assigned to **Agent_AlgorithmEngineer_Core**

## Context from Dependencies
基于你之前完成的工作，这个任务需要集成以下输出：

**Task 10.3 输出（智能复习计划可视化）：**
- `WordApp/Models/ReviewPlan.swift` - ReviewPlan 和 DailyReviewPlan 数据模型
- `WordApp/Services/ReviewPlanService.swift` - 复习计划服务（包含 generateReviewPlan, getTodayReviewCount, categorizeWordsByMemoryLevel 等方法）
- `WordApp/Views/ReviewPlanView.swift` - 复习计划视图

**Task 6.2 输出（复习调度系统）：**
- `WordApp/Services/ReviewScheduler.swift` - 复习调度服务（包含 generateReviewQueue, sortByPriority 等方法）
- ReviewStatistics 结构体 - 复习统计数据

**集成要点：**
- 可以使用 ReviewPlanService 获取需要复习的单词列表
- 可以使用 ReviewScheduler 生成复习队列和优先级排序
- 需要创建 ReviewRound 数据模型来管理复习轮次
- 需要实现分轮逻辑，将复习任务分成多轮（每轮默认50个词）

## Objective
实现分轮复习功能，将复习任务分成多轮，支持"马上复习第一轮"功能，管理复习轮次。

## Detailed Instructions
完成以下所有子任务：

1. **创建复习轮次数据模型：**
   - 创建 `WordApp/Models/ReviewRound.swift` 文件
   - 定义 `ReviewRound` 结构体（Codable, Identifiable, Equatable）：
     - `id: Int?` - 轮次 ID（数据库主键）
     - `taskId: Int` - 学习任务 ID（外键，关联到 learning_tasks.id）
     - `roundNumber: Int` - 轮次编号（1, 2, 3...）
     - `wordIds: [Int]` - 单词 ID 列表（JSON 格式存储）
     - `completedCount: Int` - 已完成数量（默认 0）
     - `targetCount: Int` - 目标数量（默认 50）
     - `startedAt: String?` - 开始时间（ISO 8601 格式，可选）
     - `completedAt: String?` - 完成时间（ISO 8601 格式，可选）
     - `createdAt: String` - 创建时间（ISO 8601 格式）
     - `updatedAt: String` - 更新时间（ISO 8601 格式）
   - 实现 `Codable` 协议，支持 JSON 序列化/反序列化
   - 实现数据库操作方法：
     - `toDatabaseRow() -> [String: Any]` - 转换为数据库行
     - `init(fromDatabaseRow:)` - 从数据库行创建

2. **扩展数据库 Schema：**
   - 在 `WordApp/Services/DatabaseService.swift` 中添加 `review_rounds` 表的创建逻辑
   - 表结构：
     - `id` INTEGER PRIMARY KEY AUTOINCREMENT
     - `task_id` INTEGER NOT NULL（外键，关联到 learning_tasks.id）
     - `round_number` INTEGER NOT NULL
     - `word_ids` TEXT NOT NULL（JSON 格式存储单词 ID 列表）
     - `completed_count` INTEGER NOT NULL DEFAULT 0
     - `target_count` INTEGER NOT NULL DEFAULT 50
     - `started_at` TEXT
     - `completed_at` TEXT
     - `created_at` TEXT NOT NULL
     - `updated_at` TEXT NOT NULL
   - 创建外键约束（关联到 learning_tasks.id）
   - 创建复合索引优化查询：`(task_id, round_number)`
   - **重要：更新数据库版本到版本 7**（与 Task 10.2 共享版本 7）
   - 在迁移逻辑中添加版本 6 到 7 的迁移（如果还未添加）

3. **实现复习轮次服务：**
   - 创建 `WordApp/Services/ReviewRoundService.swift` 文件
   - 实现 `ReviewRoundServiceProtocol` 协议：
     - `createReviewRound(taskId:roundNumber:wordIds:targetCount:)` - 创建复习轮次
     - `getReviewRound(id:)` - 获取指定轮次
     - `getReviewRounds(taskId:)` - 获取学习任务的所有轮次
     - `getCurrentRound(taskId:)` - 获取当前进行中的轮次
     - `updateReviewRound(_:)` - 更新复习轮次
     - `completeReviewRound(id:)` - 完成复习轮次
     - `generateReviewRounds(taskId:targetCount:)` - 生成复习轮次（分轮逻辑）
   - 使用单例模式或依赖注入
   - 使用 `@MainActor` 确保主线程操作
   - 使用 DatabaseService 执行数据库操作
   - 注入 ReviewPlanService 和 ReviewScheduler 依赖

4. **实现分轮逻辑：**
   - 实现 `generateReviewRounds(taskId:targetCount:)` 方法：
     - 输入：学习任务 ID、每轮目标数量（默认 50）
     - 获取需要复习的单词列表（使用 ReviewPlanService.getTodayReviewCount 或 ReviewScheduler.generateReviewQueue）
     - 按优先级排序单词（使用 ReviewScheduler.sortByPriority 或自定义排序）：
       - 第一优先级：记忆度（低优先）
       - 第二优先级：next_review_time（早优先）
     - 将单词列表分成多轮：
       - 每轮包含 targetCount 个单词
       - 如果单词总数不是 targetCount 的倍数，最后一轮包含剩余单词
     - 为每轮创建 ReviewRound 对象：
       - roundNumber: 1, 2, 3...
       - wordIds: 该轮的单词 ID 列表
       - targetCount: 目标数量
     - 保存到数据库
     - 返回轮次列表

5. **实现优先级排序：**
   - 在分轮时，按优先级排序单词：
     - 第一优先级：记忆度（memoryLevel，低优先）
     - 第二优先级：next_review_time（早优先）
   - 使用 WordLearningRecordService 获取单词的记忆度
   - 使用 Word.next_review_time 获取复习时间
   - 实现排序逻辑（使用 Swift 的 sorted 方法）

6. **创建复习轮次视图：**
   - 创建 `WordApp/Views/ReviewRoundView.swift` 文件
   - 实现复习轮次视图布局：
     - **当前轮次信息：**
       - 显示轮次编号（如"第一轮"）
       - 显示进度（已完成/目标数量）
       - 显示进度条（ProgressView）
     - **单词卡片：**
       - 显示当前单词（使用 WordCardView）
       - 支持上一张、下一张导航
     - **自评按钮：**
       - 显示自评按钮（认识、模糊、不认识）
       - 自评后更新 completedCount
     - **完成按钮：**
       - 完成当前轮次后，显示"下一轮"或"完成所有复习"按钮
   - 使用 CardView 组织界面元素
   - 使用 Theme 系统确保样式一致性
   - 支持深色模式

7. **实现轮次管理：**
   - 完成当前轮次后：
     - 更新 ReviewRound.completedAt
     - 更新 ReviewRound.completedCount = targetCount
     - 检查是否还有下一轮：
       - 如果有下一轮，提示"开始下一轮"
       - 如果没有下一轮，提示"完成所有复习"
   - 更新学习记录：
     - 在自评后，调用 WordLearningRecordService 更新学习记录
     - 调用 SM2Algorithm 更新熟悉度和 next_review_time

**重要设计注意事项：**
- **术语统一：** 统一使用"词书"（Deck），不使用"单词本"
- **数据库版本：** 严格按照审计报告，使用数据库版本 7（与 Task 10.2 共享）
- **分轮逻辑：** 每轮默认 50 个词，按记忆度和 next_review_time 排序
- **优先级排序：** 记忆度低的优先，next_review_time 早的优先

## Expected Output
- **主要文件：**
  - `WordApp/Models/ReviewRound.swift` - 复习轮次数据模型
  - `WordApp/Services/ReviewRoundService.swift` - 复习轮次服务
  - `WordApp/Views/ReviewRoundView.swift` - 复习轮次视图
  - 更新了 `WordApp/Services/DatabaseService.swift` - 添加 review_rounds 表和迁移逻辑
- **数据库 Schema 更新：**
  - `review_rounds` 表（包含所有必要字段、外键约束和复合索引）
  - 数据库版本升级：从版本 6 升级到版本 7（如果还未升级）
- **功能特性：**
  - 创建复习轮次功能
  - 分轮逻辑功能（将复习任务分成多轮）
  - 优先级排序功能（按记忆度和 next_review_time）
  - 复习轮次视图（显示轮次信息、单词卡片、自评按钮）
  - 轮次管理功能（完成当前轮次、开始下一轮）
- **成功标准：**
  - 代码可以编译运行
  - 可以生成复习轮次（分轮逻辑正确）
  - 优先级排序正确（记忆度低优先，next_review_time 早优先）
  - 复习轮次视图正确显示，用户体验良好
  - 轮次管理功能正常工作

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_4_实现分轮复习功能.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

