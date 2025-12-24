```markdown
---
task_ref: "Task 8.3 - 实现学习活动热力图与趋势"
agent_assignment: "Agent_UIDesigner, Agent_ServiceDeveloper_Core"
memory_log_path: ".apm/Memory/Phase_08_统计模块开发/Task_8_3_Implement_Activity_Heatmap.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现学习活动热力图与趋势

## Task Reference
Implementation Plan: **Task 8.3 - 实现学习活动热力图与趋势** assigned to **Agent_UIDesigner, Agent_ServiceDeveloper_Core**

## Context from Dependencies
This task depends on Task 8.1 output (StatisticsViewModel created) by Agent_ServiceDeveloper_Core:

**Integration Steps (complete in one response):**
1. Read `WordApp/ViewModels/StatisticsViewModel.swift` to understand the ViewModel structure
2. Review `WordApp/Views/StatisticsView.swift` to understand the current UI structure
3. Study SwiftUI Charts documentation to understand how to create combination charts (bar + line)
4. Examine `WordApp/Models/DailyLearningRecord.swift` to understand the data structure for activity trends

**Producer Output Summary:**
- `StatisticsViewModel`: Provides data aggregation methods and state management
- ViewModel Pattern: Follows MVVM architecture with `@StateObject` binding
- Data Access: Provides methods to query statistics from SQLite database

**Integration Requirements:**
- Must implement `getActivityTrends(days:)` method in `StatisticsViewModel` (last 14 days)
- Must use SwiftUI Charts to create combination chart (bar chart for new words, line chart for review words)
- Must implement activity heatmap similar to GitHub contribution graph
- Must ensure charts are responsive for different window sizes

**User Clarification Protocol:**
If the chart implementation approach or the heatmap design pattern is unclear, ask the User for clarification.

## Objective
实现学习活动趋势图和热力图，展示最近 14 天的每日单词产出（新学词数和复习词数），使用折线图和热力图可视化学习活动密度。

## Detailed Instructions
Complete all items in one response:

1. **实现趋势数据聚合:** 在 `WordApp/ViewModels/StatisticsViewModel.swift` 中实现趋势数据聚合：
   - 实现 `getActivityTrends(days:)` 方法（最近 14 天）
   - 从 `daily_learning_records` 表查询每日新学词数和复习词数
   - 返回日期和对应的数据点

2. **创建折线图:** 在 `WordApp/Views/StatisticsView.swift` 中创建折线图展示趋势：
   - 使用 `SwiftUI.Charts` 创建组合图表
   - 蓝色柱状图表示新学词数
   - 橙色折线表示复习词数
   - 添加 X 轴（日期）和 Y 轴（数量）标签

3. **实现热力图:** 实现学习活动热力图：
   - 参考 GitHub 贡献图的设计
   - 使用颜色深浅表示学习密度
   - 展示最近 14 天的学习活动热力图
   - 确保图表响应式，在不同窗口大小下正常显示

## Expected Output
- **Deliverables:**
  - 更新后的 `StatisticsViewModel.swift`，包含 `getActivityTrends(days:)` 方法
  - 更新后的 `StatisticsView.swift`，包含折线图和热力图
  - 数据可视化组件，支持最近 14 天的学习活动展示

- **Success criteria:**
  - 在 `StatisticsViewModel` 中实现 `getActivityTrends(days:)` 方法（最近 14 天），从 `daily_learning_records` 表查询每日新学词数和复习词数，返回日期和对应的数据点
  - 在 `StatisticsView` 中使用 `SwiftUI.Charts` 创建组合图表，蓝色柱状图表示新学词数，橙色折线表示复习词数，添加 X 轴（日期）和 Y 轴（数量）标签
  - 实现学习活动热力图，参考 GitHub 贡献图的设计，使用颜色深浅表示学习密度，展示最近 14 天的学习活动热力图
  - 确保图表响应式，在不同窗口大小下正常显示

- **File locations:**
  - `WordApp/ViewModels/StatisticsViewModel.swift` (修改)
  - `WordApp/Views/StatisticsView.swift` (修改)

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_08_统计模块开发/Task_8_3_Implement_Activity_Heatmap.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.
```

