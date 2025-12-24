---
task_ref: "Task 5.3 - 实现学习队列管理"
agent_assignment: "Agent_AlgorithmEngineer_Core"
memory_log_path: ".apm/Memory/Phase_05_核心学习功能/Task_5_3_实现学习队列管理.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现学习队列管理

## Task Reference
Implementation Plan: **Task 5.3 - 实现学习队列管理** assigned to **Agent_AlgorithmEngineer_Core**

## Context from Dependencies
基于 Task 3.4 的 Repository 层输出，使用以下关键资源：

**Task 3.4 输出参考：**
- WordRepository：`WordApp/Services/WordRepository.swift` - 数据访问抽象层
- WordRepositoryImpl：实现类，提供单词查询接口
- 支持单词查询、标签查询、熟练掌握标记查询
- 提供 `getAllWords()`, `getWordsByYear()`, `getWordsByQuestionType()`, `getWordsByTags()` 等方法

**Task 3.3 输出参考：**
- DatabaseService：`WordApp/Services/DatabaseService.swift` - 数据库服务层
- 提供数据库连接、CRUD 操作、事务处理

**Task 5.2 输出参考（可选）：**
- UserFeedbackService：`WordApp/Services/UserFeedbackService.swift` - 自评服务
- 可以用于查询用户的自评历史，辅助判断哪些单词需要复习

**集成要点：**
- 学习队列需要区分新词队列和复习队列
- 队列生成需要根据每日目标（新词数量、复习数量）
- 队列更新需要在自评后立即更新
- 队列持久化需要保存到数据库或本地文件
- 队列恢复需要在应用重启后恢复学习状态

**数据库 Schema 说明：**
- 当前数据库 Schema 包含 words、tags、word_tags、user_feedback 表
- 需要创建新的表存储学习队列状态（learning_queue 或 learning_progress 表）
- 表结构建议：
  - id (INTEGER PRIMARY KEY)
  - word_id (INTEGER, FOREIGN KEY to words.id)
  - queue_type (TEXT) - "new" 或 "review"
  - queue_position (INTEGER) - 队列中的位置
  - added_at (TEXT) - 添加到队列的时间
  - completed_at (TEXT) - 完成时间（可选）
  - 或者使用更简单的结构：
    - current_new_word_index (INTEGER) - 当前新词索引
    - current_review_word_index (INTEGER) - 当前复习词索引
    - new_words_queue (TEXT) - 新词队列 JSON 数组（word_id 列表）
    - review_words_queue (TEXT) - 复习词队列 JSON 数组（word_id 列表）

## Objective
实现学习队列管理系统，支持新词队列和复习队列的生成、更新和持久化，确保学习进度的连续性。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **设计学习队列数据结构：** 
   - 设计学习队列数据结构（LearningQueue）：
     - 创建 `LearningQueue` 结构体（Codable）：
       - newWords: [Word] - 新词队列
       - reviewWords: [Word] - 复习队列
       - currentNewWordIndex: Int - 当前新词索引
       - currentReviewWordIndex: Int - 当前复习词索引
       - dailyNewWordGoal: Int - 每日新词目标
       - dailyReviewGoal: Int - 每日复习目标
     - 创建 `QueueType` 枚举（String, Codable）：
       - new, review
     - 创建 `LearningProgress` 结构体（可选，用于持久化）：
       - currentNewWordIndex: Int
       - currentReviewWordIndex: Int
       - newWordsQueue: [Int] - 新词 ID 列表
       - reviewWordsQueue: [Int] - 复习词 ID 列表
       - lastUpdated: Date - 最后更新时间
   - 支持队列操作：
     - `addNewWord(_ word: Word)` - 添加新词到队列
     - `addReviewWord(_ word: Word)` - 添加复习词到队列
     - `removeCurrentWord(type: QueueType)` - 移除当前单词
     - `getNextWord(type: QueueType) -> Word?` - 获取下一个单词
     - `getCurrentWord(type: QueueType) -> Word?` - 获取当前单词
     - `isQueueEmpty(type: QueueType) -> Bool` - 检查队列是否为空
     - `getProgress(type: QueueType) -> (completed: Int, total: Int)` - 获取进度

2. **实现队列生成逻辑：** 
   - 实现根据每日目标生成学习队列的逻辑：
     - **新词队列生成：**
       - 从 Repository 获取未学习过的单词（is_mastered = 0 且不在 user_feedback 表中）
       - 按优先级排序（频率降序、年份降序等）
       - 取前 dailyNewWordGoal 个单词
       - 添加到 newWords 队列
     - **复习队列生成：**
       - 从 Repository 获取需要复习的单词：
         - 在 user_feedback 表中有记录
         - 根据遗忘曲线算法计算需要复习的单词（Task 6.1 会实现，这里可以先简单实现）
         - 或者：获取最近自评为"不认识"或"模糊"的单词
       - 按优先级排序（最近自评时间、错误次数等）
       - 取前 dailyReviewGoal 个单词
       - 添加到 reviewWords 队列
   - 使用 Task 3.4 的 Repository：
     - 使用 `WordRepository.getAllWords()` 获取所有单词
     - 使用 `WordRepository.getWordsByTags()` 筛选特定标签的单词
     - 使用 `DatabaseService` 或 `UserFeedbackService` 查询自评历史
   - 创建 `LearningQueueService` 类：
     - 实现 `LearningQueueServiceProtocol` 协议
     - 提供 `generateNewWordsQueue(goal: Int) async throws -> [Word]` 方法
     - 提供 `generateReviewWordsQueue(goal: Int) async throws -> [Word]` 方法
     - 提供 `generateLearningQueue(newGoal: Int, reviewGoal: Int) async throws -> LearningQueue` 方法

3. **实现队列更新逻辑：** 
   - 实现自评后更新队列状态的逻辑：
     - **移除已学习的单词：**
       - 自评后，从队列中移除当前单词
       - 更新当前索引（如果移除的是当前单词，索引不变；否则索引减 1）
     - **更新学习进度：**
       - 更新 completed 计数
       - 更新 total 计数（如果队列变化）
     - **触发下一张卡片显示：**
       - 如果当前队列为空，切换到下一个队列（新词 → 复习）
       - 如果所有队列都完成，触发完成事件
   - 创建队列更新方法：
     - `updateQueueAfterFeedback(wordId: Int, type: QueueType)` - 自评后更新队列
     - `moveToNextWord(type: QueueType) -> Word?` - 移动到下一个单词
     - `switchToNextQueue() -> QueueType?` - 切换到下一个队列
   - 使用异步操作：
     - 使用 Task 和 async/await 处理队列更新
     - 使用 @MainActor 确保主线程更新

4. **实现队列持久化：** 
   - 实现队列持久化功能：
     - **方案 1：使用数据库存储（推荐）：**
       - 创建 `learning_progress` 表：
         - id (INTEGER PRIMARY KEY)
         - current_new_word_index (INTEGER)
         - current_review_word_index (INTEGER)
         - new_words_queue (TEXT) - JSON 数组（word_id 列表）
         - review_words_queue (TEXT) - JSON 数组（word_id 列表）
         - daily_new_word_goal (INTEGER)
         - daily_review_goal (INTEGER)
         - last_updated (TEXT) - ISO 8601 格式
       - 使用 DatabaseService 执行 INSERT/UPDATE 操作
       - 每次队列更新时保存状态
     - **方案 2：使用 UserDefaults 存储（简单但有限）：**
       - 将 LearningProgress 序列化为 JSON
       - 使用 UserDefaults 存储
       - 适合小数据量，但不够灵活
   - 保存当前单词索引、队列状态、学习进度：
     - 保存 currentNewWordIndex 和 currentReviewWordIndex
     - 保存 newWordsQueue 和 reviewWordsQueue（word_id 列表）
     - 保存 dailyNewWordGoal 和 dailyReviewGoal
     - 保存 lastUpdated 时间戳
   - 创建持久化方法：
     - `saveLearningProgress() async throws` - 保存学习进度
     - `loadLearningProgress() async throws -> LearningProgress?` - 加载学习进度
   - 在队列更新时自动保存：
     - 每次队列更新后自动调用 saveLearningProgress()
     - 使用异步操作，不阻塞 UI

5. **实现队列恢复逻辑：** 
   - 实现应用重启后恢复学习状态的逻辑：
     - **加载持久化数据：**
       - 从数据库或 UserDefaults 加载 LearningProgress
       - 如果数据不存在，生成新的队列
     - **恢复队列：**
       - 根据保存的 word_id 列表，从 Repository 查询对应的 Word 对象
       - 重建 newWords 和 reviewWords 队列
       - 恢复 currentNewWordIndex 和 currentReviewWordIndex
     - **验证队列有效性：**
       - 检查队列中的单词是否仍然存在（可能被删除）
       - 检查队列是否过期（如果超过一天，重新生成）
       - 如果队列无效，重新生成队列
   - 创建恢复方法：
     - `restoreLearningQueue() async throws -> LearningQueue` - 恢复学习队列
     - `validateQueue(queue: LearningQueue) -> Bool` - 验证队列有效性
   - 在应用启动时自动恢复：
     - 在 LearningQueueService 初始化时调用 restoreLearningQueue()
     - 或在 LearningView 的 onAppear 中调用

6. **创建 LearningQueueService：** 
   - 创建 `WordApp/Services/LearningQueueService.swift` 文件
   - 实现 `LearningQueueServiceProtocol` 协议：
     - `generateLearningQueue(newGoal: Int, reviewGoal: Int) async throws -> LearningQueue`
     - `updateQueueAfterFeedback(wordId: Int, type: QueueType) async throws`
     - `getCurrentWord(type: QueueType) -> Word?`
     - `getNextWord(type: QueueType) -> Word?`
     - `getProgress(type: QueueType) -> (completed: Int, total: Int)`
     - `saveLearningProgress() async throws`
     - `restoreLearningQueue() async throws -> LearningQueue`
   - 使用单例模式或依赖注入：
     - 使用 `@MainActor` 确保主线程操作
     - 使用 `@Published` 发布队列状态变化
     - 使用 `ObservableObject` 协议，便于 SwiftUI 集成

**技术实现：**
- 使用 Swift 结构体和枚举定义队列数据结构
- 使用 async/await 处理异步操作
- 使用 @MainActor 确保主线程更新
- 使用 Codable 协议支持 JSON 序列化
- 使用 DatabaseService 或 UserDefaults 持久化存储
- 使用 WordRepository 查询单词数据

**设计决策：**
- 队列数据结构：使用 LearningQueue 结构体，包含新词和复习词队列
- 队列生成：根据每日目标从 Repository 查询单词，按优先级排序
- 队列更新：自评后立即更新队列，移除已学习的单词
- 队列持久化：使用数据库存储（推荐）或 UserDefaults（简单场景）
- 队列恢复：应用重启后自动恢复，验证队列有效性

**特殊处理：**
- 队列有效性验证：检查单词是否存在、队列是否过期
- 队列过期处理：如果队列超过一天，重新生成
- 单词删除处理：如果队列中的单词被删除，从队列中移除
- 并发安全：使用 @MainActor 确保队列操作的线程安全
- 错误处理：队列生成失败时返回空队列或默认队列

## Expected Output
- **主要交付物：** 
  - `WordApp/Services/LearningQueueService.swift` - 学习队列管理服务（400+ 行）
  - `WordApp/Models/LearningQueue.swift` - 学习队列数据模型（可选，如果创建独立文件）
  - 数据库 Schema 更新（如果需要创建新表）
- **成功标准：** 
  - 学习队列数据结构设计合理，支持新词和复习词队列
  - 队列生成逻辑正确，根据每日目标生成队列
  - 队列更新逻辑正确，自评后立即更新队列
  - 队列持久化功能正常，可以保存和加载队列状态
  - 队列恢复功能正常，应用重启后可以恢复学习状态
  - 所有功能支持异步操作，不阻塞 UI
- **文件位置：** 
  - 主要文件：`WordApp/Services/LearningQueueService.swift`
  - 可选文件：`WordApp/Models/LearningQueue.swift`

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_05_核心学习功能/Task_5_3_实现学习队列管理.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

