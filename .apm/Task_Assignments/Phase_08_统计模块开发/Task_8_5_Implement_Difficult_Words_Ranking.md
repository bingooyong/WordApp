```markdown
---
task_ref: "Task 8.5 - 实现攻克榜单"
agent_assignment: "Agent_UIDesigner, Agent_ServiceDeveloper_Core"
memory_log_path: ".apm/Memory/Phase_08_统计模块开发/Task_8_5_Implement_Difficult_Words_Ranking.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现攻克榜单

## Task Reference
Implementation Plan: **Task 8.5 - 实现攻克榜单** assigned to **Agent_UIDesigner, Agent_ServiceDeveloper_Core**

## Context from Dependencies
This task depends on Phase 1 output (database Schema upgrade completed) by Agent_DatabaseArchitect:

**Integration Steps (complete in one response):**
1. Review `.apm/Data/schema.sql` to understand the `user_feedback` table structure
2. Examine `WordApp/Models/UserFeedback.swift` to understand the feedback data model
3. Study `WordApp/ViewModels/StatisticsViewModel.swift` to understand the ViewModel structure
4. Review `WordApp/Views/WordDetailView.swift` to understand the navigation target

**Producer Output Summary:**
- Database Schema Version 11: The `user_feedback` table includes `feedback_type` field
- `UserFeedback` Model: Contains feedback data with `feedback_type` field ('unknown' for difficult words)
- `StatisticsViewModel`: Provides data aggregation methods and state management

**Integration Requirements:**
- Must implement `getTopDifficultWords(limit:)` method in `StatisticsViewModel` (top 10)
- Must query `user_feedback` table for `feedback_type='unknown'` with highest frequency
- Must return word list with failure count
- Must implement click navigation to `WordDetailView`

**User Clarification Protocol:**
If the ranking calculation logic or the navigation pattern is unclear, ask the User for clarification.

## Objective
实现攻克榜单功能，展示前 10 个最难记忆词（`feedback_type='unknown'` 频次最高的词），支持点击跳转到单词详情页，帮助用户识别和强化学习难点。

## Detailed Instructions
Complete all items in one response:

1. **实现查询逻辑:** 在 `WordApp/ViewModels/StatisticsViewModel.swift` 中实现最难记忆词查询：
   - 实现 `getTopDifficultWords(limit:)` 方法（前 10 个）
   - 从 `user_feedback` 表查询 `feedback_type='unknown'` 频次最高的词
   - 返回单词列表和失败次数

2. **展示榜单:** 在 `WordApp/Views/StatisticsView.swift` 中展示攻克榜单：
   - 创建榜单卡片，显示前 10 个最难记忆词
   - 显示单词、失败次数、难度等级
   - 实现点击跳转功能，点击单词跳转到 `WordDetailView`
   - 提供快速访问单词详情的功能

3. **优化 UI 设计:** 优化榜单 UI 设计：
   - 使用现代化列表设计
   - 添加排名标识和视觉反馈
   - 提升用户体验

## Expected Output
- **Deliverables:**
  - 更新后的 `StatisticsViewModel.swift`，包含 `getTopDifficultWords(limit:)` 方法
  - 更新后的 `StatisticsView.swift`，包含攻克榜单卡片和列表
  - 点击跳转功能，支持跳转到 `WordDetailView`

- **Success criteria:**
  - 在 `StatisticsViewModel` 中实现 `getTopDifficultWords(limit:)` 方法（前 10 个），从 `user_feedback` 表查询 `feedback_type='unknown'` 频次最高的词，返回单词列表和失败次数
  - 在 `StatisticsView` 中创建榜单卡片，显示前 10 个最难记忆词，显示单词、失败次数、难度等级
  - 实现点击跳转功能，点击单词跳转到 `WordDetailView`，提供快速访问单词详情的功能
  - 使用现代化列表设计，添加排名标识和视觉反馈，提升用户体验

- **File locations:**
  - `WordApp/ViewModels/StatisticsViewModel.swift` (修改)
  - `WordApp/Views/StatisticsView.swift` (修改)

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_08_统计模块开发/Task_8_5_Implement_Difficult_Words_Ranking.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.
```

