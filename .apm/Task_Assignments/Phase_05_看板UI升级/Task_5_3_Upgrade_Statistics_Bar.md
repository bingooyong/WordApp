```markdown
---
task_ref: "Task 5.3 - 升级"我的数据"统计栏"
agent_assignment: "Agent_UIDesigner"
memory_log_path: ".apm/Memory/Phase_05_看板UI升级/Task_5_3_Upgrade_Statistics_Bar.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 升级"我的数据"统计栏

## Task Reference
Implementation Plan: **Task 5.3 - 升级"我的数据"统计栏** assigned to **Agent_UIDesigner**

## Context from Dependencies
This task depends on Phase 6 output (LifelongWordService and LifelongWordListView) - but can use LearningStatisticsService as fallback:

**Integration Steps (complete in one response):**
1. Check if `WordApp/Services/LifelongWordService.swift` exists (Phase 6 output)
2. If exists, review `LifelongWordService` to understand how to get "见、学、记" statistics
3. If not exists, review `WordApp/Services/LearningStatisticsService.swift` as fallback
4. Examine `WordApp/Views/StudyDashboardView.swift` to understand current "我的数据" four color blocks
5. Study `WordApp/Views/LifelongWordListView.swift` if it exists (Phase 6 output)

**Producer Output Summary:**
- `LifelongWordService` (if Phase 6 completed): Provides statistics for "见过/学过/记住" counts
- `LearningStatisticsService` (fallback): Provides learning statistics as alternative data source
- `LifelongWordListView` (if Phase 6 completed): Target view for navigation

**Integration Requirements:**
- Must upgrade "我的数据" four color blocks to WanCiWang-style top horizontal statistics bar
- Must display "见、学、记" three core indicators
- Must implement click-through functionality to navigate to `LifelongWordListView` (if Phase 6 completed)
- Data source: Use `LifelongWordService` if available, otherwise use `LearningStatisticsService`

**User Clarification Protocol:**
If Phase 6 is not completed and the fallback data source is unclear, ask the User for clarification.

## Objective
将"我的数据"四个色块升级为万词王风格的顶部横向统计栏，展示"见、学、记"三个核心指标，实现点击跳转到终身词库详情页。

## Detailed Instructions
Complete all items in one response:

1. **重构统计栏 UI:** 将"我的数据"四个色块升级为万词王风格的顶部横向统计栏：
   - 展示"见、学、记"三个核心指标
   - 使用更大的数字和更清晰的视觉层次
   - 提升视觉冲击力
   - 数据来源：从 `LifelongWordService` 获取统计数据（如果 Phase 6 已完成），否则使用 `LearningStatisticsService`

2. **实现点击跳转:** 实现点击穿透功能：
   - 点击统计栏区域跳转至 `LifelongWordListView`（Phase 6 实现）
   - 使用适当的点击区域和视觉反馈
   - 如果 Phase 6 未完成，可以预留跳转逻辑或使用占位符

## Expected Output
- **Deliverables:**
  - 更新后的 `WordApp/Views/StudyDashboardView.swift`，包含升级后的统计栏 UI
  - 万词王风格的顶部横向统计栏，展示"见、学、记"三个核心指标
  - 点击跳转功能，支持跳转到 `LifelongWordListView`

- **Success criteria:**
  - 将"我的数据"四个色块升级为万词王风格的顶部横向统计栏，展示"见、学、记"三个核心指标
  - 使用更大的数字和更清晰的视觉层次，提升视觉冲击力
  - 实现点击穿透功能，点击统计栏区域跳转至 `LifelongWordListView`（Phase 6 实现）
  - 数据来源：从 `LifelongWordService` 获取统计数据（如果 Phase 6 已完成），否则使用 `LearningStatisticsService`

- **File locations:**
  - `WordApp/Views/StudyDashboardView.swift` (修改)

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_05_看板UI升级/Task_5_3_Upgrade_Statistics_Bar.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.
```

