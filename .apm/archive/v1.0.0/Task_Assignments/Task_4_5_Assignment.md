---
task_ref: "Task 4.5 - 实现数据管理功能"
agent_assignment: "Agent_IntegrationEngineer"
memory_log_path: ".apm/Memory/Phase_04_数据导入功能/Task_4_5_实现数据管理功能.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现数据管理功能

## Task Reference
Implementation Plan: **Task 4.5 - 实现数据管理功能** assigned to **Agent_IntegrationEngineer**

## Context from Dependencies
基于 Task 4.4 的测试数据导入功能输出和 Task 3.3 的数据库服务层，使用以下关键资源：

**Task 4.4 输出参考：**
- 测试报告：`WordApp/Tests/ImportTestReport.md`
- 测试结果确认功能正确性
- 数据导入功能已验证可用

**Task 3.3 输出参考：**
- DatabaseService：`WordApp/Services/DatabaseService.swift` - 数据库服务层
- 提供数据库连接、CRUD 操作、事务处理
- 支持删除操作（deleteWord 方法）

**Task 3.4 输出参考：**
- WordRepository：`WordApp/Services/WordRepository.swift` - 数据访问抽象层
- 提供单词查询、删除接口

**Task 3.6 输出参考：**
- MainView：`WordApp/Views/MainView.swift` - 主界面，使用 NavigationSplitView
- Theme：`WordApp/Services/Theme.swift` - 主题样式系统
- CardView：`WordApp/Views/Components/CardView.swift` - 可复用的卡片组件

**数据库 Schema 说明：**
- 当前数据库包含以下表：
  - words - 单词表
  - tags - 标签表
  - word_tags - 单词-标签关联表
  - user_feedback - 用户反馈表（Task 5.2 创建）
  - learning_progress - 学习进度表（Task 5.3 创建）
- 删除操作需要考虑外键约束和级联删除

**集成要点：**
- 数据管理界面应该在设置界面中提供入口
- 删除操作必须提供确认提示，防止误操作
- 重置功能必须清空所有表，重新初始化数据库
- 清空功能必须支持选择性清空

## Objective
实现数据管理功能，支持删除所有单词、重置数据库和清空数据，提供数据重置和清理功能。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **创建数据管理界面：** 
   - 创建 `WordApp/Views/DataManagementView.swift` 文件
   - 创建 DataManagementView 结构体，遵循 View 协议
   - 实现数据管理界面布局：
     - **数据统计区域：** 显示数据统计信息（单词数量、标签数量、学习记录数量等）
     - **删除所有单词按钮：** 显示删除所有单词的按钮，使用危险样式（红色）
     - **重置数据库按钮：** 显示重置数据库的按钮，使用危险样式
     - **清空数据选项：** 提供选择性清空选项（只清空单词、只清空学习记录等）
   - 使用 CardView 组织各个功能区域，提升可读性
   - 使用 Theme 系统确保样式一致性

2. **实现删除所有单词功能：** 
   - 实现删除所有单词功能：
     - 使用 DatabaseService 或 WordRepository 删除所有 words 记录
     - 同时删除关联的 word_tags 记录（级联删除）
     - 使用事务确保数据一致性
   - 提供确认提示：
     - 使用 Alert 显示确认对话框
     - 显示警告信息（"此操作将删除所有单词数据，无法恢复"）
     - 提供"确认"和"取消"选项
     - 确认后执行删除操作
   - 实现删除逻辑：
     - 使用 `DELETE FROM words` 删除所有单词
     - 使用 `DELETE FROM word_tags` 删除所有关联记录（或依赖级联删除）
     - 使用事务确保原子性
     - 删除成功后显示成功提示

3. **实现重置数据库功能：** 
   - 实现重置数据库功能：
     - 清空所有表（words, tags, word_tags, user_feedback, learning_progress 等）
     - 重新初始化数据库 Schema
     - 使用事务确保数据一致性
   - 提供确认提示：
     - 使用 Alert 显示确认对话框
     - 显示警告信息（"此操作将清空所有数据并重置数据库，无法恢复"）
     - 提供"确认"和"取消"选项
     - 确认后执行重置操作
   - 实现重置逻辑：
     - 删除所有表（`DROP TABLE IF EXISTS`）
     - 重新执行 Schema SQL（调用 DatabaseService 的初始化方法）
     - 使用事务确保原子性
     - 重置成功后显示成功提示

4. **实现清空数据功能：** 
   - 实现选择性清空数据功能：
     - **只清空单词：** 删除所有 words 和 word_tags 记录
     - **只清空学习记录：** 删除 user_feedback 和 learning_progress 记录
     - **只清空标签：** 删除 tags 和 word_tags 记录（保留单词）
     - **清空所有数据：** 等同于重置数据库
   - 创建清空选项界面：
     - 使用 List 显示清空选项
     - 每个选项使用 Toggle 或 Checkbox
     - 显示每个选项的说明（如"只清空单词，保留学习记录"）
   - 实现清空逻辑：
     - 根据选中的选项执行相应的删除操作
     - 使用事务确保数据一致性
     - 清空成功后显示成功提示

5. **实现数据统计功能：** 
   - 实现数据统计功能：
     - **单词数量：** 查询 words 表的记录数
     - **标签数量：** 查询 tags 表的记录数
     - **学习记录数量：** 查询 user_feedback 表的记录数
     - **学习进度数量：** 查询 learning_progress 表的记录数
   - 在界面中展示统计：
     - 使用 CardView 组织统计信息
     - 显示统计图标和数值
     - 使用 Theme 的文本样式确保一致性
   - 实时更新统计：
     - 使用 Task 和 async/await 异步查询统计
     - 在界面显示时自动加载统计
     - 在删除/重置操作后更新统计

6. **集成到设置界面：** 
   - 在设置界面中添加数据管理入口：
     - 在 MainView 的导航菜单中添加"数据管理"选项
     - 或创建独立的设置界面（SettingsView）
     - 在设置界面中添加"数据管理"部分
   - 传递必要的依赖：
     - 传递 WordRepository 实例（使用 @EnvironmentObject）
     - 传递 DatabaseService 实例（使用 @EnvironmentObject 或单例）
   - 显示数据统计信息：
     - 在数据管理界面顶部显示数据统计
     - 实时更新统计信息

**技术实现：**
- 使用 SwiftUI 创建数据管理界面
- 使用 DatabaseService 执行数据库操作
- 使用事务确保数据一致性
- 使用 Alert 显示确认提示
- 使用 Task 和 async/await 处理异步操作
- 使用 Theme 系统确保样式一致性

**设计决策：**
- 删除功能：提供确认提示，防止误操作
- 重置功能：清空所有表，重新初始化数据库
- 清空功能：支持选择性清空，满足不同需求
- 数据统计：实时显示数据统计，帮助用户了解数据状态
- 界面布局：使用 CardView 组织功能区域，清晰易用

**特殊处理：**
- 确认提示：所有危险操作都提供确认提示，防止误操作
- 事务处理：使用事务确保数据操作的原子性
- 级联删除：依赖数据库的级联删除功能，或手动删除关联记录
- 错误处理：操作失败时显示错误提示，允许重试
- 统计更新：操作成功后自动更新统计信息

## Expected Output
- **主要交付物：** 
  - `WordApp/Views/DataManagementView.swift` - 数据管理界面
  - 删除所有单词功能
  - 重置数据库功能
  - 清空数据功能
  - 数据统计功能
- **成功标准：** 
  - 删除所有单词功能正常，带确认提示
  - 重置数据库功能正常，带确认提示
  - 清空数据功能正常，支持选择性清空
  - 数据统计功能正常，实时显示统计信息
  - 所有功能支持深色模式（通过 Theme 系统）
  - 集成到设置界面，可以通过导航菜单访问
- **文件位置：** 
  - 主要文件：`WordApp/Views/DataManagementView.swift`
  - 可选文件：`WordApp/Views/SettingsView.swift`（如果创建独立设置界面）

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_04_数据导入功能/Task_4_5_实现数据管理功能.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

