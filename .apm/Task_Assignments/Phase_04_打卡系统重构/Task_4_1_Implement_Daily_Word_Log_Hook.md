```markdown
---
task_ref: "Task 4.1 - 实现每日单词日志 Hook"
agent_assignment: "Agent_ServiceDeveloper_Core"
memory_log_path: ".apm/Memory/Phase_04_打卡系统重构/Task_4_1_Implement_Daily_Word_Log_Hook.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现每日单词日志 Hook

## Task Reference
Implementation Plan: **Task 4.1 - 实现每日单词日志 Hook** assigned to **Agent_ServiceDeveloper_Core**

## Context from Dependencies
This task depends on Phase 1 output (database Schema upgrade completed) by Agent_DatabaseArchitect:

**Integration Steps (complete in one response):**
1. Review `.apm/Data/schema.sql` to understand the `daily_word_logs` table structure
2. Examine `WordApp/Models/DailyWordLog.swift` to understand the model structure (created in Task 1.2)
3. Study `WordApp/Services/DatabaseService.swift` to understand the CRUD methods for `daily_word_logs` table
4. Analyze `WordApp/Views/LearningView.swift` to understand where user feedback is confirmed

**Producer Output Summary:**
- Database Schema Version 11: The `daily_word_logs` table includes fields: `id`, `word_id`, `task_id`, `date` (YYYY-MM-DD), `action_type` (0-新学, 1-复习), `timestamp` (ISO 8601)
- `DailyWordLog` Model: Created in Task 1.2, includes all required fields
- `DatabaseService`: Contains `insertDailyWordLog(_:)`, `getDailyWordLogs(date:)`, `getDailyWordLogs(taskId:date:)` methods

**Integration Requirements:**
- Must insert `DailyWordLog` record immediately after user confirms feedback
- Must record `wordId`, `taskId`, `date` (YYYY-MM-DD), `actionType` (0-新学, 1-复习), `timestamp` (ISO 8601)
- Must create `DailyWordLogService` service class with CRUD methods

**User Clarification Protocol:**
If the feedback confirmation flow in `LearningView` is unclear, ask the User for clarification.

## Objective
实现每日单词日志的自动记录功能，在用户学习单词时自动插入 `DailyWordLog` 记录，支持追溯某天具体学了哪些词，解决数据颗粒度不足的问题。

## Detailed Instructions
Complete all items in one response:

1. **实现 Hook 逻辑:** 修改 `WordApp/Views/LearningView.swift` 的确认逻辑：
   - 在更新进度的同时插入 `DailyWordLog` 记录
   - 在用户确认反馈后调用 `DatabaseService.insertDailyWordLog()` 方法
   - 记录 `wordId`, `taskId`, `date` (YYYY-MM-DD), `actionType` (0-新学, 1-复习), `timestamp` (ISO 8601)
   - 确保 `actionType` 正确区分新学和复习（根据当前队列类型）

2. **创建服务类:** 创建 `WordApp/Services/DailyWordLogService.swift` 服务类：
   - 实现 `insertDailyWordLog(_:)` 方法（插入记录）
   - 实现 `getDailyWordLogs(date:)` 方法（按日期查询，date 格式为 YYYY-MM-DD）
   - 实现 `getDailyWordLogs(taskId:date:)` 方法（按任务和日期查询）
   - 使用 `DatabaseService` 的 CRUD 方法
   - 参考现有服务类的实现模式（如 `CheckInService`, `LearningTaskService`）

3. **添加单元测试:** 添加单元测试验证每日单词日志功能：
   - 测试插入日志记录
   - 测试按日期查询日志
   - 测试按任务和日期查询日志

## Expected Output
- **Deliverables:**
  - 更新后的 `WordApp/Views/LearningView.swift`，包含在确认反馈时插入 `DailyWordLog` 记录的逻辑
  - 新建的 `WordApp/Services/DailyWordLogService.swift` 服务类，包含完整的 CRUD 方法
  - 单元测试文件，验证每日单词日志功能正确性

- **Success criteria:**
  - 用户确认反馈后立即插入 `DailyWordLog` 记录
  - `DailyWordLogService` 实现完整的 CRUD 方法
  - 单元测试验证插入日志记录和按日期查询日志的功能

- **File locations:**
  - `WordApp/Views/LearningView.swift` (修改)
  - `WordApp/Services/DailyWordLogService.swift` (新建)
  - `WordApp/Tests/DailyWordLogServiceTests.swift` (新建或修改)

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_04_打卡系统重构/Task_4_1_Implement_Daily_Word_Log_Hook.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.
```

