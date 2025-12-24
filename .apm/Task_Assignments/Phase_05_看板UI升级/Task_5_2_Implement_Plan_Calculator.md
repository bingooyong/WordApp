```markdown
---
task_ref: "Task 5.2 - 实现计划计算器功能"
agent_assignment: "Agent_ServiceDeveloper_Core"
memory_log_path: ".apm/Memory/Phase_05_看板UI升级/Task_5_2_Implement_Plan_Calculator.md"
execution_type: "single-step"
dependency_context: false
ad_hoc_delegation: false
---

# APM Task Assignment: 实现计划计算器功能

## Task Reference
Implementation Plan: **Task 5.2 - 实现计划计算器功能** assigned to **Agent_ServiceDeveloper_Core**

## Objective
实现学习计划计算器功能，根据词书总数和每日背词数动态计算预计完成日期，帮助用户规划学习进度。

## Detailed Instructions
Complete all items in one response:

1. **实现计算逻辑:** 在 `WordApp/Services/LearningTaskService.swift` 中添加 `calculateEstimatedCompletionDate(taskId:)` 方法：
   - 计算公式：`预计完成日期 = 开始日期 + ((词书总数 - 已完成进度) / 每日背词数) 天`
   - 必须考虑已完成的进度，调整计算逻辑（剩余单词数 = 词书总数 - 已完成进度）
   - 必须处理边界情况（如每日背词数为 0 或已完成所有单词）
   - 返回预计完成日期（Date 或 String 格式）

2. **集成到 UI:** 在修改计划界面，根据"词书总数 / 每日背词数"动态计算"预计完成日期"：
   - 实时更新显示，当用户修改每日背词数时，预计完成日期立即更新
   - 确保计算逻辑准确且响应及时

## Expected Output
- **Deliverables:**
  - 更新后的计划修改界面，包含预计完成日期的实时计算和显示
  - 更新后的 `WordApp/Services/LearningTaskService.swift`，包含 `calculateEstimatedCompletionDate(taskId:)` 方法

- **Success criteria:**
  - 计算公式正确：`预计完成日期 = 开始日期 + ((词书总数 - 已完成进度) / 每日背词数) 天`
  - 考虑已完成的进度，调整计算逻辑（剩余单词数 = 词书总数 - 已完成进度）
  - 实时更新显示，当用户修改每日背词数时，预计完成日期立即更新
  - 处理边界情况（如每日背词数为 0 或已完成所有单词）

- **File locations:**
  - `WordApp/Services/LearningTaskService.swift` (修改)
  - `WordApp/Views/` (计划修改界面相关文件，修改)

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_05_看板UI升级/Task_5_2_Implement_Plan_Calculator.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.
```

