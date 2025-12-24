# APM 目录说明

**当前版本：** v1.0.0（已归档）  
**归档位置：** `.apm/archive/v1.0.0/`

---

## 目录结构说明

### 保留的目录和文件

#### 1. `archive/` 目录
- **用途：** 存放已归档的版本
- **内容：** v1.0.0 及后续版本的完整归档
- **状态：** ✅ 保留

#### 2. `guides/` 目录
- **用途：** APM 系统指南文档
- **内容：** Memory System Guide, Task Assignment Guide 等
- **状态：** ✅ 保留（这些是通用指南，适用于所有版本）

#### 3. `Data/` 目录
- **用途：** 数据库 Schema 文件
- **内容：** schema.sql, schema_design.md
- **状态：** ✅ 保留（当前版本仍在使用）

#### 4. `docs/` 目录
- **用途：** 设计文档
- **内容：** MultiUser_Extension_Design.md 等
- **状态：** ✅ 保留（当前版本仍在使用）

#### 5. `metadata.json`
- **用途：** APM 系统元数据
- **状态：** ✅ 保留

---

## 已清理的文件

以下文件已归档到 `.apm/archive/v1.0.0/`，可以从 `.apm/` 根目录删除：

### 1. Implementation Plan
- ❌ `Implementation_Plan.md` - 已归档

### 2. Memory System
- ❌ `Memory/` 目录及其所有内容 - 已归档

### 3. Task Assignments
- ❌ `Task_*_Assignment.md` 所有文件（69 个）- 已归档

### 4. Reports
- ❌ `Phase_10_Audit_Report.md` - 已归档 ✅ 已清理
- ❌ `Phase_10_Completion_Report.md` - 已归档 ✅ 已清理
- ❌ `Phase_Completion_Audit.md` - 已归档 ✅ 已清理
- ❌ `Project_Completion_Summary.md` - 已归档 ✅ 已清理
- ❌ `BATCH_CREATION_REPORT.md` - 已归档 ✅ 已清理
- ❌ `Manager_Agent_*.md` - 已归档 ✅ 已清理

---

## 清理建议

### 可以安全删除的文件

以下文件已经归档，可以删除：

```bash
# 删除已归档的文件
rm .apm/Implementation_Plan.md
rm -rf .apm/Memory/
rm .apm/Task_*_Assignment.md
rm .apm/*_Report.md
rm .apm/*_Summary.md
rm .apm/*_Audit.md
rm .apm/Manager_Agent_*.md
```

### 必须保留的文件

以下文件需要保留：

- ✅ `archive/` 目录
- ✅ `guides/` 目录
- ✅ `Data/` 目录
- ✅ `docs/` 目录
- ✅ `metadata.json`
- ✅ `README.md`（本文件）

---

## 下个版本开发

### 1. 参考归档文件

开发新版本时，请参考 `.apm/archive/v1.0.0/` 中的以下文件：

- **项目实现总结：** `archive/v1.0.0/PROJECT_IMPLEMENTATION_SUMMARY.md`
- **设计文档总结：** `archive/v1.0.0/DESIGN_DOCUMENTATION_SUMMARY.md`
- **版本信息：** `archive/v1.0.0/VERSION_INFO.md`
- **归档索引：** `archive/v1.0.0/ARCHIVE_INDEX.md`

### 2. 重新初始化 APM

开发新版本时：
1. 创建新的 Implementation Plan
2. 创建新的 Memory 系统
3. 创建新的 Task Assignments
4. 完成后归档到 `archive/v1.1.0/`（或相应版本号）

---

**最后更新：** 2024-12-23

