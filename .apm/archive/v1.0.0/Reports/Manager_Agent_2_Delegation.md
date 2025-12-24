# Manager Agent 2 委托提示

## 委托背景

**当前 Manager Agent：** Manager Agent 1  
**委托给：** Manager Agent 2  
**委托范围：** Phase 2 - 数据生成脚本开发（8 个任务）

## 项目上下文

**项目名称：** MBA 考研英语背单词 App  
**项目类型：** macOS 本地背单词 App，支持历年真题词汇导入、遗忘曲线复习、熟练掌握标记和易忘词自动沉淀

**当前状态：**
- **Phase 1：** 已完成（数据架构与模型设计）
  - JSON 数据格式规范已设计（`docs/data_format_specification.md`）
  - SQLite 数据库 Schema 已设计（`.apm/Data/schema.sql`）
  - Swift 数据模型已定义（`WordApp/Models/`）
  - 标签体系详细规范已设计（`docs/tag_system_design.md`）
  - Xcode 项目基础架构已创建（`WordApp/`）

- **Phase 2：** 待执行（数据生成脚本开发）
  - 8 个任务，分配给 Agent_DataGenerator
  - 可以并行执行，不依赖 Phase 3

- **Phase 3：** 正在进行（Swift App 基础框架）
  - Manager Agent 1 正在管理 Phase 3
  - 6 个任务，分配给 Agent_SwiftDeveloper_UI 和 Agent_SwiftDeveloper_Data

## 委托任务范围

**Phase 2 任务列表：**
1. Task 2.1 - 分析现有 Python 脚本结构
2. Task 2.2 - 设计数据生成脚本架构
3. Task 2.3 - 实现标签提取逻辑
4. Task 2.4 - 更新单词统计与处理逻辑
5. Task 2.5 - 实现排除词库集成与熟练掌握标记
6. Task 2.6 - 实现 JSON 输出生成
7. Task 2.7 - 创建数据生成脚本主程序
8. Task 2.8 - 测试数据生成脚本并生成示例数据

**所有任务分配给：** Agent_DataGenerator

## 关键依赖和输出

**Phase 2 依赖：**
- Task 1.1 Output：JSON 数据格式规范（`docs/data_format_specification.md`）
- Task 1.4 Output：标签体系详细规范（`docs/tag_system_design.md`）

**Phase 2 输出（供 Phase 4 使用）：**
- Task 2.8 Output：示例 JSON 数据文件（至少一个完整年份的数据，如 `docs/english/2018_words.json`）

**并行执行说明：**
- Phase 2 和 Phase 3 可以完全并行执行
- Phase 4 需要等待 Phase 2 和 Phase 3 都完成
- Phase 2 不依赖 Phase 3 的任何输出

## 现有资源

**Python 脚本文件：**
- `docs/generate_word_stats.py` - 单词统计脚本
- `docs/word_manager.py` - 单词管理工具
- `docs/english/excluded_words.json` - 排除词库
- `docs/translation_cache.json` - 翻译缓存（如果存在）

**数据文件：**
- `docs/english/2010.md` 到 `docs/english/2025.md` - 历年真题 Markdown 文件
- 各种统计文件（`*_word_stats.md`）

## Manager Agent 2 职责

作为 Manager Agent 2，你需要：

1. **阅读必要的指南文件：**
   - `.apm/guides/Implementation_Plan_Guide.md`
   - `.apm/guides/Memory_System_Guide.md`
   - `.apm/guides/Memory_Log_Guide.md`
   - `.apm/guides/Task_Assignment_Guide.md`
   - `.apm/Implementation_Plan.md`（重点关注 Phase 2 部分）

2. **理解 Phase 2 的任务结构：**
   - 阅读 `.apm/Implementation_Plan.md` 中 Phase 2 的所有任务
   - 理解任务依赖关系
   - 理解每个任务的输出要求

3. **管理 Phase 2 的执行：**
   - 按顺序创建任务分配提示（Task 2.1 → Task 2.8）
   - 审查每个任务的 Memory Log
   - 管理任务之间的依赖关系
   - 在 Phase 2 完成后创建 Phase 2 摘要到 `Memory_Root.md`

4. **与 Manager Agent 1 协调：**
   - Phase 2 和 Phase 3 并行执行，无需等待
   - Phase 4 需要等待 Phase 2 和 Phase 3 都完成
   - 如果 Phase 2 先完成，等待 Phase 3 完成后再继续 Phase 4

## 当前 Phase 2 状态

**已准备：**
- Phase 2 目录结构已创建：`.apm/Memory/Phase_02_数据生成脚本开发/`
- 所有 8 个任务的 Memory Log 文件已创建（空文件）
- Task 2.1 的任务分配提示已创建：`.apm/Task_2_1_Assignment.md`

**下一步：**
- 开始执行 Task 2.1
- 审查 Task 2.1 的完成情况
- 继续执行后续任务

## 重要文件位置

**Implementation Plan：** `.apm/Implementation_Plan.md`  
**Memory Root：** `.apm/Memory/Memory_Root.md`  
**Phase 2 Memory Logs：** `.apm/Memory/Phase_02_数据生成脚本开发/`  
**任务分配提示：** `.apm/Task_2_X_Assignment.md`（X 为任务编号）

## 开始执行

请按照以下步骤开始：

1. 阅读 `.apm/Implementation_Plan.md` 中的 Phase 2 部分
2. 阅读 `.apm/Task_2_1_Assignment.md`（已创建）
3. 开始执行 Task 2.1，创建任务分配提示并传递给 Agent_DataGenerator
4. 按照任务顺序依次执行 Phase 2 的所有任务

---

**注意：** 这是一个并行执行的阶段，与 Phase 3 同时进行。Phase 4 需要等待 Phase 2 和 Phase 3 都完成。

