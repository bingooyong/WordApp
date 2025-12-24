---
task_ref: "Task 6.1 - 实现 SM-2 算法核心逻辑"
agent_assignment: "Agent_AlgorithmEngineer_Core"
memory_log_path: ".apm/Memory/Phase_06_遗忘曲线算法实现/Task_6_1_实现_SM2_算法核心逻辑.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现 SM-2 算法核心逻辑

## Task Reference
Implementation Plan: **Task 6.1 - 实现 SM-2 算法核心逻辑** assigned to **Agent_AlgorithmEngineer_Core**

## Context from Dependencies
基于 Task 5.3 的学习队列管理输出和 Task 5.6 的学习计划配置输出，使用以下关键资源：

**Task 5.3 输出参考：**
- LearningQueueService：`WordApp/Services/LearningQueueService.swift` - 学习队列管理服务
- LearningQueue：`WordApp/Models/LearningQueue.swift` - 学习队列数据模型
- 支持自评反馈数据（通过 UserFeedbackService）

**Task 5.2 输出参考：**
- UserFeedback：`WordApp/Models/UserFeedback.swift` - 用户反馈数据模型
- UserFeedbackService：`WordApp/Services/UserFeedbackService.swift` - 用户反馈服务
- 反馈类型：`known`（认识，+1）、`fuzzy`（模糊，+0）、`unknown`（不认识，-1）

**Task 5.6 输出参考：**
- LearningPlan：`WordApp/Models/LearningPlan.swift` - 学习计划数据模型
- LearningPlanManager：`WordApp/Services/LearningPlanManager.swift` - 学习计划管理器
- 每日目标：`dailyNewWordGoal`、`dailyReviewGoal`

**Task 3.3 输出参考：**
- DatabaseService：`WordApp/Services/DatabaseService.swift` - 数据库服务层
- 支持单词记录的 CRUD 操作
- 需要扩展数据库 Schema，添加熟悉度等级、间隔时间、难度因子、下次复习时间字段

**Task 3.4 输出参考：**
- WordRepository：`WordApp/Services/WordRepository.swift` - 单词数据访问层
- 需要扩展查询方法，支持按 next_review_time 查询

**集成要点：**
- SM-2 算法需要基于用户自评反馈（UserFeedback）计算熟悉度等级
- 需要更新 Word 模型，添加熟悉度等级、间隔时间、难度因子、下次复习时间字段
- 需要扩展数据库 Schema，添加相应字段
- 需要扩展 WordRepository，支持按 next_review_time 查询
- 算法参数需要可配置（UserDefaults 存储）

## Objective
实现 SM-2 遗忘曲线算法的核心逻辑，包括熟悉度等级计算、间隔时间计算、难度因子调整和复习时间更新。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **扩展 Word 数据模型：** 
   - 更新 `WordApp/Models/Word.swift` 文件
   - 添加 SM-2 算法相关字段：
     - `familiarityLevel: Int` - 熟悉度等级（0-5，默认 0）
     - `interval: Int` - 间隔时间（天数，默认 1）
     - `easeFactor: Double` - 难度因子（1.3-2.5，默认 2.5）
     - `nextReviewTime: String?` - 下次复习时间（ISO 8601 格式，可选）
     - `consecutiveFailures: Int` - 连续失败次数（默认 0）
   - 更新 `toDatabaseRow()` 和 `init(fromDatabaseRow:)` 方法
   - 确保 Codable 协议支持新字段

2. **扩展数据库 Schema：** 
   - 更新 `WordApp/Services/DatabaseService.swift` 文件
   - 在 `words` 表中添加新字段：
     - `familiarity_level INTEGER DEFAULT 0`
     - `interval INTEGER DEFAULT 1`
     - `ease_factor REAL DEFAULT 2.5`
     - `next_review_time TEXT`
     - `consecutive_failures INTEGER DEFAULT 0`
   - 更新数据库版本（从版本 3 升级到版本 4）
   - 在迁移逻辑中添加版本 3 到 4 的迁移：
     - 使用 `ALTER TABLE` 添加新字段
     - 为现有单词设置默认值
   - 创建索引（可选，优化查询性能）：
     - `CREATE INDEX idx_words_next_review_time ON words(next_review_time)`

3. **实现熟悉度等级计算：** 
   - 创建 `WordApp/Services/SM2Algorithm.swift` 文件
   - 实现 `calculateFamiliarityLevel(currentLevel:feedback:)` 方法：
     - 输入：当前熟悉度等级（0-5）、用户反馈类型（known/fuzzy/unknown）
     - 逻辑：
       - `known`（认识）：+1
       - `fuzzy`（模糊）：+0
       - `unknown`（不认识）：-1
     - 限制：结果必须在 0-5 范围内
     - 返回：新的熟悉度等级
   - 实现边界检查：
     - 如果计算结果 < 0，返回 0
     - 如果计算结果 > 5，返回 5

4. **实现间隔时间计算：** 
   - 在 `SM2Algorithm.swift` 中实现 `calculateInterval(currentInterval:easeFactor:isFirstTime:)` 方法：
     - 输入：当前间隔时间（天数）、难度因子、是否首次学习
     - 逻辑：
       - 如果首次学习（`isFirstTime = true`）：返回 1（天）
       - 否则：使用 SM-2 公式 `interval = previous_interval * ease_factor`
     - 返回：新的间隔时间（天数，向上取整）
   - 实现边界检查：
     - 如果计算结果 < 1，返回 1
     - 如果计算结果 > 365，返回 365（可选，限制最大间隔）

5. **实现难度因子调整：** 
   - 在 `SM2Algorithm.swift` 中实现 `adjustEaseFactor(currentEaseFactor:feedback:consecutiveFailures:)` 方法：
     - 输入：当前难度因子、用户反馈类型、连续失败次数
     - 逻辑：
       - 如果反馈为 `known`（认识）：`ease_factor += 0.1`
       - 如果反馈为 `fuzzy`（模糊）：`ease_factor += 0.0`（不变）
       - 如果反馈为 `unknown`（不认识）：`ease_factor -= 0.2`
     - 限制：结果必须在 1.3-2.5 范围内
     - 返回：新的难度因子
   - 实现边界检查：
     - 如果计算结果 < 1.3，返回 1.3
     - 如果计算结果 > 2.5，返回 2.5

6. **实现复习时间更新：** 
   - 在 `SM2Algorithm.swift` 中实现 `calculateNextReviewTime(currentTime:interval:)` 方法：
     - 输入：当前时间（Date）、间隔时间（天数）
     - 逻辑：
       - 计算 `next_review_time = current_time + interval`（天数）
       - 转换为 ISO 8601 格式字符串
     - 返回：下次复习时间（ISO 8601 格式字符串）
   - 实现 `updateWordAfterReview(word:feedback:)` 方法：
     - 输入：单词对象、用户反馈类型
     - 逻辑：
       - 调用 `calculateFamiliarityLevel()` 更新熟悉度等级
       - 调用 `adjustEaseFactor()` 更新难度因子
       - 调用 `calculateInterval()` 计算新的间隔时间
       - 调用 `calculateNextReviewTime()` 计算下次复习时间
       - 更新连续失败次数（如果反馈为 `unknown`，+1；否则重置为 0）
       - 保存到数据库（使用 DatabaseService）
     - 返回：更新后的单词对象

7. **添加算法参数配置：** 
   - 创建 `SM2Config` 结构体（Codable）：
     - `initialEaseFactor: Double` - 初始难度因子（默认 2.5）
     - `easeFactorIncrease: Double` - 成功时增加的难度因子（默认 0.1）
     - `easeFactorDecrease: Double` - 失败时减少的难度因子（默认 0.2）
     - `minEaseFactor: Double` - 最小难度因子（默认 1.3）
     - `maxEaseFactor: Double` - 最大难度因子（默认 2.5）
     - `minInterval: Int` - 最小间隔时间（默认 1）
     - `maxInterval: Int` - 最大间隔时间（默认 365）
   - 创建 `SM2ConfigManager` 单例：
     - 使用 `@Published` 发布配置变化
     - 提供 `loadConfig()` 和 `saveConfig(_:)` 方法
     - 使用 UserDefaults 持久化存储（key: "SM2Config"）
     - 提供默认配置（如果不存在，使用默认值）
   - 在 `SM2Algorithm` 中使用配置：
     - 使用 `SM2ConfigManager.shared.config` 获取配置
     - 在计算中使用配置参数，而不是硬编码值

8. **扩展 WordRepository：** 
   - 更新 `WordApp/Services/WordRepository.swift` 文件
   - 添加查询方法：
     - `getWordsForReview(beforeDate:)` - 获取需要复习的单词（next_review_time <= beforeDate）
     - `updateWordReviewInfo(_:)` - 更新单词的复习信息（熟悉度等级、间隔时间、难度因子、下次复习时间）
   - 使用 DatabaseService 执行数据库操作

9. **创建 SM2Algorithm 主类：** 
   - 在 `SM2Algorithm.swift` 中创建 `SM2Algorithm` 类或结构体：
     - 实现所有计算方法（熟悉度等级、间隔时间、难度因子、复习时间）
     - 实现 `updateWordAfterReview()` 方法
     - 使用 `@MainActor` 确保主线程操作
     - 使用 DatabaseService 和 WordRepository 执行数据库操作
   - 提供静态方法或单例模式：
     - 使用单例模式（`SM2Algorithm.shared`）或静态方法
     - 确保线程安全

**技术实现：**
- 使用 Swift 实现 SM-2 算法核心逻辑
- 使用 Date 和 Calendar 处理时间计算
- 使用 UserDefaults 持久化存储算法配置
- 使用 DatabaseService 执行数据库操作
- 使用 @MainActor 确保主线程更新
- 使用 @Published 发布配置变化

**设计决策：**
- 熟悉度等级：0-5 等级，基于自评反馈（认识+1，模糊+0，不认识-1）
- 间隔时间：使用 SM-2 公式 `interval = previous_interval * ease_factor`
- 难度因子：初始值 2.5，根据反馈调整（成功+0.1，失败-0.2），限制在 1.3-2.5
- 复习时间：计算 `next_review_time = current_time + interval`
- 算法参数：可配置，使用 UserDefaults 存储，提供默认值
- 数据库迁移：使用版本 4，在现有数据库中添加新字段

**特殊处理：**
- 首次学习：间隔时间固定为 1 天
- 边界检查：熟悉度等级限制在 0-5，难度因子限制在 1.3-2.5，间隔时间限制在 1-365 天
- 连续失败：跟踪连续失败次数，用于难度因子调整
- 时间格式：使用 ISO 8601 格式存储时间
- 数据库迁移：使用 `ALTER TABLE` 添加新字段，为现有单词设置默认值

## Expected Output
- **主要交付物：** 
  - `WordApp/Services/SM2Algorithm.swift` - SM-2 算法实现（400+ 行）
  - `WordApp/Services/SM2ConfigManager.swift` - 算法配置管理器（可选，或集成到 SM2Algorithm.swift）
  - 更新了 `WordApp/Models/Word.swift` - 添加 SM-2 算法相关字段
  - 更新了 `WordApp/Services/DatabaseService.swift` - 扩展数据库 Schema（版本 4）
  - 更新了 `WordApp/Services/WordRepository.swift` - 添加复习相关查询方法
- **成功标准：** 
  - 熟悉度等级计算功能正常，支持 0-5 等级，基于自评反馈
  - 间隔时间计算功能正常，使用 SM-2 公式，处理首次学习情况
  - 难度因子调整功能正常，根据反馈调整，限制在 1.3-2.5 范围内
  - 复习时间更新功能正常，计算 next_review_time，更新数据库
  - 算法参数配置功能正常，使用 UserDefaults 存储，提供默认值
  - 数据库迁移功能正常，从版本 3 升级到版本 4，添加新字段
  - 所有功能支持边界检查和错误处理
- **文件位置：** 
  - 主要文件：`WordApp/Services/SM2Algorithm.swift`
  - 可选文件：`WordApp/Services/SM2ConfigManager.swift`（如果创建独立管理器）

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_06_遗忘曲线算法实现/Task_6_1_实现_SM2_算法核心逻辑.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

