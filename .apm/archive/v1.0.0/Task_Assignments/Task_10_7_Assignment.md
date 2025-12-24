---
task_ref: "Task 10.7 - 实现记忆度分类和可视化"
agent_assignment: "Agent_SwiftDeveloper_UI"
memory_log_path: ".apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_7_实现记忆度分类和可视化.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现记忆度分类和可视化

## Task Reference
Implementation Plan: **Task 10.7 - 实现记忆度分类和可视化** assigned to **Agent_SwiftDeveloper_UI**

## Context from Dependencies
This task depends on Task 10.2 Output (学习进度追踪系统) implemented by Agent_SwiftDeveloper_Data and Task 10.3 Output (智能复习计划可视化) implemented by Agent_AlgorithmEngineer_Core:

**Integration Steps (complete in one response):**
1. Read `WordApp/Services/WordLearningRecordService.swift` to understand how to query learning records and get memory levels
2. Review `WordApp/Models/WordLearningRecord.swift` to understand the memoryLevel field and how it's calculated
3. Examine `WordApp/Views/ReviewPlanView.swift` to understand the review plan visualization structure
4. Study `WordApp/Services/ReviewPlanService.swift` to understand how memory levels are categorized
5. Review `WordApp/Views/ReviewRoundView.swift` to understand where to apply memory level visualization (if already created)

**Producer Output Summary:**
- **WordLearningRecord (Task 10.2):** Learning progress tracking system:
  - `WordLearningRecord` model: wordId, deckId, familiarityLevel, memoryLevel (0-100)
  - `WordLearningRecordService`: query learning records, calculate memory levels
  - Memory level calculation: memoryLevel = (familiarityLevel / 5) * 100
  - Database table: `word_learning_records` (database version 7)
- **ReviewPlan (Task 10.3):** Review plan visualization:
  - `ReviewPlan` and `DailyReviewPlan` models
  - `ReviewPlanService`: generate review plans, categorize words by memory level
  - `ReviewPlanView`: display review plans with bar charts
  - Memory level categories: ≥80 (green), 60-79 (yellow), <60 (red)

**Integration Requirements:**
- Extend WordLearningRecordService to add categorizeByMemoryLevel method
- Create color mapping function to map memory level ranges to colors
- Apply color visualization in ReviewPlanView (bar charts or labels)
- Apply color visualization in ReviewRoundView (word cards or labels)
- Add memory level filter to word list view

**User Clarification Protocol:**
If the color visualization approach is ambiguous after completing integration steps, ask User about:
- Preferred color scheme (specific color values for green/yellow/red)
- Whether to use background colors, border colors, or badges for visualization
- How to handle words without learning records (default color or exclude)

## Objective
实现记忆度分类和可视化功能，按记忆度将单词分为三类，在UI中按颜色显示。

## Detailed Instructions
完成以下所有子任务：

1. **实现记忆度分类逻辑：**
   - 在 `WordApp/Services/WordLearningRecordService.swift` 中实现 `categorizeByMemoryLevel(wordIds:)` 方法
   - 方法签名：`func categorizeByMemoryLevel(wordIds: [Int]) throws -> MemoryLevelCategories`
   - 创建 `MemoryLevelCategories` 结构体：
     - `highMemoryWords: [Int]` - 记忆度≥80的单词ID列表（绿色，基本认识）
     - `mediumMemoryWords: [Int]` - 60≤记忆度<80的单词ID列表（黄色，即将遗忘）
     - `lowMemoryWords: [Int]` - 记忆度<60的单词ID列表（红色，经常出错/复习逾期）
   - 查询每个单词的学习记录，获取 memoryLevel
   - 如果没有学习记录，默认为 lowMemoryWords（记忆度 = 0）
   - 按记忆度分类单词

2. **实现记忆度颜色映射：**
   - 创建颜色映射函数（可以在 WordLearningRecordService 或独立的工具类中）：
     - `func getMemoryLevelColor(memoryLevel: Int) -> Color`
     - 输入：记忆度（0-100）
     - 返回：SwiftUI Color
     - 映射规则：
       - 记忆度≥80：绿色（Color.green 或自定义绿色）
       - 60≤记忆度<80：黄色（Color.yellow 或自定义黄色）
       - 记忆度<60：红色（Color.red 或自定义红色）
   - 创建辅助方法：
     - `func getMemoryLevelCategory(memoryLevel: Int) -> MemoryLevelCategory`
     - 返回枚举值：.high, .medium, .low

3. **在复习计划视图中应用：**
   - 更新 `WordApp/Views/ReviewPlanView.swift`
   - 在显示未来 5 天复习计划时，按颜色分类显示：
     - 使用不同颜色的柱状图或标签
     - 绿色：记忆度≥80的数量
     - 黄色：60≤记忆度<80的数量
     - 红色：记忆度<60的数量
   - 使用 ReviewPlanService 的 DailyReviewPlan 数据（已包含分类数量）
   - 确保颜色对比度足够，在深色模式下也能清晰显示

4. **在复习轮次视图中应用：**
   - 更新 `WordApp/Views/ReviewRoundView.swift`（如果已创建）
   - 在显示单词卡片时，按颜色显示单词：
     - 使用不同颜色的卡片背景或边框
     - 或使用颜色标签/徽章显示记忆度类别
   - 获取每个单词的记忆度（使用 WordLearningRecordService）
   - 应用颜色映射函数显示颜色

5. **实现记忆度筛选：**
   - 在词表查看界面中（`WordApp/Views/Components/WordListView.swift` 或相关视图），支持按记忆度筛选单词
   - 添加筛选选项：
     - 全部
     - 记忆度≥80（绿色，基本认识）
     - 60≤记忆度<80（黄色，即将遗忘）
     - 记忆度<60（红色，经常出错/复习逾期）
   - 使用 WordLearningRecordService.categorizeByMemoryLevel() 方法筛选
   - 更新单词列表显示

6. **优化可视化效果：**
   - 确保颜色对比度足够：
     - 在浅色模式下，使用深色文字
     - 在深色模式下，使用浅色文字或调整颜色亮度
   - 使用 Theme 系统确保颜色一致性
   - 测试深色模式下的显示效果
   - 确保颜色在深色模式下也能清晰显示

**重要设计注意事项：**
- **术语统一：** 统一使用"词书"（Deck），不使用"单词本"
- **记忆度分类：** 记忆度≥80（绿色）、60-79（黄色）、<60（红色）
- **颜色映射：** 使用清晰的颜色区分三类记忆度
- **深色模式：** 确保颜色在深色模式下也能清晰显示

## Expected Output
- **主要文件：**
  - 更新了 `WordApp/Services/WordLearningRecordService.swift` - 添加记忆度分类方法
  - 更新了 `WordApp/Views/ReviewPlanView.swift` - 按颜色分类显示复习计划
  - 更新了 `WordApp/Views/ReviewRoundView.swift` - 按颜色显示单词（如果已创建）
  - 更新了 `WordApp/Views/Components/WordListView.swift` - 添加记忆度筛选功能
- **功能特性：**
  - 记忆度分类逻辑功能（三类分类）
  - 记忆度颜色映射功能（绿色、黄色、红色）
  - 复习计划视图颜色可视化（按颜色分类显示）
  - 复习轮次视图颜色可视化（按颜色显示单词）
  - 记忆度筛选功能（在词表查看界面中）
  - 深色模式支持
- **成功标准：**
  - 代码可以编译运行
  - 可以按记忆度分类单词（三类分类）
  - 颜色映射正确（绿色、黄色、红色）
  - 复习计划视图按颜色正确显示
  - 复习轮次视图按颜色正确显示单词
  - 记忆度筛选功能正常工作
  - 深色模式下颜色清晰可见

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_7_实现记忆度分类和可视化.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

