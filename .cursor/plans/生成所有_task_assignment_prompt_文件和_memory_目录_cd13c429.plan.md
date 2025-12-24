---
name: 生成所有 Task Assignment Prompt 文件和 Memory 目录
overview: 为 Implementation Plan 中的所有 31 个任务生成 Task Assignment Prompt 文件（Markdown 格式），并创建对应的 Memory 目录结构和空的 Memory Log 文件，便于后续分发给 Implementation Agents。
todos:
  - id: create-directories
    content: 创建 .apm/Task_Assignments/ 目录和所有阶段子目录，创建 .apm/Memory/ 下的阶段子目录
    status: pending
  - id: generate-phase1-prompts
    content: 为 Phase 1 的 6 个任务生成 Task Assignment Prompt 文件（无依赖）
    status: pending
    dependencies:
      - create-directories
  - id: generate-phase2-prompts
    content: 为 Phase 2 的 3 个任务生成 Task Assignment Prompt 文件（依赖 Phase 1）
    status: pending
    dependencies:
      - generate-phase1-prompts
  - id: generate-phase3-prompts
    content: 为 Phase 3 的 2 个任务生成 Task Assignment Prompt 文件（依赖 Phase 1，Task 3.2 依赖 Task 3.1）
    status: pending
    dependencies:
      - generate-phase1-prompts
  - id: generate-phase4-prompts
    content: 为 Phase 4 的 4 个任务生成 Task Assignment Prompt 文件（依赖 Phase 1，Task 4.2 依赖 Task 4.1 跨 Agent）
    status: pending
    dependencies:
      - generate-phase1-prompts
  - id: generate-phase5-prompts
    content: 为 Phase 5 的 3 个任务生成 Task Assignment Prompt 文件（依赖 Phase 2, 3）
    status: pending
    dependencies:
      - generate-phase2-prompts
      - generate-phase3-prompts
  - id: generate-phase6-prompts
    content: 为 Phase 6 的 3 个任务生成 Task Assignment Prompt 文件（依赖 Phase 1，Task 6.2, 6.3 依赖 Task 6.1 跨 Agent）
    status: pending
    dependencies:
      - generate-phase1-prompts
  - id: generate-phase7-prompts
    content: 为 Phase 7 的 3 个任务生成 Task Assignment Prompt 文件（依赖 Phase 2, 3）
    status: pending
    dependencies:
      - generate-phase2-prompts
      - generate-phase3-prompts
  - id: generate-phase8-prompts
    content: 为 Phase 8 的 6 个任务生成 Task Assignment Prompt 文件（依赖 Phase 1, 3，多个任务间有依赖）
    status: pending
    dependencies:
      - generate-phase1-prompts
      - generate-phase3-prompts
  - id: create-memory-logs
    content: 为所有 31 个任务创建空的 Memory Log 文件
    status: pending
    dependencies:
      - create-directories
  - id: verify-files
    content: 验证所有文件路径、依赖关系和格式正确性
    status: pending
    dependencies:
      - generate-phase8-prompts
      - create-memory-logs
---

# 生成所有 Task Assignment Prompt 文件和 Memory 目录结构

## 目标

为 `.apm/Implementation_Plan.md` 中定义的所有 31 个任务生成：

1. **Task Assignment Prompt 文件**（Markdown 格式，便于分发给 Implementation Agents）
2. **Memory 目录结构**（按阶段组织）
3. **空的 Memory Log 文件**（供 Implementation Agents 填写）

## 文件结构

```javascript
.apm/
├── Task_Assignments/                    # 新建：存放所有 Task Assignment Prompt 文件
│   ├── Phase_01_数据库架构升级/
│   │   ├── Task_1_1_Create_LifelongWords_Table.md
│   │   ├── Task_1_2_Create_DailyWordLogs_Table.md
│   │   ├── Task_1_3_Add_LearningOrder_Field.md
│   │   ├── Task_1_4_Add_SM2_Fields.md
│   │   ├── Task_1_5_Implement_Migration_Logic.md
│   │   └── Task_1_6_Update_Schema_Documentation.md
│   ├── Phase_02_核心Bug修复/
│   │   ├── Task_2_1_Fix_Task_Isolation.md
│   │   ├── Task_2_2_Fix_Config_Alignment.md
│   │   └── Task_2_3_Fix_Date_Offset_Bug.md
│   ├── Phase_03_记忆算法持久化/
│   │   ├── Task_3_1_Implement_SM2_Persistence.md
│   │   └── Task_3_2_Implement_Dual_Path_Logic.md
│   ├── Phase_04_打卡系统重构/
│   │   ├── Task_4_1_Implement_Daily_Word_Log_Hook.md
│   │   ├── Task_4_2_Implement_DailyWordListView.md
│   │   ├── Task_4_3_Refactor_CheckIn_UI.md
│   │   └── Task_4_4_Integrate_Consecutive_Days.md
│   ├── Phase_05_看板UI升级/
│   │   ├── Task_5_1_Refactor_Task_Cards.md
│   │   ├── Task_5_2_Implement_Plan_Calculator.md
│   │   └── Task_5_3_Upgrade_Statistics_Bar.md
│   ├── Phase_06_终身词库功能/
│   │   ├── Task_6_1_Implement_LifelongWordService.md
│   │   ├── Task_6_2_Implement_LifelongWordListView.md
│   │   └── Task_6_3_Integrate_To_Statistics.md
│   ├── Phase_07_学习流程优化/
│   │   ├── Task_7_1_Implement_Task_Aware_Flow.md
│   │   ├── Task_7_2_Implement_Learning_Order.md
│   │   └── Task_7_3_Implement_Keyboard_Shortcuts.md
│   └── Phase_08_统计模块开发/
│       ├── Task_8_1_Implement_Top_Level_Summary.md
│       ├── Task_8_2_Implement_Memory_Distribution.md
│       ├── Task_8_3_Implement_Activity_Heatmap.md
│       ├── Task_8_4_Implement_Review_Forecast.md
│       ├── Task_8_5_Implement_Difficult_Words_Ranking.md
│       └── Task_8_6_Implement_UI_Integration.md
└── Memory/                              # 更新：创建阶段目录和空的 Memory Log 文件
    ├── Phase_01_数据库架构升级/
    │   ├── Task_1_1_Create_LifelongWords_Table.md  (空文件)
    │   ├── Task_1_2_Create_DailyWordLogs_Table.md  (空文件)
    │   ├── Task_1_3_Add_LearningOrder_Field.md     (空文件)
    │   ├── Task_1_4_Add_SM2_Fields.md              (空文件)
    │   ├── Task_1_5_Implement_Migration_Logic.md   (空文件)
    │   └── Task_1_6_Update_Schema_Documentation.md (空文件)
    ├── Phase_02_核心Bug修复/
    │   ├── Task_2_1_Fix_Task_Isolation.md          (空文件)
    │   ├── Task_2_2_Fix_Config_Alignment.md         (空文件)
    │   └── Task_2_3_Fix_Date_Offset_Bug.md          (空文件)
    └── ... (其他阶段类似)
```



## 实施步骤

### 步骤 1: 创建目录结构

1. 创建 `.apm/Task_Assignments/` 主目录
2. 为每个阶段创建子目录（8 个阶段）
3. 创建 `.apm/Memory/` 下的阶段子目录（如果不存在）

### 步骤 2: 分析依赖关系

对于每个任务，检查 Implementation Plan 中的依赖声明：

- **同 Agent 依赖**：使用简单上下文引用
- **跨 Agent 依赖**：使用详细集成上下文（包含文件读取指令）

关键依赖关系：

- Phase 1: 无依赖（起始阶段）
- Phase 2, 3, 4, 6, 8: 依赖 Phase 1（数据库 Schema 升级）
- Phase 5, 7: 依赖 Phase 2, 3（核心功能完成）
- Task 1.5: 依赖 Task 1.1-1.4
- Task 1.6: 依赖 Task 1.1-1.5
- Task 3.2: 依赖 Task 3.1（同 Agent）
- Task 4.2: 依赖 Task 4.1（跨 Agent）
- Task 6.2: 依赖 Task 6.1（跨 Agent）
- Task 6.3: 依赖 Task 6.1, 6.2（跨 Agent）
- Task 8.2-8.6: 依赖 Task 8.1 或其他任务

### 步骤 3: 生成 Task Assignment Prompt 文件

为每个任务生成符合 `.apm/guides/Task_Assignment_Guide.md` 规范的 Task Assignment Prompt 文件，包含：**YAML Frontmatter:**

```yaml
---
task_ref: "Task X.Y - Title"
agent_assignment: "Agent_<Domain>"
memory_log_path: ".apm/Memory/Phase_XX_<slug>/Task_X_Y_<slug>.md"
execution_type: "single-step | multi-step"
dependency_context: true | false
ad_hoc_delegation: false
---
```

**文件内容结构:**

1. Task Reference（任务引用）
2. Context from Dependencies（如果存在依赖）
3. Objective（从 Implementation Plan 提取）
4. Detailed Instructions（基于 Implementation Plan 的子任务步骤）
5. Expected Output（从 Implementation Plan 提取）
6. Memory Logging（指向对应的 Memory Log 文件路径）

### 步骤 4: 创建空的 Memory Log 文件

为每个任务创建空的 Memory Log 文件，文件路径与 Task Assignment Prompt 中的 `memory_log_path` 一致。**文件格式:** 完全空文件（Implementation Agents 会填充内容）

## 关键注意事项

### 依赖上下文处理

1. **Phase 1 任务**：无依赖，直接生成
2. **Phase 2-4, 6, 8 任务**：需要包含 Phase 1 的数据库 Schema 升级上下文
3. **Phase 5, 7 任务**：需要包含 Phase 2, 3 的核心功能完成上下文
4. **跨 Agent 依赖**：必须包含详细的文件读取指令和集成步骤

### 文件命名规范

- Task Assignment Prompt: `Task_X_Y_<slug>.md`
- Memory Log: `Task_X_Y_<slug>.md`（与 Task Assignment 同名，但在不同目录）

### 特殊处理

1. **Task 1.5 和 1.6**：需要引用前面任务的输出
2. **Task 3.2**：依赖 Task 3.1（同 Agent，简单上下文）
3. **Task 4.2**：依赖 Task 4.1（跨 Agent，详细上下文）
4. **Task 6.2, 6.3**：依赖 Task 6.1（跨 Agent，详细上下文）

## 输出文件清单

### Phase 1: 数据库架构升级（6 个文件）

- Task_1_1_Create_LifelongWords_Table.md
- Task_1_2_Create_DailyWordLogs_Table.md
- Task_1_3_Add_LearningOrder_Field.md
- Task_1_4_Add_SM2_Fields.md
- Task_1_5_Implement_Migration_Logic.md
- Task_1_6_Update_Schema_Documentation.md

### Phase 2: 核心 Bug 修复（3 个文件）

- Task_2_1_Fix_Task_Isolation.md
- Task_2_2_Fix_Config_Alignment.md
- Task_2_3_Fix_Date_Offset_Bug.md

### Phase 3: 记忆算法持久化（2 个文件）

- Task_3_1_Implement_SM2_Persistence.md
- Task_3_2_Implement_Dual_Path_Logic.md

### Phase 4: 打卡系统重构（4 个文件）

- Task_4_1_Implement_Daily_Word_Log_Hook.md
- Task_4_2_Implement_DailyWordListView.md
- Task_4_3_Refactor_CheckIn_UI.md
- Task_4_4_Integrate_Consecutive_Days.md

### Phase 5: 看板 UI 升级（3 个文件）

- Task_5_1_Refactor_Task_Cards.md
- Task_5_2_Implement_Plan_Calculator.md
- Task_5_3_Upgrade_Statistics_Bar.md

### Phase 6: 终身词库功能（3 个文件）

- Task_6_1_Implement_LifelongWordService.md
- Task_6_2_Implement_LifelongWordListView.md
- Task_6_3_Integrate_To_Statistics.md

### Phase 7: 学习流程优化（3 个文件）

- Task_7_1_Implement_Task_Aware_Flow.md
- Task_7_2_Implement_Learning_Order.md
- Task_7_3_Implement_Keyboard_Shortcuts.md

### Phase 8: 统计模块开发（6 个文件）

- Task_8_1_Implement_Top_Level_Summary.md
- Task_8_2_Implement_Memory_Distribution.md
- Task_8_3_Implement_Activity_Heatmap.md
- Task_8_4_Implement_Review_Forecast.md
- Task_8_5_Implement_Difficult_Words_Ranking.md
- Task_8_6_Implement_UI_Integration.md

**总计：31 个 Task Assignment Prompt 文件 + 31 个空的 Memory Log 文件**

## 执行顺序

1. 创建所有目录结构
2. 按阶段顺序生成 Task Assignment Prompt 文件（Phase 1 → Phase 8）