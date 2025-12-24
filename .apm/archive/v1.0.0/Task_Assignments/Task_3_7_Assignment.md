---
task_ref: "Task 3.7 - 增强单词列表搜索功能"
agent_assignment: "Agent_SwiftDeveloper_UI"
memory_log_path: ".apm/Memory/Phase_03_Swift_App_基础框架/Task_3_7_增强单词列表搜索功能.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 增强单词列表搜索功能

## Task Reference
Implementation Plan: **Task 3.7 - 增强单词列表搜索功能** assigned to **Agent_SwiftDeveloper_UI**

## Context from Dependencies
基于 Task 3.6 的基础 UI 框架和 Task 3.4 的 Repository 层，使用以下关键资源：

**Task 3.6 输出参考：**
- WordListView：`WordApp/Views/Components/WordListView.swift` - 单词列表视图组件
- 当前实现：支持基本的搜索和筛选（按年份、题型、难度），但基于内存中的单词列表筛选
- MainView：`WordApp/Views/MainView.swift` - 主界面
- Theme：`WordApp/Services/Theme.swift` - 主题样式系统

**Task 3.4 输出参考：**
- WordRepository：`WordApp/Services/WordRepository.swift` - 数据访问抽象层
- 提供以下查询方法：
  - `getWordsByYear(_ year: Int) throws -> [Word]` - 按年份查询
  - `getWordsByQuestionType(_ type: String) throws -> [Word]` - 按题型查询
  - `getWordsByTags(tags: [String: [String]]) throws -> [Word]` - 多维度标签查询
  - `searchWords(query: String) throws -> [Word]` - 按单词名称搜索

**当前实现分析：**
- WordListView 已有基本的筛选功能（FilterOptions），但基于内存筛选
- 需要改为使用 Repository 的查询方法，直接从数据库查询
- 需要增强搜索功能，支持实时搜索和组合搜索

**集成要点：**
- 搜索功能需要使用 Repository 的查询方法，而不是内存筛选
- 标签筛选需要使用 getWordsByTags 方法，支持组合查询
- 实时搜索需要优化性能，使用防抖机制
- 搜索界面需要清晰易用，支持多维度筛选

## Objective
增强单词列表的搜索和筛选功能，支持按年份、题型等标签进行搜索和筛选，提升单词查找效率。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **增强单词列表搜索功能：** 
   - 在 WordListView 中添加标签搜索功能：
     - **按年份搜索：** 使用 `WordRepository.getWordsByYear(_:)` 方法
       - 当用户选择年份时，调用 Repository 查询对应年份的单词
       - 支持选择多个年份（使用多选或组合查询）
     - **按题型搜索：** 使用 `WordRepository.getWordsByQuestionType(_:)` 方法
       - 当用户选择题型时，调用 Repository 查询对应题型的单词
       - 支持选择多个题型（使用多选或组合查询）
     - **组合搜索：** 使用 `WordRepository.getWordsByTags(_:)` 方法
       - 支持年份+题型+难度的组合查询
       - 构建 tags 字典，调用 getWordsByTags 方法
       - 示例：`["year": ["2018", "2019"], "question_type": ["reading"]]`
   - 更新 WordListView 实现：
     - 将内存筛选改为 Repository 查询
     - 使用 `@State` 管理查询条件（年份、题型、难度等）
     - 使用 Task 和 async/await 异步查询
     - 在查询条件变化时重新查询数据库
   - 保留文本搜索功能：
     - 使用 `WordRepository.searchWords(query:)` 方法
     - 或使用内存筛选（在查询结果中筛选）

2. **实现标签筛选界面：** 
   - 创建标签筛选界面：
     - 显示可用标签（年份列表、题型列表、难度列表等）
     - 支持多选（使用 Toggle 或 Checkbox）
     - 使用 Picker 或 List 展示
   - 实现年份筛选器：
     - 从数据库查询所有可用的年份（查询 word_tags 表，tag_type = "year"）
     - 使用 Picker 或 List 显示年份列表（2010-2025）
     - 支持多选（使用 Set<Int> 存储选中的年份）
   - 实现题型筛选器：
     - 从数据库查询所有可用的题型（查询 word_tags 表，tag_type = "question_type"）
     - 使用 Picker 或 List 显示题型列表（reading, translation, cloze 等）
     - 支持多选（使用 Set<String> 存储选中的题型）
   - 实现难度筛选器：
     - 从数据库查询所有可用的难度（查询 word_tags 表，tag_type = "difficulty"）
     - 使用 Picker 或 List 显示难度列表（easy, medium, hard）
     - 支持多选（使用 Set<String> 存储选中的难度）
   - 集成到 WordListView：
     - 在筛选栏中显示标签筛选器
     - 使用 Sheet 或 Popover 显示详细的筛选选项
     - 支持清除所有筛选条件

3. **实现实时搜索：** 
   - 实现实时搜索功能：
     - 输入搜索词或选择标签时立即更新列表
     - 使用 `@State` 和 `onChange` 监听变化
     - 使用 Task 和 async/await 异步查询
   - 优化搜索性能：
     - 使用防抖（debounce）减少频繁查询
     - 实现搜索防抖逻辑（延迟 300-500ms 后执行查询）
     - 使用 `Task.sleep` 或 Combine 的 `debounce` 操作符
   - 显示搜索状态：
     - 显示加载状态（使用 ProgressView）
     - 显示搜索结果数量
     - 显示空状态（无结果时显示提示）

4. **实现搜索历史（可选）：** 
   - 实现搜索历史功能：
     - 记录最近搜索的关键词和标签组合
     - 使用 UserDefaults 存储搜索历史
     - 支持快速重复搜索
   - 创建搜索历史界面：
     - 在搜索栏下方显示最近搜索记录
     - 点击历史记录快速应用搜索条件
     - 支持清除搜索历史
   - 存储搜索历史：
     - 使用 JSON 序列化存储搜索历史
     - 限制历史记录数量（最多 10-20 条）
     - 按时间排序（最新的在前）

5. **优化搜索性能：** 
   - 优化搜索性能：
     - 使用防抖（debounce）减少频繁查询
     - 缓存搜索结果（使用 @State 缓存）
     - 优化数据库查询（使用索引，避免全表扫描）
   - 实现搜索缓存：
     - 缓存常用查询结果（如"2018年"、"reading"等）
     - 使用字典缓存（key: 查询条件，value: 查询结果）
     - 设置缓存过期时间（如 5 分钟）
   - 优化查询性能：
     - 确保数据库索引正确（word_tags 表的索引）
     - 使用批量查询（一次查询多个条件）
     - 避免重复查询（检查查询条件是否变化）

6. **更新 MainView 集成：** 
   - 更新 MainView 中的单词列表视图：
     - 确保使用增强后的 WordListView
     - 传递 WordRepository 实例（使用 @EnvironmentObject）
     - 支持标签搜索和筛选
   - 测试搜索功能：
     - 测试按年份搜索（2018年、2019年等）
     - 测试按题型搜索（reading、translation 等）
     - 测试组合搜索（年份+题型+难度）
     - 测试文本搜索（单词名称、释义）

**技术实现：**
- 使用 WordRepository 的查询方法，而不是内存筛选
- 使用 @State 管理查询条件和搜索结果
- 使用 Task 和 async/await 处理异步查询
- 使用防抖机制优化搜索性能
- 使用缓存机制减少重复查询
- 使用 Theme 系统确保样式一致性

**设计决策：**
- 搜索方式：使用 Repository 查询，直接从数据库查询，而不是内存筛选
- 标签筛选：支持多选，使用 Set 存储选中的标签值
- 实时搜索：使用防抖机制，延迟 300-500ms 后执行查询
- 搜索缓存：缓存常用查询结果，提升响应速度
- 搜索历史：可选功能，使用 UserDefaults 存储

**特殊处理：**
- 查询条件变化：监听查询条件变化，自动重新查询
- 防抖机制：使用 Task.sleep 或 Combine debounce 实现防抖
- 缓存失效：查询条件变化时清除缓存
- 错误处理：查询失败时显示错误提示，允许重试
- 空状态处理：无结果时显示友好的空状态提示

## Expected Output
- **主要交付物：** 
  - 更新的 `WordApp/Views/Components/WordListView.swift` - 增强的单词列表视图
  - 标签筛选界面组件（可选独立组件）
  - 搜索历史功能（可选）
- **成功标准：** 
  - 按年份搜索功能正常，使用 Repository.getWordsByYear() 方法
  - 按题型搜索功能正常，使用 Repository.getWordsByQuestionType() 方法
  - 组合搜索功能正常，使用 Repository.getWordsByTags() 方法
  - 实时搜索功能正常，支持防抖优化
  - 搜索性能优化，响应速度 < 100ms（有缓存时）
  - 所有功能支持深色模式（通过 Theme 系统）
- **文件位置：** 
  - 主要更新：`WordApp/Views/Components/WordListView.swift`
  - 可选文件：`WordApp/Views/Components/TagFilterView.swift`（如果创建独立组件）

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_03_Swift_App_基础框架/Task_3_7_增强单词列表搜索功能.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

