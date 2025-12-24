---
task_ref: "Task 4.3 - 实现导入用户界面"
agent_assignment: "Agent_IntegrationEngineer"
memory_log_path: ".apm/Memory/Phase_04_数据导入功能/Task_4_3_实现导入用户界面.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现导入用户界面

## Task Reference
Implementation Plan: **Task 4.3 - 实现导入用户界面** assigned to **Agent_IntegrationEngineer**

## Context from Dependencies
This task depends on Task 4.2 Output (database import logic) and Task 3.6 Output by Agent_SwiftDeveloper_UI (basic UI framework):

**Integration Steps (complete in one response):**
1. Read and review `WordApp/Services/DatabaseImportService.swift` to understand the database import service, including the importWords() method, ConflictResolution enum, and ImportResult structure
2. Study `WordApp/Services/JSONImportService.swift` to understand the JSON parsing service and progress callback mechanism
3. Examine `WordApp/Views/MainView.swift` and `WordApp/Views/Components/WordListView.swift` to understand the UI framework structure and component usage patterns
4. Review `WordApp/Services/Theme.swift` to understand the theme system and styling approach

**Task 4.2 Output Summary:**
- **DatabaseImportService class**: Located at `WordApp/Services/DatabaseImportService.swift`
- **Key functionality**:
  - `importWords(words: [Word], repository: WordRepository, conflictResolution: ConflictResolution, progressCallback: ProgressCallback?) -> ImportResult`
  - ConflictResolution enum: `.update` (update existing) or `.skip` (skip existing)
  - ImportResult structure: Contains totalWords, successCount, failureCount, skippedCount, updatedCount, errors, warnings, conflicts
- **Progress callback**: `(Double, String) -> Void` - Progress percentage and status description
- **Error handling**: Returns ImportResult with detailed error information

**Task 3.6 Output Summary:**
- **MainView**: Located at `WordApp/Views/MainView.swift`, uses NavigationSplitView for macOS sidebar layout
- **UI Components**: 
  - CardView: `WordApp/Views/Components/CardView.swift` - Reusable card component
  - WordListView: `WordApp/Views/Components/WordListView.swift` - Word list component
- **Theme system**: `WordApp/Services/Theme.swift` - Theme and style management, supports dark mode
- **Navigation**: NavigationCoordinator for navigation management

**Integration Requirements:**
- Import view should integrate JSONImportService and DatabaseImportService
- File selection should use NSOpenPanel (macOS file picker)
- Progress display should use ProgressView and show real-time progress
- Import results should be clearly displayed (success/failure statistics, error list)
- Import history should be persisted (UserDefaults or database)

**Usage Patterns:**
- Call JSONImportService.importFromFile() to parse JSON
- Call DatabaseImportService.importWords() to import to database
- Use progress callbacks to update UI progress
- Display ImportResult with statistics and error information
- Store import history for future reference

**Constraints/Limitations:**
- NSOpenPanel must be used for file selection (macOS standard)
- ProgressView must show real-time progress updates
- Import results must be user-friendly (Chinese error messages)
- Import history must be persistent across app launches

## Objective
实现数据导入的用户界面，提供文件选择、导入选项、进度显示和结果展示功能，提升用户体验。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **创建导入视图：** 
   - 在 `WordApp/Views/` 目录下创建 `ImportView.swift` 文件
   - 创建 ImportView 结构体，遵循 View 协议
   - 包含以下 UI 元素：
     - **文件选择区域：** 显示选中的文件路径，提供"选择文件"按钮
     - **导入选项：** 使用 Picker 或 SegmentedControl 选择冲突处理策略（更新/跳过）
     - **导入按钮：** 主要操作按钮，触发导入流程
     - **状态显示区域：** 显示当前导入状态（未开始/解析中/导入中/完成）
   - 使用 SwiftUI 布局，使用 CardView 和 Theme 样式系统
   - 使用 @State 管理视图状态（选中的文件路径、冲突处理策略、导入状态等）

2. **实现文件选择功能：** 
   - 使用 NSOpenPanel 实现文件选择功能：
     - 创建 NSOpenPanel 实例
     - 设置文件类型过滤（只显示 .json 文件）
     - 设置允许的文件类型（["json"]）
     - 设置标题和提示信息
   - 在按钮点击时显示文件选择对话框：
     - 使用 `NSOpenPanel().runModal()` 或 `beginSheetModal(for:completionHandler:)`
     - 处理用户选择（确认或取消）
     - 获取选中的文件路径
   - 显示选中的文件路径：
     - 使用 Text 或 Label 显示文件路径
     - 如果未选择文件，显示提示信息
   - 支持拖拽文件到视图（可选，使用 `.onDrop` modifier）

3. **实现导入进度显示：** 
   - 使用 ProgressView 显示导入进度：
     - 显示进度条（0.0-1.0）
     - 显示进度百分比（如 "50%"）
     - 显示当前状态描述（如 "导入中..."）
   - 集成进度回调：
     - 在导入过程中，使用 Task 4.1 和 Task 4.2 的进度回调更新 UI
     - 显示不同阶段的进度（解析中、导入中、完成）
   - 实现进度状态管理：
     - 使用 @State 变量管理当前进度（0.0-1.0）
     - 使用 @State 变量管理当前状态描述
     - 在导入开始时重置进度，在导入过程中更新进度
   - 使用异步任务处理导入流程：
     - 使用 Task 和 async/await 处理异步导入
     - 在后台线程执行导入，在主线程更新 UI

4. **实现导入结果展示：** 
   - 显示导入结果统计：
     - 成功数量（successCount）
     - 失败数量（failureCount）
     - 跳过数量（skippedCount）
     - 更新数量（updatedCount）
     - 总单词数（totalWords）
   - 展示错误列表（如有错误）：
     - 使用 List 或 ScrollView 显示错误信息
     - 每个错误显示错误描述（使用 ImportError 的 errorDescription）
     - 使用 Alert 或 Sheet 展示详细错误信息
   - 展示警告信息（如有警告）：
     - 显示警告数量
     - 使用 List 显示警告列表
     - 警告信息使用不同的样式（如黄色提示）
   - 展示冲突信息（如有冲突）：
     - 显示冲突数量
     - 显示冲突的单词列表
   - 使用 CardView 组织结果信息，提升可读性

5. **添加导入历史记录：** 
   - 实现导入历史记录功能：
     - 创建 ImportHistory 结构体，包含：
       - 导入时间（timestamp）
       - 文件路径（filePath）
       - 导入结果（ImportResult）
     - 在导入完成后，将历史记录添加到历史列表
   - 持久化存储：
     - 使用 UserDefaults 存储导入历史（简单场景）
     - 或使用数据库存储（如果需要复杂查询）
     - 历史记录应包含：时间、文件路径、成功数量、失败数量
   - 在界面中展示历史记录：
     - 在 ImportView 中添加历史记录区域
     - 使用 List 显示历史记录列表
     - 显示最近 N 条记录（如最近 10 条）
     - 支持查看历史记录的详细信息（点击查看详情）

**重要约束：**
- 文件选择使用 NSOpenPanel（macOS 文件选择器）
- 导入进度必须实时显示，使用 ProgressView
- 导入结果必须清晰展示（成功/失败统计、错误列表）
- 导入历史记录必须持久化存储
- 所有 UI 应使用 Theme 样式系统，支持深色模式

**技术提示：**
- 使用 @State 管理视图状态
- 使用 @StateObject 或 @ObservedObject 创建 ViewModel（如果需要）
- 使用 Task 和 async/await 处理异步导入
- 使用 NSOpenPanel 的 runModal() 或 beginSheetModal() 方法
- 使用 ProgressView 显示进度
- 使用 Alert 或 Sheet 显示详细错误信息
- 使用 UserDefaults 存储简单的历史记录

## Expected Output
- **主要交付物：** 
  - 导入视图（`WordApp/Views/ImportView.swift`）
  - 文件选择、进度显示、结果展示功能
  - 导入历史记录功能
- **成功标准：** 
  - ImportView 可以成功选择 JSON 文件
  - 导入进度可以实时显示
  - 导入结果可以清晰展示（统计、错误、警告、冲突）
  - 导入历史记录可以持久化存储并在界面中展示
  - 所有 UI 使用 Theme 样式系统，支持深色模式
  - 所有功能在 Xcode 项目中可以正常编译和运行
- **文件位置：** 
  - `WordApp/Views/ImportView.swift`

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_04_数据导入功能/Task_4_3_实现导入用户界面.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

