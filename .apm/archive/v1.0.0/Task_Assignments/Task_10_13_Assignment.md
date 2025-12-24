---
task_ref: "Task 10.13 - 集成日历功能到主界面"
agent_assignment: "Agent_SwiftDeveloper_UI"
memory_log_path: ".apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_13_集成日历功能到主界面.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 集成日历功能到主界面

## Task Reference
Implementation Plan: **Task 10.13 - 集成日历功能到主界面** assigned to **Agent_SwiftDeveloper_UI**

## Context from Dependencies
This task depends on Task 10.9, 10.10, 10.11, 10.12 Output (所有日历功能):

**Integration Steps (complete in one response):**
1. Read `WordApp/Views/LearningCalendarView.swift` to understand the calendar view structure
2. Review `WordApp/Services/CheckInService.swift` to understand check-in functionality
3. Examine `WordApp/Views/LearningReviewView.swift` to understand learning review functionality
4. Study `WordApp/Views/MainView.swift` or `LearningView.swift` to understand where to add calendar entry
5. Review `WordApp/Views/DailyLearningDetailView.swift` to understand daily detail view

**Producer Output Summary:**
- **LearningCalendarView (Task 10.11):** Learning calendar view:
  - Month calendar display with check-in markers
  - Statistics display (consecutive days, total days, words learned)
  - Month navigation, date click, make-up check-in entry
- **CheckInService (Task 10.10):** Check-in system:
  - checkIn, makeUpCheckIn, getConsecutiveDays, getTotalDays methods
- **LearningReviewView (Task 10.12):** Learning review functionality:
  - Display new words and review words for a specific date
  - Word detail navigation and pronunciation
- **DailyLearningDetailView (Task 10.11):** Daily learning detail modal:
  - Display date, check-in status, learning statistics, achievements

**Integration Requirements:**
- Add learning calendar entry to main interface (MainView or LearningView)
- Integrate check-in functionality (check-in button or auto check-in after learning)
- Integrate learning review functionality (entry from calendar or learning view)
- Test all calendar-related features
- Verify data accuracy (statistics, consecutive days, learning records)

**User Clarification Protocol:**
If the integration location is ambiguous after completing integration steps, ask User about:
- Preferred location for calendar entry (MainView vs LearningView vs "My" view)
- Whether to auto check-in after learning or require manual check-in
- How to handle check-in when learning is incomplete

## Objective
集成所有日历功能到主界面，包括学习日历入口、打卡功能、学习回顾功能，进行全面测试。

## Detailed Instructions
完成以下所有子任务：

1. **在主界面添加日历入口：**
   - 在 `WordApp/Views/MainView.swift` 或 `WordApp/Views/LearningView.swift` 中添加学习日历入口
   - 可以在导航菜单中添加"学习日历"选项
   - 或在学习主界面中添加"学习日历"按钮/卡片
   - 点击进入 LearningCalendarView
   - 使用 NavigationLink 或 Sheet 导航

2. **集成打卡功能：**
   - 在学习完成后，提供打卡按钮或自动打卡：
     - **手动打卡：** 在学习主界面或学习完成界面提供"打卡"按钮
     - **自动打卡：** 学习完成后自动打卡（可选，需要用户确认）
   - 显示打卡成功提示：
     - 使用 Alert 或 Toast 显示"打卡成功"
     - 显示连续打卡天数
   - 调用 CheckInService.checkIn() 方法进行打卡

3. **集成学习回顾功能：**
   - 在日历视图或学习主界面中，提供查看学习回顾的入口：
     - 在 LearningCalendarView 中，点击日期时可以选择查看学习回顾
     - 在学习主界面中，可以添加"查看学习回顾"按钮（显示最近的学习回顾）
   - 导航到 LearningReviewView
   - 传递日期和 taskId 参数

4. **测试打卡功能：**
   - 测试打卡功能：
     - 正常打卡（今天）
     - 重复打卡（应该提示已打卡）
   - 测试补卡功能：
     - 补最近7天的打卡
     - 补超出范围的打卡（应该提示限制）
   - 测试连续打卡天数计算：
     - 验证连续打卡天数计算正确
     - 验证断档后重新计算
   - 测试总坚持天数计算：
     - 验证总打卡天数统计正确

5. **测试日历显示：**
   - 测试月份切换：
     - 左右箭头切换月份
     - 年份边界处理（1月/12月）
   - 测试日期标记：
     - 已打卡日期显示绿色圆圈
     - 未打卡日期不标记
     - "今"标记显示正确
   - 测试统计信息显示：
     - 连续打卡天数正确显示
     - 坚持天数正确显示
     - 学过词数正确显示
   - 测试日期点击：
     - 点击日期显示学习详情模态框
     - 详情内容正确显示

6. **测试学习回顾：**
   - 测试新学的词列表：
     - 显示新学的单词列表
     - 单词信息正确显示（单词、词性、中文释义）
   - 测试复习的词列表：
     - 显示复习的单词列表
     - 单词信息正确显示
   - 测试单词详情跳转：
     - 点击"详情"按钮导航到单词详情页面
     - 单词详情正确显示

7. **测试数据准确性：**
   - 验证统计信息准确性：
     - 连续打卡天数与实际打卡记录一致
     - 坚持天数与实际打卡记录一致
     - 学过词数与学习记录一致
   - 验证学习记录准确性：
     - 新学词数与实际学习记录一致
     - 复习词数与实际学习记录一致

8. **性能测试：**
   - 测试大量学习记录下的日历渲染性能：
     - 测试有大量打卡记录时的日历渲染速度
     - 测试有大量学习记录时的统计计算速度
     - 确保性能满足要求（<100ms）

9. **生成测试报告：**
   - 创建测试报告文件（`WordApp/Tests/Phase10_Calendar_Integration_Test_Report.md`）
   - 包含测试结果：
     - 打卡功能测试结果
     - 日历显示测试结果
     - 学习回顾测试结果
     - 数据准确性验证结果
     - 性能测试数据
     - 问题清单（如有问题）
     - 修复方案（如有问题）

**重要设计注意事项：**
- **术语统一：** 统一使用"词书"（Deck），不使用"单词本"
- **功能集成：** 所有日历功能必须正确集成到主界面
- **数据准确性：** 必须验证所有数据的准确性
- **性能要求：** 大量数据下性能满足要求

## Expected Output
- **主要文件：**
  - 更新了 `WordApp/Views/MainView.swift` 或 `LearningView.swift` - 添加日历入口
  - 更新了 `WordApp/Views/LearningView.swift` - 集成打卡功能
  - 更新了 `WordApp/Views/LearningCalendarView.swift` - 集成学习回顾入口
  - 创建了 `WordApp/Tests/Phase10_Calendar_Integration_Test_Report.md` - 测试报告
- **功能特性：**
  - 学习日历入口（在主界面中）
  - 打卡功能集成（手动或自动打卡）
  - 学习回顾功能集成（从日历或学习主界面进入）
  - 所有功能测试通过
  - 数据准确性验证通过
- **成功标准：**
  - 代码可以编译运行
  - 所有日历功能正确集成
  - 打卡功能测试通过
  - 日历显示测试通过
  - 学习回顾测试通过
  - 数据准确性验证通过
  - 性能测试通过

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_13_集成日历功能到主界面.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

