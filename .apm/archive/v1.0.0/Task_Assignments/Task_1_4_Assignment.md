---
task_ref: "Task 1.4 - 设计标签体系详细规范"
agent_assignment: "Agent_DataArchitect"
memory_log_path: ".apm/Memory/Phase_01_数据架构与模型设计/Task_1_4_设计标签体系详细规范.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 设计标签体系详细规范

## Task Reference
Implementation Plan: **Task 1.4 - 设计标签体系详细规范** assigned to **Agent_DataArchitect**

## Context from Dependencies
基于你在 Task 1.1 中创建的 JSON 格式规范（`docs/data_format_specification.md`），使用以下关键设计要点：

**关键输出参考：**
- JSON 格式规范文档：`docs/data_format_specification.md`
- 标签体系基础结构：tags 对象采用键值对形式，键为标签类型（String），值为标签值数组（Array）
- 核心标签类型已在 JSON 格式规范中定义：year (Integer[]), question_type (String[]), difficulty (String[]), is_high_frequency (Boolean)
- Metadata 中的 tag_schema 用于描述标签类型定义

**集成要点：**
- 标签体系详细规范应补充 Task 1.1 的格式规范
- 需要提供详细的标签值规范和验证规则
- 需要设计标签扩展机制，支持未来添加新标签类型
- 需要提供实际使用示例（JSON 示例、SQL 查询示例）

## Objective
设计灵活的标签体系详细规范，支持多维度词汇分类和查询，提供扩展机制以支持未来新标签类型的添加。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **定义核心标签类型详细规范：** 
   - **year 标签：** Integer[] 类型，支持多个年份（如 [2018, 2019]），表示单词出现的年份
   - **question_type 标签：** String[] 类型，支持多种题型（如 ["reading", "translation"]），表示单词出现的题型
   - **difficulty 标签：** String[] 类型，支持难度等级（如 ["easy", "medium", "hard"]），表示单词的难度
   - **is_high_frequency 标签：** Boolean 类型，标记是否为高频词（true/false）
   - 为每个标签类型提供详细说明：用途、数据格式、使用场景

2. **定义标签值规范：** 
   - **year 范围：** 2010-2025 及未来年份，必须是有效的年份整数
   - **question_type 枚举值：** reading（阅读理解）, translation（翻译）, cloze（完形填空），支持未来扩展新题型
   - **difficulty 等级：** easy（简单）, medium（中等）, hard（困难）
   - **is_high_frequency：** 布尔值（true/false）
   - 为每个标签值提供验证规则（格式验证、范围验证、枚举值验证）

3. **设计标签扩展机制：** 
   - **标签注册机制：** 定义如何注册新标签类型（通过 metadata.tag_schema 或配置文件）
   - **标签值验证规则：** 定义标签值的验证规则（类型验证、范围验证、格式验证）
   - **扩展指南：** 说明如何在不修改核心代码的情况下添加新标签类型
   - 提供扩展示例（如添加 "source" 标签类型，值为字符串数组）

4. **创建标签使用示例：** 
   - **JSON 示例：** 提供完整的 JSON 示例，展示多标签组合（如一个单词同时有年份、题型、难度标签）
   - **SQL 查询示例：** 提供 SQL 查询示例，展示多维度筛选（如查询 2018 年阅读理解的困难单词）
   - **扩展指南：** 提供扩展指南，说明如何添加新标签类型（步骤、代码示例、注意事项）

5. **创建标签体系设计文档：** 
   - 在 `docs/tag_system_design.md` 创建完整的标签体系设计文档
   - 包含以下内容：
     - 核心标签类型详细规范（每个标签类型的完整说明）
     - 标签值规范和验证规则（所有标签值的格式、范围、枚举值）
     - 标签扩展机制说明（如何注册、验证、使用新标签）
     - JSON 示例（至少 3-5 个单词示例，展示不同标签组合）
     - SQL 查询示例（多维度筛选查询示例）
     - 扩展指南（添加新标签类型的完整步骤和示例）
     - 使用场景和最佳实践（何时使用哪些标签、标签组合建议）

**重要约束：**
- 标签体系必须支持用户提出的灵活扩展需求（tag 年份、tag 题型等）
- 核心标签类型必须与 Task 1.1 的 JSON 格式规范一致
- 必须提供清晰的标签值规范（year 范围、question_type 枚举值等）
- 扩展机制必须支持在不修改核心代码的情况下添加新标签类型
- 文档必须包含实际使用示例，便于 Implementation Agent 理解

**参考文档：**
- Task 1.1 的 JSON 格式规范：`docs/data_format_specification.md`
- Task 1.2 的数据库 Schema：`.apm/Data/schema_design.md`（了解标签在数据库中的存储方式）

## Expected Output
- **主要交付物：** 标签体系设计文档（`docs/tag_system_design.md`），包含：
  - 核心标签类型详细规范
  - 标签值规范和验证规则
  - 标签扩展机制说明
  - JSON 示例、SQL 查询示例和扩展指南
- **成功标准：** 
  - 文档包含所有核心标签类型的详细规范
  - 所有标签值都有清晰的规范和验证规则
  - 标签扩展机制设计完整，支持未来扩展
  - 包含丰富的使用示例（JSON、SQL、扩展指南）
  - 文档补充了 Task 1.1 的格式规范，提供详细的设计说明
- **文件位置：** `docs/tag_system_design.md`

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_01_数据架构与模型设计/Task_1_4_设计标签体系详细规范.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

