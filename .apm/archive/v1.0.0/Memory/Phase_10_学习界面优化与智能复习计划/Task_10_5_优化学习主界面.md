# Task 10.5 - 优化学习主界面

## 任务信息
- **任务编号**: Task 10.5
- **任务名称**: 优化学习主界面
- **执行 Agent**: Agent_SwiftDeveloper_UI
- **完成时间**: 2024-01-15
- **状态**: ✅ 已完成

## 任务目标
优化学习主界面，整合学习任务管理、复习计划、学习进度和统计信息，提供完整的学习体验。

## 实现内容

### 1. 整合新功能到 LearningView
- **文件**: `WordApp/Views/LearningView.swift`
- **新增服务依赖**:
  - `LearningTaskService`: 管理学习任务
  - `LearningStatisticsService`: 获取学习统计
  - `ReviewPlanService`: 获取复习计划
- **新增状态变量**:
  - `currentLearningTask`: 当前学习任务
  - `learningStatistics`: 学习统计数据
  - `todayReviewCount`: 今日待复习数量
  - `showReviewPlan`: 显示复习计划视图
  - `showLearningTask`: 显示学习任务视图

### 2. 添加学习任务卡片
- **组件**: `learningTaskCard`
- **功能**:
  - 显示当前学习任务信息（词书名称、进度、每日目标）
  - 提供"换书"和"查看词表"操作按钮
  - 如果没有学习任务，显示创建按钮
- **数据来源**: `LearningTaskService.getActiveLearningTask()`

### 3. 添加复习计划入口
- **组件**: `reviewPlanEntry`
- **功能**:
  - 显示今日待复习数量
  - 显示复习建议（"马上复习第一轮50个词吧！"）
  - 提供"开始复习"按钮，导航到 `ReviewPlanView`
- **数据来源**: `ReviewPlanService.getTodayReviewCount(taskId:)`

### 4. 添加学习统计卡片
- **组件**: `learningStatisticsCard`
- **功能**:
  - 显示4个统计指标（见过、学过、记住了、坚持天数）
  - 使用2x2网格布局
  - 每个统计卡片显示数值和标签
- **数据来源**: `LearningStatisticsService.getLearningStatistics(taskId:)`

### 5. 数据加载方法
- **方法**:
  - `loadLearningTask()`: 加载当前学习任务
  - `loadLearningStatistics()`: 加载学习统计
  - `loadTodayReviewCount()`: 加载今日待复习数量
- **触发时机**: `onAppear` 和 `onChange(of: currentLearningTask?.id)`

### 6. 界面布局优化
- **布局结构**:
  1. 学习任务卡片（顶部）
  2. 复习计划入口
  3. 学习统计卡片
  4. 易忘词强化入口（原有）
  5. 学习阶段指示器（原有）
  6. 学习进度（原有）
  7. 学习统计（原有）
  8. 单词卡片（原有）
  9. 自评按钮和导航控制（原有）

## 技术实现

### 数据同步
- 使用 `@State` 和 `@StateObject` 管理状态
- 使用 `Task` 进行异步数据加载
- 使用 `onChange` 监听任务变化，自动更新统计信息

### 导航集成
- 使用 `NavigationLink` 导航到 `ReviewPlanView`
- 使用 `sheet` 显示 `LearningTaskView`
- 使用 `DeckWordListView` 显示词表

### 用户体验优化
- 实时更新统计数据
- 清晰的视觉层次（CardView 组织）
- 响应式布局

## 文件变更

### 修改的文件
- `WordApp/Views/LearningView.swift`
  - 新增学习任务卡片组件
  - 新增复习计划入口组件
  - 新增学习统计卡片组件
  - 新增数据加载方法
  - 整合所有新功能到主界面

## 依赖关系
- **依赖任务**: Task 10.1, 10.2, 10.3, 10.4
- **使用服务**:
  - `LearningTaskService` (Task 10.1)
  - `WordLearningRecordService` (Task 10.2)
  - `ReviewPlanService` (Task 10.3)
  - `ReviewRoundService` (Task 10.4)
  - `LearningStatisticsService` (Task 10.19)

## 测试要点
1. 学习任务卡片正确显示当前任务信息
2. 复习计划入口正确显示今日待复习数量
3. 学习统计正确显示和更新
4. 导航功能正常工作
5. 数据同步正确（任务变化时统计自动更新）

## 后续优化建议
1. 优化词书名称获取（当前使用简单格式，可以缓存词书信息）
2. 添加加载状态指示器
3. 优化错误处理（显示友好的错误提示）
4. 支持下拉刷新统计数据

## 完成状态
✅ 所有功能已实现并集成到学习主界面

