```markdown
---
task_ref: "Task 4.3 - 重构补卡 UI 和打卡统计逻辑"
agent_assignment: "Agent_UIDesigner, Agent_AlgorithmEngineer"
memory_log_path: ".apm/Memory/Phase_04_打卡系统重构/Task_4_3_Refactor_CheckIn_UI.md"
execution_type: "single-step"
dependency_context: false
ad_hoc_delegation: false
---

# APM Task Assignment: 重构补卡 UI 和打卡统计逻辑

## Task Reference
Implementation Plan: **Task 4.3 - 重构补卡 UI 和打卡统计逻辑** assigned to **Agent_UIDesigner, Agent_AlgorithmEngineer**

## Objective
美化补卡页面 UI，实现精准的打卡统计逻辑，提供重置功能，解决补卡 UI 简陋和"累计打卡天数"缺乏精准逻辑支持的问题。

## Detailed Instructions
Complete all items in one response:

1. **美化补卡页面:** 美化补卡页面（参考万词王风格）：
   - 使用 `.ultraThinMaterial` 打造半透明毛玻璃补卡弹窗
   - 增加"补卡后可恢复连击次数"的提示
   - 优化 UI 布局和交互体验
   - 确保弹窗样式现代化且用户友好

2. **实现统计逻辑:** 在 `WordApp/Services/CheckInService.swift` 中实现精准打卡统计逻辑：
   - 实现 `calculateTotalCheckInDays()` 方法：统计 `check_in_records` 中不重复日期的总数
   - 实现 `calculateConsecutiveDays()` 方法：逻辑计算截止到昨天的最长连续打卡天数（不是从今天开始计算）
   - 确保统计逻辑准确且高效

3. **提供重置功能:** 提供重置功能（危险操作接口）：
   - 实现 `resetAllCheckInRecords()` 方法
   - 允许用户清空所有打卡记录并重置天数
   - 添加确认对话框防止误操作
   - 确保重置操作安全且可恢复（如果可能）

## Expected Output
- **Deliverables:**
  - 更新后的补卡页面 UI，使用 `.ultraThinMaterial` 打造半透明毛玻璃弹窗
  - 更新后的 `WordApp/Services/CheckInService.swift`，包含精准的打卡统计方法
  - 重置功能接口，支持清空所有打卡记录

- **Success criteria:**
  - 补卡页面使用 `.ultraThinMaterial` 打造半透明毛玻璃弹窗，参考万词王风格
  - 增加"补卡后可恢复连击次数"的提示，优化 UI 布局和交互体验
  - 实现 `calculateTotalCheckInDays()` 方法：统计不重复日期的总数
  - 实现 `calculateConsecutiveDays()` 方法：计算截止到昨天的最长连续打卡天数
  - 提供重置功能（危险操作接口），实现 `resetAllCheckInRecords()` 方法，添加确认对话框防止误操作

- **File locations:**
  - `WordApp/Views/` (补卡页面相关视图文件，修改)
  - `WordApp/Services/CheckInService.swift` (修改)

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_04_打卡系统重构/Task_4_3_Refactor_CheckIn_UI.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.
```

