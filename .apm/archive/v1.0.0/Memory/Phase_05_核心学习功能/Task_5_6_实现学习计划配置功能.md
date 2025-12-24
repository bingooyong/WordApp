---
agent: Agent_SwiftDeveloper_UI
task_ref: Task 5.6
status: Completed
ad_hoc_delegation: false
compatibility_issues: false
important_findings: false
---

# Task Log: Task 5.6 - 实现学习计划配置功能

## Summary
实现了完整的学习计划配置功能，支持每日目标设置、词书选择和学习计划管理，让用户可以自定义学习计划。更新了学习队列生成逻辑，支持根据选中的词书筛选单词，并集成到学习主界面和设置界面。

## Details
基于 Task 5.5 的词书管理功能输出和 Task 5.4 的学习主界面，完成了以下工作：

1. **创建了学习计划数据模型**：
   - 创建了 `LearningPlan.swift` 文件（`WordApp/Models/LearningPlan.swift`，约 120 行）
   - 定义了 `LearningPlan` 结构体（Codable, Equatable）：
     - `dailyNewWordGoal: Int` - 每日新词目标（默认 20）
     - `dailyReviewGoal: Int` - 每日复习目标（默认 30）
     - `selectedDeckIds: [Int]` - 选中的词书 ID 列表（默认空数组）
     - `lastUpdated: String` - 最后更新时间（ISO 8601 格式）
   - 实现了 `Codable` 协议，支持 JSON 序列化/反序列化
   - 创建了 `LearningPlanManager` 单例：
     - 使用 `@Published` 发布学习计划变化
     - 提供 `savePlan(_:)` 和 `loadPlan()` 方法
     - 使用 UserDefaults 持久化存储（key: "LearningPlan"）
     - 使用 JSONEncoder/JSONDecoder 序列化/反序列化

2. **创建了学习计划配置界面**：
   - 创建了 `LearningPlanView.swift` 文件（`WordApp/Views/LearningPlanView.swift`，约 400 行）
   - 实现了学习计划配置界面布局：
     - **每日目标设置区域**：
       - 新词数量设置（使用 Stepper，范围 1-100，默认 20）
       - 复习数量设置（使用 Stepper，范围 1-100，默认 30）
       - 显示目标说明（如"建议范围：10-50 个"）
     - **词书选择区域**：
       - 使用 DeckSelectionView 组件显示可用词书列表
       - 支持多选（使用 Task 5.5 的 DeckSelectionView）
       - 显示选中的词书信息（名称、单词数量、总单词数量）
       - 如果未选择词书，显示提示信息（"未选择词书，将学习所有单词"）
     - **保存按钮**：
       - 提供"保存学习计划"按钮
       - 保存成功后显示成功提示（使用 Alert）
   - 使用 CardView 组织各个功能区域，提升可读性
   - 使用 Theme 系统确保样式一致性

3. **实现了每日目标设置**：
   - 实现了每日目标设置功能：
     - **新词数量**：使用 Stepper 输入，范围 1-100，默认值 20
     - **复习数量**：使用 Stepper 输入，范围 1-100，默认值 30
     - 支持范围验证（输入超出范围时提示错误）
   - 实现目标验证：
     - 检查输入值是否在有效范围内（1-100）
     - 显示验证错误提示（如"每日新词目标必须在 1-100 之间"）
     - 使用 `@State` 管理目标值（`dailyNewWordGoal`, `dailyReviewGoal`）

4. **实现了词书选择功能**：
   - 实现了词书选择功能：
     - 使用 Task 5.5 的 DeckSelectionView 组件
     - 显示可用词书列表（按年份、自定义词书等）
     - 支持多选（使用 Toggle）
     - 显示词书信息（单词数量、年份等）
   - 集成 DeckSelectionView：
     - 在 LearningPlanView 中使用 DeckSelectionView
     - 使用 `@State` 管理选中的词书 ID 列表（`selectedDeckIds: Set<Int>`）
     - 使用 Binding 传递选中的词书 ID 列表
   - 显示选中的词书信息：
     - 显示选中词书的名称列表（如"2018年真题, 2019年真题"）
     - 显示选中词书的总单词数量
     - 如果未选择词书，显示提示信息（"未选择词书，将学习所有单词"）

5. **实现了学习计划保存和加载**：
   - 实现学习计划持久化存储：
     - 使用 UserDefaults 存储（key: "LearningPlan"）
     - 使用 JSONEncoder/JSONDecoder 序列化/反序列化
     - 创建 LearningPlan 对象
     - 保存到 UserDefaults
     - 保存成功后显示成功提示
   - 实现加载逻辑：
     - 应用启动时自动加载学习计划（通过 LearningPlanManager.shared）
     - 从 UserDefaults 读取 JSON
     - 反序列化为 LearningPlan 对象
     - 如果不存在，使用默认值（新词20，复习30，无选中词书）
   - 创建学习计划管理器：
     - 创建 `LearningPlanManager` 单例
     - 提供 `savePlan(_:)` 和 `loadPlan()` 方法
     - 使用 `@Published` 发布学习计划变化

6. **集成到学习主界面和设置界面**：
   - 在设置界面添加学习计划配置入口：
     - 在 SettingsView 中添加"学习计划"部分
     - 使用 NavigationLink 导航到 LearningPlanView
     - 传递必要的依赖（WordRepository，使用 @EnvironmentObject）
   - 支持实时更新学习计划：
     - 学习计划保存后，立即应用到学习队列
     - 更新 LearningView 的 `initializeLearning()` 和 `generateNewQueue()` 方法
     - 使用 LearningQueueService 重新生成队列（根据新的目标和词书）

7. **更新了学习队列生成逻辑**：
   - 更新 LearningQueueService 的队列生成逻辑：
     - 修改 `generateLearningQueue(newGoal:reviewGoal:)` 方法
     - 添加 `deckIds: [Int]?` 参数（可选）
     - 如果提供了词书 ID 列表，只从选中的词书中获取单词
     - 使用 DeckService.getDeckWords() 获取词书中的单词
     - 从词书单词中筛选新词和复习词
   - 更新 `generateNewWordsQueue(goal:deckIds:)` 方法：
     - 添加 `deckIds: [Int]?` 参数
     - 如果提供了词书 ID，从选中的词书中获取单词
     - 合并多个词书的单词（去重）
     - 按优先级排序（频率、年份等）
     - 取前 `goal` 个单词
   - 更新 `generateReviewWordsQueue(goal:deckIds:)` 方法：
     - 添加 `deckIds: [Int]?` 参数
     - 如果提供了词书 ID，筛选出属于这些词书的单词
     - 只保留属于选中词书的单词
   - 在 LearningQueueService 中添加 DeckService 依赖：
     - 在初始化方法中添加 `deckService` 参数
     - 使用 DeckService 获取词书中的单词

8. **实现了学习计划验证**：
   - 实现学习计划验证：
     - 验证每日目标是否在有效范围内（1-100）
     - 验证是否至少选择了一个词书（可选，如果未选择则学习所有单词）
     - 验证选中的词书是否包含足够的单词（至少 >= 新词目标 + 复习目标）
   - 显示验证错误：
     - 如果验证失败，显示错误提示（使用 validationErrorView）
     - 阻止保存学习计划
     - 提供解决建议（如"请选择包含更多单词的词书"）

**技术实现细节**：
- 使用 SwiftUI 创建学习计划配置界面
- 使用 UserDefaults 持久化存储学习计划
- 使用 Codable 协议序列化/反序列化
- 使用 @State 管理配置状态
- 使用 Task 和 async/await 处理异步操作
- 使用 Theme 系统确保样式一致性
- 使用 CardView 组织界面元素
- 使用 @Published 发布学习计划变化

**设计决策**：
- 每日目标：使用 Stepper，范围 1-100，默认值 20/30
- 词书选择：使用 DeckSelectionView 组件，支持多选
- 持久化存储：使用 UserDefaults（简单场景）
- 学习计划验证：验证目标范围和词书选择
- 队列生成：根据选中的词书筛选单词，生成学习队列
- 默认值：如果学习计划不存在，使用默认值（新词20，复习30）

**特殊处理**：
- 默认值：如果学习计划不存在，使用默认值（新词20，复习30，无选中词书）
- 词书筛选：如果选中了词书，只从这些词书中获取单词；如果未选择，学习所有单词
- 队列更新：学习计划保存后，下次生成队列时自动应用新的配置
- 验证逻辑：验证词书是否包含足够的单词（至少 >= 新词目标 + 复习目标）
- 错误处理：验证失败时显示友好的错误提示
- 去重处理：合并多个词书的单词时，根据单词 ID 去重

## Output
- **主要文件**：
  - `WordApp/Models/LearningPlan.swift` - 学习计划数据模型和管理器（约 120 行）
  - `WordApp/Views/LearningPlanView.swift` - 学习计划配置界面（约 400 行）
  - 更新了 `WordApp/Services/LearningQueueService.swift` - 添加了 deckIds 参数，支持根据词书筛选单词
  - 更新了 `WordApp/Views/LearningView.swift` - 使用学习计划配置生成队列
  - 更新了 `WordApp/Views/MainView.swift` - 在设置界面添加学习计划配置入口
- **功能特性**：
  - 每日目标设置功能：支持范围验证（1-100），默认值 20/30
  - 词书选择功能：支持多选，显示词书信息
  - 学习计划保存和加载功能：使用 UserDefaults 持久化存储
  - 学习计划验证功能：验证目标范围和词书选择
  - 学习队列生成逻辑已更新：支持根据选中的词书筛选单词
  - 集成到设置界面：可以通过导航菜单访问

## Issues
None

## Next Steps
- 实现学习计划模板功能（预设学习计划）
- 实现学习计划导入/导出功能
- 优化词书筛选性能（批量查询）
- 添加学习计划统计功能（显示学习进度）
- 实现学习计划提醒功能（每日提醒）

