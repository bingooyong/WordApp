```markdown
---
task_ref: "Task 1.3 - 修改 `learning_tasks` 表添加 `learning_order` 字段"
agent_assignment: "Agent_DatabaseArchitect"
memory_log_path: ".apm/Memory/Phase_01_数据库架构升级/Task_1_3_Add_LearningOrder_Field.md"
execution_type: "single-step"
dependency_context: false
ad_hoc_delegation: false
---

# APM Task Assignment: 修改 `learning_tasks` 表添加 `learning_order` 字段

## Task Reference
Implementation Plan: **Task 1.3 - 修改 `learning_tasks` 表添加 `learning_order` 字段** assigned to **Agent_DatabaseArchitect**

## Objective
在 `learning_tasks` 表中添加 `learning_order` 字段，支持配置背词顺序（按词频排序、随机打乱、字母顺序），为学习队列生成提供排序依据。

## Detailed Instructions
Complete all items in one response:

1. **更新 LearningTask 模型:** 在 `WordApp/Models/LearningTask.swift` 中添加 `learningOrder` 字段：
   - 字段类型为 `String?`（可选），默认值为 `"recommended"`
   - 支持的值：`"recommended"`（按词频排序，默认）、`"random"`（随机打乱）、`"alphabetical_asc"`（字母升序）、`"alphabetical_desc"`（字母降序）
   - 更新 `toDatabaseRow()` 方法以包含新字段
   - 更新 `init(fromDatabaseRow:)` 方法以支持新字段
   - 确保现有代码的兼容性（新字段为可选，现有记录使用默认值）

2. **实现迁移逻辑:** 在 `WordApp/Services/DatabaseService.swift` 的 `performMigration()` 方法中添加版本 10→11 的迁移逻辑：
   - 使用 `ALTER TABLE learning_tasks ADD COLUMN learning_order TEXT DEFAULT 'recommended'` 语句
   - 确保迁移逻辑是幂等的（可以安全地多次执行，不会重复添加字段）
   - 添加错误处理，确保迁移失败时数据库状态可恢复
   - 确保现有数据的兼容性（现有记录的 `learning_order` 默认为 `'recommended'`）

3. **更新 Schema 文档:** 更新 `.apm/Data/schema.sql` 文件，在 `learning_tasks` 表定义中添加 `learning_order` 字段：
   - 字段类型：`TEXT`
   - 默认值：`'recommended'`
   - 确保 SQL 定义与代码实现一致

## Expected Output
- **Deliverables:**
  - 更新后的 `WordApp/Models/LearningTask.swift`，包含 `learningOrder` 字段和更新的数据库操作方法
  - `DatabaseService.swift` 中版本 10→11 的迁移逻辑，添加 `learning_order` 字段
  - `.apm/Data/schema.sql` 文件中 `learning_tasks` 表的更新定义

- **Success criteria:**
  - `LearningTask` 模型包含 `learningOrder` 字段，默认值为 `"recommended"`
  - 迁移逻辑正确实现，幂等且向后兼容
  - 现有数据不受影响，新字段使用合理默认值
  - Schema SQL 文件与代码实现一致

- **File locations:**
  - `WordApp/Models/LearningTask.swift` (修改)
  - `WordApp/Services/DatabaseService.swift` (修改)
  - `.apm/Data/schema.sql` (修改)

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_01_数据库架构升级/Task_1_3_Add_LearningOrder_Field.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.
```

