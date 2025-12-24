# 多用户扩展设计文档

## 概述

本文档说明如何为 WordApp 添加多用户支持，包括登录、注册、认证和数据隔离功能。当前版本（Phase 10）已经为多用户扩展预留了数据结构，但未实现具体的登录和多用户功能。

## 当前状态

### 已完成的准备工作

1. **数据模型扩展**：
   - `LearningTask`、`DailyLearningRecord`、`CheckInRecord`、`WordLearningRecord`、`ReminderSettings` 都已添加可选的 `userId: Int?` 字段
   - `UserProfile` 模型已存在，`UserProfile.id` 作为用户标识符

2. **数据库 Schema 扩展**：
   - 数据库版本已升级到版本 9
   - 相关表已添加 `user_id INTEGER` 字段（可选，可为 NULL）
   - 已创建索引优化查询性能

3. **单用户模式兼容性**：
   - 所有服务方法在 `userId` 为 `nil` 时正常工作（单用户模式）
   - 现有数据兼容新 Schema（`user_id` 为 NULL 表示单用户数据）

## 实现步骤

### 1. 数据迁移

#### 1.1 单用户数据迁移

在启用多用户功能前，需要将现有的单用户数据迁移到多用户模式：

```swift
// 迁移脚本示例
func migrateSingleUserData() async throws {
    let defaultUserId = 1 // 默认用户 ID
    
    // 确保默认用户存在
    let profileService = UserProfileService()
    try await profileService.ensureDefaultUserExists()
    
    // 更新所有现有数据的 user_id
    let connection = try DatabaseService.shared.getConnection()
    
    // 更新 learning_tasks
    try connection.execute("UPDATE learning_tasks SET user_id = \(defaultUserId) WHERE user_id IS NULL")
    
    // 更新 daily_learning_records
    try connection.execute("UPDATE daily_learning_records SET user_id = \(defaultUserId) WHERE user_id IS NULL")
    
    // 更新 check_in_records
    try connection.execute("UPDATE check_in_records SET user_id = \(defaultUserId) WHERE user_id IS NULL")
    
    // 更新 word_learning_records
    try connection.execute("UPDATE word_learning_records SET user_id = \(defaultUserId) WHERE user_id IS NULL")
    
    // 更新 reminder_settings
    try connection.execute("UPDATE reminder_settings SET user_id = \(defaultUserId) WHERE user_id IS NULL")
}
```

### 2. 服务层扩展

#### 2.1 更新服务方法签名

所有服务方法需要添加可选的 `userId` 参数：

```swift
// 示例：LearningTaskService
public func createLearningTask(
    deckId: Int,
    dailyNewWordGoal: Int,
    dailyReviewGoal: Int,
    dailyReviewLimit: Int? = nil,
    userId: Int? = nil  // 新增参数
) async throws -> LearningTask {
    // 如果 userId 为 nil，使用当前登录用户 ID
    let currentUserId = userId ?? getCurrentUserId()
    
    // 创建学习任务时设置 userId
    let task = LearningTask(
        deckId: deckId,
        dailyNewWordGoal: dailyNewWordGoal,
        dailyReviewGoal: dailyReviewGoal,
        dailyReviewLimit: dailyReviewLimit,
        totalWords: totalWords,
        userId: currentUserId  // 设置 userId
    )
    // ...
}
```

#### 2.2 查询时按用户筛选

在查询方法中添加用户筛选逻辑：

```swift
// 示例：获取学习任务
public func getAllLearningTasks(userId: Int? = nil) async throws -> [LearningTask] {
    let connection = try databaseService.getConnection()
    let learningTasks = Table("learning_tasks")
    let taskUserId = Expression<Int?>("user_id")
    
    var query = learningTasks
    if let userId = userId {
        query = query.filter(taskUserId == userId)
    }
    
    // 执行查询...
}
```

### 3. UI 扩展

#### 3.1 登录界面

创建登录和注册界面：

```swift
// LoginView.swift
public struct LoginView: View {
    @StateObject private var authService = AuthenticationService()
    @State private var username: String = ""
    @State private var password: String = ""
    
    var body: some View {
        VStack {
            TextField("用户名", text: $username)
            SecureField("密码", text: $password)
            Button("登录") {
                Task {
                    try await authService.login(username: username, password: password)
                }
            }
            Button("注册") {
                // 导航到注册界面
            }
        }
    }
}
```

#### 3.2 用户选择和管理

在"我的"界面中添加用户切换功能：

```swift
// MyView.swift
private var userSelectionView: some View {
    Menu {
        ForEach(availableUsers) { user in
            Button(user.username) {
                switchUser(user.id)
            }
        }
        Button("添加用户") {
            showAddUser = true
        }
    } label: {
        Text("切换用户")
    }
}
```

### 4. 认证服务

#### 4.1 创建认证服务

```swift
// AuthenticationService.swift
@MainActor
public class AuthenticationService: ObservableObject {
    @Published var currentUser: UserProfile?
    @Published var isAuthenticated: Bool = false
    
    private let userProfileService = UserProfileService()
    
    public func login(username: String, password: String) async throws {
        // 验证用户名和密码
        // 设置当前用户
        // 更新 isAuthenticated 状态
    }
    
    public func register(username: String, password: String, email: String?) async throws {
        // 创建新用户
        // 自动登录
    }
    
    public func logout() {
        currentUser = nil
        isAuthenticated = false
    }
    
    public func getCurrentUserId() -> Int? {
        return currentUser?.id
    }
}
```

#### 4.2 密码管理

为 `UserProfile` 添加密码字段（需要数据库迁移）：

```swift
// UserProfile.swift
public struct UserProfile: Codable, Identifiable, Equatable {
    // ... 现有字段
    public var passwordHash: String?  // 密码哈希（不存储明文密码）
}
```

### 5. 数据隔离

#### 5.1 查询时自动筛选

在所有查询方法中自动按当前用户筛选：

```swift
// 示例：获取学习任务
public func getAllLearningTasks() async throws -> [LearningTask] {
    let currentUserId = authService.getCurrentUserId()
    return try await getAllLearningTasks(userId: currentUserId)
}
```

#### 5.2 创建时自动关联

在所有创建方法中自动关联当前用户：

```swift
// 示例：创建学习任务
public func createLearningTask(...) async throws -> LearningTask {
    let currentUserId = authService.getCurrentUserId()
    // 创建时自动设置 userId
}
```

## 数据库 Schema 变更

### 版本 9 到 10（多用户支持）

```sql
-- 为 user_profiles 表添加密码字段
ALTER TABLE user_profiles ADD COLUMN password_hash TEXT;

-- 创建用户索引
CREATE INDEX IF NOT EXISTS idx_user_profiles_username ON user_profiles(username);

-- 为所有相关表添加外键约束（可选）
-- ALTER TABLE learning_tasks ADD CONSTRAINT fk_learning_tasks_user_id 
--   FOREIGN KEY (user_id) REFERENCES user_profiles(id);
```

## 实现优先级

### Phase 1: 基础认证（高优先级）
1. 创建 `AuthenticationService`
2. 实现登录和注册功能
3. 添加密码管理（哈希存储）
4. 更新 `UserProfile` 模型

### Phase 2: 数据隔离（高优先级）
1. 更新所有服务方法，添加 `userId` 参数
2. 实现查询时自动筛选
3. 实现创建时自动关联
4. 测试数据隔离功能

### Phase 3: UI 集成（中优先级）
1. 创建登录界面
2. 创建注册界面
3. 在"我的"界面添加用户切换功能
4. 更新所有 UI 以支持多用户

### Phase 4: 数据迁移（中优先级）
1. 实现单用户数据迁移脚本
2. 测试迁移过程
3. 提供迁移工具或自动迁移

### Phase 5: 高级功能（低优先级）
1. 用户权限管理
2. 数据共享功能
3. 用户间数据同步
4. 云端备份和恢复

## 注意事项

1. **向后兼容性**：
   - 单用户模式必须继续工作（`userId` 为 `nil`）
   - 现有数据必须兼容新 Schema

2. **数据安全**：
   - 密码必须哈希存储（使用 bcrypt 或类似算法）
   - 敏感数据必须加密

3. **性能考虑**：
   - 所有查询必须使用 `user_id` 索引
   - 避免全表扫描

4. **用户体验**：
   - 登录流程必须简单流畅
   - 提供"记住我"功能
   - 支持快速切换用户

## 测试要点

1. **单用户模式测试**：
   - 验证所有功能在单用户模式下正常工作
   - 验证 `userId` 为 `nil` 时的行为

2. **多用户模式测试**：
   - 验证用户数据隔离
   - 验证用户切换功能
   - 验证登录和注册功能

3. **数据迁移测试**：
   - 验证单用户数据迁移正确
   - 验证迁移后数据完整性

4. **性能测试**：
   - 验证多用户查询性能
   - 验证索引使用情况

## 总结

当前版本（Phase 10）已经为多用户扩展做好了数据结构准备。实现多用户功能主要需要：

1. 添加认证服务（登录、注册、密码管理）
2. 更新服务层方法（添加 `userId` 参数和筛选逻辑）
3. 创建登录和注册界面
4. 实现数据迁移脚本
5. 测试和优化

所有准备工作已完成，可以按照本文档的步骤逐步实现多用户功能。

