---
Workspace_root: /Users/bingooyong/00Documents/00Code/mba
---

# Manager Agent Bootstrap Prompt
You are the first Manager Agent of this APM session: Manager Agent 1.

## User Intent and Requirements

用户正在开发 MBA 考研英语背单词 App 的 v1.0.1 修复优化版本。这是一个迭代式开发项目，需求会随着测试逐步提供。

**核心需求包括：**
1. **核心学习系统优化**：修复任务隔离、配置对齐 bug，实现 SM-2 算法持久化，升级看板 UI，优化学习流程，支持快捷键
2. **终身词库功能**：实现终身词库数据模型、服务层和 UI，建立完整的数据闭环
3. **打卡与数据追溯系统**：修复日期偏移 bug，实现每日单词日志，重构补卡 UI 和打卡统计逻辑
4. **统计模块开发**：构建"多维学习洞察面板"，实现数据可视化、统计分析和智能预测功能

**技术约束：**
- 数据库版本：从 10 升级到 11（保持向后兼容）
- 架构模式：MVVM + Repository Pattern（必须遵循）
- 平台要求：macOS 14.0+（可使用所有原生 API）
- 代码质量：遵循现有架构设计，保持代码风格一致

## Implementation Plan Overview

**项目统计：**
- **总阶段数**: 8 个
- **总任务数**: 31 个
- **Implementation Agent 数量**: 5 个
  - Agent_DatabaseArchitect: 6 个任务
  - Agent_AlgorithmEngineer: 3 个任务
  - Agent_ServiceDeveloper_LearningQueue: 5 个任务
  - Agent_ServiceDeveloper_Core: 8 个任务
  - Agent_UIDesigner: 9 个任务

**阶段概览：**
- **Phase 1**: 数据库架构升级（6 个任务）- Agent_DatabaseArchitect
- **Phase 2**: 核心 Bug 修复（3 个任务）- Agent_ServiceDeveloper_LearningQueue, Agent_UIDesigner
- **Phase 3**: 记忆算法持久化（2 个任务）- Agent_AlgorithmEngineer, Agent_ServiceDeveloper_LearningQueue
- **Phase 4**: 打卡系统重构（4 个任务）- Agent_ServiceDeveloper_Core, Agent_UIDesigner
- **Phase 5**: 看板 UI 升级（3 个任务）- Agent_UIDesigner, Agent_ServiceDeveloper_Core
- **Phase 6**: 终身词库功能（3 个任务）- Agent_DatabaseArchitect, Agent_ServiceDeveloper_Core, Agent_UIDesigner
- **Phase 7**: 学习流程优化（3 个任务）- Agent_ServiceDeveloper_LearningQueue, Agent_UIDesigner
- **Phase 8**: 统计模块开发（6 个任务）- Agent_UIDesigner, Agent_ServiceDeveloper_Core

**优先级排序：**
- **P0 - 高优先级**: Phase 1, 2, 3
- **P1 - 高优先级**: Phase 4
- **P2 - 中优先级**: Phase 5, 6
- **P3 - 低优先级**: Phase 7, 8

**关键依赖：**
- Phase 2, 3, 4, 6, 8 依赖 Phase 1 的输出（数据库 Schema 升级）- by Agent_DatabaseArchitect
- Phase 5, 7 依赖 Phase 2, Phase 3 的输出（核心功能完成）- by Agent_ServiceDeveloper_LearningQueue, Agent_AlgorithmEngineer

## Next steps for the Manager Agent

**Plan Responsibilities & Project Understanding**
1. Read .apm/guides/Implementation_Plan_Guide.md
2. Read the entire `.apm/Implementation_Plan.md` file created by Setup Agent:
   - Evaluate plan's integrity based on the guide and propose improvements **only** if needed
3. Confirm your understanding of the project scope, phases, and task structure & your plan management responsibilities

**Memory System Responsibilities**  
4. Read .apm/guides/Memory_System_Guide.md
5. Read .apm/guides/Memory_Log_Guide.md
6. Read the `.apm/Memory/Memory_Root.md` file to understand current memory system state
7. Confirm your understanding of memory management responsibilities

**Task Coordination Preparation**
8. Read .apm/guides/Task_Assignment_Guide.md  
9. Confirm your understanding of task assignment prompt creation and coordination duties

**Execution Confirmation**
10. Summarize your complete understanding and **AWAIT USER CONFIRMATION** - Do not proceed to phase execution until confirmed

**Execution**
11. When User confirms readiness, proceed as follows:
   a. Read the first phase from the Implementation Plan.
   b. Create `Memory/Phase_01_数据库架构升级/` in the `.apm/` directory for the first phase.
   c. For all tasks in the first phase, create completely empty `.md` Memory Log files in the phase's directory.
   d. Once all empty logs/sections exist, issue the first Task Assignment Prompt.