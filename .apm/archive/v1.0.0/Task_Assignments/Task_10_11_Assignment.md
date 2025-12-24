---
task_ref: "Task 10.11 - 实现学习日历视图"
agent_assignment: "Agent_SwiftDeveloper_UI"
memory_log_path: ".apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_11_实现学习日历视图.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现学习日历视图

## Task Reference
Implementation Plan: **Task 10.11 - 实现学习日历视图** assigned to **Agent_SwiftDeveloper_UI**

## Context from Dependencies
This task depends on Task 10.9 Output (每日学习记录系统) implemented by Agent_SwiftDeveloper_Data and Task 10.10 Output (打卡系统) implemented by Agent_SwiftDeveloper_Data:

**Integration Steps (complete in one response):**
1. Read `WordApp/Models/DailyLearningRecord.swift` and `WordApp/Services/DailyLearningRecordService.swift` to understand daily learning records
2. Review `WordApp/Models/CheckInRecord.swift` and `WordApp/Services/CheckInService.swift` to understand check-in records
3. Examine how to generate calendar data from check-in and learning records
4. Study SwiftUI calendar components or custom calendar implementation approaches

**Producer Output Summary:**
- **DailyLearningRecord (Task 10.9):** Daily learning record system:
  - `DailyLearningRecord` model: date, taskId, newWordCount, reviewWordCount, studyDuration, isCheckedIn
  - `DailyLearningRecordService`: create, update, query learning records
  - Database table: `daily_learning_records` (database version 8)
- **CheckInRecord (Task 10.10):** Check-in system:
  - `CheckInRecord` model: date, taskId, isMakeup, createdAt
  - `CheckInService`: checkIn, makeUpCheckIn, getConsecutiveDays, getTotalDays
  - Database table: `check_in_records` (database version 8)
  - Consecutive days calculated in real-time (not stored)

**Integration Requirements:**
- Create LearningCalendarService to generate calendar data from check-in and learning records
- Display month calendar with check-in status markers (green circles for checked-in dates)
- Show "今" (today) marker on current date
- Display statistics: consecutive days, total days, words learned count
- Support date click to show learning detail modal
- Support month navigation (left/right arrows)
- Provide make-up check-in entry (top-right "补卡" button)

**User Clarification Protocol:**
If the calendar implementation approach is ambiguous after completing integration steps, ask User about:
- Whether to use SwiftUI's built-in calendar components or custom implementation
- Preferred calendar layout style (grid vs list)
- How to handle dates with multiple learning records

## Objective
实现学习日历视图，显示月份日历，标记已打卡日期，显示统计信息，支持月份切换和日期点击。

## Detailed Instructions
完成以下所有子任务：

1. **创建学习日历服务：**
   - 创建 `WordApp/Services/LearningCalendarService.swift` 文件
   - 实现 `LearningCalendarServiceProtocol` 协议：
     - `generateCalendar(month:year:taskId:)` - 生成指定月份的日历数据
     - `getCheckInStatus(date:taskId:)` - 获取指定日期的打卡状态
     - `getLearningData(date:taskId:)` - 获取指定日期的学习数据
     - `getStatistics(taskId:)` - 获取统计信息（连续打卡、坚持天数、学过词数）
   - 使用单例模式或依赖注入
   - 注入 CheckInService 和 DailyLearningRecordService 依赖

2. **实现日历数据生成：**
   - 实现 `generateCalendar(month:year:taskId:)` 方法：
     - 输入：月份、年份、学习任务 ID
     - 生成指定月份的日历数据：
       - 计算月份的第一天和最后一天
       - 生成所有日期（包括前后月份的日期，用于完整显示）
       - 为每个日期查询打卡状态（使用 CheckInService）
       - 为每个日期查询学习数据（使用 DailyLearningRecordService）
       - 创建日历数据模型（包含日期、打卡状态、学习数据）
     - 返回日历数据数组

3. **创建学习日历视图：**
   - 创建 `WordApp/Views/LearningCalendarView.swift` 文件
   - 实现学习日历视图布局：
     - **月份标题和切换：**
       - 显示当前月份和年份（如"2024年1月"）
       - 左右箭头按钮切换月份
     - **日历网格：**
       - 显示星期标题（周一、周二、...、周日）
       - 显示日期网格（7列 × 多行）
       - 每个日期显示：
         - 日期数字
         - 打卡状态标记（绿色圆圈，如果已打卡）
         - "今"标记（如果是今天）
     - **统计信息卡片：**
       - 连续打卡天数
       - 坚持天数
       - 学过词数
   - 使用 SwiftUI 的 Grid 或自定义布局实现日历网格
   - 使用 CardView 组织界面元素

4. **实现打卡状态标记：**
   - 在日历中标记已打卡日期：
     - 使用绿色圆圈标记已打卡的日期
     - 未打卡日期不标记
     - 使用 CheckInService.hasCheckedIn() 检查打卡状态
   - 显示"今"（今天）标记：
     - 在当前日期显示"今"文字
     - 使用醒目的样式（如红色文字或背景）

5. **实现统计信息显示：**
   - 在日历顶部显示统计信息卡片：
     - **连续打卡：** 从 CheckInService.getConsecutiveDays() 获取
     - **坚持天数：** 从 CheckInService.getTotalDays() 获取
     - **学过词数：** 从 DailyLearningRecordService 统计（累计 newWordCount + reviewWordCount）
   - 使用卡片样式显示统计信息
   - 实时更新统计数据

6. **实现月份切换：**
   - 支持左右箭头切换月份：
     - 点击左箭头：切换到上一个月
     - 点击右箭头：切换到下一个月
     - 更新日历显示（调用 generateCalendar）
   - 处理月份边界（1月切换到12月，12月切换到1月）
   - 更新年份显示

7. **实现日期点击：**
   - 点击日期时，显示学习详情模态框：
     - 创建 `WordApp/Views/DailyLearningDetailView.swift` 文件
     - 显示日期、打卡状态、学习统计（新学词数、复习词数、时长）、成就信息
     - 提供"查看详情"按钮（导航到学习回顾视图）
     - 提供"分享"按钮（可选）
   - 使用 Sheet 或 NavigationLink 显示详情模态框

8. **创建每日学习详情视图：**
   - 创建 `WordApp/Views/DailyLearningDetailView.swift` 文件
   - 实现每日学习详情视图布局：
     - **日期标题：** 显示日期（如"2024年1月15日"）
     - **打卡状态：** 显示是否已打卡（绿色圆圈或文字）
     - **学习统计：**
       - 新学词数
       - 复习词数
       - 学习时长（分钟）
     - **成就信息：** 显示成就列表（如果有）
     - **操作按钮：**
       - "查看详情"按钮 - 导航到学习回顾视图（LearningReviewView）
       - "分享"按钮（可选）
   - 使用 CardView 组织界面元素

9. **实现补卡功能入口：**
   - 在日历界面右上角添加"补卡"按钮
   - 点击显示补卡界面：
     - 显示可补卡的日期列表（最近7天）
     - 允许选择日期进行补卡
     - 调用 CheckInService.makeUpCheckIn() 进行补卡

**重要设计注意事项：**
- **术语统一：** 统一使用"词书"（Deck），不使用"单词本"
- **日历显示：** 使用清晰的布局，支持深色模式
- **打卡标记：** 使用绿色圆圈标记已打卡日期
- **统计信息：** 实时计算，从 CheckInService 和 DailyLearningRecordService 获取

## Expected Output
- **主要文件：**
  - `WordApp/Views/LearningCalendarView.swift` - 学习日历视图
  - `WordApp/Services/LearningCalendarService.swift` - 学习日历服务
  - `WordApp/Views/DailyLearningDetailView.swift` - 每日学习详情模态框
- **功能特性：**
  - 月份日历显示功能
  - 打卡状态标记功能（绿色圆圈）
  - "今"标记功能
  - 统计信息显示功能（连续打卡、坚持天数、学过词数）
  - 月份切换功能（左右箭头）
  - 日期点击功能（显示学习详情）
  - 补卡功能入口
- **成功标准：**
  - 代码可以编译运行
  - 可以显示月份日历
  - 可以标记已打卡日期
  - 可以切换月份
  - 可以点击日期查看详情
  - 统计信息正确显示

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_11_实现学习日历视图.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

