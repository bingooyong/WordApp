---
agent: Agent_AlgorithmEngineer_Core
task_ref: Task 5.3
status: Completed
ad_hoc_delegation: false
compatibility_issues: false
important_findings: false
---

# Task Log: Task 5.3 - 实现学习队列管理

## Summary
实现了完整的学习队列管理系统，包括新词队列和复习队列的生成、更新、持久化和恢复功能，支持学习进度的连续性和应用重启后的状态恢复。

## Details
基于 Task 3.4 的 WordRepository、Task 3.3 的 DatabaseService 和 Task 5.2 的 UserFeedbackService，完成了以下工作：

1. **设计了学习队列数据结构**：
   - 创建了 `LearningQueue.swift` 文件（`WordApp/Models/LearningQueue.swift`，约 250 行）
   - 实现了 `LearningQueue` 结构体（Codable）：
     - `newWords: [Word]` - 新词队列
     - `reviewWords: [Word]` - 复习队列
     - `currentNewWordIndex: Int` - 当前新词索引
     - `currentReviewWordIndex: Int` - 当前复习词索引
     - `dailyNewWordGoal: Int` - 每日新词目标
     - `dailyReviewGoal: Int` - 每日复习目标
   - 实现了 `QueueType` 枚举（String, Codable）：
     - `new` - 新词队列
     - `review` - 复习队列
   - 实现了 `LearningProgress` 结构体（用于持久化）：
     - 存储队列状态（索引、队列 ID 列表、目标、更新时间）
     - 支持队列过期检查（`isExpired()` 方法）
   - 实现了队列操作方法：
     - `addNewWord(_:)` / `addReviewWord(_:)` - 添加单词到队列
     - `removeCurrentWord(type:)` - 移除当前单词
     - `getNextWord(type:)` / `getCurrentWord(type:)` - 获取单词
     - `isQueueEmpty(type:)` - 检查队列是否为空
     - `getProgress(type:)` - 获取进度
     - `moveToNextWord(type:)` - 移动到下一个单词

2. **实现了队列生成逻辑**：
   - 在 `LearningQueueService` 中实现了 `generateNewWordsQueue(goal:)` 方法：
     - 从 Repository 获取未掌握的单词（`is_mastered = 0`）
     - 查询 `user_feedback` 表，排除已学习过的单词
     - 按优先级排序：频率降序、年份降序
     - 取前 `goal` 个单词添加到新词队列
   - 实现了 `generateReviewWordsQueue(goal:)` 方法：
     - 从 UserFeedbackService 获取所有用户反馈
     - 筛选需要复习的单词（最近自评为"不认识"或"模糊"的单词）
     - 按优先级排序：最近自评时间降序、反馈类型（unknown > fuzzy）
     - 从 Repository 查询对应的 Word 对象
     - 取前 `goal` 个单词添加到复习队列
   - 实现了 `generateLearningQueue(newGoal:reviewGoal:)` 方法：
     - 调用上述两个方法生成新词和复习队列
     - 创建 LearningQueue 对象
     - 自动保存学习进度

3. **实现了队列更新逻辑**：
   - 实现了 `updateQueueAfterFeedback(wordId:type:)` 方法：
     - 自评后移除当前单词（`removeCurrentWord(type:)`）
     - 自动更新学习进度
     - 如果队列为空，可以切换到下一个队列
     - 自动保存学习进度
   - 实现了 `moveToNextWord(type:)` 方法：
     - 移动到下一个单词，更新索引
   - 实现了 `switchToNextQueue()` 方法：
     - 在新词队列完成后切换到复习队列
     - 如果所有队列都完成，返回 nil

4. **实现了队列持久化**：
   - 使用数据库存储方案（推荐方案）：
     - 创建 `learning_progress` 表（按需创建，使用 `ifNotExists`）
     - 表结构：
       - `id` (INTEGER PRIMARY KEY AUTOINCREMENT)
       - `current_new_word_index` (INTEGER)
       - `current_review_word_index` (INTEGER)
       - `new_words_queue` (TEXT) - JSON 数组（word_id 列表）
       - `review_words_queue` (TEXT) - JSON 数组（word_id 列表）
       - `daily_new_word_goal` (INTEGER)
       - `daily_review_goal` (INTEGER)
       - `last_updated` (TEXT) - ISO 8601 格式
     - 使用 JSON 序列化存储队列 ID 列表
     - 每次队列更新时自动保存（`saveLearningProgress()`）
   - 实现了 `saveLearningProgress()` 方法：
     - 将 LearningQueue 转换为 LearningProgress
     - 序列化队列 ID 列表为 JSON
     - 插入或更新数据库记录（只保留一条记录）
   - 实现了 `loadLearningProgress()` 方法：
     - 从数据库查询记录
     - 反序列化 JSON 数组
     - 创建 LearningProgress 对象

5. **实现了队列恢复逻辑**：
   - 实现了 `restoreLearningQueue()` 方法：
     - 从数据库加载 LearningProgress
     - 如果数据不存在，生成新的队列
     - 如果队列过期（超过一天），重新生成队列
     - 根据保存的 word_id 列表，从 Repository 查询对应的 Word 对象
     - 重建 newWords 和 reviewWords 队列
     - 恢复索引和目标值
     - 验证队列有效性
   - 实现了 `validateQueue(queue:)` 方法：
     - 检查队列中的单词是否仍然存在（ID 验证）
     - 检查索引是否有效
     - 如果队列无效，返回 false（触发重新生成）

6. **创建了 LearningQueueService**：
   - 创建了 `LearningQueueService.swift` 文件（`WordApp/Services/LearningQueueService.swift`，约 600 行）
   - 实现了 `LearningQueueServiceProtocol` 协议：
     - `generateLearningQueue(newGoal:reviewGoal:)` - 生成学习队列
     - `updateQueueAfterFeedback(wordId:type:)` - 自评后更新队列
     - `getCurrentWord(type:)` / `getNextWord(type:)` - 获取单词
     - `getProgress(type:)` - 获取进度
     - `saveLearningProgress()` - 保存学习进度
     - `restoreLearningQueue()` - 恢复学习队列
   - 使用单例模式或依赖注入：
     - 使用 `@MainActor` 确保主线程操作
     - 使用 `@Published` 发布队列状态变化（`currentQueue`）
     - 使用 `ObservableObject` 协议，便于 SwiftUI 集成
   - 依赖注入：
     - `DatabaseService` - 数据库服务
     - `WordRepository` - 单词数据访问
     - `UserFeedbackService` - 用户反馈服务

**技术实现细节**：
- 使用 Swift 结构体和枚举定义队列数据结构
- 使用 async/await 处理异步操作（队列生成、持久化、恢复）
- 使用 @MainActor 确保主线程更新
- 使用 Codable 协议支持 JSON 序列化（队列 ID 列表）
- 使用 DatabaseService 持久化存储（learning_progress 表）
- 使用 WordRepository 查询单词数据
- 使用 UserFeedbackService 查询自评历史

**设计决策**：
- 队列数据结构：使用 LearningQueue 结构体，包含新词和复习词队列，支持索引跟踪
- 队列生成：根据每日目标从 Repository 查询单词，按优先级排序（频率、年份、自评时间）
- 队列更新：自评后立即更新队列，移除已学习的单词，自动保存进度
- 队列持久化：使用数据库存储（learning_progress 表），存储队列 ID 列表和索引
- 队列恢复：应用重启后自动恢复，验证队列有效性（单词存在性、索引有效性、过期检查）
- 队列过期处理：如果队列超过一天，自动重新生成

**特殊处理**：
- 队列有效性验证：检查单词是否存在（ID 验证）、索引是否有效
- 队列过期处理：如果队列超过一天，重新生成队列
- 单词删除处理：如果队列中的单词被删除，在恢复时自动过滤（查询失败时跳过）
- 并发安全：使用 @MainActor 确保队列操作的线程安全
- 错误处理：队列生成失败时返回空队列，队列恢复失败时重新生成队列

## Output
- **主要文件**：
  - `WordApp/Models/LearningQueue.swift` - 学习队列数据模型（约 250 行）
  - `WordApp/Services/LearningQueueService.swift` - 学习队列管理服务（约 600 行）
- **数据库 Schema 更新**：
  - `learning_progress` 表（按需创建，在 `saveLearningProgress()` 方法中创建）
  - 表结构包含：id, current_new_word_index, current_review_word_index, new_words_queue, review_words_queue, daily_new_word_goal, daily_review_goal, last_updated
- **功能特性**：
  - 新词队列生成：从未学习过的单词中按优先级选择
  - 复习队列生成：从自评历史中筛选需要复习的单词
  - 队列更新：自评后自动移除单词，更新进度
  - 队列持久化：使用数据库存储队列状态
  - 队列恢复：应用重启后自动恢复学习状态
  - 队列验证：检查队列有效性，自动处理过期和无效队列

## Issues
None

## Next Steps
- 在 LearningView 中集成 LearningQueueService，实现学习界面的队列管理
- 实现队列切换逻辑（新词队列完成后自动切换到复习队列）
- 实现队列完成事件（所有队列完成后显示完成提示）
- 优化复习队列生成算法（Task 6.1 会实现遗忘曲线算法）

