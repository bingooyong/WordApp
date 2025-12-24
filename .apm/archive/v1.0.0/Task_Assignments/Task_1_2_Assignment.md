---
task_ref: "Task 1.2 - 设计 SQLite 数据库 Schema"
agent_assignment: "Agent_DataArchitect"
memory_log_path: ".apm/Memory/Phase_01_数据架构与模型设计/Task_1_2_设计_SQLite_数据库_Schema.md"
execution_type: "multi-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 设计 SQLite 数据库 Schema

## Task Reference
Implementation Plan: **Task 1.2 - 设计 SQLite 数据库 Schema** assigned to **Agent_DataArchitect**

## Context from Dependencies
基于你在 Task 1.1 中创建的 JSON 格式规范（`docs/data_format_specification.md`），使用以下关键设计要点：

**关键输出参考：**
- JSON 格式规范文档：`docs/data_format_specification.md`
- 单词对象字段：word, frequency, tags (Object), pos (Array<String>), meanings (Array<String>), phonetic (String), examples (Array<String>), is_mastered (Boolean)
- 标签体系结构：tags 对象采用键值对形式，键为标签类型，值为标签值数组（如 year: [2018, 2019], question_type: ["reading"]）
- Metadata 结构：generated_at, total_words, tag_schema

**集成要点：**
- 数据库 Schema 必须能够存储 Task 1.1 定义的所有字段
- 标签体系需要支持多对多关系（一个单词可以有多个标签，一个标签可以关联多个单词）
- is_mastered 字段必须建立索引以支持快速筛选
- 标签值可以是数组（如年份数组），需要在关联表中支持

## Objective
设计支持标签体系、熟练掌握标记和多维度查询的 SQLite 数据库 Schema，确保数据完整性、查询性能和未来扩展性。

## Detailed Instructions
完成以下步骤，按顺序执行。**AWAIT USER CONFIRMATION** before proceeding to each subsequent step.

1. **设计核心表结构：** 设计 words 表，包含以下字段：
   - `id` (INTEGER PRIMARY KEY AUTOINCREMENT): 主键
   - `word` (TEXT UNIQUE NOT NULL): 单词本身，建立唯一索引
   - `frequency` (INTEGER NOT NULL): 单词出现频率
   - `pos` (TEXT): 词性，存储 JSON 数组字符串（如 `["n.", "adj."]`）
   - `meanings` (TEXT): 中文释义，存储 JSON 数组字符串（如 `["能量", "活力"]`）
   - `phonetic` (TEXT): 音标
   - `examples` (TEXT): 例句，存储 JSON 数组字符串
   - `is_mastered` (INTEGER NOT NULL DEFAULT 0): 熟练掌握标记（0=false, 1=true），建立索引
   - `created_at` (TEXT NOT NULL): 创建时间（ISO 8601 格式）
   - `updated_at` (TEXT NOT NULL): 更新时间（ISO 8601 格式）

2. **设计标签表结构：** 设计以下表：
   - `tags` 表：包含 `id` (INTEGER PRIMARY KEY AUTOINCREMENT), `name` (TEXT NOT NULL), `type` (TEXT NOT NULL), `description` (TEXT)
   - `word_tags` 关联表：包含 `word_id` (INTEGER), `tag_id` (INTEGER), `value` (TEXT), PRIMARY KEY(word_id, tag_id)，外键约束到 words 和 tags 表
   - `value` 字段存储标签值（可以是整数、字符串或布尔值的字符串表示）

3. **设计年份标签数据模型：** 在 word_tags 表中支持 year 标签类型：
   - 在 tags 表中创建 type='year' 的标签记录
   - value 字段存储年份整数（作为 TEXT 存储，如 "2018"）
   - 支持一个单词关联多个年份（多个 word_tags 记录）

4. **设计题型标签数据模型：** 在 word_tags 表中支持 question_type 标签类型：
   - 在 tags 表中创建 type='question_type' 的标签记录
   - value 字段存储字符串（如 "reading", "translation", "cloze"）
   - 支持一个单词关联多种题型（多个 word_tags 记录）

5. **设计索引策略：** 创建以下索引：
   - `words.word` 的唯一索引（已在表定义中通过 UNIQUE 实现）
   - `word_tags(word_id, tag_id)` 的复合索引，支持快速查询单词的所有标签
   - `words.is_mastered` 的索引，支持快速筛选已掌握/未掌握单词
   - 为常用查询组合创建复合索引（如 word_tags(tag_id, value) 用于按标签类型和值筛选）

6. **生成完整 Schema SQL 文件：** 在 `.apm/Data/schema.sql` 编写包含所有 CREATE TABLE 和 CREATE INDEX 语句的 SQL 文件：
   - 使用 `CREATE TABLE IF NOT EXISTS` 确保语句可重复执行
   - 使用 `CREATE INDEX IF NOT EXISTS` 创建索引
   - 包含外键约束（如果 SQLite 版本支持）
   - 添加必要的注释说明每个表和索引的用途

7. **创建 Schema 设计文档：** 在 `.apm/Data/schema_design.md` 编写设计文档，说明：
   - 每个表的设计理由（为什么这样设计，如何映射 JSON 格式）
   - 索引选择依据和性能考虑（为什么选择这些索引，查询性能优化）
   - 数据关系图（使用文本或 Mermaid 图表展示表之间的关系）
   - 未来扩展建议（如何添加新标签类型、如何扩展字段等）

**重要约束：**
- 必须支持多对多关系（单词-标签），使用关联表 word_tags
- is_mastered 字段必须建立索引以支持快速筛选
- 标签表设计必须支持动态标签类型扩展（通过 tags.type 字段）
- 考虑查询性能，为常用查询路径建立复合索引
- 使用 SQLite 标准数据类型，确保跨平台兼容性
- 数组字段（pos, meanings, examples）存储为 JSON 字符串，便于序列化和反序列化

## Expected Output
- **主要交付物：** 
  - Schema SQL 文件（`.apm/Data/schema.sql`），包含所有 CREATE TABLE 和 CREATE INDEX 语句
  - Schema 设计文档（`.apm/Data/schema_design.md`），说明表结构设计理由、索引选择依据、数据关系图和未来扩展建议
- **成功标准：** 
  - SQL 文件包含完整的表结构定义（words, tags, word_tags）
  - 所有必要的索引都已创建
  - SQL 语句可重复执行（使用 IF NOT EXISTS）
  - 设计文档详细说明了设计理由和性能考虑
  - Schema 支持 Task 1.1 定义的所有 JSON 字段
  - 支持多对多标签关系
  - is_mastered 字段有索引
- **文件位置：** 
  - `.apm/Data/schema.sql`
  - `.apm/Data/schema_design.md`

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_01_数据架构与模型设计/Task_1_2_设计_SQLite_数据库_Schema.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

