# SQLite 数据库 Schema 设计文档

本文档详细说明了 MBA 考研英语背单词 App 的 SQLite 数据库 Schema 设计，包括表结构设计理由、索引策略、数据关系图和未来扩展建议。

**版本**: 1.0  
**创建日期**: 2024-01-15  
**基于**: Task 1.1 JSON 数据格式规范

---

## 1. 设计概述

本数据库 Schema 设计旨在支持：
- 单词数据存储（映射 JSON 格式规范中的所有字段）
- 多维度标签体系（支持多对多关系）
- 熟练掌握标记功能
- 高效的多维度查询
- 未来扩展性（支持新标签类型和字段）

---

## 2. 表结构设计

### 2.1 words 表（单词表）

#### 表结构

| 字段名 | 类型 | 约束 | 说明 |
|--------|------|------|------|
| `id` | INTEGER | PRIMARY KEY AUTOINCREMENT | 主键，自增 |
| `word` | TEXT | UNIQUE NOT NULL | 单词本身（小写） |
| `frequency` | INTEGER | NOT NULL | 单词出现频率 |
| `pos` | TEXT | NULL | 词性数组（JSON 字符串） |
| `meanings` | TEXT | NULL | 中文释义数组（JSON 字符串） |
| `phonetic` | TEXT | NULL | 音标 |
| `examples` | TEXT | NULL | 例句数组（JSON 字符串） |
| `is_mastered` | INTEGER | NOT NULL DEFAULT 0 | 熟练掌握标记（0=false, 1=true） |
| `created_at` | TEXT | NOT NULL | 创建时间（ISO 8601） |
| `updated_at` | TEXT | NOT NULL | 更新时间（ISO 8601） |

#### 设计理由

1. **主键选择**: 使用 `INTEGER PRIMARY KEY AUTOINCREMENT` 作为主键，确保唯一性和查询性能。SQLite 的 INTEGER PRIMARY KEY 会自动成为表的 rowid，查询效率最高。

2. **word 字段唯一性**: 通过 `UNIQUE NOT NULL` 约束确保单词唯一性，同时自动创建唯一索引，支持快速单词查找。

3. **数组字段存储**: `pos`、`meanings`、`examples` 字段存储为 JSON 字符串，原因：
   - SQLite 不原生支持数组类型
   - JSON 字符串便于序列化和反序列化
   - 与 JSON 格式规范兼容，便于数据导入导出
   - 未来可以使用 SQLite 的 JSON1 扩展进行查询

4. **is_mastered 字段**: 使用 `INTEGER` 类型（0/1）而非 `BOOLEAN`，原因：
   - SQLite 不原生支持 BOOLEAN 类型
   - INTEGER 类型在 SQLite 中性能最佳
   - 符合 SQLite 布尔值存储惯例
   - 便于建立索引和查询

5. **时间戳字段**: 使用 `TEXT` 类型存储 ISO 8601 格式时间戳，原因：
   - 跨平台兼容性好
   - 便于人类阅读和调试
   - 与 JSON 格式规范中的 `generated_at` 格式一致

#### 映射 JSON 格式

| JSON 字段 | 数据库字段 | 转换说明 |
|-----------|-----------|----------|
| `word` | `word` | 直接映射 |
| `frequency` | `frequency` | 直接映射 |
| `pos` | `pos` | 数组序列化为 JSON 字符串 |
| `meanings` | `meanings` | 数组序列化为 JSON 字符串 |
| `phonetic` | `phonetic` | 直接映射 |
| `examples` | `examples` | 数组序列化为 JSON 字符串 |
| `is_mastered` | `is_mastered` | Boolean 转换为 INTEGER (false=0, true=1) |
| - | `created_at` | 导入时生成 |
| - | `updated_at` | 导入时生成 |

---

### 2.2 tags 表（标签类型表）

#### 表结构

| 字段名 | 类型 | 约束 | 说明 |
|--------|------|------|------|
| `id` | INTEGER | PRIMARY KEY AUTOINCREMENT | 主键，自增 |
| `name` | TEXT | NOT NULL | 标签类型名称（如 "year"） |
| `type` | TEXT | NOT NULL UNIQUE | 标签类型标识（与 name 相同） |
| `description` | TEXT | NULL | 标签类型描述 |

#### 设计理由

1. **标签类型元数据存储**: 此表存储标签类型的定义信息，对应 JSON 格式规范中的 `metadata.tag_schema`。

2. **type 字段唯一性**: `type` 字段设为 `UNIQUE`，确保每种标签类型只有一条记录，同时创建唯一索引支持快速查找。

3. **动态扩展支持**: 通过此表设计，可以在不修改表结构的情况下添加新标签类型，只需插入新记录即可。

4. **与 JSON 格式对应**: 
   - `name` 对应 `tag_schema` 中的键（如 "year"）
   - `description` 对应 `tag_schema` 中的 `description` 字段

#### 初始数据

表创建时会自动插入以下核心标签类型：

- `year`: 单词出现的年份
- `question_type`: 单词出现的题型
- `difficulty`: 单词难度等级
- `is_high_frequency`: 是否为高频词

---

### 2.3 word_tags 表（单词-标签关联表）

#### 表结构

| 字段名 | 类型 | 约束 | 说明 |
|--------|------|------|------|
| `word_id` | INTEGER | NOT NULL | 单词 ID（外键） |
| `tag_id` | INTEGER | NOT NULL | 标签类型 ID（外键） |
| `value` | TEXT | NOT NULL | 标签值（字符串形式） |
| - | - | PRIMARY KEY (word_id, tag_id, value) | 复合主键 |

#### 设计理由

1. **多对多关系支持**: 此表实现单词与标签之间的多对多关系：
   - 一个单词可以有多个标签（不同标签类型）
   - 一个单词的同一标签类型可以有多个值（如 year: [2018, 2019]）
   - 一个标签可以关联多个单词

2. **复合主键设计**: 使用 `(word_id, tag_id, value)` 作为复合主键，原因：
   - 支持一个单词的同一标签类型有多个值（如年份数组）
   - 防止重复记录
   - 确保数据完整性

3. **value 字段设计**: 使用 `TEXT` 类型存储所有标签值，原因：
   - SQLite 的类型系统灵活，TEXT 可以存储任何值
   - 统一类型便于查询和处理
   - 支持整数（如年份 "2018"）、字符串（如题型 "reading"）、布尔值（如 "true"/"false"）
   - 在应用层进行类型转换和验证

4. **外键约束**: 使用 `FOREIGN KEY` 约束确保数据完整性：
   - `word_id` 引用 `words.id`，删除单词时级联删除关联标签
   - `tag_id` 引用 `tags.id`，删除标签类型时级联删除关联记录

#### 映射 JSON 格式

JSON 格式中的标签对象：
```json
{
  "year": [2018, 2019],
  "question_type": ["reading"],
  "is_high_frequency": true
}
```

转换为数据库记录：
- `(word_id, tag_id(year), "2018")`
- `(word_id, tag_id(year), "2019")`
- `(word_id, tag_id(question_type), "reading")`
- `(word_id, tag_id(is_high_frequency), "true")`

---

## 3. 索引策略

### 3.1 索引设计原则

1. **查询性能优化**: 为常用查询路径创建索引
2. **写入性能平衡**: 避免过度索引，考虑写入性能
3. **复合索引优化**: 为多条件查询创建复合索引
4. **唯一性保证**: 通过 UNIQUE 约束自动创建唯一索引

### 3.2 索引列表

#### words 表索引

| 索引名 | 字段 | 类型 | 用途 |
|--------|------|------|------|
| `idx_words_is_mastered` | `is_mastered` | 单列索引 | 快速筛选已掌握/未掌握单词 |
| - | `word` | UNIQUE 索引（自动） | 快速单词查找，确保唯一性 |

**性能考虑**:
- `is_mastered` 索引支持常用查询：`SELECT * FROM words WHERE is_mastered = 0`
- `word` 唯一索引支持快速单词查找和唯一性检查

#### tags 表索引

| 索引名 | 字段 | 类型 | 用途 |
|--------|------|------|------|
| `idx_tags_type` | `type` | UNIQUE 索引 | 快速标签类型查找，确保唯一性 |

**性能考虑**:
- `type` 唯一索引支持快速查找标签类型：`SELECT * FROM tags WHERE type = 'year'`

#### word_tags 表索引

| 索引名 | 字段 | 类型 | 用途 |
|--------|------|------|------|
| `idx_word_tags_word_tag` | `(word_id, tag_id)` | 复合索引 | 查询单词的特定标签 |
| `idx_word_tags_tag_value` | `(tag_id, value)` | 复合索引 | 按标签类型和值筛选单词 |
| `idx_word_tags_word_id` | `word_id` | 单列索引 | 查询单词的所有标签 |
| `idx_word_tags_tag_id` | `tag_id` | 单列索引 | 查询标签的所有关联单词 |

**性能考虑**:

1. **idx_word_tags_word_tag**: 
   - 支持查询：`SELECT * FROM word_tags WHERE word_id = ? AND tag_id = ?`
   - 用于获取某个单词的特定标签类型的所有值

2. **idx_word_tags_tag_value**: 
   - 支持查询：`SELECT word_id FROM word_tags WHERE tag_id = ? AND value = ?`
   - 用于按标签类型和值筛选单词（如查找所有 2018 年的单词）

3. **idx_word_tags_word_id**: 
   - 支持查询：`SELECT * FROM word_tags WHERE word_id = ?`
   - 用于获取某个单词的所有标签

4. **idx_word_tags_tag_id**: 
   - 支持查询：`SELECT * FROM word_tags WHERE tag_id = ?`
   - 用于获取某个标签类型的所有关联单词

### 3.3 查询性能优化示例

#### 示例 1: 查找所有未掌握的单词
```sql
SELECT * FROM words WHERE is_mastered = 0;
```
**索引使用**: `idx_words_is_mastered`

#### 示例 2: 查找 2018 年的所有单词
```sql
SELECT w.* FROM words w
JOIN word_tags wt ON w.id = wt.word_id
JOIN tags t ON wt.tag_id = t.id
WHERE t.type = 'year' AND wt.value = '2018';
```
**索引使用**: `idx_word_tags_tag_value`, `idx_tags_type`

#### 示例 3: 查找某个单词的所有标签
```sql
SELECT t.name, t.type, wt.value FROM word_tags wt
JOIN tags t ON wt.tag_id = t.id
WHERE wt.word_id = ?;
```
**索引使用**: `idx_word_tags_word_id`

#### 示例 4: 多维度筛选（2018 年 + 阅读题型 + 未掌握）
```sql
SELECT DISTINCT w.* FROM words w
JOIN word_tags wt1 ON w.id = wt1.word_id
JOIN tags t1 ON wt1.tag_id = t1.id AND t1.type = 'year' AND wt1.value = '2018'
JOIN word_tags wt2 ON w.id = wt2.word_id
JOIN tags t2 ON wt2.tag_id = t2.id AND t2.type = 'question_type' AND wt2.value = 'reading'
WHERE w.is_mastered = 0;
```
**索引使用**: `idx_word_tags_tag_value`, `idx_words_is_mastered`

---

## 4. 数据关系图

```
┌─────────────────┐
│     words        │
├─────────────────┤
│ id (PK)         │
│ word (UNIQUE)   │◄─────┐
│ frequency       │      │
│ pos             │      │
│ meanings        │      │
│ phonetic        │      │
│ examples        │      │
│ is_mastered     │      │
│ created_at      │      │
│ updated_at      │      │
└─────────────────┘      │
         │                │
         │                │
         │ 1:N            │
         │                │
         ▼                │
┌─────────────────┐       │
│   word_tags     │       │
├─────────────────┤       │
│ word_id (FK)    │───────┘
│ tag_id (FK)     │───────┐
│ value           │       │
│ PK(word_id,     │       │
│   tag_id,       │       │
│   value)        │       │
└─────────────────┘       │
         │                │
         │                │
         │ N:1            │
         │                │
         ▼                │
┌─────────────────┐       │
│      tags      │       │
├─────────────────┤       │
│ id (PK)        │◄───────┘
│ name           │
│ type (UNIQUE)  │
│ description    │
└─────────────────┘
```

**关系说明**:
- `words` 与 `word_tags`: 一对多关系（一个单词可以有多个标签关联）
- `tags` 与 `word_tags`: 一对多关系（一个标签类型可以关联多个单词）
- `word_tags` 通过 `word_id` 和 `tag_id` 外键关联两个表

---

## 5. 未来扩展建议

### 5.1 添加新标签类型

**无需修改表结构**，只需：

1. 在 `tags` 表中插入新标签类型记录：
```sql
INSERT INTO tags (name, type, description) 
VALUES ('new_tag', 'new_tag', '新标签类型描述');
```

2. 在 `word_tags` 表中使用新标签类型：
```sql
INSERT INTO word_tags (word_id, tag_id, value)
VALUES (?, (SELECT id FROM tags WHERE type = 'new_tag'), 'tag_value');
```

### 5.2 扩展 words 表字段

如果需要添加新字段（如 `pronunciation_audio_url`）：

```sql
ALTER TABLE words ADD COLUMN pronunciation_audio_url TEXT;
```

**注意事项**:
- SQLite 的 `ALTER TABLE ADD COLUMN` 只能添加列到表末尾
- 新字段默认为 NULL，不影响现有数据
- 如需默认值，使用 `ALTER TABLE ... ADD COLUMN ... DEFAULT value`

### 5.3 性能优化扩展

1. **使用 JSON1 扩展**: 如果 SQLite 版本支持，可以使用 JSON1 扩展对 JSON 字符串字段进行查询：
```sql
SELECT * FROM words WHERE json_extract(pos, '$[0]') = 'n.';
```

2. **分区表**: 如果单词数量非常大（> 100万），可以考虑按年份或其他维度分区。

3. **全文搜索**: 如果需要全文搜索功能，可以使用 FTS5 扩展创建虚拟表。

### 5.4 数据迁移策略

1. **版本管理**: 在 `metadata` 表中记录 Schema 版本，支持版本升级和迁移。

2. **备份策略**: 定期备份数据库，支持数据恢复。

3. **增量更新**: 支持增量导入，只更新变更的单词数据。

---

## 6. 数据完整性约束

### 6.1 外键约束

- `word_tags.word_id` → `words.id` (ON DELETE CASCADE)
- `word_tags.tag_id` → `tags.id` (ON DELETE CASCADE)

**级联删除行为**:
- 删除单词时，自动删除该单词的所有标签关联
- 删除标签类型时，自动删除所有使用该标签类型的关联记录

### 6.2 唯一性约束

- `words.word`: 确保单词唯一性
- `tags.type`: 确保标签类型唯一性
- `word_tags(word_id, tag_id, value)`: 确保标签关联唯一性

### 6.3 非空约束

- `words.word`, `words.frequency`, `words.is_mastered`, `words.created_at`, `words.updated_at`: 必需字段
- `tags.name`, `tags.type`: 必需字段
- `word_tags.word_id`, `word_tags.tag_id`, `word_tags.value`: 必需字段

---

## 7. 与 JSON 格式规范的对应关系

### 7.1 数据导入流程

1. **解析 JSON**: 读取 JSON 文件，解析 `words` 数组和 `metadata` 对象
2. **插入单词**: 将每个单词对象插入 `words` 表
3. **处理标签**: 
   - 检查 `tags` 表中是否存在标签类型，不存在则插入
   - 将标签对象转换为 `word_tags` 记录（数组值拆分为多条记录）
4. **验证数据**: 检查数据完整性（外键、唯一性等）

### 7.2 数据导出流程

1. **查询单词**: 从 `words` 表查询所有单词
2. **查询标签**: 为每个单词查询所有标签，组装为标签对象
3. **组装 JSON**: 将数据组装为符合 JSON 格式规范的结构
4. **生成 metadata**: 从 `tags` 表生成 `tag_schema`，统计 `total_words`

---

## 8. 总结

本 Schema 设计具有以下特点：

1. **完整性**: 完整映射 JSON 格式规范中的所有字段
2. **灵活性**: 支持多维度标签体系，支持未来扩展
3. **性能**: 通过合理的索引设计优化查询性能
4. **可维护性**: 清晰的表结构和关系，便于维护和扩展
5. **兼容性**: 使用 SQLite 标准特性，确保跨平台兼容

---

**文档版本**: 1.0  
**最后更新**: 2024-01-15  
**维护者**: Agent_DataArchitect

