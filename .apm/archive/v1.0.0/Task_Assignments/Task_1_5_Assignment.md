---
task_ref: "Task 1.5 - 创建 Xcode 项目基础架构"
agent_assignment: "Agent_SwiftDeveloper_UI"
memory_log_path: ".apm/Memory/Phase_01_数据架构与模型设计/Task_1_5_创建_Xcode_项目基础架构.md"
execution_type: "single-step"
dependency_context: false
ad_hoc_delegation: false
---

# APM Task Assignment: 创建 Xcode 项目基础架构

## Task Reference
Implementation Plan: **Task 1.5 - 创建 Xcode 项目基础架构** assigned to **Agent_SwiftDeveloper_UI**

## Objective
创建新的 Xcode 项目，配置项目设置和目录结构，添加必要的依赖，建立可编译运行的基础框架，确保后续任务可以在实际项目中测试和验证。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **创建新的 Xcode 项目：** 
   - 使用 Xcode 创建新的 macOS App 项目
   - 项目类型：macOS App
   - 界面框架：SwiftUI
   - 最低版本：macOS 13.0
   - 项目名称：WordApp
   - 项目位置：当前工作目录（`/Users/bingooyong/00Documents/00Code/mba/`）

2. **配置项目设置：** 
   - Bundle Identifier：`com.mba.wordapp`
   - 版本号：1.0.0
   - 构建配置：Debug/Release
   - 确保项目设置正确，支持 Swift 5.9+

3. **创建目录结构：** 
   - 在 Xcode 项目中创建以下 Group（文件夹）：
     - `Models/` - 数据模型
     - `Views/` - 视图组件
     - `ViewModels/` - 视图模型
     - `Services/` - 服务层
     - `Data/` - 数据相关文件
   - 注意：`WordApp/Models/` 目录已存在（Task 1.3 创建），需要将这些文件添加到 Xcode 项目中

4. **配置 Swift Package Manager 依赖：** 
   - 添加 SQLite.swift 依赖
   - Package URL：`https://github.com/stephencelis/SQLite.swift`
   - 版本选择：最新稳定版（或指定版本，如 0.15.0）
   - 确保依赖正确添加并可以解析

5. **创建基础 App 入口：** 
   - 创建或更新 `WordAppApp.swift`（或 `WordApp.swift`）作为 App 入口
   - 显示简单的 Hello World 界面，确保项目可以编译运行
   - 示例代码：
     ```swift
     import SwiftUI
     
     @main
     struct WordAppApp: App {
         var body: some Scene {
             WindowGroup {
                 ContentView()
             }
         }
     }
     
     struct ContentView: View {
         var body: some View {
             VStack {
                 Text("MBA 考研英语背单词 App")
                     .font(.largeTitle)
                 Text("Hello, World!")
                     .font(.title)
                     .padding()
             }
             .frame(width: 400, height: 300)
         }
     }
     ```

6. **将现有模型文件添加到项目：** 
   - 将 `WordApp/Models/` 目录下的文件添加到 Xcode 项目：
     - `AnyCodable.swift`
     - `Word.swift`
     - `Tag.swift`
     - `TagTypes.swift`
   - 确保这些文件在 Xcode 项目的 Models Group 中
   - 确保文件可以正常编译（可能需要修复导入语句）

7. **验证项目可编译运行：** 
   - 在 Xcode 中构建项目（⌘+B），确保没有编译错误
   - 运行项目（⌘+R），确保可以在模拟器或真机上运行
   - 验证基础界面可以正常显示
   - 如果模型文件有编译错误，需要修复（主要是确保导入语句正确）

**重要约束：**
- 项目必须可以成功编译运行
- 必须确保所有目录结构清晰，符合后续开发需求
- SQLite.swift 依赖必须正确配置
- 现有的模型文件（Task 1.3 创建）必须添加到项目中并可以编译

**注意事项：**
- 如果 `WordApp/Models/` 目录下的文件已经存在，需要将它们添加到 Xcode 项目中（通过 "Add Files to WordApp" 或拖拽）
- 确保模型文件的导入语句正确（如 `import Foundation`）
- 如果模型文件有编译错误，需要修复以确保项目可以编译

## Expected Output
- **主要交付物：** 
  - Xcode 项目文件（`WordApp.xcodeproj`）
  - 项目目录结构（Models/, Views/, ViewModels/, Services/, Data/）
  - Swift Package Manager 依赖配置（SQLite.swift）
  - 可编译运行的 Hello World 基础 App
- **成功标准：** 
  - 项目可以成功编译（无编译错误）
  - 项目可以运行并显示基础界面
  - 所有目录结构已创建
  - SQLite.swift 依赖已正确添加
  - 现有模型文件已添加到项目中并可以编译
- **文件位置：** 
  - `WordApp.xcodeproj`
  - `WordApp/WordAppApp.swift`（或类似的主入口文件）
  - `WordApp/ContentView.swift`（或类似的内容视图）

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_01_数据架构与模型设计/Task_1_5_创建_Xcode_项目基础架构.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

