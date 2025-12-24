---
task_ref: "Task 3.6 - 实现基础 UI 框架"
agent_assignment: "Agent_SwiftDeveloper_UI"
memory_log_path: ".apm/Memory/Phase_03_Swift_App_基础框架/Task_3_6_实现基础_UI_框架.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现基础 UI 框架

## Task Reference
Implementation Plan: **Task 3.6 - 实现基础 UI 框架** assigned to **Agent_SwiftDeveloper_UI**

## Context from Dependencies
基于 Task 3.5 的 MVVM 基础架构输出，使用以下关键资源：

**Task 3.5 输出参考：**
- BaseViewModel 基类：`WordApp/ViewModels/BaseViewModel.swift`
- NavigationCoordinator：`WordApp/Services/NavigationCoordinator.swift`
- 基础 UI 组件：
  - `WordApp/Views/Components/CardView.swift` - 卡片组件
  - `WordApp/Views/Components/WordListView.swift` - 单词列表组件
- Theme 主题样式：`WordApp/Services/Theme.swift`
- MainView：`WordApp/Views/MainView.swift`（已创建，包含基础布局）
- WordAppApp：`WordApp/WordAppApp.swift`（已更新，包含依赖注入）

**集成要点：**
- 主界面应使用 macOS 的侧边栏布局（NavigationSplitView）
- 导航菜单必须清晰，支持主要功能入口
- 列表视图必须支持大量数据展示
- 详情视图必须展示完整的单词信息
- 深色模式支持必须完整

## Objective
实现 App 的基础 UI 框架，包括主界面布局、导航菜单、列表视图和详情视图，建立完整的用户界面基础。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **完善主界面布局：** 
   - 更新 `WordApp/Views/MainView.swift`（Task 3.5 已创建基础版本）
   - 使用 NavigationSplitView 创建主界面布局（macOS 侧边栏布局）：
     - **侧边栏（Sidebar）：** 导航菜单，包含学习、词书、统计、设置等主要功能入口
     - **内容区（Detail）：** 主视图内容，根据选中的菜单项显示不同内容
     - **工具栏（Toolbar）：** 操作按钮（可选，如搜索、筛选等）
   - 使用 @State 管理选中的菜单项
   - 确保布局响应式，适配不同窗口大小
   - 使用 Theme 样式系统，确保界面美观

2. **实现导航菜单：** 
   - 在 MainView 的侧边栏中创建导航菜单组件
   - 使用 List 和 NavigationLink 或自定义按钮
   - 菜单项包括：
     - 学习（Learning）
     - 单词列表（Word List）
     - 词书（Decks）
     - 统计（Statistics）
     - 设置（Settings）
   - 支持选中状态（高亮当前选中的菜单项）
   - 使用图标和文字，提升用户体验
   - 菜单项点击时更新内容区显示对应的视图

3. **完善基础列表视图：** 
   - 更新 `WordApp/Views/Components/WordListView.swift`（Task 3.5 已创建基础版本）
   - 确保列表视图支持大量数据展示（使用 LazyVStack 或 List）
   - 集成搜索功能：
     - 添加搜索框（SearchField）
     - 使用 WordRepository.searchWords() 方法
     - 实时搜索，显示搜索结果
   - 集成筛选功能：
     - 添加筛选选项（按年份、题型、难度、掌握状态等）
     - 使用 WordRepository 的标签查询方法
     - 支持多条件组合筛选
   - 集成分页功能（可选）：
     - 使用 WordRepository.getWords(limit:offset:) 方法
     - 实现分页加载，提升性能
   - 确保列表项显示完整信息（单词、音标、词性、释义、频率、掌握状态）
   - 添加空状态处理（无数据、搜索无结果）

4. **实现基础详情视图：** 
   - 创建或更新 `WordApp/Views/WordDetailView.swift`
   - 展示单词的完整信息：
     - **单词标题：** 大字体显示单词本身
     - **音标：** 显示音标（phonetic）
     - **词性：** 显示词性数组（pos）
     - **中文释义：** 显示释义数组（meanings）
     - **例句：** 显示例句数组（examples）
     - **标签信息：** 显示标签（年份、题型、难度等）
     - **频率：** 显示出现频率
     - **掌握状态：** 显示是否已掌握（is_mastered）
   - 使用 CardView 组件展示信息（每个信息块使用一个 Card）
   - 布局清晰，信息层次分明
   - 支持深色模式
   - 添加操作按钮（如标记为已掌握、添加到词书等，可选）

5. **添加深色模式支持：** 
   - 确保所有视图适配深色模式
   - 使用 Theme 系统定义的颜色（自动适配深色模式）
   - 使用 ColorScheme 环境变量（`@Environment(\.colorScheme)`）
   - 测试深色模式下的显示效果：
     - 检查所有文本颜色是否清晰可见
     - 检查背景色和前景色对比度
     - 检查卡片、按钮等组件的显示效果
   - 确保所有自定义颜色都支持深色模式

**重要约束：**
- 主界面使用 macOS 的侧边栏布局（NavigationSplitView）
- 导航菜单必须清晰，支持主要功能入口（学习、词书、统计、设置）
- 列表视图必须支持大量数据展示（使用 LazyVStack 或 List）
- 详情视图必须展示完整的单词信息
- 深色模式支持必须完整，所有视图适配 ColorScheme
- 所有视图应使用 Theme 样式系统，确保界面统一美观

**技术提示：**
- 使用 NavigationSplitView 的 sidebar 和 detail 参数
- 使用 @State 管理选中状态和搜索/筛选条件
- 使用 @EnvironmentObject 访问 WordRepository
- 使用 Task 和 async/await 处理异步数据加载
- 使用 LazyVStack 或 List 优化列表性能
- 使用 Theme 系统确保样式统一

## Expected Output
- **主要交付物：** 
  - 完善的主界面布局（`WordApp/Views/MainView.swift`）
  - 导航菜单组件（集成在 MainView 中）
  - 完善的列表视图（`WordApp/Views/Components/WordListView.swift`）
  - 基础详情视图（`WordApp/Views/WordDetailView.swift`）
  - 完整的 UI 框架
- **成功标准：** 
  - 主界面使用 NavigationSplitView，包含侧边栏和内容区
  - 导航菜单清晰，支持主要功能入口，有选中状态
  - 列表视图支持搜索、筛选和大量数据展示
  - 详情视图展示完整的单词信息，布局清晰
  - 所有视图支持深色模式，显示效果良好
  - 所有视图使用 Theme 样式系统，界面统一美观
- **文件位置：** 
  - `WordApp/Views/MainView.swift`（更新）
  - `WordApp/Views/Components/WordListView.swift`（更新）
  - `WordApp/Views/WordDetailView.swift`（创建或更新）

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_03_Swift_App_基础框架/Task_3_6_实现基础_UI_框架.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

