# 下个版本开发设置指南

**版本：** v1.0.0 → v1.1.0（或后续版本）  
**创建日期：** 2024-12-23  
**目的：** 指导下个版本开发时的上下文理解和 APM 初始化

---

## 快速开始

### 1. 理解当前实现

在开始新版本开发前，**必须阅读**以下文档以理解 v1.0.0 的实现情况：

#### 必读文档（按优先级排序）

1. **`PROJECT_IMPLEMENTATION_SUMMARY.md`** ⭐⭐⭐
   - **用途：** 了解所有已实现的功能、数据模型、服务层、UI 组件
   - **内容：** 
     - 18 个数据模型详细说明
     - 26 个服务层详细说明
     - 30+ 个 UI 视图详细说明
     - 数据库 Schema（版本 9）
     - 关键功能实现清单
   - **阅读时间：** 约 30 分钟
   - **重要性：** ⭐⭐⭐ 最高优先级

2. **`DESIGN_DOCUMENTATION_SUMMARY.md`** ⭐⭐⭐
   - **用途：** 理解关键设计决策和架构设计
   - **内容：**
     - 架构设计原则（MVVM + Repository）
     - 数据架构设计
     - 算法设计（SM-2、Leitner、易忘词识别）
     - 服务层设计
     - 10 个关键设计决策
   - **阅读时间：** 约 20 分钟
   - **重要性：** ⭐⭐⭐ 最高优先级

3. **`VERSION_INFO.md`** ⭐⭐
   - **用途：** 了解版本概述和技术栈
   - **内容：**
     - 版本概述
     - 技术栈
     - 数据库版本历史
     - 核心功能模块
     - 已知限制
   - **阅读时间：** 约 10 分钟
   - **重要性：** ⭐⭐ 高优先级

4. **`ARCHIVE_INDEX.md`** ⭐
   - **用途：** 了解归档内容结构
   - **内容：** 归档目录结构和文件清单
   - **阅读时间：** 约 5 分钟
   - **重要性：** ⭐ 参考

#### 可选参考文档

- **`Implementation_Plan/Implementation_Plan.md`** - 完整的实施计划（1693 行）
- **`Memory/Memory_Root.md`** - 所有阶段的完成情况摘要
- **`Reports/`** - 各种报告文件
- **`Task_Assignments/`** - 任务分配文件（如需了解具体任务细节）

---

## 关键信息速查

### 数据库版本
- **当前版本：** 9
- **版本历史：** 见 `VERSION_INFO.md`

### 项目完成情况
- **总阶段数：** 10 个（全部完成）
- **总任务数：** 69 个（全部完成）
- **完成状态：** 100% 完成

### 技术栈
- **开发语言：** Swift 5.9+
- **UI 框架：** SwiftUI
- **数据库：** SQLite（版本 9）
- **架构模式：** MVVM + Repository
- **平台：** macOS 13.0+

### 核心功能模块
1. 数据管理（JSON 导入、数据库管理）
2. 学习功能（单词卡片、自评机制、学习队列）
3. 复习算法（SM-2、Leitner、智能复习计划）
4. 学习追踪（进度追踪、每日记录、打卡系统）
5. 词书管理（创建、搜索、导入）
6. 用户功能（用户信息、学习统计、提醒设置）
7. 易忘词功能（识别、词书生成、强化学习）
8. 熟练掌握标记（标记、复习排除）

---

## 新版本开发流程

### 步骤 1：理解现有实现（1-2 小时）

1. **阅读必读文档**
   - `PROJECT_IMPLEMENTATION_SUMMARY.md`
   - `DESIGN_DOCUMENTATION_SUMMARY.md`
   - `VERSION_INFO.md`

2. **查看代码实现**
   - 浏览 `WordApp/Models/` 了解数据模型
   - 浏览 `WordApp/Services/` 了解服务层
   - 浏览 `WordApp/Views/` 了解 UI 组件

3. **理解数据库 Schema**
   - 查看 `Data/schema.sql`
   - 查看 `Data/schema_design.md`

### 步骤 2：规划新版本功能（1-2 小时）

1. **确定新功能需求**
   - 基于现有功能分析
   - 参考 `PROJECT_IMPLEMENTATION_SUMMARY.md` 中的"后续版本开发建议"

2. **分析影响范围**
   - 确定需要修改的数据模型
   - 确定需要修改的服务层
   - 确定需要修改的 UI 组件
   - 确定数据库 Schema 变更（如需要）

3. **设计新功能**
   - 遵循现有架构设计（MVVM + Repository）
   - 遵循现有设计原则（见 `DESIGN_DOCUMENTATION_SUMMARY.md`）
   - 保持与现有代码风格一致

### 步骤 3：初始化新版本 APM（30 分钟）

1. **创建新版本目录**
   ```bash
   mkdir -p .apm/archive/v1.1.0
   ```

2. **创建新的 Implementation Plan**
   - 参考 `archive/v1.0.0/Implementation_Plan/Implementation_Plan.md`
   - 创建新的实施计划，包含新功能的任务

3. **创建新的 Memory 系统**
   - 创建新的 `Memory/` 目录
   - 创建新的 `Memory_Root.md`

4. **创建新的 Task Assignments**
   - 根据新的 Implementation Plan 创建任务分配

### 步骤 4：开发新功能

1. **遵循现有设计**
   - 使用现有的架构模式
   - 遵循现有的设计原则
   - 保持代码风格一致

2. **更新数据库 Schema（如需要）**
   - 更新数据库版本号
   - 实现数据库迁移逻辑
   - 更新 `Data/schema.sql`

3. **实现新功能**
   - 创建新的数据模型（如需要）
   - 创建新的服务层（如需要）
   - 创建新的 UI 组件（如需要）

### 步骤 5：测试和归档

1. **测试新功能**
   - 单元测试
   - 集成测试
   - 功能测试

2. **归档新版本**
   - 归档所有 APM 文件到 `archive/v1.1.0/`
   - 创建新的项目实现总结
   - 创建新的设计文档总结

---

## 关键设计决策参考

### 必须遵循的设计决策

1. **数据模型设计**
   - 所有模型实现 Codable、Identifiable、Equatable
   - 提供 `toDatabaseRow()` 和 `init(fromDatabaseRow:)` 方法
   - 使用 ISO 8601 格式存储日期

2. **服务层设计**
   - 使用协议抽象（`*ServiceProtocol`）
   - 核心服务使用单例模式（DatabaseService, Theme）
   - 完善的错误处理

3. **数据库设计**
   - 使用版本号管理 Schema 变更
   - 为常用查询路径创建索引
   - 使用外键约束确保数据完整性

4. **UI 设计**
   - 使用 SwiftUI
   - 遵循 MVVM 架构
   - 使用 Theme 系统统一管理样式

### 可以扩展的设计

1. **多用户功能**
   - 参考 `docs/MultiUser_Extension_Design.md`
   - 数据库已预留 `user_id` 字段

2. **新算法**
   - 使用协议抽象添加新算法
   - 保持算法切换功能

3. **新标签类型**
   - 标签体系支持动态扩展
   - 参考现有标签实现

---

## 常见问题

### Q1: 如何添加新的数据模型？

**A:** 参考 `PROJECT_IMPLEMENTATION_SUMMARY.md` 中的"已实现的数据模型"部分，遵循以下步骤：
1. 创建新的 Swift 文件（如 `NewModel.swift`）
2. 实现 Codable、Identifiable、Equatable 协议
3. 提供数据库操作方法
4. 更新数据库 Schema（如需要）
5. 创建对应的服务层（如需要）

### Q2: 如何添加新的服务？

**A:** 参考 `PROJECT_IMPLEMENTATION_SUMMARY.md` 中的"已实现的服务层"部分，遵循以下步骤：
1. 定义服务协议（`*ServiceProtocol`）
2. 实现服务类（`*Service.swift`）
3. 使用单例模式（如需要）
4. 完善的错误处理

### Q3: 如何修改数据库 Schema？

**A:** 参考 `DESIGN_DOCUMENTATION_SUMMARY.md` 中的"数据库设计"部分：
1. 更新数据库版本号（当前是 9）
2. 在 `DatabaseService.swift` 中实现迁移逻辑
3. 更新 `Data/schema.sql`
4. 测试数据库迁移

### Q4: 如何添加新的 UI 视图？

**A:** 参考 `PROJECT_IMPLEMENTATION_SUMMARY.md` 中的"已实现的 UI 视图"部分：
1. 创建新的 SwiftUI 视图文件
2. 使用现有的组件（CardView, ErrorView 等）
3. 遵循 MVVM 架构
4. 使用 Theme 系统

---

## 检查清单

在开始新版本开发前，确保：

- [ ] 已阅读 `PROJECT_IMPLEMENTATION_SUMMARY.md`
- [ ] 已阅读 `DESIGN_DOCUMENTATION_SUMMARY.md`
- [ ] 已阅读 `VERSION_INFO.md`
- [ ] 已理解现有架构设计
- [ ] 已理解数据库 Schema（版本 9）
- [ ] 已理解关键设计决策
- [ ] 已规划新功能需求
- [ ] 已分析影响范围
- [ ] 已创建新的 APM 目录结构

---

## 联系和支持

如有问题，请参考：
- **归档索引：** `ARCHIVE_INDEX.md`
- **版本信息：** `VERSION_INFO.md`
- **项目实现总结：** `PROJECT_IMPLEMENTATION_SUMMARY.md`
- **设计文档总结：** `DESIGN_DOCUMENTATION_SUMMARY.md`

---

**文档创建时间：** 2024-12-23  
**创建者：** Manager Agent

