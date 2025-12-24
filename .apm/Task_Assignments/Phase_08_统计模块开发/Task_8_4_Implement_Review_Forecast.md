```markdown
---
task_ref: "Task 8.4 - 实现智能复习预测"
agent_assignment: "Agent_ServiceDeveloper_Core"
memory_log_path: ".apm/Memory/Phase_08_统计模块开发/Task_8_4_Implement_Review_Forecast.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现智能复习预测

## Task Reference
Implementation Plan: **Task 8.4 - 实现智能复习预测** assigned to **Agent_ServiceDeveloper_Core**

## Context from Dependencies
This task depends on Phase 1, Phase 3 output (database Schema and SM-2 algorithm completed):

**Integration Steps (complete in one response):**
1. Review `.apm/Data/schema.sql` to understand the `word_learning_records` table structure with `next_review_time` field
2. Examine `WordApp/Models/WordLearningRecord.swift` to understand the `nextReviewTime` field
3. Study `WordApp/ViewModels/StatisticsViewModel.swift` to understand the ViewModel structure
4. Review Phase 3 Memory Logs to understand how SM-2 algorithm persists `next_review_time`

**Producer Output Summary:**
- Database Schema Version 11: The `word_learning_records` table includes `next_review_time` field (TEXT, ISO 8601 format)
- SM-2 Algorithm: Persists `nextReviewTime` field in `WordLearningRecord` (Phase 3)
- `StatisticsViewModel`: Provides data aggregation methods and state management

**Integration Requirements:**
- Must implement `getReviewForecast(days:)` method in `StatisticsViewModel` (next 7 days)
- Must aggregate based on `word_learning_records.next_review_time` field
- Must group by date and count words to review per day
- Must display forecast data in a visual way (bar chart or list)

**User Clarification Protocol:**
If the forecast calculation logic or the visualization approach is unclear, ask the User for clarification.

## Objective
实现智能复习预测功能，基于 `word_learning_records.next_review_time` 字段聚合，展示未来 7 天每日待复习单词的预测数量，帮助用户提前感知复习压力。

## Detailed Instructions
Complete all items in one response:

1. **实现预测逻辑:** 在 `WordApp/ViewModels/StatisticsViewModel.swift` 中实现复习预测逻辑：
   - 实现 `getReviewForecast(days:)` 方法（未来 7 天）
   - 基于 `word_learning_records.next_review_time` 字段聚合
   - 按日期分组统计每日待复习单词数量
   - 返回日期和对应的预测数量

2. **展示预测数据:** 在 `WordApp/Views/StatisticsView.swift` 中展示复习预测：
   - 创建预测卡片，显示未来 7 天的每日待复习单词数量
   - 使用可视化方式（如柱状图或列表）展示预测数据
   - 添加提示信息，帮助用户提前感知复习压力，例如"明天需要复习 50 个单词"

## Expected Output
- **Deliverables:**
  - 更新后的 `StatisticsViewModel.swift`，包含 `getReviewForecast(days:)` 方法
  - 更新后的 `StatisticsView.swift`，包含复习预测卡片和可视化展示

- **Success criteria:**
  - 在 `StatisticsViewModel` 中实现 `getReviewForecast(days:)` 方法（未来 7 天），基于 `word_learning_records.next_review_time` 字段聚合，按日期分组统计每日待复习单词数量
  - 在 `StatisticsView` 中创建预测卡片，显示未来 7 天的每日待复习单词数量，使用可视化方式（如柱状图或列表）展示预测数据
  - 添加提示信息，帮助用户提前感知复习压力，例如"明天需要复习 50 个单词"
  - 确保预测数据准确，基于 SM-2 算法的 `next_review_time` 字段

- **File locations:**
  - `WordApp/ViewModels/StatisticsViewModel.swift` (修改)
  - `WordApp/Views/StatisticsView.swift` (修改)

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_08_统计模块开发/Task_8_4_Implement_Review_Forecast.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.
```

