---
task_ref: "Task 6.2 - 实现复习调度系统"
agent_assignment: "Agent_AlgorithmEngineer_Core"
memory_log_path: ".apm/Memory/Phase_06_遗忘曲线算法实现/Task_6_2_实现复习调度系统.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现复习调度系统

## Task Reference
Implementation Plan: **Task 6.2 - 实现复习调度系统** assigned to **Agent_AlgorithmEngineer_Core**

## Context from Dependencies
基于 Task 6.1 的 SM-2 算法核心逻辑输出，使用以下关键资源：

**Task 6.1 输出参考：**
- SM2Algorithm：`WordApp/Services/SM2Algorithm.swift` - SM-2 算法实现
- SM2ConfigManager：`WordApp/Services/SM2ConfigManager.swift` - 算法配置管理器
- Word 模型已扩展：包含 familiarityLevel, interval, easeFactor, nextReviewTime, consecutiveFailures 字段
- WordRepository 已扩展：包含 `getWordsForReview(beforeDate:)` 和 `updateWordReviewInfo(_:)` 方法

**Task 5.3 输出参考：**
- LearningQueueService：`WordApp/Services/LearningQueueService.swift` - 学习队列管理服务
- LearningQueue：`WordApp/Models/LearningQueue.swift` - 学习队列数据模型

**Task 5.6 输出参考：**
- LearningPlan：`WordApp/Models/LearningPlan.swift` - 学习计划数据模型
- LearningPlanManager：`WordApp/Services/LearningPlanManager.swift` - 学习计划管理器
- 每日目标：`dailyNewWordGoal`、`dailyReviewGoal`

**Task 3.4 输出参考：**
- WordRepository：`WordApp/Services/WordRepository.swift` - 单词数据访问层
- 支持按 next_review_time 查询（`getWordsForReview(beforeDate:)`）

**集成要点：**
- 复习调度系统需要根据 next_review_time 筛选需要复习的单词
- 需要调用 SM-2 算法更新单词的熟悉度和复习时间
- 需要支持优先级排序（按紧急程度和熟悉度）
- 需要集成到学习队列管理系统中

## Objective
实现复习调度系统，根据 SM-2 算法计算的复习时间生成复习队列，支持优先级排序和复习统计。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **实现复习队列生成：** 
   - 创建 `WordApp/Services/ReviewScheduler.swift` 文件
   - 实现 `generateReviewQueue(beforeDate:)` 方法：
     - 输入：截止日期（Date，默认为当前时间）
     - 逻辑：
       - 使用 WordRepository.getWordsForReview(beforeDate:) 查询需要复习的单词
       - 筛选条件：next_review_time <= beforeDate
       - 返回需要复习的单词数组
     - 返回：需要复习的单词数组（[Word]）
   - 实现队列生成逻辑：
     - 使用 Task 和 async/await 异步查询
     - 处理查询错误（显示错误提示）
     - 返回排序后的单词数组（调用优先级排序方法）

2. **实现复习优先级排序：** 
   - 在 ReviewScheduler 中实现 `sortByPriority(_:)` 方法：
     - 输入：单词数组
     - 逻辑：
       - **第一优先级：紧急程度**（next_review_time 越早越紧急）
         - 按 next_review_time 升序排序（最早的需要先复习）
       - **第二优先级：熟悉度**（熟悉度越低越优先）
         - 如果 next_review_time 相同，按 familiarityLevel 升序排序（熟悉度低的优先）
     - 返回：排序后的单词数组
   - 实现排序逻辑：
     - 使用 Swift 的 `sorted(by:)` 方法
     - 先按 next_review_time 排序，再按 familiarityLevel 排序
     - 处理 nil 值（next_review_time 为 nil 的单词排在最后）

3. **实现复习时间计算：** 
   - 在 ReviewScheduler 中实现 `calculateDailyReviewCount(goal:availableTime:)` 方法：
     - 输入：用户目标（每日复习数量）、可用时间（分钟，可选）
     - 逻辑：
       - 如果提供了可用时间：
         - 估算每个单词的复习时间（约 30 秒）
         - 计算可复习的单词数量：availableTime / 0.5（分钟）
         - 取 min(goal, 可复习数量)
       - 如果未提供可用时间：
         - 直接返回用户目标
     - 返回：每日复习数量（Int）
   - 实现时间估算逻辑：
     - 使用配置参数（每个单词的复习时间，默认 30 秒）
     - 支持用户自定义复习时间估算

4. **实现复习完成更新：** 
   - 在 ReviewScheduler 中实现 `completeReview(word:feedback:)` 方法：
     - 输入：单词对象、用户反馈类型（known/fuzzy/unknown）
     - 逻辑：
       - 调用 SM2Algorithm.updateWordAfterReview(word:feedback:) 更新单词
       - 更新熟悉度等级、间隔时间、难度因子、下次复习时间
       - 保存到数据库（使用 WordRepository.updateWordReviewInfo()）
       - 更新学习记录（可选，记录复习历史）
     - 返回：更新后的单词对象
   - 实现批量更新逻辑：
     - 支持批量完成复习（传入单词数组和反馈数组）
     - 使用事务确保数据一致性
     - 处理更新错误（显示错误提示）

5. **实现复习统计：** 
   - 在 ReviewScheduler 中实现 `getReviewStatistics()` 方法：
     - 逻辑：
       - **复习完成率**：查询今日已复习的单词数量 / 今日需要复习的单词数量
       - **平均熟悉度**：查询所有单词的平均 familiarityLevel
       - **待复习数量**：查询 next_review_time <= current_time 的单词数量
       - **已掌握数量**：查询 familiarityLevel >= 5 的单词数量
     - 返回：ReviewStatistics 结构体（包含上述统计信息）
   - 创建 ReviewStatistics 结构体：
     - `completionRate: Double` - 复习完成率（0-1）
     - `averageFamiliarity: Double` - 平均熟悉度（0-5）
     - `pendingReviewCount: Int` - 待复习数量
     - `masteredCount: Int` - 已掌握数量
   - 实现统计查询：
     - 使用数据库查询统计（使用 WordRepository 和 DatabaseService）
     - 使用 Task 和 async/await 异步查询
     - 实时计算并返回统计结果

6. **创建 ReviewScheduler 主类：** 
   - 在 ReviewScheduler.swift 中创建 `ReviewScheduler` 类：
     - 实现所有方法（复习队列生成、优先级排序、复习时间计算、复习完成更新、复习统计）
     - 使用 `@MainActor` 确保主线程操作
     - 使用 WordRepository 和 SM2Algorithm 执行操作
   - 提供单例模式：
     - 使用单例模式（`ReviewScheduler.shared`）
     - 确保线程安全（使用 @MainActor）
   - 注入依赖：
     - 在初始化方法中注入 WordRepository 和 SM2Algorithm
     - 支持依赖注入，便于单元测试

**技术实现：**
- 使用 Swift 实现复习调度系统
- 使用 Date 和 Calendar 处理时间计算
- 使用 WordRepository 查询需要复习的单词
- 使用 SM2Algorithm 更新单词的熟悉度和复习时间
- 使用 @MainActor 确保主线程更新
- 使用 Task 和 async/await 处理异步操作

**设计决策：**
- 复习队列生成：根据 next_review_time <= current_time 筛选单词
- 优先级排序：按紧急程度（时间越早越紧急）和熟悉度（越低越优先）排序
- 复习时间计算：考虑用户目标和可用时间，估算每个单词的复习时间
- 复习完成更新：调用 SM-2 算法更新单词，保存到数据库
- 复习统计：实时计算复习完成率、平均熟悉度、待复习数量、已掌握数量

**特殊处理：**
- 时间处理：使用 ISO 8601 格式存储时间，使用 Date 和 Calendar 计算时间差
- 排序逻辑：先按 next_review_time 排序，再按 familiarityLevel 排序
- 错误处理：查询和更新失败时显示友好的错误提示
- 性能优化：使用索引优化查询性能，批量更新时使用事务

## Expected Output
- **主要交付物：** 
  - `WordApp/Services/ReviewScheduler.swift` - 复习调度服务（400+ 行）
  - 复习队列生成功能
  - 复习优先级排序功能
  - 复习时间计算功能
  - 复习完成更新功能
  - 复习统计功能
- **成功标准：** 
  - 复习队列生成功能正常，根据 next_review_time 筛选单词
  - 复习优先级排序功能正常，按紧急程度和熟悉度排序
  - 复习时间计算功能正常，考虑用户目标和可用时间
  - 复习完成更新功能正常，调用 SM-2 算法更新单词
  - 复习统计功能正常，实时计算并显示统计结果
  - 所有功能支持错误处理和性能优化
- **文件位置：** 
  - 主要文件：`WordApp/Services/ReviewScheduler.swift`

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_06_遗忘曲线算法实现/Task_6_2_实现复习调度系统.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

