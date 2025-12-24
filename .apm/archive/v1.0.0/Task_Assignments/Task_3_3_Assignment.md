---
task_ref: "Task 3.3 - 实现数据库服务层"
agent_assignment: "Agent_SwiftDeveloper_Data"
memory_log_path: ".apm/Memory/Phase_03_Swift_App_基础框架/Task_3_3_实现数据库服务层.md"
execution_type: "multi-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现数据库服务层

## Task Reference
Implementation Plan: **Task 3.3 - 实现数据库服务层** assigned to **Agent_SwiftDeveloper_Data**

## Context from Dependencies
基于 Phase 1 的 Task 1.2 和 Phase 3 的 Task 3.2 的输出，使用以下关键资源：

**Task 1.2 输出参考（Agent_DataArchitect）：**
- Schema SQL 文件：`.apm/Data/schema.sql`，包含所有 CREATE TABLE 和 CREATE INDEX 语句
- Schema 设计文档：`.apm/Data/schema_design.md`，说明表结构设计理由和索引选择依据
- 数据库表结构：
  - `words` 表：id, word, frequency, pos, meanings, phonetic, examples, is_mastered, created_at, updated_at
  - `tags` 表：id, name, type, description
  - `word_tags` 关联表：word_id, tag_id, value（复合主键）
- 索引策略：7 个索引，覆盖所有常用查询路径

**Task 3.2 输出参考：**
- Swift 模型文件：`WordApp/Models/Word.swift`, `WordApp/Models/Tag.swift`, `WordApp/Models/TagTypes.swift`
- 所有模型实现 Codable 协议，包含数据库操作辅助方法（fromDatabaseRow, toDatabaseRow）
- 模型验证逻辑已添加（validate() 方法）

**集成要点：**
- 数据库 Schema 必须基于 Task 1.2 的设计
- 使用 SQLite.swift 库进行数据库操作
- 数据库文件位置：应用沙盒的 Documents 目录
- 必须支持事务处理，确保数据一致性
- 数据库迁移逻辑必须支持未来 Schema 变更

## Objective
实现 SQLite 数据库服务层，提供数据库连接管理、表结构初始化、基础 CRUD 操作和标签查询功能。

## Detailed Instructions
完成以下步骤，按顺序执行。**AWAIT USER CONFIRMATION** before proceeding to each subsequent step.

1. **创建 DatabaseService.swift：** 
   - 在 `WordApp/Services/` 目录下创建 `DatabaseService.swift` 文件
   - 创建 DatabaseService 类，使用 SQLite.swift 管理数据库连接
   - 实现单例模式（shared 静态属性），提供数据库连接属性
   - 数据库文件位置：应用沙盒的 Documents 目录（`FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]`）
   - 数据库文件名：`wordapp.db`
   - 添加必要的导入语句（Foundation, SQLite）
   - 添加错误处理类型（DatabaseError 枚举）

2. **实现数据库初始化：** 
   - 实现数据库初始化方法（`initialize()` 或 `setup()`）
   - 读取 Task 1.2 的 Schema SQL 文件（`.apm/Data/schema.sql`）
   - 执行 Schema SQL，创建所有表结构（words, tags, word_tags）
   - 创建所有索引
   - 处理初始化错误（文件读取错误、SQL 执行错误）
   - 添加日志记录（成功/失败）
   - 确保方法可以安全地重复调用（使用 IF NOT EXISTS）

3. **实现基础 CRUD 操作：** 
   - **Create（创建）：** 实现 `insertWord(_ word: Word)` 方法
     - 将 Word 对象插入 words 表
     - 处理数组字段的 JSON 序列化（pos, meanings, examples）
     - 插入关联的标签到 word_tags 表
     - 使用事务确保数据一致性
   - **Read（读取）：** 实现 `getWord(id: Int)` 和 `getAllWords()` 方法
     - 从 words 表查询单词
     - 从 word_tags 表查询关联的标签
     - 使用 Word.fromDatabaseRow() 方法创建 Word 对象
   - **Update（更新）：** 实现 `updateWord(_ word: Word)` 方法
     - 更新 words 表中的单词信息
     - 更新关联的标签（删除旧标签，插入新标签）
     - 使用事务确保数据一致性
   - **Delete（删除）：** 实现 `deleteWord(id: Int)` 方法
     - 删除 words 表中的单词
     - 删除 word_tags 表中的关联记录（使用 CASCADE 或手动删除）
     - 使用事务确保数据一致性

4. **实现标签查询功能：** 
   - 实现 `getWordsByTag(type: String, value: String)` 方法
     - 使用 JOIN 查询关联表（words JOIN word_tags JOIN tags）
     - 支持按标签类型和值筛选单词
   - 实现 `getWordsByTags(tags: [String: [String]])` 方法
     - 支持多维度标签筛选（如年份+题型+难度）
     - 使用多个 JOIN 和 WHERE 条件
   - 实现 `getWordsByYear(_ year: Int)` 方法（便捷方法）
   - 实现 `getWordsByQuestionType(_ type: String)` 方法（便捷方法）
   - 所有查询方法返回 Word 数组

5. **实现数据库迁移逻辑：** 
   - 实现数据库版本管理（在数据库中存储版本号）
   - 创建 `migrate()` 方法，检查当前版本和目标版本
   - 实现版本迁移逻辑（从旧版本升级到新版本）
   - 支持数据迁移（保留现有数据）
   - 添加迁移日志记录
   - 处理迁移错误（回滚机制）

**重要约束：**
- 使用 SQLite.swift 库进行数据库操作
- 数据库文件位置：应用沙盒的 Documents 目录
- Schema 必须基于 Task 1.2 的设计（`.apm/Data/schema.sql`）
- 必须支持事务处理，确保数据一致性
- 数据库迁移逻辑必须支持未来 Schema 变更
- 所有数据库操作必须处理错误情况

**技术提示：**
- 使用 SQLite.swift 的 Connection 类型管理数据库连接
- 使用 Table 类型定义表结构
- 使用事务（try db.transaction { ... }）确保数据一致性
- 数组字段（pos, meanings, examples）需要 JSON 序列化/反序列化
- 使用 Word.fromDatabaseRow() 和 Word.toDatabaseRow() 方法进行模型转换

## Expected Output
- **主要交付物：** 
  - `WordApp/Services/DatabaseService.swift` 文件
  - 数据库连接管理、初始化、CRUD 操作和查询功能
  - 数据库迁移逻辑
- **成功标准：** 
  - DatabaseService 类实现单例模式
  - 数据库初始化方法可以成功创建所有表结构
  - 所有 CRUD 操作可以正常工作（创建、读取、更新、删除）
  - 标签查询功能支持多维度筛选
  - 数据库迁移逻辑支持版本管理
  - 所有操作支持事务处理和错误处理
- **文件位置：** `WordApp/Services/DatabaseService.swift`

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_03_Swift_App_基础框架/Task_3_3_实现数据库服务层.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

