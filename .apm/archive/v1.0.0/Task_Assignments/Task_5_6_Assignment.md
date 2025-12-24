---
task_ref: "Task 5.6 - 实现学习计划配置功能"
agent_assignment: "Agent_SwiftDeveloper_UI"
memory_log_path: ".apm/Memory/Phase_05_核心学习功能/Task_5_6_实现学习计划配置功能.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现学习计划配置功能

## Task Reference
Implementation Plan: **Task 5.6 - 实现学习计划配置功能** assigned to **Agent_SwiftDeveloper_UI**

## Context from Dependencies
基于 Task 5.5 的词书管理功能输出，使用以下关键资源：

**Task 5.5 输出参考：**
- Deck 模型：`WordApp/Models/Deck.swift` - 词书数据模型
- DeckService：`WordApp/Services/DeckService.swift` - 词书管理服务
- DeckSelectionView：`WordApp/Views/Components/DeckSelectionView.swift` - 词书选择组件
- DeckManagementView：`WordApp/Views/DeckManagementView.swift` - 词书管理界面
- 数据库 Schema：decks 和 word_decks 表已创建

**Task 5.4 输出参考：**
- LearningView：`WordApp/Views/LearningView.swift` - 学习主界面
- 集成 LearningQueueService，支持每日目标（dailyNewWordGoal, dailyReviewGoal）

**Task 5.3 输出参考：**
- LearningQueueService：`WordApp/Services/LearningQueueService.swift` - 学习队列管理服务
- 支持 `generateLearningQueue(newGoal:reviewGoal:)` 方法
- 需要根据选中的词书生成学习队列

**Task 3.6 输出参考：**
- MainView：`WordApp/Views/MainView.swift` - 主界面
- Theme：`WordApp/Services/Theme.swift` - 主题样式系统
- CardView：`WordApp/Views/Components/CardView.swift` - 可复用的卡片组件

**集成要点：**
- 学习计划配置需要设置每日目标（新词数量、复习数量）
- 学习计划配置需要选择词书（多选，如2018年真题+2019年真题）
- 学习计划需要持久化存储（UserDefaults 或数据库）
- 学习计划配置需要集成到学习主界面或设置界面
- 学习队列生成需要根据选中的词书筛选单词

## Objective
实现学习计划配置功能，支持每日目标设置、词书选择和学习计划管理，让用户可以自定义学习计划。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **创建学习计划配置界面：** 
   - 创建 `WordApp/Views/LearningPlanView.swift` 文件
   - 创建 LearningPlanView 结构体，遵循 View 协议
   - 实现学习计划配置界面布局：
     - **每日目标设置区域：** 
       - 新词数量设置（Stepper 或 TextField）
       - 复习数量设置（Stepper 或 TextField）
       - 显示目标说明（如"每日新词目标"、"每日复习目标"）
     - **词书选择区域：** 
       - 使用 DeckSelectionView 组件显示可用词书列表
       - 支持多选（使用 Task 5.5 的 DeckSelectionView）
       - 显示选中的词书信息（名称、单词数量等）
     - **保存按钮：** 
       - 提供"保存学习计划"按钮
       - 保存成功后显示成功提示
   - 使用 CardView 组织各个功能区域，提升可读性
   - 使用 Theme 系统确保样式一致性

2. **实现每日目标设置：** 
   - 实现每日目标设置功能：
     - **新词数量：** 使用 Stepper 或 TextField 输入
       - 默认值：20（或从 UserDefaults 加载）
       - 范围：1-100
       - 支持范围验证（输入超出范围时提示错误）
     - **复习数量：** 使用 Stepper 或 TextField 输入
       - 默认值：30（或从 UserDefaults 加载）
       - 范围：1-100
       - 支持范围验证
   - 实现目标验证：
     - 检查输入值是否在有效范围内（1-100）
     - 显示验证错误提示（如"请输入 1-100 之间的数字"）
     - 使用 `@State` 管理目标值（`dailyNewWordGoal`, `dailyReviewGoal`）

3. **实现词书选择功能：** 
   - 实现词书选择功能：
     - 使用 Task 5.5 的 DeckSelectionView 组件
     - 显示可用词书列表（按年份、自定义词书等）
     - 支持多选（Checkbox 或 Toggle）
     - 显示词书信息（单词数量、年份等）
   - 集成 DeckSelectionView：
     - 在 LearningPlanView 中使用 DeckSelectionView
     - 使用 `@State` 管理选中的词书 ID 列表（`selectedDeckIds: Set<Int>`）
     - 使用 Binding 传递选中的词书 ID 列表
   - 显示选中的词书信息：
     - 显示选中词书的名称列表（如"2018年真题, 2019年真题"）
     - 显示选中词书的总单词数量
     - 如果未选择词书，显示提示信息（"请至少选择一个词书"）

4. **实现学习计划保存和加载：** 
   - 实现学习计划持久化存储：
     - **方案 1：使用 UserDefaults 存储（推荐，简单场景）：**
       - 创建 `LearningPlan` 结构体（Codable）：
         - `dailyNewWordGoal: Int`
         - `dailyReviewGoal: Int`
         - `selectedDeckIds: [Int]` - 选中的词书 ID 列表
         - `lastUpdated: Date` - 最后更新时间
       - 使用 JSONEncoder/JSONDecoder 序列化/反序列化
       - 使用 UserDefaults 存储（key: "LearningPlan"）
     - **方案 2：使用数据库存储（可选，复杂场景）：**
       - 创建 `learning_plans` 表
       - 存储学习计划配置
   - 实现保存逻辑：
     - 创建 LearningPlan 对象
     - 序列化为 JSON
     - 保存到 UserDefaults
     - 保存成功后显示成功提示
   - 实现加载逻辑：
     - 应用启动时自动加载学习计划
     - 从 UserDefaults 读取 JSON
     - 反序列化为 LearningPlan 对象
     - 如果不存在，使用默认值（新词20，复习30，无选中词书）
   - 创建学习计划管理器：
     - 创建 `LearningPlanManager` 单例（可选）
     - 提供 `savePlan(_:)` 和 `loadPlan()` 方法
     - 使用 `@Published` 发布学习计划变化

5. **集成到学习主界面：** 
   - 在学习主界面添加学习计划配置入口：
     - **方案 1：在学习界面中添加配置按钮**
       - 在 LearningView 中添加"学习计划"按钮
       - 点击后显示 LearningPlanView（使用 Sheet 或 NavigationLink）
     - **方案 2：在设置界面中添加配置入口**
       - 在 SettingsView 中添加"学习计划"选项
       - 使用 NavigationLink 导航到 LearningPlanView
   - 支持实时更新学习计划：
     - 学习计划保存后，立即应用到学习队列
     - 如果学习队列已生成，提示用户重新生成队列
     - 使用 LearningQueueService 重新生成队列（根据新的目标和词书）

6. **更新学习队列生成逻辑：** 
   - 更新 LearningQueueService 的队列生成逻辑：
     - 修改 `generateLearningQueue(newGoal:reviewGoal:)` 方法
     - 添加 `selectedDeckIds: [Int]?` 参数（可选）
     - 如果提供了词书 ID 列表，只从选中的词书中获取单词
     - 使用 DeckService.getDeckWords() 获取词书中的单词
     - 从词书单词中筛选新词和复习词
   - 实现词书筛选逻辑：
     - 如果选中了词书，只从这些词书中获取单词
     - 合并多个词书的单词（去重）
     - 按优先级排序（频率、年份等）
     - 取前 `goal` 个单词

7. **实现学习计划验证：** 
   - 实现学习计划验证：
     - 验证每日目标是否在有效范围内（1-100）
     - 验证是否至少选择了一个词书
     - 验证选中的词书是否包含足够的单词（至少 >= 新词目标 + 复习目标）
   - 显示验证错误：
     - 如果验证失败，显示错误提示
     - 阻止保存学习计划
     - 提供解决建议（如"请选择包含更多单词的词书"）

**技术实现：**
- 使用 SwiftUI 创建学习计划配置界面
- 使用 UserDefaults 持久化存储学习计划
- 使用 Codable 协议序列化/反序列化
- 使用 @State 管理配置状态
- 使用 Task 和 async/await 处理异步操作
- 使用 Theme 系统确保样式一致性
- 使用 CardView 组织界面元素

**设计决策：**
- 每日目标：使用 Stepper 或 TextField，范围 1-100，默认值 20/30
- 词书选择：使用 DeckSelectionView 组件，支持多选
- 持久化存储：使用 UserDefaults（简单场景）或数据库（复杂场景）
- 学习计划验证：验证目标范围和词书选择
- 队列生成：根据选中的词书筛选单词，生成学习队列

**特殊处理：**
- 默认值：如果学习计划不存在，使用默认值（新词20，复习30）
- 词书筛选：如果选中了词书，只从这些词书中获取单词
- 队列更新：学习计划保存后，提示用户重新生成队列
- 验证逻辑：验证词书是否包含足够的单词
- 错误处理：验证失败时显示友好的错误提示

## Expected Output
- **主要交付物：** 
  - `WordApp/Views/LearningPlanView.swift` - 学习计划配置界面（400+ 行）
  - 每日目标设置功能
  - 词书选择功能（集成 DeckSelectionView）
  - 学习计划保存和加载功能
  - 学习计划验证功能
- **成功标准：** 
  - 每日目标设置功能正常，支持范围验证（1-100）
  - 词书选择功能正常，支持多选，显示词书信息
  - 学习计划保存和加载功能正常，使用 UserDefaults 持久化存储
  - 学习计划验证功能正常，验证目标范围和词书选择
  - 学习队列生成逻辑已更新，支持根据选中的词书筛选单词
  - 所有功能支持深色模式（通过 Theme 系统）
  - 集成到学习主界面或设置界面，可以通过导航菜单访问
- **文件位置：** 
  - 主要文件：`WordApp/Views/LearningPlanView.swift`
  - 可选文件：`WordApp/Services/LearningPlanManager.swift`（如果创建独立管理器）

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_05_核心学习功能/Task_5_6_实现学习计划配置功能.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

