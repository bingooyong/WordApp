```markdown
---
task_ref: "Task 6.1 - 实现 `LifelongWordService` 服务类"
agent_assignment: "Agent_ServiceDeveloper_Core"
memory_log_path: ".apm/Memory/Phase_06_终身词库功能/Task_6_1_Implement_LifelongWordService.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现 `LifelongWordService` 服务类

## Task Reference
Implementation Plan: **Task 6.1 - 实现 `LifelongWordService` 服务类** assigned to **Agent_ServiceDeveloper_Core**

## Context from Dependencies
This task depends on Phase 1 output (database Schema upgrade completed) by Agent_DatabaseArchitect:

**Integration Steps (complete in one response):**
1. Review `.apm/Data/schema.sql` to understand the `lifelong_words` table structure
2. Examine `WordApp/Models/LifelongWord.swift` to understand the model structure (created in Task 1.1)
3. Study `WordApp/Services/DatabaseService.swift` to understand the CRUD methods for `lifelong_words` table
4. Review `WordApp/Services/UserFeedbackService.swift` to understand where to add hooks
5. Analyze `WordApp/Services/WordRepository.swift` to understand search methods where to add hooks

**Producer Output Summary:**
- Database Schema Version 11: The `lifelong_words` table includes fields: `id`, `word_id`, `source` (search/manual/task), `status` (0-见过, 1-学过, 2-记住), `interaction_count`, `first_seen_at`, `last_active_at`
- `LifelongWord` Model: Created in Task 1.1, includes all required fields
- `DatabaseService`: Contains `insertLifelongWord(_:)`, `getLifelongWord(wordId:)`, `getAllLifelongWords()` methods with upsert logic

**Integration Requirements:**
- Must implement `upsertLifelongWord` method ensuring one record per word with `interaction_count` accumulation
- Must add hooks in `UserFeedbackService.saveFeedback()` to automatically call `LifelongWordService.upsertLifelongWord()`
- Must add hooks in `WordRepository` search methods and manual word addition functionality
- Must use `ObservableObject` and `@Published` for state synchronization

**User Clarification Protocol:**
If the hook integration points or the upsert logic requirements are unclear, ask the User for clarification.

## Objective
创建终身词库服务类，实现自动采集、CRUD 操作和聚合查询功能，建立完整的数据闭环，确保所有学习行为实时注入终身词库。

## Detailed Instructions
Complete all items in one response:

1. **创建服务类:** 创建 `WordApp/Services/LifelongWordService.swift` 文件：
   - 实现 `upsertLifelongWord(wordId:source:status:)` 方法（自动采集，实现 upsert 逻辑）
   - 确保一个单词在多个任务中出现时，此表仅保留一条记录，但会累加 `interaction_count`
   - 实现 CRUD 支持：`updateLifelongWord(_:)`, `deleteLifelongWord(_:)`, `resetLifelongWord(_:)`
   - 实现聚合查询：`getLifelongWordsByDate()` 按日期分组查询
   - 使用 `ObservableObject` 和 `@Published` 实现状态同步，支持实时刷新
   - 参考现有服务类的实现模式（如 `CheckInService`, `LearningTaskService`）

2. **添加学习行为 Hook:** 在 `WordApp/Services/UserFeedbackService.swift` 中添加 Hook：
   - 在 `saveFeedback()` 方法中自动调用 `LifelongWordService.upsertLifelongWord()`
   - 确保所有学习行为实时注入终身词库
   - 根据反馈类型确定 `status` 值（0-见过, 1-学过, 2-记住）

3. **添加搜索和添加 Hook:** 在搜索单词和手动添加单词时，也调用 `upsertLifelongWord()` 方法：
   - 在 `WordRepository` 的搜索方法中添加 Hook
   - 在手动添加单词的功能中添加 Hook
   - 确保所有单词接触行为都记录到终身词库

## Expected Output
- **Deliverables:**
  - 新建的 `WordApp/Services/LifelongWordService.swift` 文件，包含完整的服务类实现
  - `upsertLifelongWord(wordId:source:status:)` 方法（自动采集，实现 upsert 逻辑）
  - CRUD 方法：`updateLifelongWord(_:)`, `deleteLifelongWord(_:)`, `resetLifelongWord(_:)`
  - 聚合查询方法：`getLifelongWordsByDate()` 按日期分组查询
  - 更新后的 `UserFeedbackService` 和 `WordRepository`，包含 Hook 调用

- **Success criteria:**
  - 实现 `upsertLifelongWord` 方法，确保一个单词在多个任务中出现时，此表仅保留一条记录，但会累加 `interaction_count`
  - 在 `UserFeedbackService.saveFeedback()` 方法中添加 Hook，自动调用 `LifelongWordService.upsertLifelongWord()`
  - 在搜索单词和手动添加单词时，也调用 `upsertLifelongWord()` 方法
  - 使用 `ObservableObject` 和 `@Published` 实现状态同步，支持实时刷新

- **File locations:**
  - `WordApp/Services/LifelongWordService.swift` (新建)
  - `WordApp/Services/UserFeedbackService.swift` (修改)
  - `WordApp/Services/WordRepository.swift` (修改)

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_06_终身词库功能/Task_6_1_Implement_LifelongWordService.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.
```

