---
task_ref: "Task 8.3 - 实现易忘词强化学习"
agent_assignment: "Agent_AlgorithmEngineer_Advanced"
memory_log_path: ".apm/Memory/Phase_08_易忘词自动沉淀/Task_8_3_实现易忘词强化学习.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现易忘词强化学习

## Task Reference
Implementation Plan: **Task 8.3 - 实现易忘词强化学习** assigned to **Agent_AlgorithmEngineer_Advanced**

## Context from Dependencies
基于 Task 8.2 的易忘词词书自动生成输出和 Task 5.4 的学习主界面输出，使用以下关键资源：

**Task 8.2 输出参考：**
- DifficultWordDeckService：`WordApp/Services/DifficultWordDeckService.swift` - 易忘词词书服务
- 易忘词词书：自动生成的词书，包含易忘词

**Task 5.4 输出参考：**
- LearningView：`WordApp/Views/LearningView.swift` - 学习主界面
- 学习流程：新词学习 → 复习 → 完成

**Task 5.3 输出参考：**
- LearningQueueService：`WordApp/Services/LearningQueueService.swift` - 学习队列管理服务
- 学习队列生成：`generateLearningQueue(newGoal:reviewGoal:deckIds:)`
- 支持根据词书 ID 生成学习队列

**集成要点：**
- 在学习界面添加易忘词强化入口
- 从易忘词词书获取单词，优先学习易忘词
- 提供学习进度统计和完成提示

## Objective
实现易忘词强化学习功能，在学习界面提供易忘词学习入口，优先学习易忘词，提供学习进度统计。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **在学习界面添加易忘词强化入口：** 
   - 更新 `WordApp/Views/LearningView.swift` 文件
   - 添加易忘词强化入口按钮：
     - 显示易忘词数量（从 DifficultWordDeckService 获取）
     - 按钮样式：使用 CardView 或 Button，显示易忘词图标和数量
     - 按钮位置：在学习界面顶部或侧边栏
   - 实现按钮点击逻辑：
     - 点击后进入易忘词学习模式
     - 切换到易忘词学习视图（使用 NavigationLink 或 Sheet）
   - 显示易忘词数量：
     - 使用 Task 和 async/await 异步查询易忘词数量
     - 实时更新易忘词数量
     - 如果易忘词数量为 0，显示提示信息

2. **实现易忘词学习队列：** 
   - 创建 `WordApp/Views/DifficultWordLearningView.swift` 文件
   - 实现易忘词学习界面：
     - 使用 LearningView 的布局和组件
     - 从易忘词词书获取单词
     - 使用 LearningQueueService 生成学习队列
   - 实现学习队列生成逻辑：
     - 获取易忘词词书（使用 DifficultWordDeckService.getDifficultWordDeck()）
     - 调用 LearningQueueService.generateLearningQueue(newGoal:reviewGoal:deckIds:) 生成队列
     - 传入易忘词词书的 ID（deckIds: [difficultWordDeckId]）
     - 设置学习目标（可选，如每日 20 个易忘词）
   - 集成学习流程：
     - 使用 WordCardView 显示单词卡片
     - 使用自评按钮进行自评
     - 使用学习队列管理学习进度

3. **实现强化学习统计：** 
   - 在 DifficultWordLearningView 中实现学习统计功能：
     - 易忘词学习进度：已完成数量 / 总数量
     - 已掌握数量：易忘词中已掌握的单词数量
     - 平均易忘程度：易忘词的平均 difficultyScore
   - 实现统计逻辑：
     - 使用数据库查询统计易忘词学习进度
     - 实时更新统计信息
     - 使用 Task 和 async/await 异步查询
   - 在界面中展示统计信息：
     - 使用 ProgressView 显示学习进度
     - 显示统计数字（已完成数量、已掌握数量等）
     - 使用 CardView 组织统计信息

4. **实现易忘词学习完成提示：** 
   - 在 DifficultWordLearningView 中实现学习完成提示功能：
     - 当日易忘词学习目标完成时显示完成提示
     - 使用 Alert 或 Sheet 显示完成提示
     - 显示鼓励信息（如"恭喜！今日易忘词学习完成"）
   - 实现完成逻辑：
     - 检查当日学习进度是否达到目标
     - 如果达到目标，显示完成提示
     - 提供继续学习或结束选项
   - 实现词书更新逻辑：
     - 学习完成后，更新易忘词词书（移除已掌握的单词）
     - 调用 DifficultWordDeckService.updateDifficultWordDeck() 更新词书
     - 重新识别易忘词，更新词书内容

5. **测试易忘词功能：** 
   - 创建测试用例：
     - 测试易忘词识别和词书生成的正确性
     - 测试易忘词学习流程的完整性
     - 测试学习进度统计的准确性
     - 测试完成提示和词书更新的正确性
   - 验证功能完整性：
     - 验证易忘词识别算法正确识别易忘词
     - 验证易忘词词书自动生成和更新
     - 验证易忘词学习流程完整
     - 验证学习进度统计准确
   - 生成测试报告：
     - 记录测试结果
     - 记录发现的问题
     - 提供修复建议

**技术实现：**
- 使用 SwiftUI 创建易忘词学习界面
- 使用 DifficultWordDeckService 管理易忘词词书
- 使用 LearningQueueService 生成学习队列
- 使用 Task 和 async/await 处理异步操作
- 使用 Theme 系统确保样式一致性

**设计决策：**
- 易忘词强化入口：在学习界面添加入口按钮，显示易忘词数量
- 易忘词学习队列：从易忘词词书获取单词，优先学习易忘词
- 强化学习统计：显示易忘词学习进度、已掌握数量、平均易忘程度
- 学习完成提示：掌握易忘词时显示完成提示，鼓励用户，更新易忘词词书

**特殊处理：**
- 学习队列生成：从易忘词词书获取单词，设置学习目标
- 学习进度统计：实时更新统计信息，显示学习进度
- 词书更新：学习完成后更新易忘词词书，移除已掌握的单词
- 错误处理：操作失败时显示友好的错误提示

## Expected Output
- **主要交付物：** 
  - 更新了 `WordApp/Views/LearningView.swift` - 添加易忘词强化入口
  - `WordApp/Views/DifficultWordLearningView.swift` - 易忘词学习界面（400+ 行）
  - 易忘词强化学习界面和功能
  - 易忘词学习队列和统计功能
  - 学习完成提示功能
- **成功标准：** 
  - 易忘词强化入口功能正常，显示易忘词数量，点击进入学习模式
  - 易忘词学习队列功能正常，从易忘词词书获取单词，优先学习易忘词
  - 强化学习统计功能正常，显示易忘词学习进度、已掌握数量
  - 易忘词学习完成提示功能正常，掌握易忘词时显示完成提示，更新易忘词词书
  - 所有功能支持深色模式（通过 Theme 系统）
- **文件位置：** 
  - 主要文件：`WordApp/Views/DifficultWordLearningView.swift`
  - 更新文件：`WordApp/Views/LearningView.swift`

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_08_易忘词自动沉淀/Task_8_3_实现易忘词强化学习.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

