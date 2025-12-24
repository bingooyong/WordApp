---
task_ref: "Task 10.10 - 实现打卡系统"
agent_assignment: "Agent_SwiftDeveloper_Data"
memory_log_path: ".apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_10_实现打卡系统.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现打卡系统

## Task Reference
Implementation Plan: **Task 10.10 - 实现打卡系统** assigned to **Agent_SwiftDeveloper_Data**

## Context from Dependencies
基于你之前完成的工作，这个任务需要集成以下输出：

**Task 10.9 输出（每日学习记录系统）：**
- `WordApp/Models/DailyLearningRecord.swift` - DailyLearningRecord 数据模型（包含 date, taskId, newWordCount, reviewWordCount, studyDuration, isCheckedIn 等字段）
- `WordApp/Services/DailyLearningRecordService.swift` - 每日学习记录服务（包含 createOrUpdateRecord, getRecord, updateCheckInStatus 等方法）
- 数据库 Schema：`daily_learning_records` 表（数据库版本 8）

**集成要点：**
- 打卡记录需要关联到学习任务（taskId）
- 打卡时需要更新 DailyLearningRecord.isCheckedIn 字段
- 连续打卡天数需要实时计算，不存储 consecutiveDays 字段（参考审计报告）
- 补卡功能需要限制时间范围（如只能补最近7天）

## Objective
实现打卡系统，支持每日打卡、补卡功能，计算连续打卡天数和总坚持天数。

## Detailed Instructions
完成以下所有子任务：

1. **创建打卡记录数据模型：**
   - 创建 `WordApp/Models/CheckInRecord.swift` 文件
   - 定义 `CheckInRecord` 结构体（Codable, Identifiable, Equatable）：
     - `id: Int?` - 记录 ID（数据库主键）
     - `date: String` - 日期（ISO 8601 格式，YYYY-MM-DD）
     - `taskId: Int` - 学习任务 ID（外键，关联到 learning_tasks.id）
     - `isMakeup: Bool` - 是否补卡（默认 false）
     - `createdAt: String` - 创建时间（ISO 8601 格式）
     - **注意：不包含 consecutiveDays 字段，实时计算**
   - 实现 `Codable` 协议，支持 JSON 序列化/反序列化
   - 实现数据库操作方法：
     - `toDatabaseRow() -> [String: Any]` - 转换为数据库行
     - `init(fromDatabaseRow:)` - 从数据库行创建

2. **扩展数据库 Schema：**
   - 在 `WordApp/Services/DatabaseService.swift` 中添加 `check_in_records` 表的创建逻辑
   - 表结构：
     - `id` INTEGER PRIMARY KEY AUTOINCREMENT
     - `date` TEXT NOT NULL（格式：YYYY-MM-DD）
     - `task_id` INTEGER NOT NULL（外键，关联到 learning_tasks.id）
     - `is_makeup` INTEGER NOT NULL DEFAULT 0（0=false, 1=true）
     - `created_at` TEXT NOT NULL
   - 创建外键约束（关联到 learning_tasks.id）
   - 创建复合索引优化查询：`(date, task_id)`, `(task_id, date)`
   - **重要：更新数据库版本到版本 8**（与 Task 10.9, 10.18, 10.20 共享版本 8）
   - 在迁移逻辑中添加版本 7 到 8 的迁移（如果还未添加）

3. **实现打卡服务：**
   - 创建 `WordApp/Services/CheckInService.swift` 文件
   - 实现 `CheckInServiceProtocol` 协议：
     - `checkIn(date:taskId:)` - 打卡（创建打卡记录）
     - `makeUpCheckIn(date:taskId:)` - 补卡（创建补卡记录）
     - `getCheckInRecord(date:taskId:)` - 获取指定日期的打卡记录
     - `getCheckInRecords(taskId:startDate:endDate:)` - 获取日期范围内的打卡记录
     - `getConsecutiveDays(taskId:)` - 实时计算连续打卡天数
     - `getTotalDays(taskId:)` - 统计总打卡天数
     - `hasCheckedIn(date:taskId:)` - 检查指定日期是否已打卡
   - 使用单例模式或依赖注入
   - 使用 `@MainActor` 确保主线程操作
   - 使用 DatabaseService 执行数据库操作
   - 注入 DailyLearningRecordService 依赖（用于更新 isCheckedIn 字段）

4. **实现打卡功能：**
   - 实现 `checkIn(date:taskId:)` 方法：
     - 检查是否已打卡（避免重复打卡）
     - 创建打卡记录（isMakeup = false）
     - 更新每日学习记录的 isCheckedIn 字段（调用 DailyLearningRecordService.updateCheckInStatus）
     - 使用事务确保数据一致性
     - 返回打卡结果

5. **实现补卡功能：**
   - 实现 `makeUpCheckIn(date:taskId:)` 方法：
     - 检查补卡时间范围（如只能补最近7天）
     - 检查是否已打卡（避免重复打卡）
     - 创建补卡记录（isMakeup = true）
     - 更新每日学习记录的 isCheckedIn 字段
     - 使用事务确保数据一致性
     - 返回补卡结果
   - 补卡限制：
     - 只能补最近 N 天（如 7 天）的打卡
     - 不能补未来日期的打卡
     - 显示补卡限制提示（如果超出范围）

6. **实现连续打卡计算：**
   - 实现 `getConsecutiveDays(taskId:)` 方法：
     - **重要：实时计算，不存储 consecutiveDays 字段**
     - 查询打卡记录（按日期降序排序）
     - 从今天开始往前计算连续打卡天数：
       - 如果今天已打卡，计数 +1
       - 检查昨天是否已打卡，如果是则计数 +1，继续往前
       - 如果中间有断档（某天未打卡），停止计算
     - 返回连续打卡天数
   - 处理边界情况：
     - 如果今天未打卡，返回 0
     - 如果从未打卡，返回 0

7. **实现总坚持天数计算：**
   - 实现 `getTotalDays(taskId:)` 方法：
     - 统计总打卡天数（包括正常打卡和补卡）
     - 查询打卡记录总数（使用 COUNT 查询）
     - 返回总打卡天数

8. **创建打卡界面：**
   - 创建打卡按钮或界面组件（可以在 DailyLearningDetailView 或其他视图中）
   - 显示连续打卡天数（调用 getConsecutiveDays 方法）
   - 提供打卡按钮：
     - 如果今天已打卡，显示"已打卡"状态
     - 如果今天未打卡，显示"打卡"按钮
   - 提供补卡功能入口：
     - 显示"补卡"按钮或菜单
     - 点击后显示补卡界面（选择日期）

**重要设计注意事项：**
- **术语统一：** 统一使用"词书"（Deck），不使用"单词本"
- **数据库版本：** 严格按照审计报告，使用数据库版本 8（与 Task 10.9, 10.18, 10.20 共享）
- **连续打卡计算：** **不存储 consecutiveDays 字段，实时计算**（参考审计报告）
- **补卡限制：** 只能补最近 N 天（如 7 天）的打卡
- **数据一致性：** 打卡时同时更新 CheckInRecord 和 DailyLearningRecord.isCheckedIn

## Expected Output
- **主要文件：**
  - `WordApp/Models/CheckInRecord.swift` - 打卡记录数据模型
  - `WordApp/Services/CheckInService.swift` - 打卡服务
  - 更新了 `WordApp/Services/DatabaseService.swift` - 添加 check_in_records 表和迁移逻辑
- **数据库 Schema 更新：**
  - `check_in_records` 表（包含所有必要字段、外键约束和复合索引）
  - 数据库版本升级：从版本 7 升级到版本 8（如果还未升级）
- **功能特性：**
  - 打卡功能（创建打卡记录，更新每日学习记录）
  - 补卡功能（创建补卡记录，限制时间范围）
  - 连续打卡天数计算功能（实时计算）
  - 总坚持天数计算功能
  - 打卡界面（显示连续打卡天数，提供打卡和补卡功能）
- **成功标准：**
  - 代码可以编译运行
  - 可以创建打卡记录和补卡记录
  - 连续打卡天数正确计算（实时计算，不存储）
  - 总坚持天数正确统计
  - 补卡功能限制时间范围
  - 打卡界面功能完整，用户体验良好

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_10_实现打卡系统.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

