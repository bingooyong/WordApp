```markdown
---
task_ref: "Task 4.2 - 实现 `DailyWordListView` 详情页"
agent_assignment: "Agent_UIDesigner"
memory_log_path: ".apm/Memory/Phase_04_打卡系统重构/Task_4_2_Implement_DailyWordListView.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现 `DailyWordListView` 详情页

## Task Reference
Implementation Plan: **Task 4.2 - 实现 `DailyWordListView` 详情页** assigned to **Agent_UIDesigner**

## Context from Dependencies
This task depends on Task 4.1 output (DailyWordLogService created) by Agent_ServiceDeveloper_Core:

**Integration Steps (complete in one response):**
1. Read `WordApp/Services/DailyWordLogService.swift` to understand the service interface and methods
2. Review `WordApp/Models/DailyWordLog.swift` to understand the data model structure
3. Examine `WordApp/Views/StudyCalendarView.swift` to understand where to add the "查看当天单词" button
4. Study existing list views (e.g., `DeckWordListView`) to understand the UI patterns and components used

**Producer Output Summary:**
- `DailyWordLogService`: Provides `getDailyWordLogs(date:)` and `getDailyWordLogs(taskId:date:)` methods for querying daily word logs
- `DailyWordLog` Model: Contains `wordId`, `taskId`, `date`, `actionType` (0-新学, 1-复习), `timestamp` fields
- Service Methods: Support querying logs by date and by task+date combination

**Integration Requirements:**
- Must use `DailyWordLogService` to fetch daily word logs for a specific date
- Must display words with brief meanings and learning type (新学/复习)
- Must integrate with `StudyCalendarView` to show the "查看当天单词" button
- Must implement clear record functionality that physically deletes `daily_word_logs` records

**User Clarification Protocol:**
If the UI integration pattern or the clear record functionality requirements are unclear, ask the User for clarification.

## Objective
创建每日单词列表详情页，支持查看某天具体学了哪些词，显示单词、简要释义、学习类型，并提供清空记录功能。

## Detailed Instructions
Complete all items in one response:

1. **创建详情页视图:** 创建 `WordApp/Views/DailyWordListView.swift` 文件：
   - 实现按日期显示单词列表的视图
   - 显示单词、简要释义、学习类型（新学/复习）
   - 使用 `DailyWordLogService` 获取指定日期的日志记录
   - 遵循现代化布局设计规范，使用 `GlassCardView` 等组件保持 UI 一致性
   - 参考现有列表视图的设计模式

2. **集成到日历视图:** 在 `WordApp/Views/StudyCalendarView.swift` 中添加"查看当天单词"按钮：
   - 添加按钮，点击后跳转或弹出 `DailyWordListView`
   - 传递选中的日期参数（YYYY-MM-DD 格式）
   - 确保按钮位置和样式与现有 UI 一致

3. **实现清空功能:** 在 `DailyWordListView` 顶部添加"清空今日记录"功能：
   - 实现物理删除该日期下的 `daily_word_logs` 记录
   - 同时删除对应的 `check_in` 状态（如果存在）
   - 添加确认对话框防止误操作
   - 使用 `DailyWordLogService` 和 `CheckInService` 实现删除逻辑

## Expected Output
- **Deliverables:**
  - 新建的 `WordApp/Views/DailyWordListView.swift` 文件，包含完整的每日单词列表视图
  - 更新后的 `WordApp/Views/StudyCalendarView.swift`，包含"查看当天单词"按钮和跳转逻辑
  - 清空记录功能，支持物理删除指定日期的日志记录

- **Success criteria:**
  - 实现按日期显示单词列表的视图，显示单词、简要释义、学习类型（新学/复习）
  - `StudyCalendarView` 包含"查看当天单词"按钮，点击后跳转或弹出 `DailyWordListView`
  - 实现清空记录功能，物理删除该日期下的 `daily_word_logs` 记录和对应的 `check_in` 状态
  - 遵循现代化布局设计规范，使用 `GlassCardView` 等组件保持 UI 一致性

- **File locations:**
  - `WordApp/Views/DailyWordListView.swift` (新建)
  - `WordApp/Views/StudyCalendarView.swift` (修改)

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_04_打卡系统重构/Task_4_2_Implement_DailyWordListView.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.
```

