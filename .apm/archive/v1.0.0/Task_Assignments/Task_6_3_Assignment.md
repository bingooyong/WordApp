---
task_ref: "Task 6.3 - 实现 Leitner 系统备选方案"
agent_assignment: "Agent_AlgorithmEngineer_Advanced"
memory_log_path: ".apm/Memory/Phase_06_遗忘曲线算法实现/Task_6_3_实现_Leitner_系统备选方案.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现 Leitner 系统备选方案

## Task Reference
Implementation Plan: **Task 6.3 - 实现 Leitner 系统备选方案** assigned to **Agent_AlgorithmEngineer_Advanced**

## Context from Dependencies
基于 Task 6.1 的 SM-2 算法核心逻辑输出，参考其实现模式，使用以下关键资源：

**Task 6.1 输出参考：**
- SM2Algorithm：`WordApp/Services/SM2Algorithm.swift` - SM-2 算法实现（参考实现模式）
- Word 模型已扩展：包含 familiarityLevel, interval, easeFactor, nextReviewTime, consecutiveFailures 字段
- 需要扩展 Word 模型，添加 box_index 字段（Leitner 盒子索引）

**Task 3.3 输出参考：**
- DatabaseService：`WordApp/Services/DatabaseService.swift` - 数据库服务层
- 需要扩展数据库 Schema，添加 box_index 字段

**Task 3.4 输出参考：**
- WordRepository：`WordApp/Services/WordRepository.swift` - 单词数据访问层
- 需要扩展查询方法，支持按 box_index 查询

**集成要点：**
- Leitner 系统需要实现 5 个盒子的复习间隔系统
- 需要支持算法切换（SM-2 或 Leitner）
- 需要扩展 Word 模型和数据库 Schema，添加 box_index 字段
- 需要实现盒子升级、降级和调度逻辑

## Objective
实现 Leitner 盒子系统作为 SM-2 算法的备选方案，支持算法切换，为用户提供更多选择。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **扩展 Word 数据模型：** 
   - 更新 `WordApp/Models/Word.swift` 文件
   - 添加 Leitner 系统相关字段：
     - `boxIndex: Int` - 盒子索引（0-4，默认 0）
   - 更新 `toDatabaseRow()` 和 `init(fromDatabaseRow:)` 方法
   - 确保 Codable 协议支持新字段

2. **扩展数据库 Schema：** 
   - 更新 `WordApp/Services/DatabaseService.swift` 文件
   - 在 `words` 表中添加新字段：
     - `box_index INTEGER DEFAULT 0`
   - 更新数据库版本（从版本 4 升级到版本 5）
   - 在迁移逻辑中添加版本 4 到 5 的迁移：
     - 使用 `ALTER TABLE` 添加新字段
     - 为现有单词设置默认值（box_index = 0）
   - 创建索引（可选，优化查询性能）：
     - `CREATE INDEX idx_words_box_index ON words(box_index)`

3. **实现 Leitner 盒子系统：** 
   - 创建 `WordApp/Services/LeitnerAlgorithm.swift` 文件
   - 定义盒子间隔配置：
     - 盒子 0：1 天
     - 盒子 1：3 天
     - 盒子 2：7 天
     - 盒子 3：14 天
     - 盒子 4：30 天
   - 实现 `getBoxInterval(boxIndex:)` 方法：
     - 输入：盒子索引（0-4）
     - 返回：盒子间隔（天数）
   - 实现盒子配置管理器（可选）：
     - 使用 UserDefaults 存储盒子间隔配置
     - 支持用户自定义盒子间隔

4. **实现盒子升级逻辑：** 
   - 在 LeitnerAlgorithm 中实现 `upgradeBox(word:)` 方法：
     - 输入：单词对象
     - 逻辑：
       - 如果 box_index < 4：box_index + 1
       - 如果 box_index >= 4：保持不变（最高盒子）
       - 计算新的 next_review_time = current_time + box_interval
       - 更新数据库
     - 返回：更新后的单词对象
   - 实现升级逻辑：
     - 使用 Calendar 计算新的复习时间
     - 转换为 ISO 8601 格式字符串
     - 保存到数据库（使用 WordRepository.updateWordReviewInfo()）

5. **实现盒子降级逻辑：** 
   - 在 LeitnerAlgorithm 中实现 `downgradeBox(word:)` 方法：
     - 输入：单词对象
     - 逻辑：
       - 如果 box_index > 0：box_index - 1
       - 如果 box_index <= 0：保持不变（最低盒子）
       - 计算新的 next_review_time = current_time + box_interval
       - 更新数据库
     - 返回：更新后的单词对象
   - 实现降级逻辑：
     - 使用 Calendar 计算新的复习时间
     - 转换为 ISO 8601 格式字符串
     - 保存到数据库

6. **实现盒子调度逻辑：** 
   - 在 LeitnerAlgorithm 中实现 `generateReviewQueue(beforeDate:)` 方法：
     - 输入：截止日期（Date，默认为当前时间）
     - 逻辑：
       - 筛选需要复习的单词（next_review_time <= beforeDate）
       - 按 box_index 排序（越小越优先）
       - 返回排序后的单词数组
     - 返回：需要复习的单词数组（[Word]）
   - 实现调度逻辑：
     - 使用 WordRepository.getWordsForReview(beforeDate:) 查询
     - 按 box_index 升序排序
     - 处理 nil 值（box_index 为 nil 的单词排在最后）

7. **实现单词更新逻辑：** 
   - 在 LeitnerAlgorithm 中实现 `updateWordAfterReview(word:feedback:)` 方法：
     - 输入：单词对象、用户反馈类型（known/fuzzy/unknown）
     - 逻辑：
       - 如果反馈为 `known`（认识）：调用 upgradeBox()
       - 如果反馈为 `fuzzy`（模糊）：保持当前盒子（不升级也不降级）
       - 如果反馈为 `unknown`（不认识）：调用 downgradeBox()
       - 保存到数据库
     - 返回：更新后的单词对象
   - 实现更新逻辑：
     - 根据反馈类型调用相应的升级/降级方法
     - 使用事务确保数据一致性
     - 处理更新错误

8. **添加算法切换功能：** 
   - 创建 `AlgorithmType` 枚举：
     - `sm2` - SM-2 算法
     - `leitner` - Leitner 算法
   - 创建 `AlgorithmConfigManager` 单例：
     - 使用 `@Published` 发布算法选择变化
     - 提供 `getSelectedAlgorithm()` 和 `setSelectedAlgorithm(_:)` 方法
     - 使用 UserDefaults 持久化存储（key: "SelectedAlgorithm"）
     - 提供默认值（SM-2）
   - 在设置界面添加算法选择：
     - 在 SettingsView 中添加算法选择选项（Picker）
     - 显示当前选择的算法
     - 保存用户选择

9. **扩展 WordRepository：** 
   - 更新 `WordApp/Services/WordRepository.swift` 文件
   - 添加查询方法（如果尚未添加）：
     - `getWordsForReview(beforeDate:)` - 获取需要复习的单词
     - `updateWordReviewInfo(_:)` - 更新单词的复习信息
   - 添加按盒子查询方法（可选）：
     - `getWordsByBoxIndex(_:)` - 获取指定盒子的单词

10. **创建 LeitnerAlgorithm 主类：** 
    - 在 LeitnerAlgorithm.swift 中创建 `LeitnerAlgorithm` 类：
      - 实现所有方法（盒子升级、降级、调度、单词更新）
      - 使用 `@MainActor` 确保主线程操作
      - 使用 DatabaseService 和 WordRepository 执行数据库操作
    - 提供单例模式：
      - 使用单例模式（`LeitnerAlgorithm.shared`）
      - 确保线程安全（使用 @MainActor）

**技术实现：**
- 使用 Swift 实现 Leitner 算法
- 使用 Date 和 Calendar 处理时间计算
- 使用 UserDefaults 持久化存储算法选择
- 使用 DatabaseService 执行数据库操作
- 使用 @MainActor 确保主线程更新
- 使用 @Published 发布算法选择变化

**设计决策：**
- 盒子系统：5 个盒子，间隔分别为 1 天、3 天、7 天、14 天、30 天
- 盒子升级：正确回答后升级到下一盒子（box_index + 1，最高为 4）
- 盒子降级：错误回答后降级到前一盒子（box_index - 1，最低为 0）
- 盒子调度：按 box_index 排序（越小越优先）
- 算法切换：用户可以在设置中选择 SM-2 或 Leitner
- 数据库迁移：使用版本 5，在现有数据库中添加 box_index 字段

**特殊处理：**
- 边界检查：box_index 限制在 0-4 范围内
- 时间格式：使用 ISO 8601 格式存储时间
- 数据库迁移：使用 `ALTER TABLE` 添加新字段，为现有单词设置默认值
- 算法切换：保存用户选择，应用启动时自动加载

## Expected Output
- **主要交付物：** 
  - `WordApp/Services/LeitnerAlgorithm.swift` - Leitner 算法实现（400+ 行）
  - 更新了 `WordApp/Models/Word.swift` - 添加 box_index 字段
  - 更新了 `WordApp/Services/DatabaseService.swift` - 扩展数据库 Schema（版本 5）
  - 更新了 `WordApp/Views/MainView.swift` - 在设置界面添加算法选择
  - 算法切换功能
- **成功标准：** 
  - Leitner 盒子系统功能正常，支持 5 个盒子，间隔分别为 1/3/7/14/30 天
  - 盒子升级功能正常，正确回答后升级到下一盒子
  - 盒子降级功能正常，错误回答后降级到前一盒子
  - 盒子调度功能正常，按 box_index 排序生成复习队列
  - 算法切换功能正常，用户可以在设置中选择 SM-2 或 Leitner
  - 数据库迁移功能正常，从版本 4 升级到版本 5，添加 box_index 字段
  - 所有功能支持边界检查和错误处理
- **文件位置：** 
  - 主要文件：`WordApp/Services/LeitnerAlgorithm.swift`

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_06_遗忘曲线算法实现/Task_6_3_实现_Leitner_系统备选方案.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

