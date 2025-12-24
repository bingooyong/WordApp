---
task_ref: "Task 5.2 - 实现自评机制"
agent_assignment: "Agent_SwiftDeveloper_UI"
memory_log_path: ".apm/Memory/Phase_05_核心学习功能/Task_5_2_实现自评机制.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现自评机制

## Task Reference
Implementation Plan: **Task 5.2 - 实现自评机制** assigned to **Agent_SwiftDeveloper_UI**

## Context from Dependencies
基于 Task 5.1 的单词卡片视图输出，使用以下关键资源：

**Task 5.1 输出参考：**
- WordCardView：`WordApp/Views/WordCardView.swift`（约 500 行）
- 卡片翻转动画、导航功能
- 卡片信息展示和样式定制功能
- 集成到主界面导航菜单中

**Task 3.3 输出参考：**
- DatabaseService：`WordApp/Services/DatabaseService.swift` - 数据库服务层，提供 CRUD 操作
- 数据库连接和事务处理
- SQL 执行接口

**Task 3.4 输出参考：**
- WordRepository：`WordApp/Services/WordRepository.swift` - 数据访问抽象层
- 提供单词查询、标签查询接口
- 支持熟练掌握标记查询

**Task 3.2 输出参考：**
- Word 模型：`WordApp/Models/Word.swift` - 单词数据模型

**集成要点：**
- 自评按钮应该集成到 WordCardView 中
- 自评数据需要存储到数据库（需要创建新的表或扩展现有表）
- 自评统计需要实时更新，使用数据库查询
- 自评历史记录需要持久化存储

**数据库 Schema 说明：**
- 当前数据库 Schema（`.apm/Data/schema.sql`）包含 words、tags、word_tags 表
- 需要创建新的表存储自评数据（user_feedback 或 learning_records 表）
- 表结构建议：
  - id (INTEGER PRIMARY KEY)
  - word_id (INTEGER, FOREIGN KEY to words.id)
  - feedback_type (TEXT) - "known", "fuzzy", "unknown"
  - timestamp (TEXT) - ISO 8601 格式
  - created_at (TEXT) - 创建时间

## Objective
实现用户自评机制，支持认识、模糊、不认识三种反馈，记录用户反馈并提供统计功能。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **创建自评按钮组件：** 
   - 创建自评按钮组件（认识、模糊、不认识）：
     - **认识（👍）：** 绿色按钮，表示用户认识这个单词
     - **模糊（😐）：** 黄色按钮，表示用户对这个单词有些模糊
     - **不认识（❌）：** 红色按钮，表示用户不认识这个单词
   - 使用 Button 和图标：
     - 使用 SF Symbols 图标或 emoji
     - 按钮样式使用 Theme 的按钮样式
     - 按钮应该有清晰的视觉区分（颜色、图标）
   - 支持点击反馈：
     - 点击时提供视觉反馈（按钮高亮、颜色变化）
     - 使用 `.buttonStyle` 修饰符自定义按钮样式
     - 按钮应该足够大，易于点击（建议最小 60pt × 60pt）
   - 按钮样式清晰易用：
     - 使用 CardView 或类似容器组织按钮
     - 按钮排列：水平排列或垂直排列
     - 按钮之间应该有合适的间距
     - 按钮应该有文字标签（"认识"、"模糊"、"不认识"）

2. **实现自评数据记录：** 
   - 实现用户反馈存储功能：
     - 创建数据库表存储自评数据（如果不存在）：
       - 表名：`user_feedback` 或 `learning_records`
       - 字段：id, word_id, feedback_type, timestamp, created_at
       - 使用 DatabaseService 执行 CREATE TABLE 语句
     - 将自评结果存储到数据库：
       - 单词ID（word_id）：当前单词的 ID
       - 反馈类型（feedback_type）："known"（认识）、"fuzzy"（模糊）、"unknown"（不认识）
       - 时间戳（timestamp）：ISO 8601 格式的当前时间
       - 创建时间（created_at）：记录创建时间
   - 使用 Task 3.3 的数据库服务：
     - 使用 DatabaseService 执行 INSERT 语句
     - 使用事务处理确保数据一致性
     - 处理插入错误（如外键约束失败）
   - 创建数据模型：
     - 创建 `UserFeedback` 结构体（Codable）：
       - id: Int?
       - wordId: Int
       - feedbackType: FeedbackType（枚举：known, fuzzy, unknown）
       - timestamp: Date
       - createdAt: Date
     - 创建 `FeedbackType` 枚举（String, Codable）：
       - known, fuzzy, unknown
   - 扩展 DatabaseService 或创建新的服务：
     - 添加 `saveUserFeedback()` 方法
     - 添加 `getUserFeedback()` 方法（用于查询历史记录）
     - 添加 `getUserFeedbackStats()` 方法（用于统计）

3. **实现自评结果反馈：** 
   - 实现视觉反馈：
     - **按钮高亮：** 点击时按钮高亮显示（使用 `.scaleEffect` 或 `.opacity`）
     - **颜色变化：** 点击后按钮颜色变化（如绿色表示成功）
     - **状态指示：** 显示当前自评状态（如 "已标记为认识"）
   - 实现动画效果：
     - **点击动画：** 按钮点击时的缩放动画（`.scaleEffect(0.9)` 然后恢复）
     - **成功提示：** 显示成功提示（如 Toast 消息或 Alert）
     - **过渡动画：** 使用 `.transition` 和 `.animation` 实现流畅的过渡
   - 提供即时的用户反馈：
     - 自评成功后立即显示反馈（不等待数据库操作完成）
     - 使用异步操作处理数据库存储，不阻塞 UI
     - 如果数据库操作失败，显示错误提示

4. **实现自评统计：** 
   - 实现自评统计功能：
     - **当日自评次数：** 统计当天自评的总次数
     - **正确率：** 统计"认识"反馈占总反馈的比例
     - **各类型统计：** 统计认识、模糊、不认识的次数
   - 使用数据库查询统计：
     - 使用 SQL 查询统计当日自评次数（WHERE DATE(timestamp) = DATE('now')）
     - 使用 SQL 查询统计正确率（COUNT(feedback_type = 'known') / COUNT(*)）
     - 使用 SQL 查询统计各类型次数（GROUP BY feedback_type）
   - 实时更新统计显示：
     - 自评后立即更新统计（使用 @Published 或 @State）
     - 使用 Task 和 async/await 异步查询统计
     - 在主线程更新 UI
   - 使用 Task 3.4 的 Repository：
     - 扩展 WordRepository 添加统计查询方法
     - 或创建新的 `UserFeedbackRepository` 专门处理自评数据
   - 在界面中展示统计：
     - 在 WordCardView 中显示统计信息（如卡片底部）
     - 使用 CardView 或类似容器组织统计信息
     - 统计信息应该清晰易读（使用图表或数字）

5. **添加自评历史记录：** 
   - 实现自评历史记录功能：
     - 查看历史自评记录（按日期、按单词）
     - 支持筛选和排序（按日期降序、按单词名称）
   - 在界面中展示历史记录列表：
     - 创建 `UserFeedbackHistoryView` 视图
     - 使用 List 显示历史记录列表
     - 每条记录显示：单词名称、反馈类型、时间戳
     - 使用 CardView 或类似容器组织记录
   - 支持筛选功能：
     - 按日期筛选（今天、本周、本月、全部）
     - 按反馈类型筛选（认识、模糊、不认识）
     - 按单词名称搜索
   - 集成到主界面：
     - 在 MainView 的导航菜单中添加"自评历史"选项
     - 或作为 WordCardView 的子视图（使用 Sheet 或 NavigationLink）

6. **集成到 WordCardView：** 
   - 将自评按钮集成到 WordCardView：
     - 在卡片底部添加自评按钮区域
     - 按钮应该在卡片背面显示（翻转后可见）
     - 或始终显示在卡片下方（不随翻转变化）
   - 自评后更新卡片状态：
     - 自评后可以自动切换到下一张卡片（可选）
     - 或保持在当前卡片，允许用户继续查看
   - 显示自评状态：
     - 如果当前单词已有自评记录，显示自评状态（如 "已标记为认识"）
     - 使用图标或颜色指示当前状态

**技术实现：**
- 使用 SwiftUI 的 Button 和自定义按钮样式
- 使用 @State 管理自评状态和统计
- 使用 Task 和 async/await 处理异步数据库操作
- 使用 @Published 或 @State 实时更新统计
- 使用 DatabaseService 执行 SQL 操作
- 创建新的数据库表存储自评数据
- 使用 Theme 系统确保样式一致性

**设计决策：**
- 自评按钮：三个按钮（认识、模糊、不认识），使用颜色区分（绿、黄、红）
- 数据存储：创建独立的 user_feedback 表，存储所有自评记录
- 统计更新：实时更新，使用异步查询不阻塞 UI
- 历史记录：支持按日期和类型筛选，使用 List 展示
- 集成方式：自评按钮集成到 WordCardView，历史记录作为独立视图

**特殊处理：**
- 数据库表创建：需要在应用首次启动时创建表（使用 DatabaseService 的迁移机制）
- 外键约束：user_feedback 表的 word_id 应该有外键约束到 words 表
- 时间戳：使用 ISO 8601 格式存储时间戳，便于查询和排序
- 统计查询：使用 SQL 聚合函数（COUNT, SUM, AVG）优化性能
- 错误处理：数据库操作失败时显示友好的错误提示

## Expected Output
- **主要交付物：** 
  - `WordApp/Views/WordCardView.swift` - 更新，添加自评按钮和统计显示
  - `WordApp/Models/UserFeedback.swift` - 自评数据模型（可选，如果创建独立文件）
  - `WordApp/Services/UserFeedbackService.swift` - 自评服务（可选，如果创建独立服务）
  - `WordApp/Views/UserFeedbackHistoryView.swift` - 自评历史记录视图（可选）
  - 数据库 Schema 更新（如果需要创建新表）
- **成功标准：** 
  - 自评按钮可以正常点击，提供清晰的视觉反馈
  - 自评数据可以正确存储到数据库
  - 自评统计可以实时更新（当日自评次数、正确率）
  - 自评历史记录可以查看和筛选
  - 自评功能集成到 WordCardView，用户体验流畅
  - 所有功能支持深色模式（通过 Theme 系统）
- **文件位置：** 
  - 主要更新：`WordApp/Views/WordCardView.swift`
  - 可选文件：`WordApp/Models/UserFeedback.swift`, `WordApp/Services/UserFeedbackService.swift`, `WordApp/Views/UserFeedbackHistoryView.swift`

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_05_核心学习功能/Task_5_2_实现自评机制.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

