---
task_ref: "Task 10.21 - 实现我的界面"
agent_assignment: "Agent_SwiftDeveloper_UI"
memory_log_path: ".apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_21_实现我的界面.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现"我的"界面

## Task Reference
Implementation Plan: **Task 10.21 - 实现"我的"界面** assigned to **Agent_SwiftDeveloper_UI**

## Context from Dependencies
基于你之前完成的工作，这个任务需要集成以下输出：

**Task 10.18 输出（用户信息管理）：**
- `WordApp/Models/UserProfile.swift` - UserProfile 数据模型
- `WordApp/Services/UserProfileService.swift` - 用户信息服务（包含 getCurrentUserProfile 等方法）
- `WordApp/Views/UserProfileEditView.swift` - 用户信息编辑界面

**Task 10.19 输出（学习统计服务）：**
- `WordApp/Models/LearningStatistics.swift` - 学习统计数据模型
- `WordApp/Services/LearningStatisticsService.swift` - 学习统计服务（包含 getLearningStatistics 等方法）

**Task 10.20 输出（提醒设置功能）：**
- `WordApp/Models/ReminderSettings.swift` - 提醒设置数据模型
- `WordApp/Services/ReminderService.swift` - 提醒服务
- `WordApp/Views/ReminderSettingsView.swift` - 提醒设置界面

**Task 5.5 输出（词书管理功能）：**
- `WordApp/Views/DeckManagementView.swift` - 词书管理界面

**集成要点：**
- 使用 UserProfileService 获取用户信息
- 使用 LearningStatisticsService 获取统计数据
- 提供功能入口导航到各个功能页面
- 统计数据实时更新

## Objective
实现"我的"界面，整合用户信息、学习统计、功能入口，提供完整的个人中心功能。

## Detailed Instructions
完成以下所有子任务：

1. **创建"我的"界面视图：**
   - 创建 `WordApp/Views/MyView.swift` 文件
   - 使用 NavigationStack 或 NavigationView 组织布局
   - 实现界面结构：
     - 用户信息区域（顶部）
     - 统计数据区域（中部）
     - 功能入口区域（底部）

2. **实现用户信息区域：**
   - 显示用户头像：
     - 从 UserProfileService 获取用户信息
     - 显示头像（圆形头像）
     - 如果无头像，显示默认头像
   - 显示用户名：
     - 从 UserProfile 获取用户名
     - 使用大号字体显示
   - 提供"修改信息"链接：
     - 点击可编辑用户信息
     - 导航到 UserProfileEditView
   - 使用 CardView 组织用户信息

3. **实现统计数据区域：**
   - 使用卡片样式显示 4 个统计指标：
     - **见过(词)：** 从 LearningStatisticsService.getWordsSeenCount() 获取
     - **学过(词)：** 从 LearningStatisticsService.getWordsLearnedCount() 获取
     - **记住了(词)：** 从 LearningStatisticsService.getWordsRememberedCount() 获取
     - **坚持天数：** 从 LearningStatisticsService.getConsecutiveDays() 获取
   - 使用 2x2 网格布局显示统计卡片
   - 每个统计卡片显示：
     - 统计数值（大号字体）
     - 统计标签（小号字体）
   - 实时更新数据（使用 @State 和 Task）

4. **实现功能入口网格：**
   - 创建功能入口网格，显示各个功能入口：
     - **我的记录：** 学习记录历史（导航到学习记录历史视图，如果已创建）
     - **单词本：** 词书管理（导航到 DeckManagementView）
     - **学习日历：** 学习日历视图（导航到 LearningCalendarView）
     - **学习设置：** 学习设置界面（导航到学习设置视图，如果已创建）
     - **提醒学习：** 提醒设置（导航到 ReminderSettingsView）
     - 其他功能（可选）
   - 使用网格布局（Grid 或 LazyVGrid）显示功能入口
   - 每个功能入口显示：
     - 图标（SF Symbols 或自定义图标）
     - 功能名称
   - 使用 CardView 或 Button 样式

5. **实现导航功能：**
   - 为每个功能入口添加导航链接：
     - 使用 NavigationLink 导航到对应的功能页面
     - 传递必要的参数（如 taskId）
   - 确保导航流畅，无卡顿

6. **集成学习统计服务：**
   - 使用 `LearningStatisticsService` 获取统计数据：
     - 在 `onAppear` 中调用 `getLearningStatistics(taskId:)` 方法
     - 使用 @State 存储统计数据
     - 实时更新显示
   - 处理加载状态：
     - 显示加载指示器（如果数据加载中）
     - 显示错误提示（如果加载失败）

7. **集成用户信息服务：**
   - 使用 `UserProfileService` 获取用户信息：
     - 在 `onAppear` 中调用 `getCurrentUserProfile()` 方法
     - 使用 @State 存储用户信息
     - 实时更新显示

8. **优化界面布局：**
   - 使用 CardView 组织界面元素：
     - 用户信息卡片
     - 统计数据卡片组
     - 功能入口网格
   - 确保布局清晰、响应式：
     - 使用 VStack 和 HStack 组织布局
     - 使用 Spacer 调整间距
     - 支持不同屏幕尺寸
   - 支持深色模式：
     - 使用 Theme 系统确保颜色一致性
     - 测试深色模式下的显示效果

9. **添加刷新功能：**
   - 支持下拉刷新统计数据：
     - 使用 refreshable 修饰符
     - 刷新时重新获取统计数据
     - 显示刷新状态
   - 确保数据最新

**重要设计注意事项：**
- **术语统一：** 统一使用"词书"（Deck），不使用"单词本"
- **界面布局：** 参考用户提供的设计，使用卡片样式组织
- **统计数据：** 实时更新，从 LearningStatisticsService 获取
- **功能入口：** 提供清晰的功能入口，支持导航到各个功能页面

## Expected Output
- **主要文件：**
  - `WordApp/Views/MyView.swift` - "我的"界面视图
- **功能特性：**
  - 用户信息区域（头像、用户名、修改信息链接）
  - 统计数据区域（见过、学过、记住了、坚持天数）
  - 功能入口网格（我的记录、单词本、学习日历、学习设置、提醒学习等）
  - 导航功能（跳转到各个功能页面）
  - 刷新功能（下拉刷新统计数据）
- **成功标准：**
  - 代码可以编译运行
  - 用户信息正确显示
  - 统计数据正确显示和更新
  - 功能入口正常工作
  - 导航功能正常
  - 界面布局清晰，用户体验良好
  - 深色模式正确显示

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_21_实现我的界面.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

