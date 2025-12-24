---
task_ref: "Task 10.20 - 实现提醒设置功能"
agent_assignment: "Agent_SwiftDeveloper_UI"
memory_log_path: ".apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_20_实现提醒设置功能.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现提醒设置功能

## Task Reference
Implementation Plan: **Task 10.20 - 实现提醒设置功能** assigned to **Agent_SwiftDeveloper_UI**

## Context from Dependencies
基于你之前完成的工作，这个任务需要集成以下输出：

**Task 10.18 输出（用户信息管理）：**
- `WordApp/Models/UserProfile.swift` - UserProfile 数据模型（包含 id, username, avatar, email 等字段）
- `WordApp/Services/UserProfileService.swift` - 用户信息服务（包含 getCurrentUserProfile 等方法）
- 数据库 Schema：`user_profiles` 表（数据库版本 8）
- **重要：** UserProfile.id 就是用户标识，不需要额外的 userId 字段

**集成要点：**
- 提醒设置需要关联到 UserProfile.id（当前使用默认 UserProfile.id = 1）
- 可以使用 UserProfileService 获取当前用户信息
- 为多用户扩展预留：在数据模型和服务方法中预留 userId 参数，关联到 UserProfile.id

## Objective
实现学习提醒设置功能，支持设置提醒时间、提醒日期，使用本地通知实现提醒。

## Detailed Instructions
完成以下所有子任务：

1. **创建提醒设置数据模型：**
   - 创建 `WordApp/Models/ReminderSettings.swift` 文件
   - 定义 `ReminderSettings` 结构体（Codable, Identifiable, Equatable）
   - 包含以下字段：
     - `id: Int?` - 设置 ID（数据库主键）
     - `enabled: Bool` - 是否启用提醒（默认 false）
     - `reminderTime: String` - 提醒时间（HH:mm 格式，如 "09:00"）
     - `reminderDays: [Int]` - 提醒日期（周一到周日，1-7，多选）
     - `userId: Int?` - 用户 ID（可选，关联到 UserProfile.id，为多用户扩展预留）
     - `createdAt: String` - 创建时间（ISO 8601 格式）
     - `updatedAt: String` - 更新时间（ISO 8601 格式）
   - 实现 `Codable` 协议，支持 JSON 序列化/反序列化
   - 实现数据库操作方法：
     - `toDatabaseRow() -> [String: Any]` - 转换为数据库行
     - `init(fromDatabaseRow:)` - 从数据库行创建

2. **扩展数据库 Schema：**
   - 在 `WordApp/Services/DatabaseService.swift` 中添加 `reminder_settings` 表的创建逻辑
   - 表结构：
     - `id` INTEGER PRIMARY KEY AUTOINCREMENT
     - `enabled` INTEGER NOT NULL DEFAULT 0（0=false, 1=true）
     - `reminder_time` TEXT NOT NULL（HH:mm 格式）
     - `reminder_days` TEXT NOT NULL（JSON 格式存储日期数组，如 [1,2,3]）
     - `user_id` INTEGER（可选，关联到 user_profiles.id，为多用户扩展预留）
     - `created_at` TEXT NOT NULL
     - `updated_at` TEXT NOT NULL
   - 创建外键约束（关联到 user_profiles.id，可选）
   - 创建索引优化查询：`(user_id)`（如果 user_id 不为 NULL）
   - **重要：更新数据库版本到版本 8**（与 Task 10.9, 10.10, 10.18 共享版本 8）
   - 在迁移逻辑中添加版本 7 到 8 的迁移（如果还未添加）

3. **实现提醒服务：**
   - 创建 `WordApp/Services/ReminderService.swift` 文件
   - 实现 `ReminderServiceProtocol` 协议：
     - `getReminderSettings(userId:)` - 获取提醒设置（userId 可选，当前使用默认 UserProfile.id）
     - `updateReminderSettings(_:)` - 更新提醒设置
     - `scheduleReminder()` - 安排本地通知
     - `cancelReminder()` - 取消已安排的提醒
   - 使用单例模式或依赖注入
   - 使用 `@MainActor` 确保主线程操作
   - 使用 DatabaseService 执行数据库操作
   - 使用 UserNotifications 框架实现本地通知

4. **实现本地通知：**
   - 使用 UserNotifications 框架（import UserNotifications）
   - 实现 `scheduleReminder()` 方法：
     - 检查提醒设置是否启用（enabled = true）
     - 请求通知权限（如果未授权）
     - 创建通知内容（UNMutableNotificationContent）：
       - title: "该学习了"
       - body: "今天还没有学习，快来背单词吧！"
       - sound: .default
     - 创建通知触发器（UNCalendarNotificationTrigger）：
       - 根据 reminderTime 和 reminderDays 设置触发时间
       - 支持重复通知（每周重复）
     - 创建通知请求（UNNotificationRequest）并添加到通知中心
   - 处理通知权限请求：
     - 在首次使用提醒功能时，请求通知权限
     - 如果用户拒绝权限，显示提示信息

5. **实现通知取消：**
   - 实现 `cancelReminder()` 方法：
     - 取消所有已安排的提醒通知
     - 使用 UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
     - 或使用标识符取消特定通知

6. **创建提醒设置界面：**
   - 创建 `WordApp/Views/ReminderSettingsView.swift` 文件
   - 实现提醒设置界面布局：
     - **提醒开关：**
       - 使用 Toggle 开关启用/禁用提醒
       - 显示开关状态
     - **时间选择器：**
       - 使用 DatePicker 选择提醒时间（只显示时间，不显示日期）
       - 格式：HH:mm（24 小时制）
       - 绑定到 reminderTime 字段
     - **日期选择器：**
       - 使用多选列表选择提醒日期（周一到周日）
       - 显示日期选项（周一、周二、...、周日）
       - 支持多选（使用 Toggle）
       - 绑定到 reminderDays 字段
     - **保存按钮：**
       - 提供"保存设置"按钮
       - 保存成功后显示成功提示
   - 使用 CardView 组织界面元素
   - 使用 Theme 系统确保样式一致性
   - 支持深色模式

7. **实现通知权限请求：**
   - 在 ReminderSettingsView 的 `onAppear` 中检查通知权限
   - 如果未授权，显示权限请求对话框
   - 使用 UNUserNotificationCenter.current().requestAuthorization() 请求权限
   - 处理权限请求结果（授权/拒绝）

8. **实现通知更新：**
   - 当提醒设置更改时（保存设置后），更新已安排的提醒
   - 调用 `cancelReminder()` 取消旧提醒
   - 调用 `scheduleReminder()` 安排新提醒
   - 确保通知正确更新

9. **预留多用户扩展：**
   - 在数据模型和服务方法中预留 userId 参数
   - 关联到 UserProfile.id，当前使用默认 UserProfile.id（id=1）
   - 在代码注释中说明多用户扩展的设计思路

**重要设计注意事项：**
- **术语统一：** 统一使用"词书"（Deck），不使用"单词本"
- **数据库版本：** 严格按照审计报告，使用数据库版本 8（与 Task 10.9, 10.10, 10.18 共享）
- **通知权限：** 必须在首次使用时请求通知权限
- **多用户扩展：** 预留 userId 参数，关联到 UserProfile.id，当前使用默认用户

## Expected Output
- **主要文件：**
  - `WordApp/Models/ReminderSettings.swift` - 提醒设置数据模型
  - `WordApp/Services/ReminderService.swift` - 提醒服务
  - `WordApp/Views/ReminderSettingsView.swift` - 提醒设置界面
  - 更新了 `WordApp/Services/DatabaseService.swift` - 添加 reminder_settings 表和迁移逻辑
- **数据库 Schema 更新：**
  - `reminder_settings` 表（包含所有必要字段、外键约束和索引）
  - 数据库版本升级：从版本 7 升级到版本 8（如果还未升级）
- **功能特性：**
  - 提醒设置管理功能（创建、更新、查询）
  - 本地通知功能（安排、取消通知）
  - 提醒设置界面（开关、时间选择、日期选择）
  - 通知权限请求功能
  - 通知更新功能（设置更改时更新通知）
- **成功标准：**
  - 代码可以编译运行
  - 可以创建和更新提醒设置
  - 可以安排和取消本地通知
  - 通知在指定时间正确触发
  - 提醒设置界面功能完整，用户体验良好

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_20_实现提醒设置功能.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

