---
task_ref: "Task 10.22 - 预留多用户扩展设计"
agent_assignment: "Agent_DataArchitect"
memory_log_path: ".apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_22_预留多用户扩展设计.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 预留多用户扩展设计

## Task Reference
Implementation Plan: **Task 10.22 - 预留多用户扩展设计** assigned to **Agent_DataArchitect**

## Context from Dependencies
This task depends on Task 10.18, 10.19, 10.20, 10.21 Output (所有用户相关功能):

**Integration Steps (complete in one response):**
1. Read all data models from Task 10.18-10.21 to understand current data structures
2. Review `WordApp/Models/UserProfile.swift` to understand UserProfile structure (UserProfile.id is the user identifier)
3. Examine `WordApp/Models/LearningTask.swift`, `DailyLearningRecord.swift`, `CheckInRecord.swift`, `WordLearningRecord.swift`, `ReminderSettings.swift` to identify which models need userId field
4. Study `WordApp/Services/DatabaseService.swift` to understand database schema and migration logic
5. Review service layer methods to understand where to add optional userId parameters

**Producer Output Summary:**
- **UserProfile (Task 10.18):** User information management:
  - `UserProfile` model: id, username, avatar, email, createdAt, updatedAt
  - **Important:** UserProfile.id is the user identifier, no additional userId field needed
  - Database table: `user_profiles` (database version 8)
- **LearningTask (Task 10.1):** Learning task management
- **DailyLearningRecord (Task 10.9):** Daily learning records
- **CheckInRecord (Task 10.10):** Check-in records
- **WordLearningRecord (Task 10.2):** Word learning records
- **ReminderSettings (Task 10.20):** Reminder settings

**Integration Requirements:**
- Add optional userId field to key data models (LearningTask, DailyLearningRecord, CheckInRecord, WordLearningRecord, ReminderSettings)
- Add optional user_id field to corresponding database tables
- Update service layer methods to support optional userId parameter
- Create extension design document explaining how to add login and multi-user functionality
- Ensure single-user mode still works (userId = nil)
- Test data compatibility (existing data with user_id = NULL)

**User Clarification Protocol:**
If the extension design approach is ambiguous after completing integration steps, ask User about:
- Whether to add userId to all tables or only specific ones
- Migration strategy for existing data
- Service layer API design (always require userId vs optional)

## Objective
在设计数据模型和数据库Schema时考虑多用户扩展，为后续登录和多用户功能预留接口，但不实现具体功能。

## Detailed Instructions
完成以下所有子任务：

1. **分析需要扩展的数据模型：**
   - 识别需要支持多用户的数据模型：
     - LearningTask（学习任务）
     - DailyLearningRecord（每日学习记录）
     - CheckInRecord（打卡记录）
     - WordLearningRecord（单词学习记录）
     - ReminderSettings（提醒设置）
   - **注意：** UserProfile 不需要 userId 字段，UserProfile.id 就是用户标识
   - 分析每个数据模型的关联关系：
     - 哪些模型需要关联到 UserProfile.id
     - 哪些模型已经通过其他方式关联（如通过 LearningTask.taskId）

2. **更新数据模型：**
   - 在以下数据模型中添加可选的 userId 字段：
     - `WordApp/Models/LearningTask.swift` - 添加 `userId: Int?` 字段
     - `WordApp/Models/DailyLearningRecord.swift` - 添加 `userId: Int?` 字段
     - `WordApp/Models/CheckInRecord.swift` - 添加 `userId: Int?` 字段
     - `WordApp/Models/WordLearningRecord.swift` - 添加 `userId: Int?` 字段
     - `WordApp/Models/ReminderSettings.swift` - 添加 `userId: Int?` 字段（如果还未添加）
   - 字段类型：`Int?`（可选，关联到 UserProfile.id）
   - 当前使用默认 UserProfile.id（单用户模式，userId = nil 或默认值）
   - 更新数据库操作方法（toDatabaseRow, init(fromDatabaseRow:)）

3. **更新数据库Schema：**
   - 在 `WordApp/Services/DatabaseService.swift` 中更新相关表结构：
     - `learning_tasks` 表：添加 `user_id INTEGER` 字段（可选，可为 NULL）
     - `daily_learning_records` 表：添加 `user_id INTEGER` 字段（可选，可为 NULL）
     - `check_in_records` 表：添加 `user_id INTEGER` 字段（可选，可为 NULL）
     - `word_learning_records` 表：添加 `user_id INTEGER` 字段（可选，可为 NULL）
     - `reminder_settings` 表：添加 `user_id INTEGER` 字段（如果还未添加，可选，可为 NULL）
   - 创建外键约束（关联到 user_profiles.id，可选）
   - 创建索引优化查询：`(user_id)`（如果 user_id 不为 NULL）
   - **重要：更新数据库版本到版本 9**（参考审计报告）
   - 在迁移逻辑中添加版本 8 到 9 的迁移：
     - 使用 `ALTER TABLE` 添加 `user_id` 字段（允许 NULL）
     - 为现有数据设置 user_id = NULL（表示单用户数据）
     - 创建索引

4. **更新服务层方法：**
   - 在以下服务方法中添加可选的 userId 参数：
     - `LearningTaskService`: 所有方法添加 `userId: Int?` 参数（默认 nil）
     - `DailyLearningRecordService`: 所有方法添加 `userId: Int?` 参数（默认 nil）
     - `CheckInService`: 所有方法添加 `userId: Int?` 参数（默认 nil）
     - `WordLearningRecordService`: 所有方法添加 `userId: Int?` 参数（默认 nil）
     - `ReminderService`: 所有方法添加 `userId: Int?` 参数（默认 nil）
   - 当前使用 nil（单用户模式），为后续扩展预留接口
   - 在查询时，如果 userId 为 nil，不按用户筛选（单用户模式）
   - 如果 userId 不为 nil，按用户筛选（多用户模式）

5. **创建扩展设计文档：**
   - 创建文档文件（`.apm/docs/MultiUser_Extension_Design.md`）
   - 说明如何添加登录和多用户功能：
     - **数据迁移：** 说明如何将现有单用户数据迁移到多用户模式
     - **服务层扩展：** 说明如何在服务方法中使用 userId 参数
     - **UI扩展：** 说明如何在UI中添加用户选择和管理功能
     - **登录功能：** 说明如何添加用户登录、注册、认证功能
     - **数据隔离：** 说明如何实现多用户数据隔离
   - 包含设计决策和实现建议

6. **验证单用户模式：**
   - 确保所有功能在单用户模式下正常工作：
     - 所有服务方法在 userId 为 nil 时正常工作
     - 所有查询不按用户筛选（返回所有数据）
     - 所有创建操作使用默认 UserProfile.id（id=1）
   - 测试所有功能确保单用户模式正常

7. **测试数据兼容性：**
   - 确保现有数据可以兼容新的Schema：
     - user_id 为 NULL 表示单用户数据
     - 现有数据在迁移后 user_id 为 NULL
     - 所有查询正确处理 NULL 值
   - 测试数据迁移：
     - 验证版本 8 到 9 的迁移正确执行
     - 验证现有数据不受影响

**重要设计注意事项：**
- **术语统一：** 统一使用"词书"（Deck），不使用"单词本"
- **数据库版本：** 严格按照审计报告，使用数据库版本 9
- **数据模型：** UserProfile.id 就是用户标识，不需要额外的 userId 字段
- **单用户模式：** 当前版本所有功能在单用户模式下正常工作（userId 为 nil）
- **多用户扩展：** 为后续扩展预留接口，但不实现具体功能

## Expected Output
- **主要文件：**
  - 更新了所有相关数据模型（添加可选的 userId 字段）
  - 更新了 `WordApp/Services/DatabaseService.swift` - 添加 user_id 字段和迁移逻辑
  - 更新了所有相关服务（添加可选的 userId 参数）
  - 创建了 `.apm/docs/MultiUser_Extension_Design.md` - 扩展设计文档
- **数据库 Schema 更新：**
  - 所有相关表添加 `user_id` 字段（可选，可为 NULL）
  - 数据库版本升级：从版本 8 升级到版本 9
- **功能特性：**
  - 数据模型扩展（添加可选的 userId 字段）
  - 数据库Schema扩展（添加可选的 user_id 字段）
  - 服务层扩展（添加可选的 userId 参数）
  - 扩展设计文档（说明如何添加登录和多用户功能）
  - 单用户模式验证（所有功能正常工作）
  - 数据兼容性测试（现有数据兼容新Schema）
- **成功标准：**
  - 代码可以编译运行
  - 所有功能在单用户模式下正常工作
  - 数据模型和数据库Schema正确扩展
  - 服务层方法正确添加 userId 参数
  - 扩展设计文档完整
  - 数据兼容性测试通过

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_22_预留多用户扩展设计.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

