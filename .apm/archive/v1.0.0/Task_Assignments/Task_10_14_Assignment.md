---
task_ref: "Task 10.14 - 实现增强的单词搜索功能"
agent_assignment: "Agent_SwiftDeveloper_UI"
memory_log_path: ".apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_14_实现增强的单词搜索功能.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现增强的单词搜索功能

## Task Reference
Implementation Plan: **Task 10.14 - 实现增强的单词搜索功能** assigned to **Agent_SwiftDeveloper_UI**

## Context from Dependencies
基于你之前完成的工作，这个任务需要集成以下输出：

**Task 5.5 输出（词书管理功能）：**
- `WordApp/Models/Deck.swift` - Deck 数据模型
- `WordApp/Services/DeckService.swift` - 词书管理服务（包含 createDeck, getAllDecks, getDeckWords, addWordsToDeck 等方法）
- `WordApp/Views/CreateDeckView.swift` - 创建词书界面
- 数据库 Schema：`decks` 表和 `word_decks` 关联表

**Task 3.7 输出（增强单词列表搜索功能）：**
- `WordApp/Views/Components/WordListView.swift` - 增强的单词列表视图
- `WordApp/Views/Components/TagFilterView.swift` - 标签筛选视图组件
- `WordApp/Services/WordRepository.swift` - Repository 层，包含 `getWordsByTags()`, `getWordsByYear()`, `getWordsByQuestionType()`, `searchWords()` 等方法
- FilterOptions 结构体，支持多选标签筛选

**集成要点：**
- 可以使用 WordRepository 的现有查询方法进行标签筛选
- 可以使用 TagFilterView 组件作为基础，创建新的 TagFilterPanel
- 需要扩展 WordRepository 添加掌握程度筛选支持
- 需要集成到 CreateDeckView 中，支持在创建词书时使用增强搜索功能

## Objective
实现增强的单词搜索功能，支持按标签筛选（掌握程度、考试年份、来源），支持组合筛选和实时搜索。

## Detailed Instructions
完成以下所有子任务：

1. **扩展WordRepository：**
   - 在 `WordApp/Services/WordRepository.swift` 中添加 `searchWordsWithFilters(query:tags:masteryStatus:)` 方法
   - 方法签名：`func searchWordsWithFilters(query: String?, tags: [String: [String]]?, masteryStatus: Bool?) throws -> [Word]`
   - 支持多标签组合查询（使用现有的 `getWordsByTags()` 方法）
   - 支持掌握程度筛选（使用 `is_mastered` 字段）
   - 支持文本搜索（使用现有的 `searchWords()` 方法）
   - 组合所有筛选条件，使用 AND 逻辑

2. **创建增强的单词搜索服务：**
   - 创建 `WordApp/Services/EnhancedWordSearchService.swift` 文件
   - 实现标签筛选、组合筛选、实时搜索功能
   - 封装 WordRepository 的查询方法，提供更高级的搜索接口
   - 实现搜索结果的缓存机制（可选，提升性能）

3. **实现标签筛选逻辑：**
   - 实现 `filterByTags(words:tags:)` 方法，按标签筛选单词（year、question_type）
   - 使用 WordRepository.getWordsByTags() 方法
   - 支持多标签组合筛选（AND 逻辑）

4. **实现掌握程度筛选：**
   - 实现 `filterByMasteryStatus(words:isMastered:)` 方法，按掌握程度筛选单词
   - 使用 WordRepository.getMasteredWords() 或 getUnmasteredWords() 方法
   - 支持查询已掌握（isMastered = true）或未掌握（isMastered = false）的单词

5. **创建标签筛选面板组件：**
   - 创建 `WordApp/Views/Components/TagFilterPanel.swift` 文件
   - 参考 Task 3.7 的 TagFilterView 组件设计
   - 提供掌握程度单选选项（全部/已掌握/未掌握）
   - 提供年份多选选项（2010-2025等）
   - 提供来源多选选项（阅读、翻译、完型填空等）
   - 使用清晰的 UI 布局，支持深色模式

6. **集成到词书创建界面：**
   - 更新 `WordApp/Views/CreateDeckView.swift`
   - 添加标签筛选面板（TagFilterPanel）
   - 集成搜索功能，在搜索框中输入关键词时实时应用标签筛选
   - 显示筛选后的单词列表，支持多选单词添加到词书
   - 显示筛选结果统计（如"找到 50 个单词"）

7. **实现实时搜索：**
   - 在搜索框中输入关键词时，实时应用标签筛选
   - 使用 `@State` 和 `onChange` 监听搜索词和筛选条件变化
   - 使用 Task 和 async/await 异步查询
   - 实现防抖机制（延迟 300ms 后执行查询），参考 Task 3.7 的实现
   - 更新单词列表显示

8. **实现组合筛选：**
   - 支持同时应用多个标签条件（掌握程度 + 年份 + 来源）
   - 使用 AND 逻辑组合筛选结果
   - 确保所有筛选条件都正确应用
   - 显示当前应用的筛选条件（如"已掌握 | 2018年 | 阅读"）

**重要设计注意事项：**
- **术语统一：** 统一使用"词书"（Deck），不使用"单词本"
- **标签系统：** 使用现有的标签系统（tags字段），支持year和question_type标签
- **掌握程度筛选：** 使用is_mastered字段进行筛选
- **性能优化：** 使用防抖机制和缓存机制优化搜索性能

## Expected Output
- **主要文件：**
  - `WordApp/Services/EnhancedWordSearchService.swift` - 增强的单词搜索服务
  - `WordApp/Views/Components/TagFilterPanel.swift` - 标签筛选面板组件
  - 更新了 `WordApp/Services/WordRepository.swift` - 添加 searchWordsWithFilters 方法
  - 更新了 `WordApp/Views/CreateDeckView.swift` - 集成标签筛选和搜索功能
- **功能特性：**
  - 按标签筛选功能（掌握程度、年份、来源）
  - 组合筛选功能（同时应用多个标签条件）
  - 实时搜索功能（输入关键词时实时筛选）
  - 标签筛选面板组件（清晰的 UI 界面）
  - 集成到词书创建界面（支持在创建词书时使用增强搜索）
- **成功标准：**
  - 代码可以编译运行
  - 可以按掌握程度、年份、来源筛选单词
  - 可以组合多个筛选条件
  - 实时搜索功能正常工作
  - 筛选结果正确显示，支持多选添加到词书

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_14_实现增强的单词搜索功能.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

