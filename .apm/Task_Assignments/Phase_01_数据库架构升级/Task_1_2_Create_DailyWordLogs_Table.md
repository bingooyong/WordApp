```markdown
---
task_ref: "Task 1.2 - 创建 `daily_word_logs` 表和模型"
agent_assignment: "Agent_DatabaseArchitect"
memory_log_path: ".apm/Memory/Phase_01_数据库架构升级/Task_1_2_Create_DailyWordLogs_Table.md"
execution_type: "single-step"
dependency_context: false
ad_hoc_delegation: false
---

# APM Task Assignment: 创建 `daily_word_logs` 表和模型

## Task Reference
Implementation Plan: **Task 1.2 - 创建 `daily_word_logs` 表和模型** assigned to **Agent_DatabaseArchitect**

## Objective
创建每日单词日志数据模型和对应的数据库表，支持追溯某天具体学了哪些词，记录每个单词的学习类型（新学/复习）和时间戳。

## Detailed Instructions
Complete all items in one response:

1. **创建 DailyWordLog 模型:** 在 `WordApp/Models/` 目录创建 `DailyWordLog.swift` 文件，实现完整的 `DailyWordLog` 模型类。模型必须：
   - 实现 `Codable`, `Identifiable`, `Equatable` 协议
   - 包含以下字段：`id` (Int?), `wordId` (Int), `taskId` (Int), `date` (String, YYYY-MM-DD), `actionType` (Int: 0-新学, 1-复习), `timestamp` (String, ISO 8601)
   - 提供 `toDatabaseRow()` 方法将模型转换为数据库行
   - 提供 `init(fromDatabaseRow:)` 方法从数据库行初始化模型
   - 遵循现有数据模型的编码规范，使用 ISO 8601 格式存储时间戳，使用 YYYY-MM-DD 格式存储日期

2. **实现表创建逻辑:** 在 `WordApp/Services/DatabaseService.swift` 的 `executeEmbeddedSchema()` 方法中添加 `daily_word_logs` 表创建逻辑。表结构必须：
   - 包含所有字段定义（id, word_id, task_id, date, action_type, timestamp）
   - 创建外键约束关联 `words` 表（`word_id` 外键到 `words.id`）
   - 创建外键约束关联 `learning_tasks` 表（`task_id` 外键到 `learning_tasks.id`）
   - 创建索引：`word_id`, `task_id`, `date`（支持高效的按日期和任务查询）
   - 使用 SQLite.swift 的 Table API

3. **实现 CRUD 方法:** 在 `DatabaseService.swift` 中实现三个基础 CRUD 方法：
   - `insertDailyWordLog(_:)` - 插入每日单词日志记录
   - `getDailyWordLogs(date:)` - 按日期查询日志记录（date 格式为 YYYY-MM-DD）
   - `getDailyWordLogs(taskId:date:)` - 按任务和日期查询日志记录
   - 参考现有 CRUD 方法的实现模式

4. **更新 Schema 文档:** 更新 `.apm/Data/schema.sql` 文件，添加 `daily_word_logs` 表的完整 SQL 定义，确保与代码实现完全一致。

## Expected Output
- **Deliverables:**
  - `WordApp/Models/DailyWordLog.swift` - 完整的 `DailyWordLog` 模型类，实现 `Codable`, `Identifiable`, `Equatable` 协议，包含 `toDatabaseRow()` 和 `init(fromDatabaseRow:)` 方法
  - `DatabaseService.swift` 中的 `daily_word_logs` 表创建逻辑（在 `executeEmbeddedSchema()` 方法中）
  - `DatabaseService.swift` 中的三个 CRUD 方法：`insertDailyWordLog(_:)`, `getDailyWordLogs(date:)`, `getDailyWordLogs(taskId:date:)`
  - `.apm/Data/schema.sql` 文件中 `daily_word_logs` 表的完整 SQL 定义

- **Success criteria:**
  - 模型类完整实现所有必需协议和字段
  - 表创建逻辑正确，包含外键约束和索引
  - CRUD 方法支持按日期和任务查询
  - Schema SQL 文件与代码实现一致

- **File locations:**
  - `WordApp/Models/DailyWordLog.swift` (新建)
  - `WordApp/Services/DatabaseService.swift` (修改)
  - `.apm/Data/schema.sql` (修改)

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_01_数据库架构升级/Task_1_2_Create_DailyWordLogs_Table.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.
```

