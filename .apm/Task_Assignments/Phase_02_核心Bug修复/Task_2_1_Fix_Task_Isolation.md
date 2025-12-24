```markdown
---
task_ref: "Task 2.1 - 修复 `LearningQueueService` 任务隔离逻辑"
agent_assignment: "Agent_ServiceDeveloper_LearningQueue"
memory_log_path: ".apm/Memory/Phase_02_核心Bug修复/Task_2_1_Fix_Task_Isolation.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 修复 `LearningQueueService` 任务隔离逻辑

## Task Reference
Implementation Plan: **Task 2.1 - 修复 `LearningQueueService` 任务隔离逻辑** assigned to **Agent_ServiceDeveloper_LearningQueue**

## Context from Dependencies
This task depends on Phase 1 output (database Schema upgrade completed) by Agent_DatabaseArchitect:

**Integration Steps (complete in one response):**
1. Review the database schema changes in `.apm/Data/schema.sql` to understand the updated `learning_tasks` table structure with the new `learning_order` field
2. Examine `WordApp/Services/LearningTaskService.swift` to understand how to retrieve task information by `taskId`, particularly the `deckId` associated with each task
3. Study `WordApp/Services/LearningQueueService.swift` to understand the current implementation of `generateNewWordsQueue()` and `generateReviewWordsQueue()` methods

**Producer Output Summary:**
- Database Schema Version 11: The `learning_tasks` table now includes a `learning_order` field, and the database structure supports task-based word filtering
- `LearningTaskService`: Provides methods to retrieve task information, including the `deckId` associated with each task
- Task-Deck Relationship: Each learning task is associated with a specific deck (词书) through the `deckId` field

**Integration Requirements:**
- Must use `taskId` to retrieve the task's `deckId` from `LearningTaskService`, not rely on the `deckIds` parameter
- Ensure query logic only retrieves words from the deck associated with the task
- Both new word queue and review queue must implement task isolation

**User Clarification Protocol:**
If the current implementation structure is unclear after reviewing the files, ask the User about the specific query patterns used for word retrieval.

## Objective
修复学习队列服务中的任务隔离 bug，确保每个学习任务只能从关联的词书中获取单词，任务 A 绝对不会出现任务 B 的词，实现严格的任务隔离机制。

## Detailed Instructions
Complete all items in one response:

1. **分析现有实现:** 分析 `WordApp/Services/LearningQueueService.swift` 中的 `generateNewWordsQueue()` 和 `generateReviewWordsQueue()` 方法：
   - 检查当前实现中是否从任务关联的 `deck_id` 过滤单词
   - 识别任务隔离逻辑的缺陷（是否依赖传入的 `deckIds` 参数而不是从任务获取）
   - 确定需要修改的具体位置

2. **更新方法签名:** 修改 `generateNewWordsQueue()` 和 `generateReviewWordsQueue()` 方法签名：
   - 添加 `taskId` 参数（Int 类型）
   - 在方法内部通过 `taskId` 从 `LearningTaskService` 获取任务的 `deckId`
   - 使用获取的 `deckId` 替代或补充现有的 `deckIds` 参数逻辑

3. **实现任务隔离逻辑:** 在查询逻辑中，确保只从任务关联的 `deck_id` 对应的词书中获取单词：
   - 新词队列：只包含任务关联词书中的未学习单词
   - 复习队列：只包含任务关联词书中的需要复习单词
   - 确保任务 A 绝对不会出现任务 B 的词
   - 移除或更新对传入 `deckIds` 参数的依赖

4. **添加单元测试:** 创建测试用例验证任务隔离逻辑：
   - 创建两个不同任务（不同词书）的测试用例
   - 验证新词队列和复习队列都正确隔离
   - 确保单词不会混淆（任务 A 的队列不包含任务 B 的词）

## Expected Output
- **Deliverables:**
  - 更新后的 `WordApp/Services/LearningQueueService.swift`，包含修复后的 `generateNewWordsQueue()` 和 `generateReviewWordsQueue()` 方法
  - 方法签名更新：添加 `taskId` 参数，从 `LearningTaskService` 获取任务的 `deckId` 并用于过滤单词
  - 单元测试文件，验证任务隔离逻辑正确性

- **Success criteria:**
  - 方法通过 `taskId` 从 `LearningTaskService` 获取任务的 `deckId`
  - 查询逻辑确保只从任务关联的 `deck_id` 对应的词书中获取单词
  - 新词队列和复习队列都实现任务隔离
  - 单元测试验证不同任务的单词不会混淆

- **File locations:**
  - `WordApp/Services/LearningQueueService.swift` (修改)
  - `WordApp/Tests/LearningQueueServiceTests.swift` (新建或修改)

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_02_核心Bug修复/Task_2_1_Fix_Task_Isolation.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.
```

