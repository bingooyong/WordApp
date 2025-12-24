---
name: Phase 10 Task Assignment 批量创建计划
overview: 为 Phase 10 的所有 22 个任务创建 Task Assignment 文件，确保每个任务都有完整的任务分配提示，包含正确的依赖上下文、详细指令和预期输出。
todos: []
---

# Phase 10 Task Assignment 批量创建计划

## 目标

为 Phase 10 的所有 22 个任务创建完整的 Task Assignment 文件，确保每个任务都有：

- 正确的 YAML frontmatter
- 准确的依赖上下文（Same-Agent 或 Cross-Agent）
- 详细的执行指令
- 明确的预期输出和成功标准

## 当前状态

- ✅ 已创建：Task 10.1 的 Task Assignment (`.apm/Task_10_1_Assignment.md`)
- ⏳ 待创建：Task 10.2 - 10.22（共 21 个）

## 任务分组和依赖关系分析

### 第一批任务（可并行执行，依赖已完成）

1. **Task 10.1** ✅ 已创建

- Agent: Agent_SwiftDeveloper_UI
- 依赖: Task 5.5, 5.6 (Same-Agent: Agent_SwiftDeveloper_UI)

2. **Task 10.14** - 实现增强的单词搜索功能

- Agent: Agent_SwiftDeveloper_UI
- 依赖: Task 5.5 (Same-Agent), Task 3.7 (Same-Agent)
- 类型: Same-Agent 依赖

3. **Task 10.15** - 实现直接导入单词功能

- Agent: Agent_SwiftDeveloper_Data
- 依赖: Task 5.5 (Cross-Agent: Agent_SwiftDeveloper_UI), Task 3.4 (Same-Agent: Agent_SwiftDeveloper_Data)
- 类型: Cross-Agent 依赖（需要详细集成上下文）

4. **Task 10.18** - 实现用户信息管理

- Agent: Agent_SwiftDeveloper_UI
- 依赖: Task 3.3 (Cross-Agent: Agent_SwiftDeveloper_Data)
- 类型: Cross-Agent 依赖（需要详细集成上下文）

### 第二批任务（依赖第一批）

5. **Task 10.2** - 实现学习进度追踪系统

- Agent: Agent_SwiftDeveloper_Data
- 依赖: Task 10.1 (Cross-Agent: Agent_SwiftDeveloper_UI), Task 6.1 (Same-Agent: Agent_AlgorithmEngineer_Core)
- 类型: Cross-Agent 依赖（需要详细集成上下文）

6. **Task 10.9** - 实现每日学习记录系统

- Agent: Agent_SwiftDeveloper_Data
- 依赖: Task 10.1 (Cross-Agent: Agent_SwiftDeveloper_UI), Task 5.2 (Cross-Agent: Agent_SwiftDeveloper_UI)
- 类型: Cross-Agent 依赖（需要详细集成上下文）

7. **Task 10.16** - 优化词书创建界面

- Agent: Agent_SwiftDeveloper_UI
- 依赖: Task 10.14 (Same-Agent), Task 10.15 (Cross-Agent: Agent_SwiftDeveloper_Data)
- 类型: Cross-Agent 依赖（需要详细集成上下文）

8. **Task 10.20** - 实现提醒设置功能

- Agent: Agent_SwiftDeveloper_UI
- 依赖: Task 10.18 (Same-Agent)
- 类型: Same-Agent 依赖

### 第三批任务（依赖第二批）

9. **Task 10.3** - 实现智能复习计划可视化

- Agent: Agent_AlgorithmEngineer_Core
- 依赖: Task 10.2 (Cross-Agent: Agent_SwiftDeveloper_Data), Task 6.2 (Same-Agent)
- 类型: Cross-Agent 依赖（需要详细集成上下文）

10. **Task 10.4** - 实现分轮复习功能

    - Agent: Agent_AlgorithmEngineer_Core
    - 依赖: Task 10.3 (Same-Agent), Task 6.2 (Same-Agent)
    - 类型: Same-Agent 依赖

11. **Task 10.6** - 实现复习数量智能计算

    - Agent: Agent_AlgorithmEngineer_Core
    - 依赖: Task 10.2 (Cross-Agent: Agent_SwiftDeveloper_Data), Task 6.2 (Same-Agent)
    - 类型: Cross-Agent 依赖（需要详细集成上下文）

12. **Task 10.7** - 实现记忆度分类和可视化

    - Agent: Agent_SwiftDeveloper_UI
    - 依赖: Task 10.2 (Cross-Agent: Agent_SwiftDeveloper_Data), Task 10.3 (Cross-Agent: Agent_AlgorithmEngineer_Core)
    - 类型: Cross-Agent 依赖（需要详细集成上下文）

13. **Task 10.10** - 实现打卡系统

    - Agent: Agent_SwiftDeveloper_Data
    - 依赖: Task 10.9 (Same-Agent)
    - 类型: Same-Agent 依赖

14. **Task 10.19** - 实现学习统计服务

    - Agent: Agent_SwiftDeveloper_Data
    - 依赖: Task 10.2 (Same-Agent), Task 10.10 (Same-Agent), Task 5.2 (Cross-Agent: Agent_SwiftDeveloper_UI)
    - 类型: Cross-Agent 依赖（需要详细集成上下文）

### 第四批任务（依赖第三批）

15. **Task 10.5** - 优化学习主界面

    - Agent: Agent_SwiftDeveloper_UI
    - 依赖: Task 10.1-10.4 (混合依赖)
    - 类型: 需要多个依赖的集成上下文

16. **Task 10.8** - 集成和测试

    - Agent: Agent_IntegrationEngineer
    - 依赖: Task 10.1-10.7 (所有新功能)
    - 类型: 需要多个依赖的集成上下文

17. **Task 10.11** - 实现学习日历视图

    - Agent: Agent_SwiftDeveloper_UI
    - 依赖: Task 10.9 (Cross-Agent: Agent_SwiftDeveloper_Data), Task 10.10 (Cross-Agent: Agent_SwiftDeveloper_Data)
    - 类型: Cross-Agent 依赖（需要详细集成上下文）

18. **Task 10.12** - 实现学习回顾功能

    - Agent: Agent_SwiftDeveloper_UI
    - 依赖: Task 10.9 (Cross-Agent: Agent_SwiftDeveloper_Data)
    - 类型: Cross-Agent 依赖（需要详细集成上下文）

19. **Task 10.13** - 集成日历功能到主界面

    - Agent: Agent_SwiftDeveloper_UI
    - 依赖: Task 10.9-10.12 (所有日历功能)
    - 类型: 需要多个依赖的集成上下文

20. **Task 10.17** - 测试和优化词书创建功能

    - Agent: Agent_IntegrationEngineer
    - 依赖: Task 10.14-10.16 (所有词书创建增强功能)
    - 类型: 需要多个依赖的集成上下文

21. **Task 10.21** - 实现"我的"界面

    - Agent: Agent_SwiftDeveloper_UI
    - 依赖: Task 10.18-10.20 (Same-Agent), Task 5.5 (Same-Agent)
    - 类型: Same-Agent 依赖

22. **Task 10.22** - 预留多用户扩展设计

    - Agent: Agent_DataArchitect
    - 依赖: Task 10.18-10.21 (所有用户相关功能)
    - 类型: 需要多个依赖的集成上下文

## 创建策略

### 1. 依赖上下文处理

- **Same-Agent 依赖**: 使用简单上下文引用，提供关键文件路径和集成要点
- **Cross-Agent 依赖**: 使用详细集成上下文，包含：
- 明确的集成步骤（文件读取指令）
- 完整的输出摘要
- 集成要求说明
- 用户澄清协议

### 2. 关键设计决策（来自审计报告）

- **数据库版本规划**:
- 版本 6: Task 10.1 (learning_tasks 表)
- 版本 7: Task 10.2 (word_learning_records), Task 10.4 (review_rounds)
- 版本 8: Task 10.9 (daily_learning_records), Task 10.10 (check_in_records), Task 10.18 (user_profiles), Task 10.20 (reminder_settings)
- 版本 9: Task 10.22 (多用户扩展)
- **术语统一**: 统一使用"词书"（Deck），不使用"单词本"
- **数据模型设计**: CheckInRecord 不包含 consecutiveDays 字段（实时计算），UserProfile.id 就是用户标识

### 3. 文件命名规范

- 所有 Task Assignment 文件命名格式: `.apm/Task_10_X_Assignment.md` (X 为任务编号 1-22)
- Memory Log 路径: `.apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_X_<slug>.md`

## 实施步骤

### 步骤 1: 创建第一批任务的 Task Assignment（3个）

1. Task 10.14 - 增强的单词搜索功能
2. Task 10.15 - 直接导入单词功能
3. Task 10.18 - 用户信息管理

### 步骤 2: 创建第二批任务的 Task Assignment（4个）

4. Task 10.2 - 学习进度追踪系统
5. Task 10.9 - 每日学习记录系统
6. Task 10.16 - 优化词书创建界面
7. Task 10.20 - 提醒设置功能

### 步骤 3: 创建第三批任务的 Task Assignment（6个）

8. Task 10.3 - 智能复习计划可视化
9. Task 10.4 - 分轮复习功能
10. Task 10.6 - 复习数量智能计算
11. Task 10.7 - 记忆度分类和可视化
12. Task 10.10 - 打卡系统
13. Task 10.19 - 学习统计服务

### 步骤 4: 创建第四批任务的 Task Assignment（8个）

14. Task 10.5 - 优化学习主界面
15. Task 10.8 - 集成和测试
16. Task 10.11 - 学习日历视图
17. Task 10.12 - 学习回顾功能
18. Task 10.13 - 集成日历功能到主界面
19. Task 10.17 - 测试和优化词书创建功能
20. Task 10.21 - "我的"界面
21. Task 10.22 - 预留多用户扩展设计

## 每个 Task Assignment 必须包含的内容

### YAML Frontmatter

```yaml
---
task_ref: "Task 10.X - [任务标题]"
agent_assignment: "[Agent名称]"
memory_log_path: ".apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_X_[slug].md"
execution_type: "single-step | multi-step"
dependency_context: true | false
ad_hoc_delegation: false
---
```



### 主要章节

1. **Task Reference**: 任务编号和 Agent 分配
2. **Context from Dependencies**: 依赖任务的输出参考（如果 dependency_context: true）
3. **Objective**: 任务目标（从 Implementation Plan 提取）
4. **Detailed Instructions**: 详细的执行步骤（基于 Implementation Plan 的子任务）
5. **Expected Output**: 预期输出和成功标准
6. **Memory Logging**: Memory Log 文件路径和指南引用

## 关键注意事项

1. **数据库版本管理**: 严格按照审计报告中的版本规划，在相关任务的详细指令中明确指定数据库版本号
2. **术语统一**: 在所有 Task Assignment 中统一使用"词书"、"学习任务"、"记忆度"等术语
3. **数据模型设计**: 确保所有数据模型设计符合审计报告要求（如 CheckInRecord 不包含 consecutiveDays）
4. **依赖上下文**: 仔细区分 Same-Agent 和 Cross-Agent 依赖，提供适当详细程度的上下文
5. **Memory Log 路径**: 确保每个任务的 memory_log_path 指向正确的 Memory Log 文件

## 验证标准

完成所有 Task Assignment 创建后，验证：

- ✅ 所有 22 个任务都有对应的 Task Assignment 文件
- ✅ 所有依赖关系都正确处理（Same-Agent 或 Cross-Agent）
- ✅ 所有数据库版本号都符合审计报告规划
- ✅ 所有术语都统一（使用"词书"而非"单词本"）
- ✅ 所有 Memory Log 路径都正确
- ✅ 所有详细指令都基于 Implementation Plan 的子任务

## 文件位置

- **Task Assignments**: `.apm/Task_10_X_Assignment.md` (X = 1-22)
- **Memory Logs**: `.apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_X_<slug>.md`
- **Implementation Plan**: `.apm/Implementation_Plan.md` (Phase 10 部分: 1100-1692 行)