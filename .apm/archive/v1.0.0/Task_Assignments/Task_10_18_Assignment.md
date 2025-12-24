---
task_ref: "Task 10.18 - 实现用户信息管理"
agent_assignment: "Agent_SwiftDeveloper_UI"
memory_log_path: ".apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_18_实现用户信息管理.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现用户信息管理

## Task Reference
Implementation Plan: **Task 10.18 - 实现用户信息管理** assigned to **Agent_SwiftDeveloper_UI**

## Context from Dependencies
This task depends on Task 3.3 Output (数据库服务层) implemented by Agent_SwiftDeveloper_Data:

**Integration Steps (complete in one response):**
1. Read `WordApp/Services/DatabaseService.swift` to understand the database service structure and how to create tables
2. Review the database migration logic to understand how to add new tables and update database version
3. Examine the existing table creation patterns (words, tags, word_tags tables) to follow the same structure
4. Study the database version management system (schema_version table) to understand how to update version

**Producer Output Summary:**
- **DatabaseService (Task 3.3):** Provides database management functionality:
  - Database connection management (singleton pattern)
  - Table creation and initialization (executeEmbeddedSchema method)
  - Database migration logic (migrate, getCurrentVersion, updateVersion methods)
  - Transaction support for data consistency
  - Current database version: 5 (from previous phases)
  - Database file location: Application sandbox Documents directory (`wordapp.db`)
- **Database Schema Pattern:**
  - Tables created using SQLite.swift Table API
  - Fields defined using Expression types
  - Indexes created for performance optimization
  - Foreign key constraints for data integrity
  - Version management through schema_version table

**Integration Requirements:**
- Create `user_profiles` table in DatabaseService
- Update database version to version 8 (as specified in audit report)
- Follow existing table creation patterns (similar to words, decks tables)
- Use transaction support for data consistency
- Implement database migration logic for version 5 to 8 upgrade
- Support single-user mode initially, but design for multi-user extension (via UserProfile.id)

**User Clarification Protocol:**
If the database schema design is ambiguous after completing integration steps, ask User about:
- Whether to use INTEGER or TEXT for user ID (recommend INTEGER for primary key)
- Avatar storage approach (file path vs URL vs base64)
- Email field requirements (optional vs required)

## Objective
实现用户信息管理功能，支持用户头像、用户名等基础信息管理，为后续登录和多用户功能预留扩展空间。

## Detailed Instructions
完成以下所有子任务：

1. **创建用户信息数据模型：**
   - 创建 `WordApp/Models/UserProfile.swift` 文件
   - 定义 `UserProfile` 结构体（Codable, Identifiable, Equatable）
   - 包含以下字段：
     - `id: Int?` - 用户 ID（数据库主键，**注意：id就是用户标识，不需要额外的userId字段**）
     - `username: String` - 用户名
     - `avatar: String?` - 头像路径或URL（可选）
     - `email: String?` - 邮箱（可选）
     - `createdAt: String` - 创建时间（ISO 8601 格式）
     - `updatedAt: String` - 更新时间（ISO 8601 格式）
   - 实现 `Codable` 协议，支持 JSON 序列化/反序列化
   - 实现数据库操作方法：
     - `toDatabaseRow() -> [String: Any]` - 转换为数据库行
     - `init(fromDatabaseRow:)` - 从数据库行创建

2. **扩展数据库 Schema：**
   - 在 `WordApp/Services/DatabaseService.swift` 中添加 `user_profiles` 表的创建逻辑
   - 表结构：
     - `id` INTEGER PRIMARY KEY AUTOINCREMENT
     - `username` TEXT NOT NULL
     - `avatar` TEXT（可选）
     - `email` TEXT（可选）
     - `created_at` TEXT NOT NULL
     - `updated_at` TEXT NOT NULL
   - 创建索引（username，用于快速查询）
   - **重要：更新数据库版本到版本 8**（当前版本是 5，参考审计报告）
   - 在迁移逻辑中添加版本 5 到 8 的迁移（跳过版本 6 和 7，因为它们会在其他任务中处理）

3. **实现用户信息服务：**
   - 创建 `WordApp/Services/UserProfileService.swift` 文件
   - 实现 `UserProfileServiceProtocol` 协议：
     - `getCurrentUserProfile()` - 获取当前用户信息（单用户模式，返回默认用户）
     - `getUserProfile(id:)` - 获取指定用户信息（为多用户扩展预留）
     - `createUserProfile(username:avatar:email:)` - 创建用户信息
     - `updateUserProfile(_:)` - 更新用户信息
     - `deleteUserProfile(id:)` - 删除用户信息（可选，为多用户扩展预留）
   - 使用单例模式或依赖注入
   - 使用 `@MainActor` 确保主线程操作
   - 使用 DatabaseService 执行数据库操作
   - 使用事务确保数据一致性

4. **实现头像管理：**
   - 实现头像选择功能（使用 NSPanel 或 NSImagePicker）
   - 实现头像存储功能（保存到应用沙盒的 Documents 目录或缓存目录）
   - 实现头像加载功能（从文件路径或URL加载图片）
   - 支持图片格式：JPEG、PNG
   - 可选：实现图片压缩和裁剪功能

5. **创建用户信息编辑界面：**
   - 创建 `WordApp/Views/UserProfileEditView.swift` 文件
   - 实现用户信息编辑界面布局：
     - **头像区域：**
       - 显示当前头像（圆形头像）
       - 提供"选择头像"按钮
       - 支持点击头像选择新图片
     - **用户名输入：**
       - 使用 TextField 输入用户名
       - 支持验证（非空、长度限制等）
     - **邮箱输入（可选）：**
       - 使用 TextField 输入邮箱
       - 支持邮箱格式验证（可选）
     - **保存按钮：**
       - 提供"保存"按钮
       - 保存成功后显示成功提示
   - 使用 CardView 组织界面元素
   - 使用 Theme 系统确保样式一致性
   - 支持深色模式

6. **实现默认用户创建：**
   - 在 UserProfileService 中实现 `ensureDefaultUserExists()` 方法
   - 应用首次启动时，检查是否存在用户信息
   - 如果不存在，自动创建默认用户：
     - username: "用户" 或 "User"
     - avatar: nil
     - email: nil
     - id: 1（默认用户ID）
   - 在 App 启动时调用此方法（在 WordAppApp.swift 中）

7. **预留多用户扩展：**
   - 在数据模型和服务方法中考虑多用户扩展
   - 其他表（LearningTask, DailyLearningRecord等）通过关联到UserProfile.id实现多用户支持
   - 当前版本使用默认UserProfile（id=1），为后续扩展做好准备
   - 在代码注释中说明多用户扩展的设计思路

**重要设计注意事项：**
- **术语统一：** 统一使用"词书"（Deck），不使用"单词本"
- **数据库版本：** 严格按照审计报告，使用数据库版本 8
- **数据模型：** UserProfile.id就是用户标识，不需要额外的userId字段
- **单用户模式：** 当前版本实现单用户模式，但设计时考虑多用户扩展
- **头像存储：** 支持本地图片选择，存储路径或URL

## Expected Output
- **主要文件：**
  - `WordApp/Models/UserProfile.swift` - 用户信息数据模型
  - `WordApp/Services/UserProfileService.swift` - 用户信息服务
  - `WordApp/Views/UserProfileEditView.swift` - 用户信息编辑界面
  - 更新了 `WordApp/Services/DatabaseService.swift` - 添加 user_profiles 表和迁移逻辑
  - 更新了 `WordApp/WordAppApp.swift` - 添加默认用户创建逻辑
- **数据库 Schema 更新：**
  - `user_profiles` 表（包含所有必要字段和索引）
  - 数据库版本升级：从版本 5 升级到版本 8
- **功能特性：**
  - 创建用户信息功能
  - 更新用户信息功能（头像、用户名、邮箱）
  - 头像管理功能（选择、存储、加载）
  - 用户信息编辑界面
  - 默认用户自动创建功能
- **成功标准：**
  - 代码可以编译运行
  - 可以创建和更新用户信息
  - 可以选择和保存头像
  - 应用启动时自动创建默认用户
  - 用户信息正确存储到数据库

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_18_实现用户信息管理.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

