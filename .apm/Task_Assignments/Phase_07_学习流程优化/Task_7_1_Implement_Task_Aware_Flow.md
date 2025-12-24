```markdown
---
task_ref: "Task 7.1 - 实现任务感知的学习流程"
agent_assignment: "Agent_ServiceDeveloper_LearningQueue"
memory_log_path: ".apm/Memory/Phase_07_学习流程优化/Task_7_1_Implement_Task_Aware_Flow.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现任务感知的学习流程

## Task Reference
Implementation Plan: **Task 7.1 - 实现任务感知的学习流程** assigned to **Agent_ServiceDeveloper_LearningQueue**

## Context from Dependencies
This task depends on Phase 2, Phase 3 output (core functionality completed):

**Integration Steps (complete in one response):**
1. Review `WordApp/Services/LearningQueueService.swift` to understand the `generateLearningQueue(taskId:newGoal:reviewGoal:)` method
2. Examine `WordApp/Views/LearningView.swift` to understand the current learning flow
3. Study `WordApp/Services/LearningTaskService.swift` to understand how to update task progress

**Producer Output Summary:**
- `LearningQueueService`: Provides `generateLearningQueue(taskId:newGoal:reviewGoal:)` method for task-aware queue generation
- Task Isolation: Fixed in Phase 2, ensuring tasks are properly isolated
- SM-2 Persistence: Implemented in Phase 3, ensuring learning state is properly saved

**Integration Requirements:**
- Must modify `LearningView` to be driven by `taskId`
- Must automatically filter queue content based on whether user clicks "背新词" or "复习"
- Must implement progress closure, updating `learning_tasks.current_progress` in real-time

**User Clarification Protocol:**
If the learning flow integration pattern or the progress update mechanism is unclear, ask the User for clarification.

## Objective
实现任务感知的学习流程，使 `LearningView` 由 `taskId` 驱动，根据用户点击的"背新词"或"复习"自动过滤队列内容，实现进度闭环。

## Detailed Instructions
Complete all items in one response:

1. **实现任务感知:** 修改 `WordApp/Views/LearningView.swift`：
   - 使其由 `taskId` 驱动
   - 进入学习时根据用户点击的是"背新词"还是"复习"，自动过滤队列内容
   - 使用 `LearningQueueService.generateLearningQueue(taskId:newGoal:reviewGoal:)` 方法生成队列

2. **实现进度闭环:** 实现进度闭环：
   - 每确认一个新词，实时更新 `learning_tasks.current_progress`
   - 在 `LearningView` 中调用 `LearningTaskService.updateProgress(taskId:increment:)` 方法
   - 确保进度更新及时且准确

3. **添加单元测试:** 添加单元测试验证任务感知逻辑：
   - 测试不同任务的学习流程
   - 验证进度更新正确

## Expected Output
- **Deliverables:**
  - 更新后的 `WordApp/Views/LearningView.swift`，包含任务感知逻辑
  - 更新后的 `WordApp/Services/LearningTaskService.swift`，包含 `updateProgress(taskId:increment:)` 方法
  - 单元测试文件，验证任务感知逻辑正确性

- **Success criteria:**
  - `LearningView` 由 `taskId` 驱动，进入学习时根据用户点击的是"背新词"还是"复习"，自动过滤队列内容
  - 使用 `LearningQueueService.generateLearningQueue(taskId:newGoal:reviewGoal:)` 方法生成队列
  - 实现进度闭环，每确认一个新词，实时更新 `learning_tasks.current_progress`
  - 单元测试验证不同任务的学习流程，验证进度更新正确

- **File locations:**
  - `WordApp/Views/LearningView.swift` (修改)
  - `WordApp/Services/LearningTaskService.swift` (修改)
  - `WordApp/Tests/LearningViewTests.swift` (新建或修改)

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_07_学习流程优化/Task_7_1_Implement_Task_Aware_Flow.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.
```

