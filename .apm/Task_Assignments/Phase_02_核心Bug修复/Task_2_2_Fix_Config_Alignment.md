```markdown
---
task_ref: "Task 2.2 - 修复 `LearningQueueService` 配置对齐逻辑"
agent_assignment: "Agent_ServiceDeveloper_LearningQueue"
memory_log_path: ".apm/Memory/Phase_02_核心Bug修复/Task_2_2_Fix_Config_Alignment.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 修复 `LearningQueueService` 配置对齐逻辑

## Task Reference
Implementation Plan: **Task 2.2 - 修复 `LearningQueueService` 配置对齐逻辑** assigned to **Agent_ServiceDeveloper_LearningQueue**

## Context from Dependencies
This task depends on Phase 1 output (database Schema upgrade completed) by Agent_DatabaseArchitect:

**Integration Steps (complete in one response):**
1. Review the database schema changes in `.apm/Data/schema.sql` to understand the updated `learning_tasks` table structure
2. Examine `WordApp/Models/LearningTask.swift` to understand the `dailyNewWordGoal` and `dailyReviewGoal` fields
3. Study `WordApp/Services/LearningTaskService.swift` to understand how to retrieve task configuration values
4. Analyze `WordApp/Services/LearningQueueService.swift` to identify all hardcoded number limits

**Producer Output Summary:**
- Database Schema Version 11: The `learning_tasks` table includes `daily_new_word_goal` and `daily_review_goal` fields
- `LearningTask` Model: Contains `dailyNewWordGoal` and `dailyReviewGoal` properties
- `LearningTaskService`: Provides methods to retrieve task configuration values by `taskId`

**Integration Requirements:**
- Must remove all hardcoded number limits (such as `20`, `50`, etc.)
- Must retrieve task configuration from `LearningTaskService` using `taskId`
- Must use `dailyNewWordGoal` and `dailyReviewGoal` values instead of hardcoded limits

**User Clarification Protocol:**
If the current hardcoded values are unclear or the configuration retrieval pattern is ambiguous, ask the User for clarification.

## Objective
修复学习队列服务中的配置对齐 bug，消除所有硬编码的数量限制，确保从 `LearningTask` 的配置（`dailyNewWordGoal` 和 `dailyReviewGoal`）读取限制数量，实现配置驱动的队列生成。

## Detailed Instructions
Complete all items in one response:

1. **查找硬编码:** 在 `WordApp/Services/LearningQueueService.swift` 中搜索所有硬编码的数量限制：
   - 搜索数字常量（如 `20`, `50` 等）
   - 识别所有应该从配置读取的地方
   - 记录所有需要替换的硬编码值及其位置

2. **实现配置读取:** 修改 `generateLearningQueue()` 方法：
   - 更新方法签名添加 `taskId` 参数（Int 类型）
   - 从 `LearningTaskService` 获取任务的配置值：
     - 使用 `taskId` 获取 `LearningTask` 对象
     - 读取 `dailyNewWordGoal` 和 `dailyReviewGoal` 值
   - 使用这些配置值替代所有硬编码的数量限制
   - 确保配置变更后，队列生成立即生效，无需重启应用

3. **添加单元测试:** 创建测试用例验证配置对齐逻辑：
   - 创建不同任务配置不同目标数量的测试用例
   - 验证生成的学习队列数量与配置一致
   - 测试配置变更后队列生成立即生效

## Expected Output
- **Deliverables:**
  - 更新后的 `WordApp/Services/LearningQueueService.swift`，移除所有硬编码的数量限制
  - 更新后的 `generateLearningQueue()` 方法，从 `LearningTask` 配置读取限制数量
  - 单元测试文件，验证配置对齐逻辑正确性

- **Success criteria:**
  - 所有硬编码的数量限制已移除
  - 方法从 `LearningTaskService` 获取任务的 `dailyNewWordGoal` 和 `dailyReviewGoal`
  - 配置值替代所有硬编码的数量限制
  - 单元测试验证生成的学习队列数量与配置一致

- **File locations:**
  - `WordApp/Services/LearningQueueService.swift` (修改)
  - `WordApp/Tests/LearningQueueServiceTests.swift` (新建或修改)

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_02_核心Bug修复/Task_2_2_Fix_Config_Alignment.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.
```

