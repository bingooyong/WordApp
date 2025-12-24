---
task_ref: "Task 10.5 - 优化学习主界面"
agent_assignment: "Agent_SwiftDeveloper_UI"
memory_log_path: ".apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_5_优化学习主界面.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 优化学习主界面

## Task Reference
Implementation Plan: **Task 10.5 - 优化学习主界面** assigned to **Agent_SwiftDeveloper_UI**

## Context from Dependencies
This task depends on Task 10.1, 10.2, 10.3, 10.4 Output (所有新功能):

**Integration Steps (complete in one response):**
1. Read `WordApp/Models/LearningTask.swift` and `WordApp/Services/LearningTaskService.swift` to understand learning task management
2. Review `WordApp/Services/WordLearningRecordService.swift` to understand learning progress tracking
3. Examine `WordApp/Views/ReviewPlanView.swift` to understand review plan visualization
4. Study `WordApp/Views/ReviewRoundView.swift` to understand review round functionality
5. Review `WordApp/Views/LearningView.swift` to understand the current learning interface structure

**Producer Output Summary:**
- **LearningTask (Task 10.1):** Learning task management:
  - LearningTask model, LearningTaskService, LearningTaskView
  - Switch deck functionality, view word list functionality
- **WordLearningRecord (Task 10.2):** Learning progress tracking:
  - WordLearningRecord model, WordLearningRecordService
  - Memory level calculation and statistics
- **ReviewPlan (Task 10.3):** Review plan visualization:
  - ReviewPlan model, ReviewPlanService, ReviewPlanView
  - Review plan generation and visualization
- **ReviewRound (Task 10.4):** Review round functionality:
  - ReviewRound model, ReviewRoundService, ReviewRoundView
  - Multi-round review management

**Integration Requirements:**
- Integrate all new features into LearningView
- Display learning task card with progress and actions
- Display learning statistics (words seen, learned, remembered)
- Add review plan entry (today's review count)
- Optimize word card display (optional video background, clearer self-assessment buttons)

**User Clarification Protocol:**
If the UI integration approach is ambiguous after completing integration steps, ask User about:
- Preferred layout style (card-based vs list-based)
- Whether to show all features on one screen or use tabs/sections
- Video background requirements and implementation approach

## Objective
优化学习主界面，整合学习任务管理、复习计划、学习进度和统计信息，提供完整的学习体验。

## Detailed Instructions
完成以下所有子任务：

1. **重新设计学习主界面：**
   - 更新 `WordApp/Views/LearningView.swift` 或创建 `WordApp/Views/EnhancedLearningView.swift`
   - 参考用户提供的界面设计（如果有）
   - 整合所有新功能：学习任务、复习计划、学习进度、统计信息
   - 使用清晰的布局结构（CardView 组织）

2. **添加学习任务卡片：**
   - 显示当前学习任务信息：
     - 词书名称（从 LearningTask.deckId 获取）
     - 进度条（已背单词数量/总单词数量）
     - 每日目标（新词目标、复习目标）
   - 提供操作按钮：
     - "换书"按钮 - 切换到其他学习任务
     - "查看词表"按钮 - 查看词书中的所有单词
   - 使用 CardView 显示，样式清晰

3. **添加学习统计显示：**
   - 显示学习统计信息（使用 LearningStatisticsService）：
     - 见过(词)数量
     - 学过(词)数量
     - 记住(词)数量
   - 使用卡片样式组织（3 个统计卡片）
   - 实时更新统计数据（使用 @State 和 Task）

4. **添加复习计划入口：**
   - 显示今日待复习数量（从 ReviewPlanService.getTodayReviewCount 获取）
   - 使用醒目的按钮或卡片显示
   - 点击进入复习计划视图（ReviewPlanView）
   - 显示复习建议（如"马上复习第一轮50个词"）

5. **优化学习卡片显示：**
   - 更新 `WordApp/Views/WordCardView.swift`
   - 支持视频背景（可选）：
     - 如果支持，添加视频背景选项
     - 使用 AVKit 框架播放视频（可选）
   - 更清晰的自评按钮：
     - 优化按钮样式和布局
     - 添加说明文字（如"认识"、"模糊"、"不认识"）
     - 确保按钮清晰易用

6. **整合所有功能：**
   - 确保学习任务、复习计划、学习进度、统计信息正确整合：
     - 学习任务变化时，更新统计信息和复习计划
     - 学习新词或复习时，更新学习进度和统计信息
     - 复习计划变化时，更新显示
   - 确保数据同步（使用 @State, @Published, 或 Combine）

7. **优化交互体验：**
   - 确保按钮响应及时（<100ms）
   - 优化动画效果（流畅自然）
   - 提供清晰的反馈（成功提示、错误提示）
   - 确保界面流畅，无卡顿

**重要设计注意事项：**
- **术语统一：** 统一使用"词书"（Deck），不使用"单词本"
- **界面整合：** 所有新功能必须正确整合，数据同步
- **用户体验：** 界面清晰、操作流畅、反馈及时

## Expected Output
- **主要文件：**
  - 更新了 `WordApp/Views/LearningView.swift` 或创建了 `WordApp/Views/EnhancedLearningView.swift` - 优化的学习主界面
  - 更新了 `WordApp/Views/WordCardView.swift` - 优化的学习卡片显示
- **功能特性：**
  - 学习任务卡片（显示任务信息、进度、操作按钮）
  - 学习统计显示（见过、学过、记住的单词数量）
  - 复习计划入口（今日待复习数量、进入复习计划）
  - 优化的学习卡片显示（可选视频背景、清晰的自评按钮）
  - 功能整合（所有新功能正确整合和同步）
- **成功标准：**
  - 代码可以编译运行
  - 学习主界面整合所有新功能
  - 学习任务卡片正确显示
  - 学习统计正确显示和更新
  - 复习计划入口正常工作
  - 学习卡片显示优化，用户体验良好

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_5_优化学习主界面.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

