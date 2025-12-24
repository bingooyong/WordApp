---
task_ref: "Task 10.16 - 优化词书创建界面"
agent_assignment: "Agent_SwiftDeveloper_UI"
memory_log_path: ".apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_16_优化词书创建界面.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 优化词书创建界面

## Task Reference
Implementation Plan: **Task 10.16 - 优化词书创建界面** assigned to **Agent_SwiftDeveloper_UI**

## Context from Dependencies
This task depends on Task 10.14 Output (增强的单词搜索功能) implemented by Agent_SwiftDeveloper_UI and Task 10.15 Output (直接导入单词功能) implemented by Agent_SwiftDeveloper_Data:

**Integration Steps (complete in one response):**
1. Read `WordApp/Services/EnhancedWordSearchService.swift` to understand the enhanced search functionality
2. Review `WordApp/Views/Components/TagFilterPanel.swift` to understand the tag filter panel component
3. Examine `WordApp/Services/WordImportService.swift` to understand the word import service and its methods
4. Study `WordApp/Views/CreateDeckView.swift` to understand the current deck creation interface structure
5. Review the import result data model (WordImportResult) to understand import result structure

**Producer Output Summary:**
- **EnhancedWordSearchService (Task 10.14):** Enhanced word search functionality:
  - `searchWordsWithFilters(query:tags:masteryStatus:)` - Search words with multiple filters
  - `TagFilterPanel` component - Tag filter panel with mastery status, year, and source filters
  - Integration with WordRepository for database queries
  - Real-time search with debounce mechanism
- **WordImportService (Task 10.15):** Direct word import functionality:
  - `WordImportService` - Word list parsing, validation, and normalization
  - `importWordsToDeck(deckId:text:)` - Complete import workflow
  - `WordImportResult` - Import result data model (successCount, failureCount, invalidWords)
  - `DeckService.addWordsToDeckFromList()` - Batch add words to deck

**Integration Requirements:**
- Integrate TagFilterPanel into CreateDeckView for search mode
- Integrate WordImportService into CreateDeckView for import mode
- Create mode switching UI (SegmentedControl or TabView)
- Maintain deck name and description input in both modes
- Unify the word addition logic (both modes use DeckService.addWordsToDeck)
- Display import results (success/failure counts, invalid words list)

**User Clarification Protocol:**
If the UI integration is ambiguous after completing integration steps, ask User about:
- Preferred mode switching UI component (SegmentedControl vs TabView)
- Whether to show import preview before confirmation
- Layout preferences for the unified interface

## Objective
优化词书创建界面，整合搜索和导入功能，提供更好的用户体验。

## Detailed Instructions
完成以下所有子任务：

1. **重新设计词书创建界面：**
   - 更新 `WordApp/Views/CreateDeckView.swift`
   - 添加模式切换功能（搜索添加/直接导入）
   - 保持词书名称和描述输入区域在两种模式下都显示
   - 使用清晰的布局，确保界面易用

2. **实现模式切换：**
   - 使用 SegmentedControl 或 TabView 实现模式切换
   - 模式选项：
     - "搜索添加" - 使用增强搜索功能添加单词
     - "直接导入" - 使用文本导入功能添加单词
   - 切换模式时，保持词书名称和描述输入的值
   - 切换模式时，清空当前选择的单词列表（可选）

3. **集成搜索功能：**
   - 在搜索模式下，显示以下组件：
     - 搜索框（TextField）- 输入关键词搜索
     - 标签筛选面板（TagFilterPanel）- 按掌握程度、年份、来源筛选
     - 单词列表（List）- 显示筛选后的单词，支持多选
     - 已选单词统计 - 显示已选择的单词数量
     - "添加到词书"按钮 - 将选中的单词添加到词书
   - 使用 EnhancedWordSearchService 进行搜索和筛选
   - 实现实时搜索（使用防抖机制）
   - 支持多选单词（使用 Toggle 或 Checkbox）

4. **集成导入功能：**
   - 在直接导入模式下，显示以下组件：
     - 文本输入框（TextEditor）- 输入单词列表（支持多行）
     - 导入按钮 - 触发导入操作
     - 预览列表（可选）- 显示将要添加的单词列表
     - 导入结果 - 显示成功数量、失败数量、不存在的单词列表
   - 使用 WordImportService 进行导入
   - 显示导入进度（使用 ProgressView）
   - 显示导入结果（使用 Alert 或 Sheet）

5. **优化布局：**
   - 使用 CardView 组织界面元素
   - 词书信息区域（名称、描述）- 始终显示在顶部
   - 模式切换区域 - 显示在词书信息下方
   - 内容区域 - 根据模式显示不同的内容（搜索或导入）
   - 操作按钮区域 - 显示在底部（创建词书按钮）
   - 确保布局清晰、响应式，支持深色模式

6. **实现统一的添加逻辑：**
   - 无论是搜索添加还是直接导入，最终都调用相同的添加方法
   - 使用 DeckService.addWordsToDeck() 或 addWordsToDeckFromList() 方法
   - 统一处理添加结果（成功/失败提示）
   - 添加成功后，更新已选单词列表或显示成功提示

7. **优化用户体验：**
   - 添加加载状态：
     - 搜索时显示加载指示器
     - 导入时显示进度条
   - 错误提示：
     - 搜索失败时显示错误信息
     - 导入失败时显示详细错误信息（不存在的单词列表）
   - 成功反馈：
     - 添加成功后显示成功提示
     - 更新界面状态（清空选择或显示结果）
   - 确保操作流畅，响应及时

8. **支持深色模式：**
   - 确保所有界面元素在深色模式下正确显示
   - 使用 Theme 系统确保颜色一致性
   - 测试深色模式下的显示效果

**重要设计注意事项：**
- **术语统一：** 统一使用"词书"（Deck），不使用"单词本"
- **模式切换：** 使用清晰的 UI 组件（SegmentedControl 或 TabView）切换模式
- **统一逻辑：** 两种模式最终都调用相同的添加方法，确保一致性
- **用户体验：** 提供清晰的反馈（加载状态、错误提示、成功反馈）

## Expected Output
- **主要文件：**
  - 更新了 `WordApp/Views/CreateDeckView.swift` - 优化的词书创建界面
- **功能特性：**
  - 模式切换功能（搜索添加/直接导入）
  - 搜索模式集成（搜索框、标签筛选、单词列表、多选）
  - 导入模式集成（文本输入、导入按钮、预览、结果）
  - 统一的添加逻辑
  - 优化的布局和用户体验
  - 深色模式支持
- **成功标准：**
  - 代码可以编译运行
  - 可以切换搜索和导入模式
  - 搜索功能正常工作（实时搜索、标签筛选、多选）
  - 导入功能正常工作（文本解析、验证、批量添加）
  - 界面布局清晰，用户体验良好
  - 深色模式正确显示

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_16_优化词书创建界面.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

