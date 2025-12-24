```markdown
---
task_ref: "Task 2.3 - 修复 `StudyCalendarView` 日期偏移 bug"
agent_assignment: "Agent_UIDesigner"
memory_log_path: ".apm/Memory/Phase_02_核心Bug修复/Task_2_3_Fix_Date_Offset_Bug.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 修复 `StudyCalendarView` 日期偏移 bug

## Task Reference
Implementation Plan: **Task 2.3 - 修复 `StudyCalendarView` 日期偏移 bug** assigned to **Agent_UIDesigner**

## Context from Dependencies
This task depends on Phase 1 output (database Schema upgrade completed) by Agent_DatabaseArchitect:

**Integration Steps (complete in one response):**
1. Review `WordApp/Views/StudyCalendarView.swift` to understand the current date calculation logic
2. Examine the `DayCellView` component to understand how `isToday` is determined
3. Study the calendar initialization and date rendering logic

**Producer Output Summary:**
- Database Schema Version 11: The database structure supports date-based queries for learning records
- Date Storage Format: Dates are stored in YYYY-MM-DD format in the database

**Integration Requirements:**
- Must ensure `Calendar.current` uses system local locale settings
- Must use `Calendar.current.isDateInToday(_:)` method for today detection
- Must ensure all date calculations use correct timezone

**User Clarification Protocol:**
If the current date calculation logic is unclear or timezone handling is ambiguous, ask the User for clarification.

## Objective
修复学习日历视图中的日期偏移 bug，确保日历显示"今天"为正确的系统日期，修正 `Calendar` 计算逻辑中的时区或索引偏移问题。

## Detailed Instructions
Complete all items in one response:

1. **分析日期计算逻辑:** 分析 `WordApp/Views/StudyCalendarView.swift` 和 `DayCellView` 中的日期计算逻辑：
   - 检查 `Calendar.current` 的使用方式
   - 检查 `isToday` 的判断逻辑（是否使用简单的日期字符串比较）
   - 识别时区或索引偏移问题

2. **修复时区设置:** 确保 `Calendar.current` 使用系统本地区域设置：
   - 在 `StudyCalendarView` 初始化时设置 `Calendar.current.locale = Locale.current`
   - 确保所有日期计算都使用正确的时区
   - 避免时区偏移导致的日期错误

3. **修复 isToday 判断:** 使用 `Calendar.current.isDateInToday(_:)` 方法判断是否为今天：
   - 修复 `DayCellView` 中的日期比较逻辑
   - 移除简单的日期字符串比较（如果存在）
   - 使用 `Calendar.current.isDateInToday(_:)` 方法进行准确的今天判断

4. **验证修复:** 测试验证日期显示正确：
   - 验证"今天"标记正确显示在当前日期
   - 验证日历显示的日期与系统日期一致
   - 测试不同时区下的日期显示（如果可能）

## Expected Output
- **Deliverables:**
  - 更新后的 `WordApp/Views/StudyCalendarView.swift`，包含修复后的日期计算逻辑
  - 更新后的 `DayCellView`，包含修复后的 `isToday` 判断逻辑
  - 验证测试确保日期显示正确

- **Success criteria:**
  - `Calendar.current` 使用系统本地区域设置
  - 使用 `Calendar.current.isDateInToday(_:)` 方法判断是否为今天
  - 所有日期计算都使用正确的时区
  - "今天"标记正确显示在当前日期，日历显示的日期与系统日期一致

- **File locations:**
  - `WordApp/Views/StudyCalendarView.swift` (修改)
  - `WordApp/Views/Components/DayCellView.swift` (修改，如果存在独立文件)

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_02_核心Bug修复/Task_2_3_Fix_Date_Offset_Bug.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.
```

