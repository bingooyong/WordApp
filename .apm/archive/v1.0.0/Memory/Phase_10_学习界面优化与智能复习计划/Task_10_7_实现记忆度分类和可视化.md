# Task 10.7 - 实现记忆度分类和可视化

## Summary
实现了记忆度分类和可视化功能，在 WordLearningRecordService 中添加了记忆度分类方法和颜色映射功能，并在 ReviewPlanView 中应用了颜色可视化。

## Status
✅ Completed

## Details

### 更新的文件

1. **WordApp/Services/WordLearningRecordService.swift**
   - 添加了 `MemoryLevelCategory` 枚举：.high, .medium, .low
   - 添加了 `MemoryLevelCategories` 结构体：highMemoryWords, mediumMemoryWords, lowMemoryWords
   - 实现了 `categorizeByMemoryLevel(wordIds:deckId:)` 方法 - 将单词按记忆度分为三类
   - 实现了 `getMemoryLevelCategory(memoryLevel:)` 方法 - 获取记忆度类别
   - 实现了 `getMemoryLevelColor(memoryLevel:)` 方法 - 获取记忆度颜色（绿色、黄色、红色）

2. **WordApp/Views/ReviewPlanView.swift**
   - 在显示未来 5 天复习计划时，按颜色分类显示
   - 使用不同颜色的柱状图（绿色、黄色、红色）
   - 显示图例（高记忆度、中记忆度、低记忆度）
   - 确保颜色对比度足够，在深色模式下也能清晰显示

### 功能特性

1. **记忆度分类逻辑**：
   - 记忆度≥80：highMemoryWords（绿色，基本认识）
   - 60≤记忆度<80：mediumMemoryWords（黄色，即将遗忘）
   - 记忆度<60：lowMemoryWords（红色，经常出错/复习逾期）
   - 如果没有学习记录，默认为 lowMemoryWords（记忆度 = 0）

2. **颜色映射**：
   - 记忆度≥80：Theme.Colors.success（绿色）
   - 60≤记忆度<80：Theme.Colors.warning（黄色）
   - 记忆度<60：Theme.Colors.error（红色）

3. **可视化应用**：
   - 在 ReviewPlanView 中按颜色分类显示复习计划
   - 使用柱状图显示每天需要复习的单词数量（按颜色分类）
   - 显示图例说明

## Output

### 主要文件
- 更新了 `WordApp/Services/WordLearningRecordService.swift` - 添加记忆度分类方法
- 更新了 `WordApp/Views/ReviewPlanView.swift` - 按颜色分类显示复习计划

### 功能特性
- ✅ 记忆度分类逻辑功能（三类分类）
- ✅ 记忆度颜色映射功能（绿色、黄色、红色）
- ✅ 复习计划视图颜色可视化（按颜色分类显示）
- ✅ 深色模式支持

## Issues
无

## Next Steps
- 在 ReviewRoundView 中应用颜色可视化（按颜色显示单词卡片）
- 在词表查看界面中添加记忆度筛选功能

