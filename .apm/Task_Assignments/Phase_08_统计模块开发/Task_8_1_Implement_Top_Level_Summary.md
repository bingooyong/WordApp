```markdown
---
task_ref: "Task 8.1 - 实现顶层统计摘要"
agent_assignment: "Agent_ServiceDeveloper_Core"
memory_log_path: ".apm/Memory/Phase_08_统计模块开发/Task_8_1_Implement_Top_Level_Summary.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现顶层统计摘要

## Task Reference
Implementation Plan: **Task 8.1 - 实现顶层统计摘要** assigned to **Agent_ServiceDeveloper_Core**

## Context from Dependencies
This task depends on Phase 1 output (database Schema upgrade completed) by Agent_DatabaseArchitect:

**Integration Steps (complete in one response):**
1. Review `.apm/Data/schema.sql` to understand all database tables (lifelong_words, user_feedback, daily_learning_records, word_learning_records)
2. Examine `WordApp/Services/DatabaseService.swift` to understand how to query statistics from SQLite
3. Study `WordApp/Views/StudyDashboardView.swift` to understand the card style and UI patterns
4. Review existing ViewModels to understand the MVVM pattern used in the project

**Producer Output Summary:**
- Database Schema Version 11: All tables are available for statistics queries
- `lifelong_words` table: For lifelong word count statistics
- `user_feedback` table: For accuracy calculations
- `daily_learning_records` table: For study duration calculations
- `word_learning_records` table: For memory health score calculations

**Integration Requirements:**
- Must implement data aggregation logic from SQLite database
- Must create `StatisticsViewModel` following MVVM pattern
- Must use `GlassCardView` component for UI consistency
- Must use `@StateObject` for ViewModel binding

**User Clarification Protocol:**
If the statistics calculation formulas or the data aggregation approach is unclear, ask the User for clarification.

## Objective
实现统计模块的顶层统计摘要，展示四个核心指标（终身词数、记忆健康度、总学习时长、平均正确率），提供数据聚合逻辑和实时更新机制。

## Detailed Instructions
Complete all items in one response:

1. **创建 ViewModel:** 创建 `WordApp/ViewModels/StatisticsViewModel.swift` 文件：
   - 实现数据聚合逻辑，从 SQLite 数据库查询统计数据
   - 实现 `getLifelongWordCount()` 方法（从 `lifelong_words` 表统计总数）
   - 实现 `getMemoryHealthScore()` 方法（计算已掌握单词占总学习词数的百分比）
   - 实现 `getTotalStudyDuration()` 方法（累加所有学习记录的时间）
   - 实现 `getAverageAccuracy()` 方法（基于 feedback 的 known/total 比例）
   - 使用 `ObservableObject` 和 `@Published` 实现状态同步

2. **实现统计卡片:** 在 `WordApp/Views/StatisticsView.swift` 中实现四个核心指标卡片：
   - 【终身词数】卡片
   - 【记忆健康度】卡片（显示百分比）
   - 【总学习时长】卡片（格式化显示）
   - 【平均正确率】卡片（显示百分比）
   - 使用 `GlassCardView` 组件，参考 `StudyDashboardView` 的卡片风格，保持 UI 一致性

3. **实现数据绑定:** 实现数据绑定和实时更新：
   - 使用 `@StateObject` 绑定 `StatisticsViewModel`
   - 实现数据刷新逻辑
   - 确保数据更新及时

## Expected Output
- **Deliverables:**
  - 新建的 `WordApp/ViewModels/StatisticsViewModel.swift` 文件，包含完整的数据聚合逻辑
  - 更新后的 `WordApp/Views/StatisticsView.swift`，包含四个核心指标卡片
  - 数据绑定和实时更新机制

- **Success criteria:**
  - 实现数据聚合逻辑，从 SQLite 数据库查询统计数据：`getLifelongWordCount()`, `getMemoryHealthScore()`, `getTotalStudyDuration()`, `getAverageAccuracy()`
  - 在 `StatisticsView.swift` 中实现四个核心指标卡片：【终身词数】、【记忆健康度】（显示百分比）、【总学习时长】（格式化显示）、【平均正确率】（显示百分比）
  - 使用 `GlassCardView` 组件，参考 `StudyDashboardView` 的卡片风格，保持 UI 一致性
  - 使用 `@StateObject` 绑定 `StatisticsViewModel`，实现数据刷新逻辑

- **File locations:**
  - `WordApp/ViewModels/StatisticsViewModel.swift` (新建)
  - `WordApp/Views/StatisticsView.swift` (新建或修改)

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_08_统计模块开发/Task_8_1_Implement_Top_Level_Summary.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.
```

