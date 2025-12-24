```markdown
---
task_ref: "Task 7.2 - 实现学习顺序配置功能"
agent_assignment: "Agent_ServiceDeveloper_LearningQueue"
memory_log_path: ".apm/Memory/Phase_07_学习流程优化/Task_7_2_Implement_Learning_Order.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现学习顺序配置功能

## Task Reference
Implementation Plan: **Task 7.2 - 实现学习顺序配置功能** assigned to **Agent_ServiceDeveloper_LearningQueue**

## Context from Dependencies
This task depends on Phase 1 output (database Schema upgrade completed) by Agent_DatabaseArchitect:

**Integration Steps (complete in one response):**
1. Review `.apm/Data/schema.sql` to understand the `learning_tasks` table structure with `learning_order` field
2. Examine `WordApp/Models/LearningTask.swift` to understand the `learningOrder` field (added in Task 1.3)
3. Study `WordApp/Services/LearningQueueService.swift` to understand current queue generation logic
4. Review task configuration UI to understand where to add the learning order selector

**Producer Output Summary:**
- Database Schema Version 11: The `learning_tasks` table includes `learning_order` field (TEXT, default 'recommended')
- `LearningTask` Model: Contains `learningOrder` field (String?, default "recommended")
- Supported Values: "recommended" (按词频排序，默认), "random" (随机打乱), "alphabetical_asc" (字母升序), "alphabetical_desc" (字母降序)

**Integration Requirements:**
- Must implement learning order logic in `LearningQueueService`
- Must add learning order selector in task configuration UI
- Must apply learning order configuration when generating learning queues

**User Clarification Protocol:**
If the sorting logic implementation or the UI integration pattern is unclear, ask the User for clarification.

## Objective
实现学习顺序配置功能，支持按词频排序、随机打乱、字母顺序等多种学习顺序，允许用户在任务配置中选择学习顺序。

## Detailed Instructions
Complete all items in one response:

1. **实现排序逻辑:** 在 `WordApp/Services/LearningQueueService.swift` 中实现学习顺序逻辑：
   - 支持 `recommended`（按词频排序，默认）
   - 支持 `random`（随机打乱）
   - 支持 `alphabetical_asc`（字母升序）
   - 支持 `alphabetical_desc`（字母降序）

2. **添加配置界面:** 在任务配置界面添加学习顺序选择器：
   - 允许用户选择学习顺序
   - 保存到 `LearningTask.learningOrder` 字段
   - 确保选择器样式和位置合理

3. **应用配置:** 在生成学习队列时，根据 `LearningTask.learningOrder` 的值，对单词进行排序或打乱：
   - 确保学习顺序配置立即生效，无需重启应用

## Expected Output
- **Deliverables:**
  - 更新后的 `WordApp/Services/LearningQueueService.swift`，包含学习顺序逻辑
   - 更新后的任务配置界面，包含学习顺序选择器
   - 学习队列生成时应用学习顺序配置

- **Success criteria:**
  - 在 `LearningQueueService` 中实现学习顺序逻辑，支持 `recommended`（按词频排序，默认）、`random`（随机打乱）、`alphabetical_asc/desc`（字母顺序）
  - 在任务配置界面添加学习顺序选择器，允许用户选择学习顺序，保存到 `LearningTask.learningOrder` 字段
  - 在生成学习队列时，根据 `LearningTask.learningOrder` 的值，对单词进行排序或打乱
  - 确保学习顺序配置立即生效，无需重启应用

- **File locations:**
  - `WordApp/Services/LearningQueueService.swift` (修改)
  - `WordApp/Views/` (任务配置界面相关文件，修改)

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_07_学习流程优化/Task_7_2_Implement_Learning_Order.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.
```

