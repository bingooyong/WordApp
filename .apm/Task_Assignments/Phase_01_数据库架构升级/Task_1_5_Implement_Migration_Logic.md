```markdown
---
task_ref: "Task 1.5 - 实现数据库版本 11 迁移逻辑"
agent_assignment: "Agent_DatabaseArchitect"
memory_log_path: ".apm/Memory/Phase_01_数据库架构升级/Task_1_5_Implement_Migration_Logic.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现数据库版本 11 迁移逻辑

## Task Reference
Implementation Plan: **Task 1.5 - 实现数据库版本 11 迁移逻辑** assigned to **Agent_DatabaseArchitect**

## Context from Dependencies
Building on your previous work in Tasks 1.1-1.4, you have created:
- `lifelong_words` 表创建逻辑 (Task 1.1)
- `daily_word_logs` 表创建逻辑 (Task 1.2)
- `learning_order` 字段添加逻辑 (Task 1.3)
- SM-2 字段添加逻辑 (Task 1.4)

**Key Outputs to Use:**
- Table creation logic for `lifelong_words` and `daily_word_logs` from Tasks 1.1 and 1.2
- ALTER TABLE statements for `learning_order` field from Task 1.3
- ALTER TABLE statements for SM-2 fields from Task 1.4

**Integration Approach:**
For this task, integrate all the migration logic from Tasks 1.1-1.4 into a single, cohesive migration function that updates the database version from 10 to 11. Ensure the migration is idempotent and handles errors gracefully.

## Objective
实现完整的数据库版本 10→11 迁移逻辑，整合所有新表和字段的创建，确保迁移过程安全、幂等且向后兼容，现有数据不受影响。

## Detailed Instructions
Complete all items in one response:

1. **更新版本号:** 在 `WordApp/Services/DatabaseService.swift` 中将 `currentVersion` 常量从 10 更新为 11。

2. **实现迁移逻辑:** 在 `DatabaseService.swift` 的 `performMigration()` 方法中实现版本 10→11 的完整迁移逻辑：
   - 整合 Task 1.1-1.4 的所有变更：
     - 创建 `lifelong_words` 表（包含外键约束和索引）
     - 创建 `daily_word_logs` 表（包含外键约束和索引）
     - 添加 `learning_order` 字段到 `learning_tasks` 表
     - 添加 `interval` 和 `next_review_time` 字段到 `word_learning_records` 表
   - 迁移顺序：先创建新表，再添加字段，确保外键约束正确
   - 迁移逻辑必须是幂等的（可以安全地多次执行，不会重复创建表或字段）
   - 必须添加完善的错误处理和回滚机制，确保迁移失败时数据库状态可恢复
   - 必须确保现有数据完全不受影响（向后兼容），所有新字段对现有记录使用合理的默认值
   - 使用事务确保迁移的原子性

3. **验证迁移:** 测试从版本 10 升级到版本 11 的完整流程：
   - 确保现有数据不受影响
   - 确保所有新表和字段正确创建
   - 确保迁移可以安全地多次执行（幂等性测试）
   - 验证外键约束和索引正确创建

## Expected Output
- **Deliverables:**
  - 更新后的 `DatabaseService.swift`，包含版本号更新（从 10 到 11）和完整的迁移逻辑
  - 迁移逻辑整合 Task 1.1-1.4 的所有变更：创建 `lifelong_words` 表、创建 `daily_word_logs` 表、添加 `learning_order` 字段、添加 SM-2 字段
  - 验证测试确保迁移成功且数据完整性

- **Success criteria:**
  - 数据库版本号正确更新为 11
  - 迁移逻辑完整整合所有变更，幂等且向后兼容
  - 错误处理和回滚机制完善
  - 迁移测试通过，现有数据不受影响

- **File locations:**
  - `WordApp/Services/DatabaseService.swift` (修改)

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_01_数据库架构升级/Task_1_5_Implement_Migration_Logic.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.
```

