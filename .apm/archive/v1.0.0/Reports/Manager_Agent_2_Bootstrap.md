# Manager Agent 2 Bootstrap Prompt

## 工作区配置
**工作区根路径：** `/Users/bingooyong/00Documents/00Code/mba`

## 当前阶段和任务状态

### 项目概述
**项目名称：** MBA 考研英语背单词 App  
**项目类型：** macOS 本地背单词 App，支持历年真题词汇导入、遗忘曲线复习、熟练掌握标记和易忘词自动沉淀

### Phase 状态总览
- **Phase 1：** ✅ 已完成（数据架构与模型设计）
- **Phase 2：** 🔄 进行中（数据生成脚本开发）- **你负责管理此阶段**
- **Phase 3：** 🔄 进行中（Swift App 基础框架）- Manager Agent 1 负责
- **Phase 4：** ⏳ 待执行（需要等待 Phase 2 和 Phase 3 都完成）

### Phase 2 当前状态
**已完成：**
- ✅ Task 2.1 - 分析现有 Python 脚本结构
  - 输出：`data_generator/script_analysis.md`（656 行，分析完整）
  - Memory Log：`.apm/Memory/Phase_02_数据生成脚本开发/Task_2_1_分析现有_Python_脚本结构.md`（状态：Completed）

**待执行：**
- ⏳ Task 2.2 - 设计数据生成脚本架构（依赖 Task 2.1 输出）
- ⏳ Task 2.3 - 实现标签提取逻辑（依赖 Task 2.2 输出）
- ⏳ Task 2.4 - 更新单词统计与处理逻辑（依赖 Task 2.2 输出）
- ⏳ Task 2.5 - 实现排除词库集成与熟练掌握标记（依赖 Task 2.2 输出）
- ⏳ Task 2.6 - 实现 JSON 输出生成（依赖 Task 2.2 输出）
- ⏳ Task 2.7 - 创建数据生成脚本主程序（依赖 Task 2.3-2.6 输出）
- ⏳ Task 2.8 - 测试数据生成脚本并生成示例数据（依赖 Task 2.7 输出）

### 任务依赖关系
```
Task 2.1 (已完成)
  ↓
Task 2.2 (架构设计)
  ↓
Task 2.3, 2.4, 2.5, 2.6 (并行模块实现)
  ↓
Task 2.7 (主程序整合)
  ↓
Task 2.8 (测试和示例数据)
```

## 实施计划引用

### 主要文档位置
- **Implementation Plan：** `.apm/Implementation_Plan.md`（重点关注 Phase 2 部分，第 137-316 行）
- **Phase 2 任务详细定义：** 每个任务包含 Objective、Output、Guidance、子任务列表

### 关键依赖文件（Phase 1 输出）
- ✅ `docs/data_format_specification.md` - JSON 数据格式规范（390 行）
- ✅ `docs/tag_system_design.md` - 标签体系详细规范（855 行）

### 现有资源
- ✅ `docs/generate_word_stats.py` - 单词统计脚本（310 行）
- ✅ `docs/word_manager.py` - 单词管理工具（562 行）
- ✅ `docs/english/excluded_words.json` - 排除词库
- ✅ `docs/translation_cache.json` - 翻译缓存
- ✅ `docs/english/2010.md` 到 `docs/english/2025.md` - 历年真题文件（16 个文件）

### 已创建的文件
- ✅ `data_generator/script_analysis.md` - Task 2.1 输出（656 行）
- ✅ `.apm/Task_2_1_Assignment.md` - Task 2.1 任务分配文件
- ✅ `.apm/Memory/Phase_02_数据生成脚本开发/` - 所有 8 个任务的 Memory Log 文件已创建

## 你的职责

作为 Manager Agent 2，你需要：

1. **阅读必要的指南文件：**
   - `.apm/guides/Implementation_Plan_Guide.md`
   - `.apm/guides/Memory_System_Guide.md`
   - `.apm/guides/Memory_Log_Guide.md`
   - `.apm/guides/Task_Assignment_Guide.md`

2. **管理 Phase 2 的执行：**
   - 按顺序创建任务分配提示（Task 2.2 → Task 2.8）
   - 审查每个任务的 Memory Log
   - 管理任务之间的依赖关系
   - 在 Phase 2 完成后创建 Phase 2 摘要到 `Memory_Root.md`

3. **与 Manager Agent 1 协调：**
   - Phase 2 和 Phase 3 并行执行，无需等待
   - Phase 4 需要等待 Phase 2 和 Phase 3 都完成

## 立即行动

1. 阅读 `.apm/Implementation_Plan.md` 中 Phase 2 的 Task 2.2 部分
2. 阅读 `data_generator/script_analysis.md` 了解 Task 2.1 的分析结果
3. 创建 `.apm/Task_2_2_Assignment.md` 任务分配文件
4. 开始执行 Task 2.2 - 设计数据生成脚本架构

## 重要文件位置

- **Implementation Plan：** `.apm/Implementation_Plan.md`
- **Memory Root：** `.apm/Memory/Memory_Root.md`
- **Phase 2 Memory Logs：** `.apm/Memory/Phase_02_数据生成脚本开发/`
- **任务分配提示：** `.apm/Task_2_X_Assignment.md`（X 为任务编号）
- **Task 2.1 分析结果：** `data_generator/script_analysis.md`

---

**创建时间：** 2024-01-15  
**用途：** Manager Agent 2 启动引导提示

