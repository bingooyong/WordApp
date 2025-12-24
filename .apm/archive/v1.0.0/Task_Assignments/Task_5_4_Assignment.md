---
task_ref: "Task 5.4 - 实现学习主界面"
agent_assignment: "Agent_SwiftDeveloper_UI"
memory_log_path: ".apm/Memory/Phase_05_核心学习功能/Task_5_4_实现学习主界面.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现学习主界面

## Task Reference
Implementation Plan: **Task 5.4 - 实现学习主界面** assigned to **Agent_SwiftDeveloper_UI**

## Context from Dependencies
基于 Task 5.1、5.2 和 5.3 的输出，使用以下关键资源：

**Task 5.1 输出参考：**
- WordCardView：`WordApp/Views/WordCardView.swift`（约 500 行）
- 卡片翻转动画、导航功能
- 卡片信息展示和样式定制功能

**Task 5.2 输出参考：**
- UserFeedbackService：`WordApp/Services/UserFeedbackService.swift` - 自评服务
- UserFeedbackHistoryView：`WordApp/Views/UserFeedbackHistoryView.swift` - 自评历史记录视图
- 自评按钮、自评统计、自评历史记录功能

**Task 5.3 输出参考：**
- LearningQueueService：`WordApp/Services/LearningQueueService.swift`（约 600 行）
- LearningQueue：`WordApp/Models/LearningQueue.swift`（约 250 行）
- 队列生成、更新、持久化和恢复逻辑
- 支持新词队列和复习队列管理

**Task 3.6 输出参考：**
- MainView：`WordApp/Views/MainView.swift` - 主界面，使用 NavigationSplitView
- Theme：`WordApp/Services/Theme.swift` - 主题样式系统
- CardView：`WordApp/Views/Components/CardView.swift` - 可复用的卡片组件

**集成要点：**
- 学习主界面需要整合单词卡片、自评机制和学习队列
- 学习流程应该清晰（新词学习 → 复习 → 完成）
- 学习进度需要实时显示（进度条、完成数量）
- 学习统计需要展示当日学习时长、掌握单词数
- 学习完成时需要显示完成提示

## Objective
实现学习主界面，整合单词卡片、自评机制和学习队列，提供完整的学习流程和进度展示。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **创建学习主视图：** 
   - 创建 `WordApp/Views/LearningView.swift` 文件
   - 创建 LearningView 结构体，遵循 View 协议
   - 整合以下组件：
     - **单词卡片（Task 5.1）：** 使用 WordCardView 显示当前单词
     - **自评按钮（Task 5.2）：** 在 WordCardView 中已集成，或单独显示
     - **学习队列（Task 5.3）：** 使用 LearningQueueService 管理队列
   - 显示学习入口：
     - **今日新词：** 显示新词队列的进度和入口按钮
     - **今日复习：** 显示复习队列的进度和入口按钮
     - **易忘词：** 显示易忘词入口（Task 8.3 会实现，这里可以先显示占位）
   - 使用 CardView 组织各个入口，提升可读性
   - 使用 Theme 系统确保样式一致性

2. **实现学习流程导航：** 
   - 实现学习流程导航（新词学习 → 复习 → 完成）：
     - **新词学习阶段：** 显示新词队列的单词卡片
     - **复习阶段：** 新词队列完成后自动切换到复习队列
     - **完成阶段：** 所有队列完成后显示完成提示
   - 使用 TabView 或分段控件切换学习模式：
     - 使用 `Picker` 或 `SegmentedControl` 切换队列类型（新词/复习）
     - 或使用自动切换逻辑（新词完成后自动切换到复习）
   - 自动切换到下一阶段：
     - 监听队列完成事件（`isQueueEmpty(type:)`）
     - 新词队列完成后自动切换到复习队列
     - 所有队列完成后触发完成事件
   - 显示当前学习阶段：
     - 在界面顶部显示当前阶段（"新词学习"、"复习"、"已完成"）
     - 使用图标或颜色区分不同阶段

3. **实现学习进度显示：** 
   - 使用 ProgressView 显示学习进度：
     - **进度条：** 使用 `ProgressView(value:progress)` 显示进度
     - **完成数量：** 显示 "已完成/总数"（如 "15 / 20"）
     - **百分比：** 显示百分比（如 "75%"）
   - 实时更新进度：
     - 使用 `LearningQueueService.getProgress(type:)` 获取进度
     - 监听队列状态变化（使用 `@Published` 或 `@State`）
     - 自评后立即更新进度
   - 显示新词和复习的进度：
     - 分别显示新词队列进度和复习队列进度
     - 使用两个独立的 ProgressView
     - 或使用一个总进度（新词 + 复习）
   - 使用 CardView 组织进度信息，提升可读性

4. **实现学习统计展示：** 
   - 展示当日学习统计：
     - **学习时长：** 记录学习开始时间，计算学习时长
     - **掌握单词数：** 统计当日自评为"认识"的单词数量
     - **自评次数：** 统计当日自评总次数
     - **正确率：** 计算"认识"反馈占总反馈的比例
   - 使用数据库查询统计：
     - 使用 `UserFeedbackService.getUserFeedbackStats()` 获取自评统计
     - 使用 SQL 查询统计学习时长（需要记录学习开始时间）
     - 实时更新统计显示
   - 在界面中展示统计：
     - 使用 CardView 组织统计信息
     - 显示统计图标和数值
     - 使用 Theme 的文本样式确保一致性
   - 实时更新显示：
     - 使用 `@State` 或 `@Published` 管理统计状态
     - 自评后立即更新统计
     - 使用 Task 和 async/await 异步查询统计

5. **添加学习完成提示：** 
   - 实现学习完成提示功能：
     - **完成检测：** 监听队列完成事件，当日目标完成时触发
     - **完成提示：** 显示完成提示（Alert 或 Sheet）
     - **完成选项：** 提供继续学习或结束选项
   - 当日目标完成时显示完成提示：
     - 检查新词队列和复习队列是否都完成
     - 或检查当日目标是否达到（新词目标 + 复习目标）
     - 使用 `LearningQueueService.getProgress(type:)` 检查进度
   - 显示完成提示（Alert 或 Sheet）：
     - 使用 `Alert` 显示简单的完成提示
     - 或使用 `Sheet` 显示详细的完成统计
     - 显示完成信息：完成时间、掌握单词数、学习时长等
   - 提供继续学习或结束选项：
     - **继续学习：** 生成新的学习队列，继续学习
     - **结束：** 关闭学习界面，返回主界面
     - 使用 Button 实现选项

6. **集成到主界面：** 
   - 在 MainView 的导航菜单中更新"学习"选项：
     - 在 `NavigationItem.learning` 的路由中显示 LearningView
     - 或替换现有的占位视图
   - 传递必要的依赖：
     - 传递 WordRepository 实例（使用 @EnvironmentObject）
     - 传递 LearningQueueService 实例（使用 @StateObject 或 @EnvironmentObject）
     - 传递 UserFeedbackService 实例（使用 @StateObject 或 @EnvironmentObject）
   - 初始化学习队列：
     - 在 LearningView 的 `onAppear` 中调用 `restoreLearningQueue()`
     - 如果队列不存在或过期，生成新的队列
     - 显示加载状态（使用 ProgressView 或 ActivityIndicator）

7. **实现学习时长记录：** 
   - 实现学习时长记录功能：
     - **开始时间：** 记录学习开始时间（使用 Date）
     - **结束时间：** 记录学习结束时间
     - **学习时长：** 计算学习时长（结束时间 - 开始时间）
   - 持久化存储学习时长：
     - 使用 UserDefaults 存储学习开始时间
     - 或使用数据库存储学习记录（可选）
   - 在统计中显示学习时长：
     - 实时计算并显示学习时长（当前时间 - 开始时间）
     - 使用 `Timer` 或 `onReceive` 每秒更新显示
     - 格式化显示（如 "1小时 30分钟" 或 "90分钟"）

**技术实现：**
- 使用 SwiftUI 的 View 协议创建学习主视图
- 使用 @StateObject 或 @EnvironmentObject 管理服务依赖
- 使用 @State 管理视图状态（当前队列类型、进度、统计等）
- 使用 Task 和 async/await 处理异步操作
- 使用 ProgressView 显示进度
- 使用 Alert 或 Sheet 显示完成提示
- 使用 Theme 系统确保样式一致性
- 使用 CardView 组织界面元素

**设计决策：**
- 学习流程：新词学习 → 复习 → 完成，自动切换阶段
- 进度显示：分别显示新词和复习的进度，或显示总进度
- 统计展示：显示学习时长、掌握单词数、自评次数、正确率
- 完成提示：使用 Alert 或 Sheet 显示完成信息，提供继续或结束选项
- 学习时长：实时计算并显示，使用 Timer 每秒更新

**特殊处理：**
- 队列初始化：应用启动时恢复队列，如果不存在或过期则生成新队列
- 队列切换：新词队列完成后自动切换到复习队列
- 完成检测：检查新词和复习队列是否都完成，或检查当日目标是否达到
- 学习时长：记录学习开始时间，实时计算并显示学习时长
- 错误处理：队列生成失败时显示错误提示，允许重试

## Expected Output
- **主要交付物：** 
  - `WordApp/Views/LearningView.swift` - 学习主视图（500+ 行）
  - 学习流程导航、进度显示、统计展示功能
  - 学习完成提示功能
- **成功标准：** 
  - 学习主界面可以正常显示，整合了单词卡片、自评机制和学习队列
  - 学习流程清晰，可以自动切换阶段（新词 → 复习 → 完成）
  - 学习进度可以实时显示（进度条、完成数量、百分比）
  - 学习统计可以实时更新（学习时长、掌握单词数、自评次数、正确率）
  - 学习完成时可以显示完成提示，提供继续或结束选项
  - 所有功能支持深色模式（通过 Theme 系统）
  - 集成到主界面，可以通过导航菜单访问
- **文件位置：** `WordApp/Views/LearningView.swift`

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_05_核心学习功能/Task_5_4_实现学习主界面.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

