```markdown
---
task_ref: "Task 3.2 - 实现新词和复习的双路径逻辑"
agent_assignment: "Agent_ServiceDeveloper_LearningQueue"
memory_log_path: ".apm/Memory/Phase_03_记忆算法持久化/Task_3_2_Implement_Dual_Path_Logic.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现新词和复习的双路径逻辑

## Task Reference
Implementation Plan: **Task 3.2 - 实现新词和复习的双路径逻辑** assigned to **Agent_ServiceDeveloper_LearningQueue**

## Context from Dependencies
This task depends on Phase 1 output (database Schema upgrade) and Task 3.1 output (SM-2 algorithm persistence) by Agent_AlgorithmEngineer:

**Integration Steps (complete in one response):**
1. Review `.apm/Data/schema.sql` to understand the `word_learning_records` table structure with SM-2 fields
2. Examine `WordApp/Models/WordLearningRecord.swift` to understand the `familiarityLevel` and `nextReviewTime` fields
3. Study `WordApp/Services/LearningQueueService.swift` to understand current new word and review word queue generation logic
4. Review Task 3.1 Memory Log to understand how SM-2 fields are persisted in `WordLearningRecord`

**Producer Output Summary:**
- Database Schema Version 11: The `word_learning_records` table includes `interval` and `next_review_time` fields
- SM-2 Persistence: `WordLearningRecord` now stores `familiarityLevel` and `nextReviewTime` fields that are updated by SM-2 algorithm
- `WordLearningRecord` Model: Contains `familiarityLevel` (Int, 0-5) and `nextReviewTime` (String?, ISO 8601) fields

**Integration Requirements:**
- Must use `WordLearningRecord` SM-2 fields (`familiarityLevel` and `nextReviewTime`) to distinguish new words from review words
- New word definition: `WordLearningRecord` does not exist OR `familiarityLevel = 0`
- Review word definition: `nextReviewTime <= current time` AND `is_mastered = 0`
- Must not rely on `Word` table fields for this logic

**User Clarification Protocol:**
If the relationship between `WordLearningRecord` fields and new/review word logic is unclear, ask the User for clarification.

## Objective
实现新词和复习的双路径逻辑，基于 `WordLearningRecord` 的 SM-2 字段（`familiarityLevel` 和 `nextReviewTime`）准确区分新词和复习词，确保学习队列生成逻辑正确。

## Detailed Instructions
Complete all items in one response:

1. **实现新词判断逻辑:** 修改 `WordApp/Services/LearningQueueService.swift` 中的新词判断逻辑：
   - 更新 `generateNewWordsQueue()` 方法
   - 使用 `WordLearningRecord` 判断新词（新词定义：`WordLearningRecord` 不存在或 `familiarityLevel = 0`）
   - 不能依赖 `Word` 表的字段，必须使用 `WordLearningRecord` 的 SM-2 字段

2. **实现复习判断逻辑:** 修改 `WordApp/Services/LearningQueueService.swift` 中的复习判断逻辑：
   - 更新 `generateReviewWordsQueue()` 方法
   - 使用 `WordLearningRecord.nextReviewTime` 判断复习词（复习定义：`nextReviewTime <= 当前时间` 且 `is_mastered = 0`）
   - 不能依赖 `Word` 表的字段，必须使用 `WordLearningRecord` 的 SM-2 字段

3. **添加单元测试:** 添加单元测试验证双路径逻辑：
   - 测试新词队列生成（确保只包含未学习的词）
   - 测试复习队列生成（确保只包含需要复习的词）
   - 验证新词和复习词的判断逻辑正确

## Expected Output
- **Deliverables:**
  - 更新后的 `WordApp/Services/LearningQueueService.swift`，包含基于 `WordLearningRecord` 的新词和复习判断逻辑
  - 更新后的 `generateNewWordsQueue()` 方法，使用 `WordLearningRecord` 判断新词
  - 更新后的 `generateReviewWordsQueue()` 方法，使用 `WordLearningRecord.nextReviewTime` 判断复习词
  - 单元测试文件，验证双路径逻辑正确性

- **Success criteria:**
  - 新词队列只包含未学习的词（`WordLearningRecord` 不存在或 `familiarityLevel = 0`）
  - 复习队列只包含需要复习的词（`nextReviewTime <= 当前时间` 且 `is_mastered = 0`）
  - 使用 `WordLearningRecord` 的 SM-2 字段进行判断，不依赖 `Word` 表的字段
  - 单元测试验证新词队列和复习队列生成逻辑正确

- **File locations:**
  - `WordApp/Services/LearningQueueService.swift` (修改)
  - `WordApp/Tests/LearningQueueServiceTests.swift` (新建或修改)

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_03_记忆算法持久化/Task_3_2_Implement_Dual_Path_Logic.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.
```

