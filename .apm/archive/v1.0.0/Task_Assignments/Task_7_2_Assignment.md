---
task_ref: "Task 7.2 - 实现熟练掌握标记用户界面"
agent_assignment: "Agent_SwiftDeveloper_UI"
memory_log_path: ".apm/Memory/Phase_07_熟练掌握标记功能/Task_7_2_实现熟练掌握标记用户界面.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现熟练掌握标记用户界面

## Task Reference
Implementation Plan: **Task 7.2 - 实现熟练掌握标记用户界面** assigned to **Agent_SwiftDeveloper_UI**

## Context from Dependencies
基于 Task 7.1 的熟练掌握标记数据模型输出和 Task 5.1 的单词卡片视图输出，使用以下关键资源：

**Task 7.1 输出参考：**
- WordRepository：`WordApp/Services/WordRepository.swift` - 已扩展熟练掌握标记相关查询方法
- 标记状态查询：`getMasteredWords()`, `getUnmasteredWords()`
- 批量标记：`markWordsAsMastered(wordIds:)`
- 标记撤销：`unmarkWordsAsMastered(wordIds:)`
- 标记统计：`getMasteredWordCount()`, `getMasteredWordStatistics()`

**Task 5.1 输出参考：**
- WordCardView：`WordApp/Views/WordCardView.swift` - 单词卡片视图
- 支持卡片翻转、导航和信息展示

**Task 3.6 输出参考：**
- WordListView：`WordApp/Views/Components/WordListView.swift` - 单词列表视图
- 支持搜索和筛选功能

**Task 5.5 输出参考：**
- DeckDetailView：`WordApp/Views/DeckDetailView.swift` - 词书详情视图
- 显示词书中的单词列表

**集成要点：**
- 在单词卡片中添加标记按钮
- 在词书列表中添加标记筛选功能
- 创建批量标记界面
- 提供视觉反馈和确认提示

## Objective
实现熟练掌握标记的用户界面，在单词卡片和词书列表中提供标记功能，支持单个和批量标记操作。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **在单词卡片添加标记按钮：** 
   - 更新 `WordApp/Views/WordCardView.swift` 文件
   - 在卡片底部或工具栏添加"已掌握"按钮：
     - 使用 Button 和图标（如 "checkmark.circle.fill"）
     - 按钮状态反映当前标记状态：
       - 已标记：显示填充图标，使用绿色
       - 未标记：显示轮廓图标，使用灰色
     - 按钮文本：已标记显示"已掌握"，未标记显示"标记为已掌握"
   - 实现按钮点击逻辑：
     - 调用 WordRepository 的标记/取消标记方法
     - 更新按钮状态
     - 提供视觉反馈（按钮高亮、图标变化）

2. **实现标记操作：** 
   - 在 WordCardView 中实现标记/取消标记功能：
     - 使用 `@State` 管理标记状态（`isMastered: Bool`）
     - 在 `onAppear` 时加载单词的标记状态
     - 点击按钮时切换标记状态
     - 调用 WordRepository 更新数据库
   - 实现视觉反馈：
     - 按钮点击时显示动画效果（scale 或 opacity 动画）
     - 标记成功时显示成功提示（使用 Alert 或 Toast）
     - 标记失败时显示错误提示
   - 使用 Task 和 async/await 处理异步操作

3. **实现批量标记界面：** 
   - 创建 `WordApp/Views/BatchMarkView.swift` 文件
   - 实现批量标记界面：
     - 使用 List 显示单词列表
     - 支持多选（使用 Toggle 或选择模式）
     - 显示每个单词的标记状态
     - 提供"全部标记"和"取消标记"按钮
   - 实现批量标记逻辑：
     - 收集选中的单词 ID
     - 调用 WordRepository.markWordsAsMastered(wordIds:) 批量标记
     - 调用 WordRepository.unmarkWordsAsMastered(wordIds:) 批量取消标记
     - 使用事务确保数据一致性
     - 显示操作结果（成功/失败提示）
   - 集成到词书详情视图：
     - 在 DeckDetailView 中添加批量标记入口
     - 使用 Sheet 或 NavigationLink 显示批量标记界面

4. **实现标记筛选：** 
   - 更新 `WordApp/Views/Components/WordListView.swift` 文件
   - 在筛选选项中添加标记筛选：
     - 添加筛选选项（全部/已标记/未标记）
     - 使用 Picker 或 SegmentedControl 显示选项
     - 使用 `@State` 管理选中的筛选选项
   - 实现筛选逻辑：
     - 根据选中的选项调用相应的查询方法：
       - 全部：使用 `getAllWords()`
       - 已标记：使用 `getMasteredWords()`
       - 未标记：使用 `getUnmasteredWords()`
     - 实时更新列表（使用 Task 和 async/await）
   - 在词书列表视图中应用筛选：
     - 在 DeckDetailView 中应用标记筛选
     - 在单词列表页面中应用标记筛选

5. **添加标记确认提示：** 
   - 在 WordCardView 中实现标记确认提示（可选）：
     - 使用 `@State` 管理确认对话框显示状态
     - 在标记操作时显示确认对话框（Alert）
     - 显示警告信息（如"标记为已掌握后，该单词将不再进入复习队列"）
     - 提供"确认"和"取消"选项
   - 实现确认逻辑：
     - 用户确认后执行标记操作
     - 用户取消则不执行任何操作
   - 在设置中添加选项（可选）：
     - 允许用户选择是否需要确认提示
     - 使用 UserDefaults 存储用户偏好

**技术实现：**
- 使用 SwiftUI 创建标记界面
- 使用 WordRepository 执行标记操作
- 使用 @State 管理界面状态
- 使用 Task 和 async/await 处理异步操作
- 使用 Theme 系统确保样式一致性
- 使用 CardView 组织界面元素

**设计决策：**
- 标记按钮：清晰易用，状态明确，提供即时反馈
- 批量标记：支持多选，提供批量操作按钮
- 标记筛选：在列表视图中提供筛选选项，实时更新
- 确认提示：可选，防止误操作，可配置
- 视觉反馈：动画效果和成功提示，提升用户体验

**特殊处理：**
- 状态同步：标记操作后立即更新界面状态
- 错误处理：操作失败时显示友好的错误提示
- 性能优化：批量操作使用事务，减少数据库操作次数
- 用户体验：提供动画效果和即时反馈，提升交互体验

## Expected Output
- **主要交付物：** 
  - 更新了 `WordApp/Views/WordCardView.swift` - 添加标记按钮
  - 更新了 `WordApp/Views/Components/WordListView.swift` - 添加标记筛选
  - `WordApp/Views/BatchMarkView.swift` - 批量标记界面（300+ 行）
  - 标记按钮组件和标记界面
  - 批量标记界面
  - 标记筛选功能
- **成功标准：** 
  - 标记按钮功能正常，状态明确，提供即时反馈
  - 标记操作功能正常，支持标记/取消标记，提供视觉反馈
  - 批量标记界面功能正常，支持多选和批量操作
  - 标记筛选功能正常，实时更新列表
  - 确认提示功能正常（可选），防止误操作
  - 所有功能支持深色模式（通过 Theme 系统）
- **文件位置：** 
  - 主要文件：`WordApp/Views/BatchMarkView.swift`
  - 更新文件：`WordApp/Views/WordCardView.swift`, `WordApp/Views/Components/WordListView.swift`

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_07_熟练掌握标记功能/Task_7_2_实现熟练掌握标记用户界面.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

