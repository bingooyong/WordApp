```markdown
---
task_ref: "Task 1.1 - 创建 `lifelong_words` 表和模型"
agent_assignment: "Agent_DatabaseArchitect"
memory_log_path: ".apm/Memory/Phase_01_数据库架构升级/Task_1_1_Create_LifelongWords_Table.md"
execution_type: "single-step"
dependency_context: false
ad_hoc_delegation: false
---

# APM Task Assignment: 创建 `lifelong_words` 表和模型

## Task Reference
Implementation Plan: **Task 1.1 - 创建 `lifelong_words` 表和模型** assigned to **Agent_DatabaseArchitect**

## Objective
创建终身词库数据模型和对应的数据库表，支持记录用户从搜索、手动添加或学习任务中接触到的所有单词明细，实现全局唯一的单词记录和交互次数累加功能。

## Detailed Instructions
Complete all items in one response:

1. **创建 LifelongWord 模型:** 在 `WordApp/Models/` 目录创建 `LifelongWord.swift` 文件，实现完整的 `LifelongWord` 模型类。模型必须：
   - 实现 `Codable`, `Identifiable`, `Equatable` 协议
   - 包含以下字段：`id` (Int?), `wordId` (Int), `source` (String: search/manual/task), `status` (Int: 0-见过, 1-学过, 2-记住), `interactionCount` (Int), `firstSeenAt` (String, ISO 8601), `lastActiveAt` (String, ISO 8601)
   - 提供 `toDatabaseRow()` 方法将模型转换为数据库行
   - 提供 `init(fromDatabaseRow:)` 方法从数据库行初始化模型
   - 遵循现有数据模型的编码规范（参考 `WordApp/Models/Word.swift` 和 `WordApp/Models/LearningTask.swift`）

2. **实现表创建逻辑:** 在 `WordApp/Services/DatabaseService.swift` 的 `executeEmbeddedSchema()` 方法中添加 `lifelong_words` 表创建逻辑。表结构必须：
   - 包含所有字段定义（id, word_id, source, status, interaction_count, first_seen_at, last_active_at）
   - 创建外键约束关联 `words` 表（`word_id` 外键到 `words.id`）
   - 创建索引：`word_id`, `source`, `status`
   - 使用 SQLite.swift 的 Table API（参考现有表的创建方式）

3. **实现 CRUD 方法:** 在 `DatabaseService.swift` 中实现三个基础 CRUD 方法：
   - `insertLifelongWord(_:)` - 必须实现 upsert 逻辑（如果记录已存在则更新，否则插入），确保一个单词在多个任务中出现时，此表仅保留一条记录，但会累加 `interaction_count`
   - `getLifelongWord(wordId:)` - 根据 wordId 获取终身词库记录
   - `getAllLifelongWords()` - 获取所有终身词库记录
   - 参考现有 CRUD 方法的实现模式（如 `insertWord(_:)`, `getWord(id:)` 等）

4. **更新 Schema 文档:** 更新 `.apm/Data/schema.sql` 文件，添加 `lifelong_words` 表的完整 SQL 定义，确保与代码实现完全一致。SQL 定义必须包括：
   - 完整的表结构（字段类型、约束）
   - 外键约束定义
   - 索引定义

## Expected Output
- **Deliverables:**
  - `WordApp/Models/LifelongWord.swift` - 完整的 `LifelongWord` 模型类，实现 `Codable`, `Identifiable`, `Equatable` 协议，包含 `toDatabaseRow()` 和 `init(fromDatabaseRow:)` 方法
  - `DatabaseService.swift` 中的 `lifelong_words` 表创建逻辑（在 `executeEmbeddedSchema()` 方法中）
  - `DatabaseService.swift` 中的三个 CRUD 方法：`insertLifelongWord(_:)`, `getLifelongWord(wordId:)`, `getAllLifelongWords()`
  - `.apm/Data/schema.sql` 文件中 `lifelong_words` 表的完整 SQL 定义

- **Success criteria:**
  - 模型类完整实现所有必需协议和字段
  - 表创建逻辑正确，包含外键约束和索引
  - `insertLifelongWord` 实现正确的 upsert 逻辑（累加 `interaction_count`）
  - Schema SQL 文件与代码实现一致

- **File locations:**
  - `WordApp/Models/LifelongWord.swift` (新建)
  - `WordApp/Services/DatabaseService.swift` (修改)
  - `.apm/Data/schema.sql` (修改)

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_01_数据库架构升级/Task_1_1_Create_LifelongWords_Table.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.
```

