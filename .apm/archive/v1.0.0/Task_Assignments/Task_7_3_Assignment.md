---
task_ref: "Task 7.3 - 实现复习排除逻辑"
agent_assignment: "Agent_SwiftDeveloper_Data"
memory_log_path: ".apm/Memory/Phase_07_熟练掌握标记功能/Task_7_3_实现复习排除逻辑.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现复习排除逻辑

## Task Reference
Implementation Plan: **Task 7.3 - 实现复习排除逻辑** assigned to **Agent_SwiftDeveloper_Data**

## Context from Dependencies
基于 Task 7.1 的熟练掌握标记数据模型输出和 Task 6.2 的复习调度系统输出，使用以下关键资源：

**Task 7.1 输出参考：**
- WordRepository：`WordApp/Services/WordRepository.swift` - 已扩展熟练掌握标记相关查询方法
- 标记状态查询：`getMasteredWords()`, `getUnmasteredWords()`
- Word 模型包含 `is_mastered: Bool` 字段

**Task 6.2 输出参考：**
- ReviewScheduler：`WordApp/Services/ReviewScheduler.swift` - 复习调度服务
- 复习队列生成：`generateReviewQueue(beforeDate:)`
- 需要更新复习队列生成逻辑，排除已标记单词

**Task 5.3 输出参考：**
- LearningQueueService：`WordApp/Services/LearningQueueService.swift` - 学习队列管理服务
- 学习队列生成：`generateLearningQueue(newGoal:reviewGoal:deckIds:)`
- 需要更新学习队列生成逻辑，新词学习不排除，但复习队列排除

**集成要点：**
- 复习队列生成必须排除 is_mastered=true 的单词
- 新词学习不排除（用户仍可学习新词）
- 需要实现排除统计和排除恢复功能

## Objective
实现熟练掌握标记后的复习排除逻辑，确保标记为熟练掌握的单词不进入复习队列，但保留在新词学习中。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **更新复习队列生成：** 
   - 更新 `WordApp/Services/ReviewScheduler.swift` 文件
   - 修改 `generateReviewQueue(beforeDate:)` 方法：
     - 在查询条件中添加 `is_mastered = false` 筛选
     - 修改查询条件：`next_review_time <= beforeDate AND is_mastered = false`
     - 确保已标记的单词不进入复习队列
   - 更新 WordRepository 的查询方法（如果尚未支持）：
     - 更新 `getWordsForReview(beforeDate:)` 方法
     - 添加 `excludeMastered: Bool` 参数（默认为 true）
     - 在查询中添加 `is_mastered = false` 条件
   - 测试排除逻辑：
     - 创建测试数据（部分单词标记为已掌握）
     - 验证复习队列不包含已标记单词

2. **更新学习队列生成：** 
   - 更新 `WordApp/Services/LearningQueueService.swift` 文件
   - 修改新词队列生成逻辑：
     - 新词学习不排除已标记单词（用户仍可学习新词）
     - 保持原有逻辑不变
   - 修改复习队列生成逻辑：
     - 复习队列排除已标记单词
     - 在生成复习队列时添加 `is_mastered = false` 筛选
     - 调用 ReviewScheduler 的生成方法（已包含排除逻辑）
   - 确保逻辑正确：
     - 新词队列：不排除已标记单词
     - 复习队列：排除已标记单词

3. **实现排除统计：** 
   - 在 ReviewScheduler 或 WordRepository 中实现排除统计：
     - `getExcludedWordCount()` - 获取排除的单词数量（is_mastered=true 的数量）
   - 实现统计逻辑：
     - 查询 `is_mastered = true` 的单词数量
     - 使用 `COUNT(*)` SQL 查询
     - 返回统计结果
   - 在界面中展示统计信息：
     - 在学习界面或统计界面显示排除的单词数量
     - 实时更新统计信息
     - 使用 Task 和 async/await 异步查询

4. **实现排除恢复：** 
   - 在 WordRepository 中实现排除恢复功能：
     - 使用现有的 `unmarkWordsAsMastered(wordIds:)` 方法
     - 取消 is_mastered 标记后，单词重新进入复习队列
   - 实现恢复逻辑：
     - 取消标记后，更新 next_review_time（可选，设置为当前时间或根据熟悉度计算）
     - 确保单词重新进入复习队列
     - 保存到数据库
   - 创建恢复界面（可选）：
     - 在设置或数据管理界面中添加"恢复已掌握单词"选项
     - 显示已掌握单词列表，支持批量恢复
     - 提供确认提示，防止误操作

5. **测试排除逻辑：** 
   - 创建测试用例：
     - 测试标记后不进入复习队列
     - 测试取消标记后重新进入复习队列
     - 测试新词学习不排除已标记单词
     - 测试复习队列排除已标记单词
   - 验证排除逻辑正确性：
     - 标记单词后，验证复习队列不包含该单词
     - 取消标记后，验证复习队列包含该单词
     - 验证新词队列不受影响
   - 生成测试报告：
     - 记录测试结果
     - 记录发现的问题
     - 提供修复建议

**技术实现：**
- 使用 Swift 实现复习排除逻辑
- 使用 SQLite.swift 执行数据库查询
- 更新 ReviewScheduler 和 LearningQueueService
- 使用 Task 和 async/await 处理异步操作
- 使用 @MainActor 确保主线程更新

**设计决策：**
- 复习队列排除：已标记单词不进入复习队列
- 新词学习不排除：用户仍可学习新词
- 排除统计：实时显示排除的单词数量
- 排除恢复：支持误标记后恢复学习
- 测试验证：全面测试排除逻辑的正确性

**特殊处理：**
- 查询条件：在查询中添加 is_mastered = false 筛选
- 逻辑分离：新词学习和复习队列使用不同的逻辑
- 恢复逻辑：取消标记后更新 next_review_time，确保重新进入复习队列
- 错误处理：操作失败时显示友好的错误提示

## Expected Output
- **主要交付物：** 
  - 更新了 `WordApp/Services/ReviewScheduler.swift` - 更新复习队列生成逻辑
  - 更新了 `WordApp/Services/LearningQueueService.swift` - 更新学习队列生成逻辑
  - 更新了 `WordApp/Services/WordRepository.swift` - 添加排除统计方法
  - 复习排除逻辑（集成到复习调度系统）
  - 排除统计功能
  - 排除恢复功能
  - 测试验证报告
- **成功标准：** 
  - 复习队列生成排除已标记单词，逻辑正确
  - 新词学习不排除已标记单词，逻辑正确
  - 排除统计功能正常，实时显示排除的单词数量
  - 排除恢复功能正常，支持误标记后恢复学习
  - 测试验证通过，排除逻辑正确性得到确认
- **文件位置：** 
  - 更新文件：`WordApp/Services/ReviewScheduler.swift`, `WordApp/Services/LearningQueueService.swift`, `WordApp/Services/WordRepository.swift`

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_07_熟练掌握标记功能/Task_7_3_实现复习排除逻辑.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

