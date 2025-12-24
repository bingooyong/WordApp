# Task 10.3 - 实现智能复习计划可视化

## Summary
实现了智能复习计划可视化系统，包括 ReviewPlan 和 DailyReviewPlan 数据模型、ReviewPlanService 服务，以及 ReviewPlanView 视图。系统能够生成未来 5 天的复习计划，按记忆度分类显示（绿色、黄色、红色），并提供今日待复习总数和复习建议。

## Status
✅ Completed

## Details

### 创建的文件

1. **WordApp/Models/ReviewPlan.swift**
   - 定义了 `ReviewPlan` 结构体，包含 taskId、dailyPlans、totalReviewCount
   - 定义了 `DailyReviewPlan` 结构体，包含 date、totalCount、highMemoryCount、mediumMemoryCount、lowMemoryCount
   - 实现了 Codable 协议，支持 JSON 序列化/反序列化

2. **WordApp/Services/ReviewPlanService.swift**
   - 实现了 `ReviewPlanServiceProtocol` 协议
   - `generateReviewPlan(taskId:days:)` - 生成未来 N 天的复习计划（默认 5 天）
   - `getTodayReviewCount(taskId:)` - 获取今日待复习总数
   - `categorizeWordsByMemoryLevel(wordIds:deckId:)` - 将单词按记忆度分为三类
   - 集成了 ReviewScheduler、WordLearningRecordService、LearningTaskService、DeckService

3. **WordApp/Views/ReviewPlanView.swift**
   - 实现了复习计划可视化视图
   - 显示今日待复习总数（大号数字）
   - 显示未来 5 天复习计划（柱状图，按颜色分类）
   - 显示复习建议（"马上复习第一轮 50 个词"按钮）
   - 使用 CardView 和 Theme 系统确保样式一致性

### 集成的依赖

- **ReviewScheduler (Task 6.2)**: 使用 `predictReviewCount` 和 `getWordsForReviewByDate` 方法获取需要复习的单词
- **WordLearningRecordService (Task 10.2)**: 使用 `getLearningRecord` 方法获取单词的记忆度
- **LearningTaskService (Task 10.1)**: 获取学习任务信息

### 功能特性

1. **复习计划生成**：
   - 支持生成未来 N 天的复习计划（默认 5 天）
   - 基于 next_review_time 和记忆度计算每天需要复习的单词数量
   - 按记忆度分类统计（高、中、低）

2. **记忆度分类**：
   - 记忆度≥80：highMemoryCount（绿色，基本认识）
   - 60≤记忆度<80：mediumMemoryCount（黄色，即将遗忘）
   - 记忆度<60：lowMemoryCount（红色，经常出错/复习逾期）

3. **可视化显示**：
   - 今日待复习总数（大号数字显示）
   - 未来 5 天复习计划（柱状图，按颜色分类）
   - 复习建议（"马上复习第一轮 50 个词"按钮）

## Output

### 主要文件
- `WordApp/Models/ReviewPlan.swift` - 复习计划数据模型
- `WordApp/Services/ReviewPlanService.swift` - 复习计划服务
- `WordApp/Views/ReviewPlanView.swift` - 复习计划视图

### 功能特性
- ✅ 生成未来 5 天复习计划功能
- ✅ 复习数量计算功能（按日期和记忆度分类）
- ✅ 记忆度分类功能（三类：高、中、低）
- ✅ 复习计划可视化功能（柱状图显示）
- ✅ 复习建议功能（今日待复习总数、马上复习按钮）

## Issues
无

## Next Steps
- 集成 ReviewPlanView 到学习主界面（Task 10.5）
- 实现"马上复习第一轮"按钮的导航功能（需要 Task 10.4 的 ReviewRoundView）

