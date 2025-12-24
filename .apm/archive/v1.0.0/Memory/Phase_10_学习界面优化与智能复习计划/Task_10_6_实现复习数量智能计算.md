# Task 10.6 - 实现复习数量智能计算

## Summary
优化了复习调度系统，实现了复习数量的智能计算和预测功能，支持每日复习上限设置。更新了 LearningTask 模型，添加了 dailyReviewLimit 字段，并在 ReviewScheduler 中实现了动态计算、预测和任务分配功能。

## Status
✅ Completed

## Details

### 更新的文件

1. **WordApp/Models/LearningTask.swift**
   - 添加了 `dailyReviewLimit: Int?` 字段（可选，nil 表示无限制）
   - 更新了初始化方法和数据库操作方法，支持 dailyReviewLimit 字段

2. **WordApp/Services/DatabaseService.swift**
   - 在版本 7 迁移中添加了 `daily_review_limit` 字段到 `learning_tasks` 表
   - 在 `executeEmbeddedSchema` 中添加了 `daily_review_limit` 字段的创建逻辑
   - 更新了所有 LearningTask 相关的查询和更新操作

3. **WordApp/Services/LearningTaskService.swift**
   - 更新了所有 CRUD 操作，支持 dailyReviewLimit 字段
   - 在创建学习任务时，默认 dailyReviewLimit 为 nil（无限制）

4. **WordApp/Services/ReviewScheduler.swift**
   - 添加了依赖注入：LearningTaskService、DeckService、WordLearningRecordService
   - 实现了 `getTodayReviewCount(taskId:)` 方法 - 获取今日待复习数量（基于学习任务）
   - 实现了 `predictReviewCount(taskId:date:)` 方法 - 预测指定日期需要复习的单词数量
   - 实现了 `getWordsForReviewByDate(taskId:date:)` 方法 - 获取指定日期需要复习的单词列表
   - 实现了 `allocateReviewTasks(taskId:limit:)` 方法 - 分配复习任务（考虑每日上限）
   - 优化了查询逻辑，支持按学习任务筛选单词，排除已掌握的单词

### 功能特性

1. **动态复习数量计算**：
   - 基于 next_review_time 动态计算今日待复习数量
   - 支持按学习任务筛选（只统计该任务关联的词书中的单词）
   - 排除已掌握的单词（isMastered = true 或 familiarityLevel >= 5）

2. **复习数量预测**：
   - 支持预测未来 N 天的复习数量
   - 基于 next_review_time 和记忆度计算
   - 考虑每日复习上限

3. **每日复习上限**：
   - 在 LearningTask 中添加了 dailyReviewLimit 字段（可选）
   - 支持设置每日复习上限
   - nil 表示无限制

4. **复习任务分配**：
   - 如果数量超过上限，按优先级分配前 limit 个单词
   - 剩余的单词推迟到明天（更新 next_review_time = tomorrow）
   - 使用优先级排序（记忆度低优先，next_review_time 早优先）

## Output

### 主要文件
- 更新了 `WordApp/Models/LearningTask.swift` - 添加 dailyReviewLimit 字段
- 更新了 `WordApp/Services/DatabaseService.swift` - 添加 daily_review_limit 字段和迁移逻辑
- 更新了 `WordApp/Services/LearningTaskService.swift` - 支持 dailyReviewLimit 字段
- 更新了 `WordApp/Services/ReviewScheduler.swift` - 添加智能计算和预测功能

### 功能特性
- ✅ 优化的复习数量计算功能（动态计算）
- ✅ 复习数量预测功能（预测未来几天的复习数量）
- ✅ 每日复习上限配置功能
- ✅ 复习任务分配功能（超过上限时按优先级分配）

## Issues
无

## Next Steps
- 在 ReviewPlanService 中使用预测功能（Task 10.3）
- 在 UI 中显示每日复习上限设置（Task 10.5）

