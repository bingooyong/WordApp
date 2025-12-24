---
task_ref: "Task 10.12 - 实现学习回顾功能"
agent_assignment: "Agent_SwiftDeveloper_UI"
memory_log_path: ".apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_12_实现学习回顾功能.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现学习回顾功能

## Task Reference
Implementation Plan: **Task 10.12 - 实现学习回顾功能** assigned to **Agent_SwiftDeveloper_UI**

## Context from Dependencies
This task depends on Task 10.9 Output (每日学习记录系统) implemented by Agent_SwiftDeveloper_Data:

**Integration Steps (complete in one response):**
1. Read `WordApp/Models/DailyLearningRecord.swift` to understand the daily learning record structure
2. Review `WordApp/Services/DailyLearningRecordService.swift` to understand how to query learning records and word lists
3. Examine `getNewWords(date:taskId:)` and `getReviewWords(date:taskId:)` methods to understand how to get word lists for a specific date
4. Study existing word detail view components to understand how to display word information

**Producer Output Summary:**
- **DailyLearningRecord (Task 10.9):** Daily learning record system:
  - `DailyLearningRecord` model: date, taskId, newWordCount, reviewWordCount, studyDuration, isCheckedIn
  - `DailyLearningRecordService`: 
    - `getNewWords(date:taskId:)` - Get list of new words learned on a specific date
    - `getReviewWords(date:taskId:)` - Get list of words reviewed on a specific date
  - Database table: `daily_learning_records` (database version 8)
  - Learning records track daily learning data per learning task

**Integration Requirements:**
- Extend DailyLearningRecordService to add getLearningReview method
- Create LearningReviewView to display learning review for a specific date
- Display new words list and review words list with word details
- Support word detail navigation and pronunciation (if available)
- Integrate with calendar view for date selection

**User Clarification Protocol:**
If the word list display format is ambiguous after completing integration steps, ask User about:
- Preferred word list layout (list vs grid)
- Whether to show all word details inline or require detail button click
- Pronunciation implementation approach (if not already available)

## Objective
实现学习回顾功能，显示某一天的学习详情，包括新学的词列表和复习的词列表。

## Detailed Instructions
完成以下所有子任务：

1. **实现学习回顾服务：**
   - 在 `WordApp/Services/DailyLearningRecordService.swift` 中实现 `getLearningReview(date:taskId:)` 方法
   - 方法签名：`func getLearningReview(date: String, taskId: Int) throws -> LearningReview`
   - 创建 `LearningReview` 结构体：
     - `date: String` - 日期
     - `newWords: [Word]` - 新学的单词列表
     - `reviewWords: [Word]` - 复习的单词列表
     - `newWordCount: Int` - 新学单词数量
     - `reviewWordCount: Int` - 复习单词数量
   - 调用 `getNewWords(date:taskId:)` 和 `getReviewWords(date:taskId:)` 方法获取单词列表
   - 返回 LearningReview 对象

2. **创建学习回顾视图：**
   - 创建 `WordApp/Views/LearningReviewView.swift` 文件
   - 实现学习回顾视图布局：
     - **日期标题：** 显示日期（格式："12.23日学习回顾"）
     - **新学的词部分：** 显示新学的单词列表
     - **复习的词部分：** 显示复习的单词列表
   - 使用 NavigationStack 或 NavigationView 组织布局
   - 使用 CardView 组织界面元素

3. **实现新学的词列表：**
   - 显示"新学的词"部分：
     - 使用 List 或 LazyVStack 显示单词列表
     - 每个词显示：
       - 单词（大字体）
       - 词性（pos，如 "n.", "v."）
       - 中文释义（meanings，显示第一个或全部）
       - 发音按钮（🔊图标）
       - 详情按钮（"详情"文字或图标）
     - 使用 CardView 或 ListRow 组织每个单词
   - 支持滚动查看（使用 ScrollView）

4. **实现复习的词列表：**
   - 显示"复习的词"部分：
     - 使用相同的格式显示复习的单词
     - 每个词显示：单词、词性、中文释义、发音按钮、详情按钮
   - 使用相同的布局和样式

5. **实现单词详情跳转：**
   - 点击"详情"按钮时，导航到单词详情页面：
     - 创建或使用现有的单词详情视图
     - 显示单词的完整信息（单词、音标、词性、释义、例句、标签等）
     - 使用 NavigationLink 或 Sheet 导航

6. **实现发音功能：**
   - 点击发音按钮时，播放单词发音：
     - 如果支持，使用 AVFoundation 或系统 TTS 播放发音
     - 如果单词有 phonetic 字段，显示音标
     - 处理发音失败的情况（显示错误提示）

7. **优化列表显示：**
   - 使用 LazyVStack 优化长列表性能：
     - 只渲染可见的单词项
     - 支持滚动查看
   - 优化列表项布局：
     - 确保布局清晰
     - 支持深色模式

8. **集成到日历视图：**
   - 在 `LearningCalendarView` 或 `DailyLearningDetailView` 中，点击日期时可以选择查看学习回顾：
     - 在日期详情中提供"查看学习回顾"按钮
     - 点击导航到 LearningReviewView
     - 传递日期和 taskId 参数

**重要设计注意事项：**
- **术语统一：** 统一使用"词书"（Deck），不使用"单词本"
- **日期格式：** 显示为"12.23日学习回顾"格式（月.日）
- **列表性能：** 使用 LazyVStack 优化长列表性能
- **单词显示：** 显示单词、词性、中文释义，提供发音和详情功能

## Expected Output
- **主要文件：**
  - `WordApp/Views/LearningReviewView.swift` - 学习回顾视图
  - 更新了 `WordApp/Services/DailyLearningRecordService.swift` - 添加 getLearningReview 方法
  - 更新了 `WordApp/Views/LearningCalendarView.swift` 或 `DailyLearningDetailView.swift` - 集成学习回顾入口
- **功能特性：**
  - 学习回顾服务功能（获取某一天的学习回顾数据）
  - 新学的词列表显示功能
  - 复习的词列表显示功能
  - 单词详情跳转功能
  - 发音功能（如果支持）
  - 集成到日历视图
- **成功标准：**
  - 代码可以编译运行
  - 可以显示指定日期的学习回顾
  - 新学的词和复习的词列表正确显示
  - 单词详情跳转正常工作
  - 发音功能正常工作（如果支持）
  - 列表性能良好（支持长列表）

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_12_实现学习回顾功能.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

