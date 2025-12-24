# JSON 数据格式规范

本文档定义了 MBA 考研英语背单词 App 的标准 JSON 数据格式规范，用于数据生成脚本和 App 导入功能之间的数据交换。

## 1. JSON 根结构

JSON 文档的根结构包含两个主要部分：

```json
{
  "words": [...],
  "metadata": {...}
}
```

- **words** (Array, 必需): 包含所有单词对象的数组
- **metadata** (Object, 必需): 包含数据生成信息和标签模式定义的元数据对象

## 2. 单词对象 (Word Object)

每个单词对象表示一个单词及其相关信息，包含以下字段：

### 2.1 必需字段

| 字段名 | 类型 | 说明 | 示例 |
|--------|------|------|------|
| `word` | String | 单词本身（小写） | `"energy"` |
| `frequency` | Integer | 单词出现频率（总次数） | `18` |
| `tags` | Object | 标签对象，支持多维度标签 | 见下方标签体系说明 |
| `is_mastered` | Boolean | 熟练掌握标记，默认值为 `false` | `false` |

### 2.2 可选字段

| 字段名 | 类型 | 说明 | 示例 |
|--------|------|------|------|
| `pos` | Array<String> | 词性数组（向后兼容字段，建议使用 `pos_meanings`） | `["n.", "adj."]` |
| `meanings` | Array<String> | 中文释义数组（所有词性的含义合并，向后兼容字段，建议使用 `pos_meanings`） | `["能量", "活力"]` |
| `pos_meanings` | Object | 按词性分组的含义字典（推荐使用） | `{"n.": ["能量", "活力"], "v.": ["使充满活力"]}` |
| `phonetic` | String | 音标（支持英式/美式） | `"/ˈɛnəd͡ʒi/"` |
| `examples` | Array<String> | 例句数组 | `["The energy is important."]` |

### 2.3 字段约束

- **word**: 
  - 必须为小写字符串
  - 不能为空字符串
  - 仅包含字母（a-z）
  
- **frequency**: 
  - 必须为正整数（≥ 1）
  
- **tags**: 
  - 必须为对象类型
  - 键为标签类型（String），值为标签值数组（Array）
  - 标签值数组可以为空数组 `[]`，表示该标签类型未应用
  - 支持一个单词关联多个标签值（如多个年份）
  
- **is_mastered**: 
  - 必须为布尔值
  - 如果未提供，默认值为 `false`
  
- **pos**: 
  - 数组元素必须为字符串
  - 常见值：`"n."`, `"v."`, `"adj."`, `"adv."`, `"prep."`, `"conj."` 等
  - 注意：此字段为向后兼容字段，建议使用 `pos_meanings` 字段
  
- **meanings**: 
  - 数组元素必须为字符串（UTF-8 编码，支持中文）
  - 每个释义应为独立的字符串元素
  - 注意：此字段为向后兼容字段，包含所有词性的含义合并，建议使用 `pos_meanings` 字段
  
- **pos_meanings**: 
  - 必须为对象类型
  - 键为词性字符串（如 `"n."`, `"v."` 等）
  - 值为该词性对应的中文释义数组
  - 每个词性可以对应多个含义
  - 示例：`{"n.": ["成见", "偏见"], "v.": ["使产生歧视"]}`
  - 此字段用于建立词性和含义的对应关系，推荐使用
  
- **phonetic**: 
  - 字符串格式，使用国际音标（IPA）表示
  - 可以包含英式/美式音标，用分号分隔
  
- **examples**: 
  - 数组元素必须为字符串
  - 每个例句应为完整的英文句子

## 3. 标签体系 (Tags System)

标签对象采用键值对形式，支持多维度标签分类。结构如下：

```json
{
  "year": [2018, 2019],
  "question_type": ["reading"],
  "difficulty": ["medium"],
  "is_high_frequency": true
}
```

### 3.1 标签类型定义

标签类型在 `metadata.tag_schema` 中定义。核心标签类型包括：

| 标签类型 | 值类型 | 说明 | 示例值 |
|---------|--------|------|--------|
| `year` | Array<Integer> | 年份数组，表示单词出现的年份 | `[2018, 2019]` |
| `question_type` | Array<String> | 题型数组，表示单词出现的题型 | `["reading", "translation"]` |
| `difficulty` | Array<String> | 难度等级数组 | `["easy", "medium", "hard"]` |
| `is_high_frequency` | Boolean | 是否为高频词 | `true` 或 `false` |

### 3.2 标签值规范

- **year**: 
  - 整数数组，范围：2010-2025 及未来年份
  - 支持多个年份，如 `[2018, 2019, 2020]`
  
- **question_type**: 
  - 字符串数组，枚举值：`"reading"`, `"translation"`, `"cloze"`, `"new_question_type"` 等
  - 支持多种题型组合
  
- **difficulty**: 
  - 字符串数组，枚举值：`"easy"`, `"medium"`, `"hard"`
  - 支持多个难度等级
  
- **is_high_frequency**: 
  - 布尔值，`true` 表示高频词，`false` 表示非高频词

### 3.3 标签扩展机制

标签体系设计支持未来扩展新标签类型，无需修改核心代码：

1. 在 `metadata.tag_schema` 中注册新标签类型
2. 在 JSON 数据中使用新标签类型作为键
3. 标签值可以是数组（支持多个值）或基本类型（Boolean, String, Number）

## 4. Metadata 对象

`metadata` 对象包含数据生成信息和标签模式定义：

```json
{
  "generated_at": "2024-01-15T10:30:00Z",
  "total_words": 700,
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
    }
  }
}
```

### 4.1 字段定义

| 字段名 | 类型 | 说明 | 约束 |
|--------|------|------|------|
| `generated_at` | String | 数据生成时间（ISO 8601 格式） | 必需，格式：`YYYY-MM-DDTHH:mm:ssZ` |
| `total_words` | Integer | 单词总数 | 必需，必须等于 `words` 数组长度 |
| `tag_schema` | Object | 标签模式定义 | 必需，描述所有标签类型的定义和约束 |

### 4.2 Tag Schema 结构

`tag_schema` 对象中，每个键对应一个标签类型，值为该标签类型的模式定义对象：

| 字段名 | 类型 | 说明 |
|--------|------|------|
| `type` | String | 标签值类型：`"array"`, `"boolean"`, `"string"`, `"integer"` |
| `value_type` | String | 数组元素类型（当 `type` 为 `"array"` 时必需） |
| `description` | String | 标签类型描述 |
| `range` | Array | 数值范围（适用于整数类型） |
| `enum` | Array | 枚举值列表（适用于字符串类型） |
| `extensible` | Boolean | 是否支持扩展新值 |

## 5. 完整示例 JSON

以下示例展示了包含 5 个单词的完整 JSON 数据：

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
      "meanings": ["能量", "活力", "精力"],
      "pos_meanings": {
        "n.": ["能量", "活力", "精力"]
      },
      "phonetic": "/ˈɛnəd͡ʒi/",
      "examples": [
        "The energy is important.",
        "Renewable energy sources are becoming more popular."
      ],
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
      "examples": [
        "Digital technology has changed our lives."
      ],
      "is_mastered": false
    },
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
      "meanings": ["力量", "权力", "电力", "给...提供动力"],
      "pos_meanings": {
        "n.": ["力量", "权力", "电力"],
        "v.": ["给...提供动力"]
      },
      "phonetic": "/ˈpaʊər/",
      "examples": [
        "Wind power is a clean energy source."
      ],
      "is_mastered": true
    },
    {
      "word": "prejudice",
      "frequency": 2,
      "tags": {
        "year": [2018],
        "question_type": ["reading"],
        "difficulty": ["medium"],
        "is_high_frequency": false
      },
      "pos": ["n.", "v."],
      "meanings": ["成见", "偏见", "使产生歧视"],
      "pos_meanings": {
        "n.": ["成见", "偏见"],
        "v.": ["使产生歧视"]
      },
      "phonetic": "/ˈprɛd͡ʒədɪs/",
      "examples": [
        "Prejudice against certain groups still exists in society."
      ],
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
      "phonetic": "/wɪnd/",
      "is_mastered": false
    },
    {
      "word": "facebook",
      "frequency": 9,
      "tags": {
        "year": [2018],
        "question_type": ["reading"],
        "difficulty": ["easy"],
        "is_high_frequency": false
      },
      "pos": ["n."],
      "meanings": ["Facebook（社交网络平台）"],
      "is_mastered": false
    }
  ],
  "metadata": {
    "generated_at": "2024-01-15T10:30:00Z",
    "total_words": 5,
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

## 6. 字段验证规则

### 6.1 格式验证

1. **JSON 格式验证**:
   - 必须是有效的 JSON 格式
   - 使用 UTF-8 编码
   - 支持中文等 Unicode 字符

2. **根结构验证**:
   - 必须包含 `words` 和 `metadata` 字段
   - `words` 必须为数组类型
   - `metadata` 必须为对象类型

3. **单词对象验证**:
   - 每个单词对象必须包含 `word`, `frequency`, `tags`, `is_mastered` 字段
   - `word` 必须为非空小写字符串
   - `frequency` 必须为正整数
   - `tags` 必须为对象类型
   - `is_mastered` 必须为布尔值（如果缺失，默认为 `false`）

4. **标签验证**:
   - 标签键必须存在于 `metadata.tag_schema` 中（或为可扩展标签）
   - 标签值必须符合 `tag_schema` 中定义的类型和约束
   - 数组类型标签的值必须为数组
   - 布尔类型标签的值必须为布尔值

5. **Metadata 验证**:
   - `generated_at` 必须为有效的 ISO 8601 格式字符串
   - `total_words` 必须等于 `words` 数组的实际长度
   - `tag_schema` 必须为对象类型，包含所有使用的标签类型定义

### 6.2 范围验证

1. **年份范围**: `year` 标签值应在 2010-2025 范围内（或根据 `tag_schema` 中定义的 `range`）
2. **题型枚举**: `question_type` 标签值应在枚举列表中（或根据 `tag_schema` 中定义的 `enum`）
3. **难度枚举**: `difficulty` 标签值应在 `["easy", "medium", "hard"]` 中

### 6.3 必填字段检查

必需字段检查清单：

- [ ] JSON 根结构包含 `words` 和 `metadata`
- [ ] 每个单词对象包含 `word`, `frequency`, `tags`, `is_mastered`
- [ ] `metadata` 包含 `generated_at`, `total_words`, `tag_schema`
- [ ] `total_words` 等于 `words` 数组长度

### 6.4 数据一致性验证

1. **单词总数一致性**: `metadata.total_words` 必须等于 `words.length`
2. **标签模式一致性**: 所有单词对象中使用的标签类型必须在 `metadata.tag_schema` 中有定义
3. **标签值一致性**: 所有标签值必须符合 `tag_schema` 中定义的类型和约束

## 7. 编码和字符集

- **字符编码**: UTF-8
- **换行符**: 支持 Unix (LF) 和 Windows (CRLF) 格式
- **JSON 格式**: 标准 JSON（RFC 7159），支持 Unicode 转义序列

## 8. 版本兼容性

本文档定义的格式为 **v1.0**。未来版本更新时，将遵循以下原则：

1. **向后兼容**: 新版本应尽可能保持向后兼容
2. **扩展性**: 通过 `tag_schema.extensible` 字段支持新标签类型扩展
3. **版本标识**: 未来版本可能在 `metadata` 中添加 `version` 字段

## 9. 使用场景

### 9.1 数据生成脚本输出

Python 数据生成脚本应按照此规范生成 JSON 文件，供 App 导入使用。

### 9.2 App 导入功能

Swift App 的导入功能应验证并解析此格式的 JSON 文件，将数据导入 SQLite 数据库。

### 9.3 数据交换

此格式可用于：
- 数据生成脚本 → App 导入
- 数据备份和恢复
- 数据迁移和同步

## 10. 注意事项

1. **性能考虑**: 大量单词数据（> 10000 个单词）时，建议使用流式解析或分批处理
2. **内存使用**: JSON 文件大小应控制在合理范围内（建议 < 50MB）
3. **错误处理**: 解析时应进行完整的验证，对不符合规范的字段进行错误报告
4. **默认值**: `is_mastered` 字段如果缺失，应默认为 `false`
5. **标签扩展**: 添加新标签类型时，应在 `tag_schema` 中注册，确保验证规则正确

---

**文档版本**: v1.0  
**最后更新**: 2024-01-15  
**维护者**: Agent_DataArchitect

