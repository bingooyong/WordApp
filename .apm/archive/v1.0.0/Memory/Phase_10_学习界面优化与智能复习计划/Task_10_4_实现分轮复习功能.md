# Task 10.4 - 实现分轮复习功能

## Summary
实现了分轮复习功能，包括 ReviewRound 数据模型、ReviewRoundService 服务，以及 ReviewRoundView 视图。系统能够将复习任务分成多轮（每轮默认50个词），按记忆度和 next_review_time 排序，支持"马上复习第一轮"功能。

## Status
✅ Completed

## Details

### 创建的文件

1. **WordApp/Models/ReviewRound.swift**
   - 定义了 `ReviewRound` 结构体（Codable, Identifiable, Equatable）
   - 字段：id, taskId, roundNumber, wordIds (JSON格式), completedCount, targetCount, startedAt, completedAt, createdAt, updatedAt
   - 实现了数据库操作方法：`toDatabaseRow()` 和 `init(fromDatabaseRow:)`
   - wordIds 使用 JSON 格式存储

2. **WordApp/Services/ReviewRoundService.swift**
   - 实现了 `ReviewRoundServiceProtocol` 协议
   - `createReviewRound(taskId:roundNumber:wordIds:targetCount:)` - 创建复习轮次
   - `getReviewRound(id:)` - 获取指定轮次
   - `getReviewRounds(taskId:)` - 获取学习任务的所有轮次
   - `getCurrentRound(taskId:)` - 获取当前进行中的轮次
   - `updateReviewRound(_:)` - 更新复习轮次
   - `completeReviewRound(id:)` - 完成复习轮次
   - `generateReviewRounds(taskId:targetCount:)` - 生成复习轮次（分轮逻辑）
   - 实现了 `sortWordsByPriority` 方法：按记忆度（低优先）和 next_review_time（早优先）排序

3. **WordApp/Views/ReviewRoundView.swift**
   - 实现了复习轮次视图
   - 显示轮次信息（轮次编号、进度条）
   - 显示单词卡片（使用 WordCardView）
   - 支持上一张、下一张导航
   - 自评按钮（认识、模糊、不认识）
   - 自评后更新 completedCount 和学习记录
   - 完成当前轮次后，显示完成提示

4. **WordApp/Services/DatabaseService.swift**
   - 在版本 7 迁移中添加了 `review_rounds` 表的创建逻辑
   - 在 `executeEmbeddedSchema` 中添加了 `review_rounds` 表的创建逻辑
   - 实现了 `saveReviewRound(_:)` 方法
   - 实现了 `getReviewRound(id:)` 方法
   - 实现了 `getReviewRounds(taskId:)` 方法
   - 实现了 `updateReviewRound(_:)` 方法
   - 创建了复合索引：`(task_id, round_number)`

### 数据库 Schema 更新

- **review_rounds 表**（数据库版本 7）：
  - `id` INTEGER PRIMARY KEY AUTOINCREMENT
  - `task_id` INTEGER NOT NULL（外键，关联到 learning_tasks.id）
  - `round_number` INTEGER NOT NULL
  - `word_ids` TEXT NOT NULL（JSON 格式存储单词 ID 列表）
  - `completed_count` INTEGER NOT NULL DEFAULT 0
  - `target_count` INTEGER NOT NULL DEFAULT 50
  - `started_at` TEXT
  - `completed_at` TEXT
  - `created_at` TEXT NOT NULL
  - `updated_at` TEXT NOT NULL
  - 外键约束：关联到 learning_tasks.id，级联删除
  - 复合索引：`(task_id, round_number)`

### 功能特性

1. **分轮逻辑**：
   - 获取需要复习的单词列表（使用 ReviewScheduler.getWordsForReviewByDate）
   - 按优先级排序单词（记忆度低优先，next_review_time 早优先）
   - 将单词列表分成多轮（每轮包含 targetCount 个单词，默认 50）
   - 如果单词总数不是 targetCount 的倍数，最后一轮包含剩余单词

2. **优先级排序**：
   - 第一优先级：记忆度（memoryLevel，低优先）
   - 第二优先级：next_review_time（早优先）
   - 使用 WordLearningRecordService 获取单词的记忆度

3. **轮次管理**：
   - 完成当前轮次后，更新 ReviewRound.completedAt
   - 更新 ReviewRound.completedCount = targetCount
   - 检查是否还有下一轮
   - 更新学习记录（调用 WordLearningRecordService 和 SM2Algorithm）

## Output

### 主要文件
- `WordApp/Models/ReviewRound.swift` - 复习轮次数据模型
- `WordApp/Services/ReviewRoundService.swift` - 复习轮次服务
- `WordApp/Views/ReviewRoundView.swift` - 复习轮次视图
- 更新了 `WordApp/Services/DatabaseService.swift` - 添加 review_rounds 表和迁移逻辑

### 数据库 Schema 更新
- `review_rounds` 表（包含所有必要字段、外键约束和复合索引）
- 数据库版本升级：从版本 6 升级到版本 7（与 Task 10.2 共享版本 7）

### 功能特性
- ✅ 创建复习轮次功能
- ✅ 分轮逻辑功能（将复习任务分成多轮）
- ✅ 优先级排序功能（按记忆度和 next_review_time）
- ✅ 复习轮次视图（显示轮次信息、单词卡片、自评按钮）
- ✅ 轮次管理功能（完成当前轮次、开始下一轮）

## Issues
无

## Next Steps
- 在 ReviewPlanView 中集成"马上复习第一轮"按钮的导航功能
- 优化 ReviewRoundView 的用户体验

