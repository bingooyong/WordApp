# Manager Agent Phase 10 Bootstrap Prompt

## 工作区配置
**工作区根路径：** `/Users/bingooyong/00Documents/00Code/mba`

## 当前阶段和任务状态

### 项目概述
**项目名称：** MBA 考研英语背单词 App  
**项目类型：** macOS 本地背单词 App，支持历年真题词汇导入、遗忘曲线复习、熟练掌握标记和易忘词自动沉淀

### Phase 状态总览
- **Phase 1：** ✅ 已完成（数据架构与模型设计）
- **Phase 2：** ✅ 已完成（数据生成脚本开发）
- **Phase 3：** ✅ 已完成（Swift App 基础框架）
- **Phase 4：** ✅ 已完成（数据导入功能）
- **Phase 5：** ✅ 已完成（核心学习功能）
- **Phase 6：** ✅ 已完成（遗忘曲线算法实现）
- **Phase 7：** ✅ 已完成（熟练掌握标记功能）
- **Phase 8：** ✅ 已完成（易忘词自动沉淀）
- **Phase 9：** ✅ 已完成（测试与优化）
- **Phase 10：** 🔄 进行中（学习界面优化与智能复习计划）- **你负责管理此阶段**

### Phase 10 当前状态
**阶段概述：** Phase 10 包含 22 个任务，分为 4 个功能组：
1. **学习界面优化和智能复习计划**（Task 10.1-10.8）：学习任务管理、学习进度追踪、智能复习计划、分轮复习等
2. **日历功能**（Task 10.9-10.13）：每日学习记录、打卡系统、学习日历视图、学习回顾等
3. **词书创建增强**（Task 10.14-10.17）：增强的单词搜索、直接导入单词、词书创建界面优化等
4. **"我的"界面**（Task 10.18-10.22）：用户信息管理、学习统计、提醒设置、"我的"界面、多用户扩展预留等

**已完成：**
- ✅ Phase 10 审计完成（`.apm/Phase_10_Audit_Report.md`）
- ✅ 所有问题已修复（数据库版本规划、数据模型优化、术语统一）

**待执行：**
- ⏳ Task 10.1 - 实现基于单词本的学习任务管理（依赖 Task 5.5, 5.6）
- ⏳ Task 10.2 - 实现学习进度追踪系统（依赖 Task 10.1, 6.1）
- ⏳ Task 10.3 - 实现智能复习计划可视化（依赖 Task 10.2, 6.2）
- ⏳ Task 10.4 - 实现分轮复习功能（依赖 Task 10.3, 6.2）
- ⏳ Task 10.5 - 优化学习主界面（依赖 Task 10.1-10.4）
- ⏳ Task 10.6 - 实现复习数量智能计算（依赖 Task 10.2, 6.2）
- ⏳ Task 10.7 - 实现记忆度分类和可视化（依赖 Task 10.2, 10.3）
- ⏳ Task 10.8 - 集成和测试（依赖 Task 10.1-10.7）
- ⏳ Task 10.9 - 实现每日学习记录系统（依赖 Task 10.1, 5.2）
- ⏳ Task 10.10 - 实现打卡系统（依赖 Task 10.9）
- ⏳ Task 10.11 - 实现学习日历视图（依赖 Task 10.9, 10.10）
- ⏳ Task 10.12 - 实现学习回顾功能（依赖 Task 10.9）
- ⏳ Task 10.13 - 集成日历功能到主界面（依赖 Task 10.9-10.12）
- ⏳ Task 10.14 - 实现增强的单词搜索功能（依赖 Task 5.5, 3.7）
- ⏳ Task 10.15 - 实现直接导入单词功能（依赖 Task 5.5, 3.4）
- ⏳ Task 10.16 - 优化词书创建界面（依赖 Task 10.14, 10.15）
- ⏳ Task 10.17 - 测试和优化词书创建功能（依赖 Task 10.14-10.16）
- ⏳ Task 10.18 - 实现用户信息管理（依赖 Task 3.3）
- ⏳ Task 10.19 - 实现学习统计服务（依赖 Task 10.2, 10.10, 5.2）
- ⏳ Task 10.20 - 实现提醒设置功能（依赖 Task 10.18）
- ⏳ Task 10.21 - 实现"我的"界面（依赖 Task 10.18-10.20, 5.5）
- ⏳ Task 10.22 - 预留多用户扩展设计（依赖 Task 10.18-10.21）

### 任务依赖关系
```
第一批（可并行执行）：
- Task 10.1 (依赖 5.5, 5.6)
- Task 10.14 (依赖 5.5, 3.7)
- Task 10.15 (依赖 5.5, 3.4)
- Task 10.18 (依赖 3.3)

第二批（依赖第一批）：
- Task 10.2 (依赖 10.1, 6.1)
- Task 10.9 (依赖 10.1, 5.2)
- Task 10.16 (依赖 10.14, 10.15)
- Task 10.20 (依赖 10.18)

第三批（依赖第二批）：
- Task 10.3 (依赖 10.2, 6.2)
- Task 10.4 (依赖 10.3, 6.2)
- Task 10.6 (依赖 10.2, 6.2)
- Task 10.7 (依赖 10.2, 10.3)
- Task 10.10 (依赖 10.9)
- Task 10.19 (依赖 10.2, 10.10, 5.2)

第四批（依赖第三批）：
- Task 10.5 (依赖 10.1-10.4)
- Task 10.8 (依赖 10.1-10.7)
- Task 10.11 (依赖 10.9, 10.10)
- Task 10.12 (依赖 10.9)
- Task 10.13 (依赖 10.9-10.12)
- Task 10.17 (依赖 10.14-10.16)
- Task 10.21 (依赖 10.18-10.20, 5.5)
- Task 10.22 (依赖 10.18-10.21)
```

## 实施计划引用

### 主要文档位置
- **Implementation Plan：** `.apm/Implementation_Plan.md`（重点关注 Phase 10 部分，第 1100-1690 行）
- **Phase 10 审计报告：** `.apm/Phase_10_Audit_Report.md`（包含问题分析和修复建议）
- **Phase 10 任务详细定义：** 每个任务包含 Objective、Output、Guidance、子任务列表

### 关键依赖文件（Phase 1-9 输出）
- ✅ `WordApp/Models/Word.swift` - Word 数据模型（包含 SM-2 和 Leitner 字段）
- ✅ `WordApp/Models/Deck.swift` - Deck 数据模型（词书）
- ✅ `WordApp/Services/DatabaseService.swift` - 数据库服务（当前版本 5）
- ✅ `WordApp/Services/WordRepository.swift` - Repository 模式
- ✅ `WordApp/Services/SM2Algorithm.swift` - SM-2 算法实现
- ✅ `WordApp/Services/ReviewScheduler.swift` - 复习调度系统
- ✅ `WordApp/Services/DeckService.swift` - 词书管理服务
- ✅ `WordApp/Services/LearningQueueService.swift` - 学习队列管理
- ✅ `WordApp/Views/LearningView.swift` - 学习主界面
- ✅ `WordApp/Views/CreateDeckView.swift` - 词书创建界面

### 重要设计决策（来自审计报告）
1. **数据库版本规划：**
   - 版本 6：Task 10.1（learning_tasks 表）
   - 版本 7：Task 10.2（word_learning_records），Task 10.4（review_rounds）
   - 版本 8：Task 10.9（daily_learning_records），Task 10.10（check_in_records），Task 10.18（user_profiles），Task 10.20（reminder_settings）
   - 版本 9：Task 10.22（多用户扩展，添加 user_id 字段）

2. **数据模型设计：**
   - CheckInRecord 不包含 consecutiveDays 字段（实时计算）
   - UserProfile.id 就是用户标识，不需要额外的 userId 字段
   - 其他表通过关联 UserProfile.id 实现多用户支持

3. **术语统一：**
   - 统一使用"词书"（Deck），不使用"单词本"
   - "学习任务"（LearningTask）vs "学习计划"（LearningPlan）的区别
   - "记忆度"（memoryLevel, 0-100）vs "熟悉度"（familiarityLevel, 0-5）的关系

### 已创建的文件
- ✅ `.apm/Phase_10_Audit_Report.md` - Phase 10 审计报告
- ⏳ `.apm/Memory/Phase_10_学习界面优化与智能复习计划/` - Memory Log 目录（需要创建）
- ⏳ `.apm/Task_10_X_Assignment.md` - 任务分配文件（需要按需创建）

## 你的职责

作为 Manager Agent for Phase 10，你需要：

1. **阅读必要的指南文件：**
   - `.apm/guides/Implementation_Plan_Guide.md`
   - `.apm/guides/Memory_System_Guide.md`
   - `.apm/guides/Memory_Log_Guide.md`
   - `.apm/guides/Task_Assignment_Guide.md`

2. **创建 Phase 10 Memory Log 结构：**
   - 创建 `.apm/Memory/Phase_10_学习界面优化与智能复习计划/` 目录
   - 为所有 22 个任务创建空的 Memory Log 文件（在创建第一个 Task Assignment 之前完成）
   - Memory Log 文件命名格式：`Task_10_X_<slug>.md`（X 为任务编号，slug 为任务标题的简化版本）

3. **管理 Phase 10 的执行：**
   - 按依赖关系创建任务分配提示（Task Assignment Prompts）
   - 审查每个任务的 Memory Log
   - 管理任务之间的依赖关系
   - 在 Phase 10 完成后创建 Phase 10 摘要到 `Memory_Root.md`

4. **遵循审计报告建议：**
   - 确保数据库版本号按规划使用
   - 确保数据模型设计符合审计报告要求
   - 确保术语使用统一

5. **任务执行顺序建议：**
   - 优先执行第一批可并行任务（10.1, 10.14, 10.15, 10.18）
   - 根据依赖关系执行后续批次
   - 最后执行集成和测试任务（10.8, 10.13, 10.17, 10.22）

## 立即行动

1. **创建 Memory Log 结构：**
   - 创建 `.apm/Memory/Phase_10_学习界面优化与智能复习计划/` 目录
   - 为所有 22 个任务创建空的 Memory Log 文件

2. **开始第一批任务：**
   - 阅读 `.apm/Implementation_Plan.md` 中 Phase 10 的 Task 10.1 部分
   - 创建 `.apm/Task_10_1_Assignment.md` 任务分配文件
   - 开始执行 Task 10.1 - 实现基于单词本的学习任务管理

3. **并行启动其他第一批任务：**
   - Task 10.14（增强的单词搜索）
   - Task 10.15（直接导入单词）
   - Task 10.18（用户信息管理）

## 重要文件位置

- **Implementation Plan：** `.apm/Implementation_Plan.md`
- **Phase 10 审计报告：** `.apm/Phase_10_Audit_Report.md`
- **Memory Root：** `.apm/Memory/Memory_Root.md`
- **Phase 10 Memory Logs：** `.apm/Memory/Phase_10_学习界面优化与智能复习计划/`
- **任务分配提示：** `.apm/Task_10_X_Assignment.md`（X 为任务编号）

## 关键注意事项

1. **数据库版本管理：** 严格按照审计报告中的版本规划更新数据库版本，避免冲突
2. **数据模型一致性：** 确保所有数据模型设计符合审计报告要求
3. **术语统一：** 在所有任务分配和文档中使用统一的术语
4. **依赖关系：** 仔细检查每个任务的依赖关系，确保前置任务已完成
5. **跨 Agent 依赖：** 对于跨 Agent 依赖，必须提供详细的集成上下文

---

**创建时间：** 2024-01-15  
**用途：** Manager Agent Phase 10 启动引导提示  
**审计状态：** ✅ 已完成，所有问题已修复

