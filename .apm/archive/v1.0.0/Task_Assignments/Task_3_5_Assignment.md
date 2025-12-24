---
task_ref: "Task 3.5 - 搭建 MVVM 基础架构"
agent_assignment: "Agent_SwiftDeveloper_UI"
memory_log_path: ".apm/Memory/Phase_03_Swift_App_基础框架/Task_3_5_搭建_MVVM_基础架构.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 搭建 MVVM 基础架构

## Task Reference
Implementation Plan: **Task 3.5 - 搭建 MVVM 基础架构** assigned to **Agent_SwiftDeveloper_UI**

## Context from Dependencies
基于 Task 3.4 的 Repository 层输出，使用以下关键资源：

**Task 3.4 输出参考（Agent_SwiftDeveloper_Data）：**
- WordRepository 协议：`WordApp/Services/WordRepository.swift`
- WordRepositoryImpl 实现类：封装 DatabaseService，提供数据访问接口
- 查询接口：
  - `getAllWords()`, `getWord(id:)`, `searchWords(query:)`
  - `getWordsByTags(tags:)`, `getWordsByYear(_:)`, `getWordsByQuestionType(_:)`
  - `getMasteredWords()`, `getUnmasteredWords()`
  - `getWords(limit:offset:)` - 分页查询
- MockWordRepository 类：用于单元测试

**集成要点：**
- ViewModel 需要使用 WordRepository 获取数据
- ViewModel 必须遵循 ObservableObject 协议
- 导航管理使用 NavigationStack（macOS 13+）
- 基础组件必须可复用，遵循 SwiftUI 最佳实践
- 主题样式必须支持深色模式

## Objective
搭建 MVVM 架构基础，创建 ViewModel 基类、导航管理、基础 UI 组件、主题样式管理和 App 主入口。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **创建基础 ViewModel 协议：** 
   - 在 `WordApp/ViewModels/` 目录下创建 `BaseViewModel.swift` 文件
   - 创建 BaseViewModel 协议，遵循 ObservableObject
   - 提供通用属性：
     - `@Published var isLoading: Bool = false` - 加载状态
     - `@Published var errorMessage: String?` - 错误信息
     - `@Published var error: Error?` - 错误对象
   - 提供通用方法：
     - `func handleError(_ error: Error)` - 错误处理方法
     - `func clearError()` - 清除错误
   - 创建 BaseViewModel 基类（可选），所有 ViewModel 继承此类
   - 添加文档注释说明使用方式

2. **实现导航管理：** 
   - 在 `WordApp/Services/` 或 `WordApp/ViewModels/` 目录下创建 `NavigationCoordinator.swift`
   - 创建 NavigationCoordinator 类，管理导航状态
   - 使用 NavigationStack（macOS 13+）或 NavigationView（兼容旧版本）
   - 定义路由枚举（如 `enum AppRoute { case learning, wordList, statistics, settings }`）
   - 实现导航方法：
     - `func navigate(to route: AppRoute)` - 导航到指定路由
     - `func navigateBack()` - 返回上一页
   - 支持参数传递（通过路由关联的参数）
   - 使用 @Published 属性管理当前路由状态

3. **创建基础 View 组件：** 
   - 在 `WordApp/Views/Components/` 目录下创建可复用的 UI 组件：
     - **CardView：** 创建 `CardView.swift`
       - 通用的卡片容器组件
       - 支持自定义内容、样式、圆角、阴影
       - 遵循 SwiftUI 组件设计模式
     - **ButtonView：** 创建 `ButtonView.swift`（可选，或使用系统 Button）
       - 自定义按钮样式
       - 支持主要、次要、危险等样式变体
     - **ListView：** 创建 `WordListView.swift`（单词列表组件）
       - 使用 LazyVStack 或 List 展示单词列表
       - 支持搜索和筛选
       - 可复用的列表项组件
   - 所有组件支持自定义样式，遵循 SwiftUI 最佳实践
   - 添加文档注释和示例用法

4. **实现主题和样式管理：** 
   - 在 `WordApp/Services/` 或 `WordApp/ViewModels/` 目录下创建 `Theme.swift` 文件
   - 创建 Theme 管理器：
     - 定义颜色常量（主色、次色、背景色、文本色等）
     - 定义字体常量（标题、正文、小字等）
     - 定义布局常量（间距、圆角、阴影等）
   - 支持深色模式适配：
     - 使用 SwiftUI 的 ColorScheme 环境变量
     - 为浅色和深色模式定义不同的颜色值
     - 使用 `@Environment(\.colorScheme)` 获取当前模式
   - 创建 Theme 结构体或枚举，包含所有样式定义
   - 创建扩展方法，方便在 View 中使用（如 `Theme.primaryColor`）

5. **创建 App 主入口：** 
   - 检查并更新 `WordApp/WordAppApp.swift` 文件（Task 1.5 已创建）
   - 初始化依赖：
     - 初始化 DatabaseService：`DatabaseService.shared.initialize()`
     - 创建 WordRepository 实例：`let repository = WordRepositoryImpl()`
   - 设置依赖注入（使用 @StateObject 或环境对象）：
     - 将 WordRepository 注入到环境中（使用 `.environmentObject()`）
     - 将 NavigationCoordinator 注入到环境中
   - 设置根视图和导航：
     - 创建根视图（如 MainView 或 ContentView）
     - 配置 NavigationStack 或 NavigationView
     - 设置窗口样式和默认大小
   - 确保 App 可以正常启动并显示基础界面

**重要约束：**
- ViewModel 必须遵循 ObservableObject 协议
- 导航管理使用 NavigationStack（macOS 13+）或 NavigationView（兼容旧版本）
- 基础组件必须可复用，遵循 SwiftUI 最佳实践
- 主题样式必须支持深色模式
- 所有组件和样式应该遵循 macOS 设计规范

**技术提示：**
- 使用 @Published 属性包装器使 ViewModel 可观察
- 使用 @EnvironmentObject 在 View 中访问共享对象
- 使用 @StateObject 创建 ViewModel 实例
- 使用 ColorScheme 环境变量适配深色模式
- 使用 NavigationStack 的 path 绑定管理导航状态
- 遵循 SwiftUI 的声明式编程模式

## Expected Output
- **主要交付物：** 
  - MVVM 架构基础文件：
    - `WordApp/ViewModels/BaseViewModel.swift` - ViewModel 基类
    - `WordApp/Services/NavigationCoordinator.swift` - 导航管理
    - `WordApp/Views/Components/CardView.swift` - 卡片组件
    - `WordApp/Views/Components/WordListView.swift` - 列表组件
    - `WordApp/Services/Theme.swift` - 主题样式管理
    - `WordApp/WordAppApp.swift` - App 主入口（更新）
  - 可复用的 UI 组件库
  - 统一的主题和样式系统
- **成功标准：** 
  - BaseViewModel 协议和基类已创建，提供通用属性和方法
  - NavigationCoordinator 可以管理导航状态和路由
  - 基础 UI 组件可复用，遵循 SwiftUI 最佳实践
  - 主题样式系统支持深色模式
  - App 主入口正确初始化依赖并可以正常启动
  - 所有组件在 Xcode 项目中可以正常编译
- **文件位置：** 
  - `WordApp/ViewModels/BaseViewModel.swift`
  - `WordApp/Services/NavigationCoordinator.swift`
  - `WordApp/Views/Components/`（组件目录）
  - `WordApp/Services/Theme.swift`
  - `WordApp/WordAppApp.swift`

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_03_Swift_App_基础框架/Task_3_5_搭建_MVVM_基础架构.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

