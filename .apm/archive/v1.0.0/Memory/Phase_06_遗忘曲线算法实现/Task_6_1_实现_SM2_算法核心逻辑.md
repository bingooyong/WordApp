---
agent: Agent_AlgorithmEngineer_Core
task_ref: Task 6.1
status: Completed
ad_hoc_delegation: false
compatibility_issues: false
important_findings: false
---

# Task Log: Task 6.1 - 实现 SM-2 算法核心逻辑

## Summary
实现了完整的 SM-2 遗忘曲线算法核心逻辑，包括熟悉度等级计算、间隔时间计算、难度因子调整和复习时间更新。扩展了 Word 数据模型和数据库 Schema，创建了 SM2Algorithm 服务和配置管理器，并扩展了 WordRepository 以支持复习相关查询。

## Details
基于 Task 5.3 的学习队列管理输出和 Task 5.6 的学习计划配置输出，完成了以下工作：

1. **扩展了 Word 数据模型**：
   - 更新了 `WordApp/Models/Word.swift` 文件
   - 添加了 SM-2 算法相关字段：
     - `familiarityLevel: Int` - 熟悉度等级（0-5，默认 0）
     - `interval: Int` - 间隔时间（天数，默认 1）
     - `easeFactor: Double` - 难度因子（1.3-2.5，默认 2.5）
     - `nextReviewTime: String?` - 下次复习时间（ISO 8601 格式，可选）
     - `consecutiveFailures: Int` - 连续失败次数（默认 0）
   - 更新了 `init()` 方法，添加新字段的默认值
   - 更新了 `toDatabaseRow()` 方法，包含新字段
   - 更新了 `init(fromDatabaseRow:)` 方法，从数据库行读取新字段
   - 确保 Codable 协议支持新字段（新字段仅在数据库操作时使用，JSON 中不包含）

2. **扩展了数据库 Schema**：
   - 更新了 `WordApp/Services/DatabaseService.swift` 文件
   - 在 `words` 表中添加了新字段：
     - `familiarity_level INTEGER DEFAULT 0`
     - `interval INTEGER DEFAULT 1`
     - `ease_factor REAL DEFAULT 2.5`
     - `next_review_time TEXT`
     - `consecutive_failures INTEGER DEFAULT 0`
   - 更新了数据库版本（从版本 3 升级到版本 4）
   - 在迁移逻辑中添加了版本 3 到 4 的迁移：
     - 使用 `ALTER TABLE` 添加新字段
     - 为现有单词设置默认值
     - 创建索引（`idx_words_next_review_time`）优化查询性能
   - 处理跨版本迁移（从 0 直接到 4）

3. **实现了熟悉度等级计算**：
   - 在 `SM2Algorithm.swift` 中实现了 `calculateFamiliarityLevel(currentLevel:feedback:)` 方法：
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

4. **实现了间隔时间计算**：
   - 在 `SM2Algorithm.swift` 中实现了 `calculateInterval(currentInterval:easeFactor:isFirstTime:)` 方法：
     - 输入：当前间隔时间（天数）、难度因子、是否首次学习
     - 逻辑：
       - 如果首次学习（`isFirstTime = true`）：返回 1（天）
       - 否则：使用 SM-2 公式 `interval = previous_interval * ease_factor`
     - 返回：新的间隔时间（天数，向上取整）
   - 实现边界检查：
     - 如果计算结果 < 1，返回 1
     - 如果计算结果 > 365，返回 365（限制最大间隔）

5. **实现了难度因子调整**：
   - 在 `SM2Algorithm.swift` 中实现了 `adjustEaseFactor(currentEaseFactor:feedback:consecutiveFailures:)` 方法：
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

6. **实现了复习时间更新**：
   - 在 `SM2Algorithm.swift` 中实现了 `calculateNextReviewTime(currentTime:interval:)` 方法：
     - 输入：当前时间（Date）、间隔时间（天数）
     - 逻辑：
       - 计算 `next_review_time = current_time + interval`（天数）
       - 转换为 ISO 8601 格式字符串
     - 返回：下次复习时间（ISO 8601 格式字符串）
   - 实现了 `updateWordAfterReview(word:feedback:)` 方法：
     - 输入：单词对象、用户反馈类型
     - 逻辑：
       - 调用 `calculateFamiliarityLevel()` 更新熟悉度等级
       - 调用 `adjustEaseFactor()` 更新难度因子
       - 调用 `calculateInterval()` 计算新的间隔时间
       - 调用 `calculateNextReviewTime()` 计算下次复习时间
       - 更新连续失败次数（如果反馈为 `unknown`，+1；否则重置为 0）
       - 如果熟悉度等级达到 5，标记为已掌握
       - 保存到数据库（使用 WordRepository.updateWordReviewInfo()）
     - 返回：更新后的单词对象

7. **添加了算法参数配置**：
   - 创建了 `SM2Config` 结构体（Codable）：
     - `initialEaseFactor: Double` - 初始难度因子（默认 2.5）
     - `easeFactorIncrease: Double` - 成功时增加的难度因子（默认 0.1）
     - `easeFactorDecrease: Double` - 失败时减少的难度因子（默认 0.2）
     - `minEaseFactor: Double` - 最小难度因子（默认 1.3）
     - `maxEaseFactor: Double` - 最大难度因子（默认 2.5）
     - `minInterval: Int` - 最小间隔时间（默认 1）
     - `maxInterval: Int` - 最大间隔时间（默认 365）
   - 创建了 `SM2ConfigManager` 单例：
     - 使用 `@Published` 发布配置变化
     - 提供 `loadConfig()` 和 `saveConfig(_:)` 方法
     - 使用 UserDefaults 持久化存储（key: "SM2Config"）
     - 提供默认配置（如果不存在，使用默认值）
   - 在 `SM2Algorithm` 中使用配置：
     - 使用 `SM2ConfigManager.shared.config` 获取配置
     - 在计算中使用配置参数，而不是硬编码值

8. **扩展了 WordRepository**：
   - 更新了 `WordApp/Services/WordRepository.swift` 文件
   - 在协议中添加了查询方法：
     - `getWordsForReview(beforeDate:)` - 获取需要复习的单词（next_review_time <= beforeDate）
     - `updateWordReviewInfo(_:)` - 更新单词的复习信息（熟悉度等级、间隔时间、难度因子、下次复习时间）
   - 在 `WordRepositoryImpl` 中实现了这些方法：
     - 使用 DatabaseService 执行数据库操作
     - 使用 SQLite.swift 查询和更新
   - 在 `MockWordRepository` 中也实现了这些方法（用于单元测试）

9. **创建了 SM2Algorithm 主类**：
   - 在 `SM2Algorithm.swift` 中创建了 `SM2Algorithm` 类：
     - 实现所有计算方法（熟悉度等级、间隔时间、难度因子、复习时间）
     - 实现 `updateWordAfterReview()` 方法
     - 使用 `@MainActor` 确保主线程操作
     - 使用 DatabaseService 和 WordRepository 执行数据库操作
   - 提供单例模式：
     - 使用单例模式（`SM2Algorithm.shared`）
     - 确保线程安全（使用 @MainActor）

**技术实现细节**：
- 使用 Swift 实现 SM-2 算法核心逻辑
- 使用 Date 和 Calendar 处理时间计算
- 使用 UserDefaults 持久化存储算法配置
- 使用 DatabaseService 执行数据库操作
- 使用 @MainActor 确保主线程更新
- 使用 @Published 发布配置变化
- 使用 SQLite.swift 执行数据库查询和更新

**设计决策**：
- 熟悉度等级：0-5 等级，基于自评反馈（认识+1，模糊+0，不认识-1）
- 间隔时间：使用 SM-2 公式 `interval = previous_interval * ease_factor`，首次学习固定为 1 天
- 难度因子：初始值 2.5，根据反馈调整（成功+0.1，失败-0.2），限制在 1.3-2.5
- 复习时间：计算 `next_review_time = current_time + interval`
- 算法参数：可配置，使用 UserDefaults 存储，提供默认值
- 数据库迁移：使用版本 4，在现有数据库中添加新字段

**特殊处理**：
- 首次学习：间隔时间固定为 1 天
- 边界检查：熟悉度等级限制在 0-5，难度因子限制在 1.3-2.5，间隔时间限制在 1-365 天
- 连续失败：跟踪连续失败次数，用于难度因子调整
- 时间格式：使用 ISO 8601 格式存储时间
- 数据库迁移：使用 `ALTER TABLE` 添加新字段，为现有单词设置默认值
- 已掌握标记：如果熟悉度等级达到 5，自动标记为已掌握

## Output
- **主要文件**：
  - `WordApp/Services/SM2Algorithm.swift` - SM-2 算法实现（约 400 行）
  - 更新了 `WordApp/Models/Word.swift` - 添加 SM-2 算法相关字段
  - 更新了 `WordApp/Services/DatabaseService.swift` - 扩展数据库 Schema（版本 4）
  - 更新了 `WordApp/Services/WordRepository.swift` - 添加复习相关查询方法
- **功能特性**：
  - 熟悉度等级计算功能：支持 0-5 等级，基于自评反馈
  - 间隔时间计算功能：使用 SM-2 公式，处理首次学习情况
  - 难度因子调整功能：根据反馈调整，限制在 1.3-2.5 范围内
  - 复习时间更新功能：计算 next_review_time，更新数据库
  - 算法参数配置功能：使用 UserDefaults 存储，提供默认值
  - 数据库迁移功能：从版本 3 升级到版本 4，添加新字段
  - 所有功能支持边界检查和错误处理

## Issues
None

## Next Steps
- 集成 SM-2 算法到学习队列生成逻辑（Task 6.2）
- 实现复习队列生成（根据 next_review_time 筛选单词）
- 添加算法参数配置界面（允许用户自定义算法参数）
- 优化数据库查询性能（使用索引）
- 实现算法效果统计（显示算法对学习效果的影响）

