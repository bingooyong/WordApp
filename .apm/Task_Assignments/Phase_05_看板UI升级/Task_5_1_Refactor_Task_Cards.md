```markdown
---
task_ref: "Task 5.1 - 重构 `StudyDashboardView` 任务卡片"
agent_assignment: "Agent_UIDesigner"
memory_log_path: ".apm/Memory/Phase_05_看板UI升级/Task_5_1_Refactor_Task_Cards.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 重构 `StudyDashboardView` 任务卡片

## Task Reference
Implementation Plan: **Task 5.1 - 重构 `StudyDashboardView` 任务卡片** assigned to **Agent_UIDesigner**

## Context from Dependencies
This task depends on Phase 2, Phase 3 output (core functionality completed):

**Integration Steps (complete in one response):**
1. Review `WordApp/Services/LearningQueueService.swift` to understand how to get actual new word and review word counts
2. Examine `WordApp/Views/StudyDashboardView.swift` to understand the current task card UI structure
3. Study existing UI components (e.g., `GlassCardView`) to understand the design patterns

**Producer Output Summary:**
- `LearningQueueService`: Provides methods to generate learning queues and get word counts
- Core Functionality: Task isolation and configuration alignment bugs are fixed (Phase 2)
- SM-2 Persistence: Algorithm persistence is implemented (Phase 3)

**Integration Requirements:**
- Must display actual new word count and review word count from `LearningQueueService`
- Must add a small "查询词表" button that navigates to `DeckWordListView`
- Must follow modern layout design specifications, use `GlassCardView` components

**User Clarification Protocol:**
If the UI integration pattern or the button navigation logic is unclear, ask the User for clarification.

## Objective
重构学习看板的任务卡片 UI，展示两个独立的大按钮（背新词和复习），增加查询词表功能，实现万词王风格的设计。

## Detailed Instructions
Complete all items in one response:

1. **实现大按钮:** 在任务卡片中展示两个独立的大按钮：
   - **[来背 \(N\) 个新词]** 按钮（显示实际新词数量，从 `LearningQueueService` 获取）
   - **[复习 \(M\) 个单词]** 按钮（显示实际复习数量，从 `LearningQueueService` 获取）
   - 确保按钮大小和样式符合万词王风格

2. **添加查询按钮:** 增加 **[查询词表]** 小按钮：
   - 点击跳转至该词书的 `DeckWordListView`
   - 使用较小的按钮样式，不影响主要操作
   - 确保按钮位置和样式合理

3. **优化布局样式:** 优化任务卡片的布局和样式：
   - 参考万词王风格，使用现代化设计
   - 确保按钮大小和间距合理
   - 遵循现代化布局设计规范，使用 `GlassCardView` 等组件

## Expected Output
- **Deliverables:**
  - 更新后的 `WordApp/Views/StudyDashboardView.swift`，包含重构后的任务卡片 UI
  - 两个独立的大按钮：**[来背 \(N\) 个新词]** 和 **[复习 \(M\) 个单词]**（显示实际数量）
  - **[查询词表]** 小按钮，支持跳转到词书详情页

- **Success criteria:**
  - 任务卡片中展示两个独立的大按钮，显示实际新词数量和复习数量（从 `LearningQueueService` 获取）
  - 增加 **[查询词表]** 小按钮，点击跳转至该词书的 `DeckWordListView`
  - 参考万词王风格，使用现代化设计，优化任务卡片的布局和样式
  - 遵循现代化布局设计规范，使用 `GlassCardView` 等组件

- **File locations:**
  - `WordApp/Views/StudyDashboardView.swift` (修改)

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_05_看板UI升级/Task_5_1_Refactor_Task_Cards.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.
```

