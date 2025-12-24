```markdown
---
task_ref: "Task 1.6 - 更新 Schema SQL 文件和文档"
agent_assignment: "Agent_DatabaseArchitect"
memory_log_path: ".apm/Memory/Phase_01_数据库架构升级/Task_1_6_Update_Schema_Documentation.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 更新 Schema SQL 文件和文档

## Task Reference
Implementation Plan: **Task 1.6 - 更新 Schema SQL 文件和文档** assigned to **Agent_DatabaseArchitect**

## Context from Dependencies
Building on your previous work in Tasks 1.1-1.5, you have:
- Created `lifelong_words` table and model (Task 1.1)
- Created `daily_word_logs` table and model (Task 1.2)
- Added `learning_order` field to `learning_tasks` table (Task 1.3)
- Added SM-2 fields to `word_learning_records` table (Task 1.4)
- Implemented complete migration logic (Task 1.5)

**Key Outputs to Use:**
- All table and field definitions from Tasks 1.1-1.4
- Complete migration logic from Task 1.5

**Integration Approach:**
For this task, consolidate all schema changes into the SQL schema file and update the model inventory documentation to reflect the new models and fields.

## Objective
更新数据库 Schema SQL 文件和模型清单文档，确保文档与代码实现完全一致，为后续开发和维护提供准确的参考。

## Detailed Instructions
Complete all items in one response:

1. **更新 Schema SQL 文件:** 更新 `.apm/Data/schema.sql` 文件，包含所有新表和字段的完整定义：
   - 添加 `lifelong_words` 表的完整 SQL 定义（包含字段类型、约束、索引和外键关系）
   - 添加 `daily_word_logs` 表的完整 SQL 定义（包含字段类型、约束、索引和外键关系）
   - 更新 `learning_tasks` 表定义，添加 `learning_order` 字段
   - 更新 `word_learning_records` 表定义，添加 `interval` 和 `next_review_time` 字段
   - 确保所有 SQL 定义与代码实现完全一致
   - Schema SQL 文件必须包含完整的表定义、字段类型、约束、索引和外键关系

2. **更新模型清单文档:** 更新 `WordApp/docs/Data_Models_Inventory.md` 文档，添加新模型的详细说明：
   - 添加 `LifelongWord` 模型的详细说明，包括：
     - 字段说明（每个字段的用途和数据类型）
     - 数据类型说明
     - 约束条件（外键、索引等）
     - 关系说明（与其他表的关系）
     - 使用场景
   - 添加 `DailyWordLog` 模型的详细说明，包括：
     - 字段说明（每个字段的用途和数据类型）
     - 数据类型说明
     - 约束条件（外键、索引等）
     - 关系说明（与其他表的关系）
     - 使用场景
   - 更新 `LearningTask` 模型说明，添加 `learningOrder` 字段说明
   - 更新 `WordLearningRecord` 模型说明，添加 `interval` 和 `nextReviewTime` 字段说明
   - 确保文档格式与现有文档保持一致，遵循项目的文档规范

## Expected Output
- **Deliverables:**
  - 更新后的 `.apm/Data/schema.sql` 文件，包含所有新表（`lifelong_words`, `daily_word_logs`）和字段（`learning_order`, `interval`, `next_review_time`）的完整 SQL 定义
  - 更新后的 `WordApp/docs/Data_Models_Inventory.md` 文档，添加 `LifelongWord` 和 `DailyWordLog` 的详细说明

- **Success criteria:**
  - Schema SQL 文件包含完整的表定义、字段类型、约束、索引和外键关系
  - 文档更新包括字段说明、数据类型、约束条件、关系说明和使用场景
  - 文档格式与现有文档保持一致
  - 所有文档与代码实现完全一致

- **File locations:**
  - `.apm/Data/schema.sql` (修改)
  - `WordApp/docs/Data_Models_Inventory.md` (修改)

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_01_数据库架构升级/Task_1_6_Update_Schema_Documentation.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.
```

