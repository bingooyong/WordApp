```markdown
---
task_ref: "Task 8.2 - 实现记忆状态分布图"
agent_assignment: "Agent_UIDesigner"
memory_log_path: ".apm/Memory/Phase_08_统计模块开发/Task_8_2_Implement_Memory_Distribution.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现记忆状态分布图

## Task Reference
Implementation Plan: **Task 8.2 - 实现记忆状态分布图** assigned to **Agent_UIDesigner**

## Context from Dependencies
This task depends on Task 8.1 output (StatisticsViewModel created) by Agent_ServiceDeveloper_Core:

**Integration Steps (complete in one response):**
1. Read `WordApp/ViewModels/StatisticsViewModel.swift` to understand the ViewModel structure and data access patterns
2. Review `WordApp/Views/StatisticsView.swift` to understand the current UI structure
3. Study SwiftUI Charts documentation or examples to understand how to create donut charts
4. Examine `WordApp/Models/WordLearningRecord.swift` to understand the `familiarityLevel` field structure

**Producer Output Summary:**
- `StatisticsViewModel`: Provides data aggregation methods and state management using `ObservableObject` and `@Published`
- ViewModel Pattern: Follows MVVM architecture with `@StateObject` binding
- Data Access: Provides methods to query statistics from SQLite database

**Integration Requirements:**
- Must implement `getMemoryStageDistribution()` method in `StatisticsViewModel`
- Must use SwiftUI Charts to create donut chart (圆环图)
- Must use blue-to-green gradient color scheme
- Must add legend explaining each memory stage
- Must implement smooth entrance animation

**User Clarification Protocol:**
If the chart implementation approach or the memory stage classification is unclear, ask the User for clarification.

## Objective
使用 `SwiftUI.Charts` 创建记忆状态分布圆环图，展示单词在不同记忆阶段（未开始、熟悉中、巩固中、已掌握）的分布情况，使用蓝色到绿色的渐变配色。

## Detailed Instructions
Complete all items in one response:

1. **实现数据聚合:** 在 `WordApp/ViewModels/StatisticsViewModel.swift` 中实现记忆状态数据聚合：
   - 实现 `getMemoryStageDistribution()` 方法
   - 状态分类：未开始 (New, familiarityLevel=0), 熟悉中 (level 1-2), 巩固中 (level 3-4), 已掌握 (level 5)
   - 从 `word_learning_records` 表查询数据
   - 返回按状态分组的统计数据

2. **创建圆环图:** 在 `WordApp/Views/StatisticsView.swift` 中使用 `SwiftUI.Charts` 创建圆环图（Donut Chart）：
   - 使用 `Chart` 和 `SectorMark` 创建
   - 配色方案使用蓝色到绿色的渐变
   - 添加图例说明各个状态的含义，确保用户理解图表内容

3. **实现动画:** 实现平滑的入场动画：
   - 使用 `.animation()` 修饰符
   - 实现图表数据的渐入动画效果

## Expected Output
- **Deliverables:**
  - 更新后的 `StatisticsViewModel.swift`，包含 `getMemoryStageDistribution()` 方法
  - 更新后的 `StatisticsView.swift`，包含记忆状态分布圆环图
  - 平滑的入场动画效果

- **Success criteria:**
  - 在 `StatisticsViewModel` 中实现 `getMemoryStageDistribution()` 方法，状态分类：未开始 (New, familiarityLevel=0), 熟悉中 (level 1-2), 巩固中 (level 3-4), 已掌握 (level 5)，从 `word_learning_records` 表查询数据
  - 在 `StatisticsView` 中使用 `SwiftUI.Charts` 创建圆环图（Donut Chart），使用 `Chart` 和 `SectorMark` 创建，配色方案使用蓝色到绿色的渐变
  - 添加图例说明各个状态的含义，确保用户理解图表内容
  - 实现平滑的入场动画，使用 `.animation()` 修饰符，实现图表数据的渐入动画效果

- **File locations:**
  - `WordApp/ViewModels/StatisticsViewModel.swift` (修改)
  - `WordApp/Views/StatisticsView.swift` (修改)

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_08_统计模块开发/Task_8_2_Implement_Memory_Distribution.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.
```

