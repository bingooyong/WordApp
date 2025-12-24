# 标签体系设计文档

本文档详细说明了 MBA 考研英语背单词 App 的标签体系设计，包括核心标签类型规范、标签值验证规则、扩展机制和使用示例。本文档补充了 Task 1.1 的 JSON 格式规范，提供详细的标签体系设计说明。

**版本**: 1.0  
**创建日期**: 2024-01-15  
**基于**: Task 1.1 JSON 数据格式规范

---

## 1. 设计概述

标签体系设计旨在支持：
- **多维度词汇分类**：通过不同标签类型对单词进行多维度分类
- **灵活查询**：支持基于标签的多维度筛选和查询
- **未来扩展**：支持在不修改核心代码的情况下添加新标签类型
- **数据完整性**：通过验证规则确保标签值的正确性

### 1.1 标签体系架构

标签体系采用键值对形式，支持以下特性：
- **标签类型（Key）**：字符串类型，标识标签的类别（如 "year", "question_type"）
- **标签值（Value）**：可以是数组或基本类型（Boolean, String, Number）
- **多值支持**：数组类型标签支持一个单词关联多个值（如多个年份）
- **类型安全**：通过 tag_schema 定义标签类型和值的约束

---

## 2. 核心标签类型详细规范

### 2.1 year 标签（年份标签）

#### 基本信息

| 属性 | 值 |
|------|-----|
| **标签类型** | `year` |
| **值类型** | `Array<Integer>` |
| **数组元素类型** | `Integer` |
| **是否必需** | 否（可选） |
| **是否可扩展** | 是 |

#### 用途说明

- **主要用途**：标识单词出现的年份，用于按年份筛选和统计单词
- **使用场景**：
  - 按年份筛选单词（如查找 2018 年的所有单词）
  - 统计不同年份的单词分布
  - 追踪单词在不同年份的出现情况

#### 数据格式

- **格式**：整数数组
- **示例值**：
  - 单个年份：`[2018]`
  - 多个年份：`[2018, 2019, 2020]`
  - 空数组：`[]`（表示该标签未应用）

#### 标签值规范

- **范围**：2010-2025 及未来年份
- **格式要求**：
  - 必须是有效的年份整数（4 位数字）
  - 范围：2010 ≤ year ≤ 当前年份 + 10（支持未来年份）
  - 数组中的年份可以重复（虽然不推荐）
  - 数组中的年份应按升序排列（推荐，非强制）

#### 验证规则

1. **类型验证**：值必须是数组类型
2. **元素类型验证**：数组元素必须是整数
3. **范围验证**：每个年份值必须在 2010-2035 范围内
4. **格式验证**：年份必须是 4 位数字

#### JSON 示例

```json
{
  "word": "energy",
  "tags": {
    "year": [2018, 2019]
  }
}
```

#### 数据库存储

- **表**：`word_tags`
- **存储方式**：每个年份值存储为一条记录
- **示例**：
  - `(word_id=1, tag_id=year_tag_id, value="2018")`
  - `(word_id=1, tag_id=year_tag_id, value="2019")`

---

### 2.2 question_type 标签（题型标签）

#### 基本信息

| 属性 | 值 |
|------|-----|
| **标签类型** | `question_type` |
| **值类型** | `Array<String>` |
| **数组元素类型** | `String` |
| **是否必需** | 否（可选） |
| **是否可扩展** | 是 |

#### 用途说明

- **主要用途**：标识单词出现的题型，用于按题型筛选和统计单词
- **使用场景**：
  - 按题型筛选单词（如查找阅读理解的所有单词）
  - 统计不同题型的单词分布
  - 针对特定题型进行单词复习

#### 数据格式

- **格式**：字符串数组
- **示例值**：
  - 单个题型：`["reading"]`
  - 多个题型：`["reading", "translation"]`
  - 空数组：`[]`（表示该标签未应用）

#### 标签值规范

- **枚举值**：
  - `"reading"` - 阅读理解
  - `"translation"` - 翻译
  - `"cloze"` - 完形填空
- **扩展性**：支持未来添加新题型（如 `"new_question_type"`）
- **格式要求**：
  - 字符串必须小写
  - 使用下划线分隔单词（如 `"new_question_type"`）
  - 数组中的题型可以重复（虽然不推荐）

#### 验证规则

1. **类型验证**：值必须是数组类型
2. **元素类型验证**：数组元素必须是字符串
3. **枚举值验证**：字符串值应在枚举列表中（或为可扩展的新值）
4. **格式验证**：字符串应为小写，使用下划线分隔

#### JSON 示例

```json
{
  "word": "digital",
  "tags": {
    "question_type": ["reading", "translation"]
  }
}
```

#### 数据库存储

- **表**：`word_tags`
- **存储方式**：每个题型值存储为一条记录
- **示例**：
  - `(word_id=1, tag_id=question_type_tag_id, value="reading")`
  - `(word_id=1, tag_id=question_type_tag_id, value="translation")`

---

### 2.3 difficulty 标签（难度标签）

#### 基本信息

| 属性 | 值 |
|------|-----|
| **标签类型** | `difficulty` |
| **值类型** | `Array<String>` |
| **数组元素类型** | `String` |
| **是否必需** | 否（可选） |
| **是否可扩展** | 否（固定枚举值） |

#### 用途说明

- **主要用途**：标识单词的难度等级，用于按难度筛选和分级学习
- **使用场景**：
  - 按难度筛选单词（如查找困难单词）
  - 分级学习（先学简单单词，再学困难单词）
  - 难度统计和分析

#### 数据格式

- **格式**：字符串数组
- **示例值**：
  - 单个难度：`["easy"]`
  - 多个难度：`["easy", "medium"]`（不常见，但支持）
  - 空数组：`[]`（表示该标签未应用）

#### 标签值规范

- **枚举值**（固定，不可扩展）：
  - `"easy"` - 简单
  - `"medium"` - 中等
  - `"hard"` - 困难
- **格式要求**：
  - 字符串必须小写
  - 只能使用预定义的枚举值

#### 验证规则

1. **类型验证**：值必须是数组类型
2. **元素类型验证**：数组元素必须是字符串
3. **枚举值验证**：字符串值必须在 `["easy", "medium", "hard"]` 中
4. **格式验证**：字符串应为小写

#### JSON 示例

```json
{
  "word": "energy",
  "tags": {
    "difficulty": ["medium"]
  }
}
```

#### 数据库存储

- **表**：`word_tags`
- **存储方式**：每个难度值存储为一条记录
- **示例**：
  - `(word_id=1, tag_id=difficulty_tag_id, value="medium")`

---

### 2.4 is_high_frequency 标签（高频词标签）

#### 基本信息

| 属性 | 值 |
|------|-----|
| **标签类型** | `is_high_frequency` |
| **值类型** | `Boolean` |
| **是否必需** | 否（可选） |
| **是否可扩展** | 否（固定布尔值） |

#### 用途说明

- **主要用途**：标记是否为高频词，用于优先学习和重点复习
- **使用场景**：
  - 筛选高频词进行优先学习
  - 统计高频词数量
  - 高频词专项复习

#### 数据格式

- **格式**：布尔值
- **示例值**：
  - `true` - 是高频词
  - `false` - 不是高频词

#### 标签值规范

- **值类型**：布尔值（`true` 或 `false`）
- **默认值**：如果未提供，默认为 `false`
- **格式要求**：必须是有效的布尔值

#### 验证规则

1. **类型验证**：值必须是布尔类型
2. **值验证**：值必须是 `true` 或 `false`

#### JSON 示例

```json
{
  "word": "energy",
  "tags": {
    "is_high_frequency": true
  }
}
```

#### 数据库存储

- **表**：`word_tags`
- **存储方式**：布尔值存储为字符串（"true" 或 "false"）
- **示例**：
  - `(word_id=1, tag_id=is_high_frequency_tag_id, value="true")`

---

## 3. 标签值规范和验证规则

### 3.1 通用验证规则

所有标签值必须遵循以下通用验证规则：

1. **类型验证**：标签值必须符合 tag_schema 中定义的类型
2. **格式验证**：标签值必须符合格式要求（如小写、下划线分隔等）
3. **范围验证**：数值类型标签值必须在指定范围内
4. **枚举值验证**：字符串类型标签值应在枚举列表中（如果定义了枚举）

### 3.2 各标签类型的验证规则汇总

| 标签类型 | 类型验证 | 范围/枚举验证 | 格式验证 |
|---------|---------|--------------|---------|
| `year` | 数组，元素为整数 | 2010-2035 | 4 位数字 |
| `question_type` | 数组，元素为字符串 | reading, translation, cloze（可扩展） | 小写，下划线分隔 |
| `difficulty` | 数组，元素为字符串 | easy, medium, hard（固定） | 小写 |
| `is_high_frequency` | 布尔值 | true, false | 布尔值 |

### 3.3 验证错误处理

当标签值不符合规范时，应：
1. **记录警告**：记录不符合规范的标签值
2. **使用默认值**：如果可能，使用默认值（如 is_high_frequency 默认为 false）
3. **跳过无效值**：对于数组类型，跳过无效元素，保留有效元素
4. **错误报告**：在数据导入时报告验证错误

---

## 4. 标签扩展机制

### 4.1 扩展设计原则

标签体系设计支持在不修改核心代码的情况下添加新标签类型，遵循以下原则：

1. **注册机制**：通过 `metadata.tag_schema` 注册新标签类型
2. **验证规则**：为新标签类型定义验证规则
3. **数据库支持**：数据库 Schema 已支持动态标签类型（无需修改表结构）
4. **向后兼容**：新标签类型不影响现有标签和功能

### 4.2 标签注册机制

#### 4.2.1 在 JSON 中注册

在 JSON 文件的 `metadata.tag_schema` 中注册新标签类型：

```json
{
  "metadata": {
    "tag_schema": {
      "year": { ... },
      "question_type": { ... },
      "new_tag": {
        "type": "array",
        "value_type": "string",
        "description": "新标签类型描述",
        "enum": ["value1", "value2"],
        "extensible": true
      }
    }
  }
}
```

#### 4.2.2 在数据库中注册

在 `tags` 表中插入新标签类型记录：

```sql
INSERT INTO tags (name, type, description)
VALUES ('new_tag', 'new_tag', '新标签类型描述');
```

### 4.3 标签值验证规则定义

为新标签类型定义验证规则：

1. **类型验证**：定义标签值的类型（array, boolean, string, integer）
2. **值类型验证**：如果类型为 array，定义数组元素类型
3. **范围验证**：如果类型为 integer，定义数值范围
4. **枚举值验证**：如果类型为 string，定义枚举值列表
5. **扩展性**：定义是否支持扩展新值

### 4.4 扩展指南

#### 步骤 1：定义标签类型规范

在 `docs/tag_system_design.md` 中添加新标签类型的详细规范，包括：
- 基本信息（标签类型、值类型、是否必需、是否可扩展）
- 用途说明
- 数据格式
- 标签值规范
- 验证规则

#### 步骤 2：在 tag_schema 中注册

在 JSON 文件的 `metadata.tag_schema` 中添加新标签类型的定义：

```json
{
  "new_tag": {
    "type": "array",
    "value_type": "string",
    "description": "新标签类型描述",
    "enum": ["value1", "value2"],
    "extensible": true
  }
}
```

#### 步骤 3：在数据库中添加标签类型

在 `tags` 表中插入新标签类型记录：

```sql
INSERT INTO tags (name, type, description)
VALUES ('new_tag', 'new_tag', '新标签类型描述');
```

#### 步骤 4：在数据中使用新标签

在单词对象的 `tags` 中使用新标签：

```json
{
  "word": "example",
  "tags": {
    "year": [2018],
    "new_tag": ["value1", "value2"]
  }
}
```

### 4.5 扩展示例：添加 source 标签

假设要添加一个 `source` 标签，用于标识单词的来源（如 "textbook", "article", "video"）。

#### 步骤 1：定义标签规范

```markdown
### source 标签（来源标签）

- **标签类型**：`source`
- **值类型**：`Array<String>`
- **枚举值**：`["textbook", "article", "video"]`（可扩展）
- **用途**：标识单词的来源
```

#### 步骤 2：在 tag_schema 中注册

```json
{
  "source": {
    "type": "array",
    "value_type": "string",
    "description": "单词来源",
    "enum": ["textbook", "article", "video"],
    "extensible": true
  }
}
```

#### 步骤 3：在数据库中添加

```sql
INSERT INTO tags (name, type, description)
VALUES ('source', 'source', '单词来源');
```

#### 步骤 4：在数据中使用

```json
{
  "word": "example",
  "tags": {
    "year": [2018],
    "question_type": ["reading"],
    "source": ["textbook", "article"]
  }
}
```

---

## 5. 标签使用示例

### 5.1 JSON 示例

#### 示例 1：单个标签

```json
{
  "word": "energy",
  "frequency": 18,
  "tags": {
    "year": [2018]
  },
  "is_mastered": false
}
```

#### 示例 2：多个标签组合

```json
{
  "word": "digital",
  "frequency": 11,
  "tags": {
    "year": [2018, 2019],
    "question_type": ["reading"],
    "difficulty": ["easy"],
    "is_high_frequency": true
  },
  "is_mastered": false
}
```

#### 示例 3：复杂标签组合

```json
{
  "word": "power",
  "frequency": 11,
  "tags": {
    "year": [2018],
    "question_type": ["reading", "translation"],
    "difficulty": ["medium"],
    "is_high_frequency": false
  },
  "pos": ["n.", "v."],
  "meanings": ["力量", "权力", "电力"],
  "phonetic": "/ˈpaʊər/",
  "examples": ["Wind power is a clean energy source."],
  "is_mastered": true
}
```

#### 示例 4：完整单词列表

```json
{
  "words": [
    {
      "word": "energy",
      "frequency": 18,
      "tags": {
        "year": [2018],
        "question_type": ["reading"],
        "difficulty": ["medium"],
        "is_high_frequency": true
      },
      "pos": ["n."],
      "meanings": ["能量", "活力"],
      "phonetic": "/ˈɛnəd͡ʒi/",
      "examples": ["The energy is important."],
      "is_mastered": false
    },
    {
      "word": "digital",
      "frequency": 11,
      "tags": {
        "year": [2018, 2019],
        "question_type": ["reading"],
        "difficulty": ["easy"],
        "is_high_frequency": true
      },
      "pos": ["adj.", "n."],
      "meanings": ["数字的", "数字设备"],
      "phonetic": "/ˈdɪd͡ʒɪtəɫ/",
      "is_mastered": false
    },
    {
      "word": "wind",
      "frequency": 10,
      "tags": {
        "year": [2018],
        "question_type": ["reading"],
        "difficulty": ["easy"],
        "is_high_frequency": false
      },
      "pos": ["n.", "v."],
      "meanings": ["风", "缠绕"],
      "is_mastered": false
    }
  ],
  "metadata": {
    "generated_at": "2024-01-15T10:30:00Z",
    "total_words": 3,
    "tag_schema": {
      "year": {
        "type": "array",
        "value_type": "integer",
        "description": "单词出现的年份",
        "range": [2010, 2025],
        "extensible": true
      },
      "question_type": {
        "type": "array",
        "value_type": "string",
        "description": "单词出现的题型",
        "enum": ["reading", "translation", "cloze"],
        "extensible": true
      },
      "difficulty": {
        "type": "array",
        "value_type": "string",
        "description": "单词难度等级",
        "enum": ["easy", "medium", "hard"],
        "extensible": false
      },
      "is_high_frequency": {
        "type": "boolean",
        "description": "是否为高频词",
        "extensible": false
      }
    }
  }
}
```

### 5.2 SQL 查询示例

#### 示例 1：查询 2018 年的所有单词

```sql
SELECT DISTINCT w.*
FROM words w
JOIN word_tags wt ON w.id = wt.word_id
JOIN tags t ON wt.tag_id = t.id
WHERE t.type = 'year' AND wt.value = '2018';
```

#### 示例 2：查询阅读理解的单词

```sql
SELECT DISTINCT w.*
FROM words w
JOIN word_tags wt ON w.id = wt.word_id
JOIN tags t ON wt.tag_id = t.id
WHERE t.type = 'question_type' AND wt.value = 'reading';
```

#### 示例 3：查询 2018 年阅读理解的单词

```sql
SELECT DISTINCT w.*
FROM words w
JOIN word_tags wt1 ON w.id = wt1.word_id
JOIN tags t1 ON wt1.tag_id = t1.id AND t1.type = 'year' AND wt1.value = '2018'
JOIN word_tags wt2 ON w.id = wt2.word_id
JOIN tags t2 ON wt2.tag_id = t2.id AND t2.type = 'question_type' AND wt2.value = 'reading';
```

#### 示例 4：查询 2018 年阅读理解的困难单词

```sql
SELECT DISTINCT w.*
FROM words w
JOIN word_tags wt1 ON w.id = wt1.word_id
JOIN tags t1 ON wt1.tag_id = t1.id AND t1.type = 'year' AND wt1.value = '2018'
JOIN word_tags wt2 ON w.id = wt2.word_id
JOIN tags t2 ON wt2.tag_id = t2.id AND t2.type = 'question_type' AND wt2.value = 'reading'
JOIN word_tags wt3 ON w.id = wt3.word_id
JOIN tags t3 ON wt3.tag_id = t3.id AND t3.type = 'difficulty' AND wt3.value = 'hard';
```

#### 示例 5：查询高频词

```sql
SELECT DISTINCT w.*
FROM words w
JOIN word_tags wt ON w.id = wt.word_id
JOIN tags t ON wt.tag_id = t.id
WHERE t.type = 'is_high_frequency' AND wt.value = 'true';
```

#### 示例 6：查询未掌握的高频词

```sql
SELECT DISTINCT w.*
FROM words w
JOIN word_tags wt ON w.id = wt.word_id
JOIN tags t ON wt.tag_id = t.id
WHERE t.type = 'is_high_frequency' 
  AND wt.value = 'true'
  AND w.is_mastered = 0;
```

#### 示例 7：统计各年份的单词数量

```sql
SELECT wt.value AS year, COUNT(DISTINCT w.id) AS word_count
FROM words w
JOIN word_tags wt ON w.id = wt.word_id
JOIN tags t ON wt.tag_id = t.id
WHERE t.type = 'year'
GROUP BY wt.value
ORDER BY wt.value;
```

#### 示例 8：查询同时出现在 2018 和 2019 年的单词

```sql
SELECT DISTINCT w.*
FROM words w
WHERE w.id IN (
    SELECT wt1.word_id
    FROM word_tags wt1
    JOIN tags t1 ON wt1.tag_id = t1.id
    WHERE t1.type = 'year' AND wt1.value = '2018'
)
AND w.id IN (
    SELECT wt2.word_id
    FROM word_tags wt2
    JOIN tags t2 ON wt2.tag_id = t2.id
    WHERE t2.type = 'year' AND wt2.value = '2019'
);
```

---

## 6. 使用场景和最佳实践

### 6.1 标签使用场景

#### 场景 1：按年份学习

**需求**：按年份顺序学习单词，先学较早年份的单词

**实现**：
- 使用 `year` 标签筛选特定年份的单词
- 按年份排序，从早到晚学习

**查询示例**：
```sql
SELECT DISTINCT w.*
FROM words w
JOIN word_tags wt ON w.id = wt.word_id
JOIN tags t ON wt.tag_id = t.id
WHERE t.type = 'year' AND wt.value = '2018'
ORDER BY w.frequency DESC;
```

#### 场景 2：按题型复习

**需求**：针对特定题型进行单词复习

**实现**：
- 使用 `question_type` 标签筛选特定题型的单词
- 可以组合多个题型（如同时复习阅读和翻译）

**查询示例**：
```sql
SELECT DISTINCT w.*
FROM words w
JOIN word_tags wt ON w.id = wt.word_id
JOIN tags t ON wt.tag_id = t.id
WHERE t.type = 'question_type' AND wt.value IN ('reading', 'translation');
```

#### 场景 3：分级学习

**需求**：先学简单单词，再学困难单词

**实现**：
- 使用 `difficulty` 标签筛选不同难度的单词
- 按难度顺序学习（easy → medium → hard）

**查询示例**：
```sql
SELECT DISTINCT w.*
FROM words w
JOIN word_tags wt ON w.id = wt.word_id
JOIN tags t ON wt.tag_id = t.id
WHERE t.type = 'difficulty' AND wt.value = 'easy'
ORDER BY w.frequency DESC;
```

#### 场景 4：高频词优先

**需求**：优先学习高频词

**实现**：
- 使用 `is_high_frequency` 标签筛选高频词
- 结合 `is_mastered` 字段，只学习未掌握的高频词

**查询示例**：
```sql
SELECT DISTINCT w.*
FROM words w
JOIN word_tags wt ON w.id = wt.word_id
JOIN tags t ON wt.tag_id = t.id
WHERE t.type = 'is_high_frequency' 
  AND wt.value = 'true'
  AND w.is_mastered = 0
ORDER BY w.frequency DESC;
```

#### 场景 5：多维度筛选

**需求**：查找 2018 年阅读理解的困难高频词

**实现**：
- 组合多个标签进行筛选
- 使用多个 JOIN 连接不同的标签

**查询示例**：
```sql
SELECT DISTINCT w.*
FROM words w
JOIN word_tags wt1 ON w.id = wt1.word_id
JOIN tags t1 ON wt1.tag_id = t1.id AND t1.type = 'year' AND wt1.value = '2018'
JOIN word_tags wt2 ON w.id = wt2.word_id
JOIN tags t2 ON wt2.tag_id = t2.id AND t2.type = 'question_type' AND wt2.value = 'reading'
JOIN word_tags wt3 ON w.id = wt3.word_id
JOIN tags t3 ON wt3.tag_id = t3.id AND t3.type = 'difficulty' AND wt3.value = 'hard'
JOIN word_tags wt4 ON w.id = wt4.word_id
JOIN tags t4 ON wt4.tag_id = t4.id AND t4.type = 'is_high_frequency' AND wt4.value = 'true';
```

### 6.2 最佳实践

#### 实践 1：标签组合建议

- **年份 + 题型**：用于按年份和题型筛选单词
- **年份 + 难度**：用于按年份和难度筛选单词
- **题型 + 难度**：用于按题型和难度筛选单词
- **高频词标记**：可以与其他任何标签组合使用

#### 实践 2：标签值选择

- **年份**：使用实际出现的年份，支持多个年份
- **题型**：根据单词实际出现的题型选择，可以多选
- **难度**：根据单词的实际难度选择，通常只有一个值
- **高频词**：根据单词出现频率判断，通常为 true 或 false

#### 实践 3：标签扩展

- **谨慎扩展**：只在确实需要时才添加新标签类型
- **文档更新**：添加新标签类型时，及时更新文档
- **向后兼容**：确保新标签类型不影响现有功能
- **验证规则**：为新标签类型定义清晰的验证规则

#### 实践 4：性能优化

- **索引使用**：利用数据库索引优化标签查询
- **查询优化**：避免过多的 JOIN，考虑使用子查询
- **缓存策略**：对于常用标签查询，考虑使用缓存

---

## 7. 总结

本标签体系设计具有以下特点：

1. **灵活性**：支持多维度标签分类，支持一个单词关联多个标签值
2. **扩展性**：支持在不修改核心代码的情况下添加新标签类型
3. **完整性**：提供详细的标签规范、验证规则和使用示例
4. **实用性**：提供丰富的 SQL 查询示例和使用场景
5. **规范性**：所有标签类型都有清晰的规范和验证规则

标签体系设计为单词管理提供了强大的分类和查询能力，支持灵活的多维度筛选和统计分析。

---

**文档版本**: 1.0  
**最后更新**: 2024-01-15  
**维护者**: Agent_DataArchitect

