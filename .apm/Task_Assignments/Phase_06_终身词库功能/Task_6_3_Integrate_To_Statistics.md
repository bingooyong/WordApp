```markdown
---
task_ref: "Task 6.3 - 集成终身词库到统计面板"
agent_assignment: "Agent_UIDesigner"
memory_log_path: ".apm/Memory/Phase_06_终身词库功能/Task_6_3_Integrate_To_Statistics.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 集成终身词库到统计面板

## Task Reference
Implementation Plan: **Task 6.3 - 集成终身词库到统计面板** assigned to **Agent_UIDesigner**

## Context from Dependencies
This task depends on Task 6.1, 6.2 output by Agent_ServiceDeveloper_Core:

**Integration Steps (complete in one response):**
1. Review `WordApp/Services/LifelongWordService.swift` to understand how to get "见过/学过/记住" statistics
2. Examine `WordApp/Views/StudyDashboardView.swift` to understand the statistics panel location
3. Study `WordApp/Views/LifelongWordListView.swift` to understand the data structure

**Producer Output Summary:**
- `LifelongWordService`: Provides methods to get statistics for "见过/学过/记住" counts
- `LifelongWordListView`: Displays lifelong words with statistics
- Service Methods: Support real-time data updates using `ObservableObject` and `@Published`

**Integration Requirements:**
- Must use `LifelongWordService` data in the statistics bar
- Must display "见过/学过/记住" counts in real-time
- Must use `@Published` or `Combine` for real-time refresh
- Must ensure statistics panel updates immediately after learning

**User Clarification Protocol:**
If the statistics panel integration location or the state synchronization pattern is unclear, ask the User for clarification.

## Objective
将终身词库数据集成到统计面板，实现实时显示"见过/学过/记住"的数量，确保学习后统计面板立即更新。

## Detailed Instructions
Complete all items in one response:

1. **集成数据源:** 在 `WordApp/Views/StudyDashboardView.swift` 的统计栏中：
   - 使用 `LifelongWordService` 的数据，实时显示"见过/学过/记住"的数量
   - 使用 `@Published` 或 `Combine` 实现实时刷新
   - 确保数据来源正确且更新及时

2. **实现状态同步:** 确保学习后，统计面板立即更新：
   - 在 `LifelongWordService` 中使用 `ObservableObject` 和 `@Published`
   - 在 `StudyDashboardView` 中监听数据变化
   - 确保数据更新及时，用户体验流畅

## Expected Output
- **Deliverables:**
  - 更新后的 `WordApp/Views/StudyDashboardView.swift`，使用 `LifelongWordService` 的数据
  - 实时刷新机制，使用 `@Published` 或 `Combine` 实现状态同步

- **Success criteria:**
  - 在 `StudyDashboardView` 的统计栏中，使用 `LifelongWordService` 的数据，实时显示"见过/学过/记住"的数量
  - 使用 `@Published` 或 `Combine` 实现实时刷新，确保学习后统计面板立即更新
  - 在 `LifelongWordService` 中使用 `ObservableObject` 和 `@Published`，在 `StudyDashboardView` 中监听数据变化
  - 确保数据更新及时，用户体验流畅

- **File locations:**
  - `WordApp/Views/StudyDashboardView.swift` (修改)

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_06_终身词库功能/Task_6_3_Integrate_To_Statistics.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.
```

