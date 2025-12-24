```markdown
---
task_ref: "Task 6.2 - 实现 `LifelongWordListView` 明细页"
agent_assignment: "Agent_UIDesigner"
memory_log_path: ".apm/Memory/Phase_06_终身词库功能/Task_6_2_Implement_LifelongWordListView.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现 `LifelongWordListView` 明细页

## Task Reference
Implementation Plan: **Task 6.2 - 实现 `LifelongWordListView` 明细页** assigned to **Agent_UIDesigner**

## Context from Dependencies
This task depends on Task 6.1 output (LifelongWordService created) by Agent_ServiceDeveloper_Core:

**Integration Steps (complete in one response):**
1. Read `WordApp/Services/LifelongWordService.swift` to understand the service interface and methods
2. Review `WordApp/Models/LifelongWord.swift` to understand the data model structure
3. Study existing list views (e.g., `DeckWordListView`, `DailyWordListView`) to understand the UI patterns
4. Examine `WordApp/Views/StudyDashboardView.swift` to understand the navigation context

**Producer Output Summary:**
- `LifelongWordService`: Provides CRUD methods and aggregation queries (`getLifelongWordsByDate()`, `updateLifelongWord(_:)`, `deleteLifelongWord(_:)`, `resetLifelongWord(_:)`)
- `LifelongWord` Model: Contains `wordId`, `source`, `status` (0-见过, 1-学过, 2-记住), `interactionCount`, `firstSeenAt`, `lastActiveAt` fields
- Service Methods: Support querying, updating, deleting, and resetting lifelong words

**Integration Requirements:**
- Must use `LifelongWordService` to fetch and display lifelong words
- Must display "见过/学过/记住" statistics at the top
- Must show words in reverse chronological order (by date), grouped by date
- Must implement edit, reset, and delete operations
- Must implement search functionality within the lifelong word library

**User Clarification Protocol:**
If the UI integration pattern or the operation requirements are unclear, ask the User for clarification.

## Objective
创建终身词库明细页，展示"见过/学过/记住"的统计数据和按日期倒序排列的单词流，支持编辑、重置、删除和搜索功能。

## Detailed Instructions
Complete all items in one response:

1. **创建明细页视图:** 创建 `WordApp/Views/LifelongWordListView.swift` 文件：
   - 顶部展示"见过/学过/记住"的巨型数字，使用视觉冲击力强的设计
   - 下方是按日期倒序排列的单词流，使用分组显示（按日期分组）
   - 使用 `LifelongWordService` 获取数据
   - 参考万词王风格，使用现代化设计

2. **实现操作功能:** 实现右键或侧滑支持：
   - 编辑详细信息
   - 重置该词记忆进度
   - 从终身词库彻底删除
   - 实现搜索功能，支持在终身词库内进行二次检索，搜索响应快速

3. **优化 UI 体验:** 优化 UI 布局和交互体验：
   - 参考万词王风格，使用现代化设计
   - 确保列表滚动流畅
   - 搜索响应快速

## Expected Output
- **Deliverables:**
  - 新建的 `WordApp/Views/LifelongWordListView.swift` 文件，包含完整的明细页视图
  - 顶部统计区域，展示"见过/学过/记住"的巨型数字
  - 按日期倒序排列的单词流列表
  - 操作功能：编辑、重置、删除和搜索

- **Success criteria:**
  - 顶部展示"见过/学过/记住"的巨型数字，使用视觉冲击力强的设计
  - 下方按日期倒序排列的单词流，使用分组显示（按日期分组）
  - 实现右键或侧滑支持：编辑详细信息、重置该词记忆进度、从终身词库彻底删除
  - 实现搜索功能，支持在终身词库内进行二次检索，搜索响应快速
  - 参考万词王风格，使用现代化设计，确保列表滚动流畅

- **File locations:**
  - `WordApp/Views/LifelongWordListView.swift` (新建)

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_06_终身词库功能/Task_6_2_Implement_LifelongWordListView.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.
```

