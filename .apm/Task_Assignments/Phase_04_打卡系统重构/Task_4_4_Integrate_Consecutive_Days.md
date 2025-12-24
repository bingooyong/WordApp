```markdown
---
task_ref: "Task 4.4 - 在首页集成坚持天数显示"
agent_assignment: "Agent_UIDesigner"
memory_log_path: ".apm/Memory/Phase_04_打卡系统重构/Task_4_4_Integrate_Consecutive_Days.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 在首页集成坚持天数显示

## Task Reference
Implementation Plan: **Task 4.4 - 在首页集成坚持天数显示** assigned to **Agent_UIDesigner**

## Context from Dependencies
This task depends on Task 4.3 output (CheckInService statistics methods) by Agent_AlgorithmEngineer:

**Integration Steps (complete in one response):**
1. Review `WordApp/Services/CheckInService.swift` to understand the `getConsecutiveDays()` method (or `calculateConsecutiveDays()`)
2. Examine `WordApp/Views/StudyDashboardView.swift` to understand the current layout and where to add the consecutive days display
3. Study existing UI components to understand how to implement the "burning flame" icon and animation effects

**Producer Output Summary:**
- `CheckInService`: Provides `getConsecutiveDays()` or `calculateConsecutiveDays()` method that returns the consecutive check-in days
- Statistics Logic: Calculates consecutive days up to yesterday (not starting from today)

**Integration Requirements:**
- Must display "已坚持 X 天" with a "burning flame" icon in the top hero area or personal data area
- Must use `CheckInService.getConsecutiveDays()` to get the consecutive days
- Must use `@Published` or `Combine` to implement state synchronization
- Must refresh immediately after makeup check-in succeeds

**User Clarification Protocol:**
If the UI integration location or the state synchronization pattern is unclear, ask the User for clarification.

## Objective
在首页（`StudyDashboardView`）集成坚持天数显示，使用"燃烧的火焰"图标实时显示连续打卡天数，确保补卡成功后立即刷新。

## Detailed Instructions
Complete all items in one response:

1. **集成坚持天数显示:** 在 `WordApp/Views/StudyDashboardView.swift` 的顶部英雄区或个人数据区：
   - 增加"燃烧的火焰"图标
   - 实时显示"已坚持 X 天"（使用 `CheckInService.getConsecutiveDays()`）
   - 使用动画效果增强视觉反馈，提升用户体验
   - 确保显示位置和样式与现有 UI 风格保持一致

2. **实现状态同步:** 确保补卡成功后，首页的天数能立即刷新：
   - 使用 `@Published` 或 `Combine` 实现状态同步
   - 在补卡成功后触发首页数据刷新
   - 确保数据更新及时，用户体验流畅

## Expected Output
- **Deliverables:**
  - 更新后的 `WordApp/Views/StudyDashboardView.swift`，包含"燃烧的火焰"图标和坚持天数显示
  - 状态同步机制，确保补卡成功后首页天数立即刷新

- **Success criteria:**
  - `StudyDashboardView` 的顶部英雄区或个人数据区包含"燃烧的火焰"图标，实时显示"已坚持 X 天"
  - 使用动画效果增强视觉反馈，提升用户体验
  - 使用 `@Published` 或 `Combine` 实现状态同步，确保补卡成功后首页天数立即刷新
  - 遵循现代化布局设计规范，与现有 UI 风格保持一致

- **File locations:**
  - `WordApp/Views/StudyDashboardView.swift` (修改)

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_04_打卡系统重构/Task_4_4_Integrate_Consecutive_Days.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.
```

