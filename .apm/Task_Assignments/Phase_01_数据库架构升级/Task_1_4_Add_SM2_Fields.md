```markdown
---
task_ref: "Task 1.4 - 扩展 `word_learning_records` 表添加 SM-2 字段"
agent_assignment: "Agent_DatabaseArchitect"
memory_log_path: ".apm/Memory/Phase_01_数据库架构升级/Task_1_4_Add_SM2_Fields.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 扩展 `word_learning_records` 表添加 SM-2 字段

## Task Reference
Implementation Plan: **Task 1.4 - 扩展 `word_learning_records` 表添加 SM-2 字段** assigned to **Agent_DatabaseArchitect**

## Context from Dependencies
Building on your Task 1.3 work, you have already implemented the migration logic framework in `DatabaseService.swift` for adding fields to existing tables. Use the same pattern for adding SM-2 fields to `word_learning_records` table.

**Key Outputs to Use:**
- Migration logic pattern in `DatabaseService.performMigration()` method from Task 1.3
- ALTER TABLE statement approach for adding columns with default values

**Integration Approach:**
For this task, use the same migration pattern you established in Task 1.3, but add two separate ALTER TABLE statements for the two new fields.

## Objective
在 `word_learning_records` 表中添加 SM-2 算法相关字段（`interval` 和 `next_review_time`），支持将 SM-2 算法的复习间隔和下次复习时间持久化到数据库，实现学习状态的完整保存和恢复。

## Detailed Instructions
Complete all items in one response:

1. **更新 WordLearningRecord 模型:** 在 `WordApp/Models/WordLearningRecord.swift` 中添加两个新字段：
   - `interval` (Int) - 间隔时间（天数），默认值为 0
   - `nextReviewTime` (String?) - 下次复习时间，存储 ISO 8601 格式，可选
   - 更新 `toDatabaseRow()` 方法以包含新字段
   - 更新 `init(fromDatabaseRow:)` 方法以支持新字段
   - 确保现有代码的兼容性（新字段使用合理默认值）

2. **实现迁移逻辑:** 在 `WordApp/Services/DatabaseService.swift` 的 `performMigration()` 方法中添加版本 10→11 的迁移逻辑：
   - 使用两个 ALTER TABLE 语句分别添加字段：
     - `ALTER TABLE word_learning_records ADD COLUMN interval INTEGER DEFAULT 0`
     - `ALTER TABLE word_learning_records ADD COLUMN next_review_time TEXT`
   - 确保迁移逻辑是幂等的（可以安全地多次执行）
   - 添加错误处理，确保迁移失败时数据库状态可恢复
   - 确保现有数据的兼容性（现有记录的 `interval` 默认为 0，`next_review_time` 为 NULL）

3. **更新 Schema 文档:** 更新 `.apm/Data/schema.sql` 文件，在 `word_learning_records` 表定义中添加新字段：
   - `interval` 字段：类型 `INTEGER`，默认值 `0`
   - `next_review_time` 字段：类型 `TEXT`，可选（NULL）
   - 确保 SQL 定义与代码实现一致

## Expected Output
- **Deliverables:**
  - 更新后的 `WordApp/Models/WordLearningRecord.swift`，包含 `interval` 和 `nextReviewTime` 字段和更新的数据库操作方法
  - `DatabaseService.swift` 中版本 10→11 的迁移逻辑，添加两个新字段
  - `.apm/Data/schema.sql` 文件中 `word_learning_records` 表的更新定义

- **Success criteria:**
  - `WordLearningRecord` 模型包含 `interval` 和 `nextReviewTime` 字段
  - 迁移逻辑正确实现，使用两个 ALTER TABLE 语句，幂等且向后兼容
  - 现有数据不受影响，新字段使用合理默认值
  - Schema SQL 文件与代码实现一致

- **File locations:**
  - `WordApp/Models/WordLearningRecord.swift` (修改)
  - `WordApp/Services/DatabaseService.swift` (修改)
  - `.apm/Data/schema.sql` (修改)

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_01_数据库架构升级/Task_1_4_Add_SM2_Fields.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.
```

