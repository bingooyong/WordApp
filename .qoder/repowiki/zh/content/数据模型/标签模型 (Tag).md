# 标签模型 (Tag)

<cite>
**本文档引用文件**   
- [Tag.swift](file://WordApp/Models/Tag.swift)
- [TagTypes.swift](file://WordApp/Models/TagTypes.swift)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift)
- [EnhancedWordSearchService.swift](file://WordApp/Services/EnhancedWordSearchService.swift)
- [TagFilterView.swift](file://WordApp/Views/Components/TagFilterView.swift)
- [AnyCodable.swift](file://WordApp/Models/AnyCodable.swift)
- [tag_system_design.md](file://docs/tag_system_design.md)
- [data_format_specification.md](file://docs/data_format_specification.md)
- [Database_Design.md](file://WordApp/docs/Database_Design.md)
- [TagQueryTests.swift](file://WordApp/Tests/TagQueryTests.swift)
</cite>

## 目录
1. [引言](#引言)
2. [标签实体设计](#标签实体设计)
3. [标签类型枚举 (TagTypes)](#标签类型枚举-tagtypes)
4. [标签与单词的多对多关系](#标签与单词的多对多关系)
5. [数据库设计](#数据库设计)
6. [标签查询与性能优化](#标签查询与性能优化)
7. [实际使用示例](#实际使用示例)
8. [总结](#总结)

## 引言

本标签模型文档旨在详细阐述单词学习应用中标签（Tag）系统的设计与实现。标签系统是实现多维度词汇分类和筛选的核心机制，它允许用户根据年份、题型、难度、是否为高频词等多个维度对单词进行组织和查询。本文档将深入解析`Tag`实体的结构、`TagTypes`枚举的业务含义、标签与单词之间的多对多关系实现方式，以及相关的数据库设计和查询优化策略。通过本模型，用户可以高效地进行针对性学习，例如筛选出2018年真题中的阅读理解词汇进行专项复习。

**Section sources**
- [Tag.swift](file://WordApp/Models/Tag.swift)
- [TagTypes.swift](file://WordApp/Models/TagTypes.swift)
- [tag_system_design.md](file://docs/tag_system_design.md)

## 标签实体设计

`Tag`实体是标签系统的核心数据结构，定义在`WordApp/Models/Tag.swift`文件中。它是一个遵循`Codable`, `Equatable`, 和`Identifiable`协议的Swift结构体，用于在应用内存中表示一个标签实例，并与数据库进行交互。

### 字段结构

`Tag`结构体包含以下关键字段：

- **`id: Int?`**: 标签的数据库主键，为可选类型。
- **`name: String`**: 标签类型名称，例如 `"year"` 或 `"question_type"`。
- **`type: String`**: 标签类型标识符，通常与`name`字段值相同，用于查询优化。
- **`description: String?`**: 标签类型的描述信息。
- **`value: String`**: 标签的具体值，以字符串形式存储。尽管值在逻辑上可以是整数、布尔值或字符串，但在数据库和`Tag`结构体中统一存储为`String`类型，通过辅助方法进行类型转换。

```swift
public struct Tag: Codable, Equatable, Identifiable {
    public let id: Int?
    public let name: String
    public let type: String
    public let description: String?
    public var value: String
}
```

### 辅助方法与类型转换

为了方便使用，`Tag`结构体提供了扩展方法，用于将`value`字段转换为其他数据类型：

- **`intValue`**: 将`value`转换为`Int?`，适用于年份标签。
- **`boolValue`**: 将`value`转换为`Bool?`，适用于`is_high_frequency`等布尔值标签。
- **`stringValue`**: 返回`value`的字符串形式，适用于题型、难度等标签。

### 验证机制

`Tag`结构体包含一个`validate()`方法和`isValid()`方法，用于确保数据的完整性。验证规则包括：
- `name`和`type`字段不能为空。
- `value`字段不能为空。
- （可选）`name`和`type`字段应保持一致。

**Section sources**
- [Tag.swift](file://WordApp/Models/Tag.swift)

## 标签类型枚举 (TagTypes)

`TagTypes`枚举定义在`WordApp/Models/TagTypes.swift`文件中，它为标签系统提供了类型安全和业务语义。该文件定义了多个枚举，其中`TagType`是核心的标签类型标识符。

### 核心标签类型

`TagType`枚举列出了系统支持的所有标签类型，每个枚举值对应一个具体的业务维度：

- **`.year`**: 对应标签类型 `"year"`，用于标识单词出现的年份（如2018、2019）。
- **`.questionType`**: 对应标签类型 `"question_type"`，用于标识单词出现的题型（如阅读、翻译、完形填空）。
- **`.difficulty`**: 对应标签类型 `"difficulty"`，用于标识单词的难度等级（简单、中等、困难）。
- **`.isHighFrequency`**: 对应标签类型 `"is_high_frequency"`，用于标记单词是否为高频词。

### 业务含义与扩展性

每个标签类型都有明确的业务含义：
- **年度标签**: 支持按年份复习真题词汇，追踪词汇的出现频率。
- **题型标签**: 允许用户针对特定考试题型（如阅读理解）进行集中学习。
- **难度标签**: 实现分级学习，用户可以先掌握简单词汇，再逐步攻克困难词汇。
- **高频词标签**: 帮助用户优先学习和复习出现频率高的核心词汇。

`TagType`枚举的设计支持未来扩展，新的标签类型（如“来源”、“主题”）可以被添加到系统中，而无需修改核心查询逻辑。

**Section sources**
- [TagTypes.swift](file://WordApp/Models/TagTypes.swift)

## 标签与单词的多对多关系

标签系统的核心是实现单词（Word）与标签（Tag）之间的多对多关系。一个单词可以拥有多个标签（如2018年、阅读、中等难度），而一个标签类型（如“2018年”）也可以应用于多个单词。

### 实现方式

该关系通过数据库中的关联表`word_tags`来实现，其设计遵循标准的多对多关系模式。

```mermaid
erDiagram
WORD ||--o{ WORD_TAGS : "包含"
TAG ||--o{ WORD_TAGS : "关联"
WORD {
int64 id PK
string word UK
int frequency
...
}
TAG {
int64 id PK
string name
string type UK
string description
}
WORD_TAGS {
int64 word_id FK
int64 tag_id FK
string value
}
```

**Diagram sources **
- [Database_Design.md](file://WordApp/docs/Database_Design.md#4-word_tags单词标签关联表)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L207-L214)

### 关系说明

- **`words` 表**: 存储单词的基本信息。
- **`tags` 表**: 存储标签类型的元数据（如`name`, `type`）。
- **`word_tags` 表**: 关联表，存储具体的标签值。其主键由`(word_id, tag_id, value)`组成，确保了同一个单词对同一种标签类型不会重复拥有相同的值。
- **外键约束**: `word_tags.word_id` 指向 `words.id`，`word_tags.tag_id` 指向 `tags.id`，并设置了`CASCADE DELETE`，确保当单词或标签类型被删除时，相关的关联记录也会被自动清除。

**Section sources**
- [Database_Design.md](file://WordApp/docs/Database_Design.md)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift)

## 数据库设计

标签系统的数据库设计在`WordApp/docs/Database_Design.md`文档中有详细说明。

### 核心表结构

| 表名 | 字段 | 类型 | 约束 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| **`tags`** | `id` | INTEGER | PRIMARY KEY | 标签类型ID |
| | `name` | TEXT | NOT NULL | 标签名称 |
| | `type` | TEXT | UNIQUE, NOT NULL | 标签类型（如 "year"） |
| | `description` | TEXT | NULL | 描述 |
| **`word_tags`** | `word_id` | INTEGER | NOT NULL, FK | 单词ID |
| | `tag_id` | INTEGER | NOT NULL, FK | 标签类型ID |
| | `value` | TEXT | NOT NULL | 标签值（字符串） |

### 索引设计

为了优化查询性能，在`word_tags`表上建立了多个索引：
- **复合索引 `(tag_id, value)`**: 这是最重要的索引，用于加速按标签类型和具体值（如`type='year' AND value='2018'`）的查询。
- **单列索引 `word_id`**: 用于加速通过单词ID查找其所有标签的查询。

**Section sources**
- [Database_Design.md](file://WordApp/docs/Database_Design.md)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L296-L299)

## 标签查询与性能优化

标签查询是用户交互的核心，系统通过多层设计来保证查询的灵活性和性能。

### 查询接口

`WordRepository`协议定义了多种查询方法，如`getWordsByYear(_:)`和`getWordsByTags(tags:)`，这些方法被`WordRepositoryImpl`实现，并最终调用`DatabaseService`中的底层SQL查询。

```mermaid
sequenceDiagram
participant UI as "用户界面"
participant SearchService as "EnhancedWordSearchService"
participant Repository as "WordRepositoryImpl"
participant DBService as "DatabaseService"
UI->>SearchService : 发起带标签的搜索请求
SearchService->>Repository : 调用 searchWordsWithFilters()
Repository->>DBService : 调用 getWordsByTags()
DBService->>DBService : 执行SQL JOIN查询
DBService-->>Repository : 返回Word数组
Repository-->>SearchService : 返回结果
SearchService-->>UI : 显示筛选结果
Note over DBService,Repository : 利用索引快速定位数据
```

**Diagram sources **
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L30-L37)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L936-L977)

### 性能优化策略

1.  **数据库索引**: 如上所述，`word_tags`表上的`(tag_id, value)`复合索引是性能优化的关键，它能将查询时间从O(n)降低到接近O(log n)。
2.  **查询优化**: `getWordsByTags`方法通过将多标签查询分解为多个子查询，然后计算结果集的交集来实现，这比在单个SQL查询中使用复杂的`OR`/`AND`逻辑更高效。
3.  **缓存机制**: `EnhancedWordSearchService`类中设计了`searchCache`属性，可用于缓存频繁的搜索结果，避免重复的数据库查询，进一步提升响应速度。

**Section sources**
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift)
- [EnhancedWordSearchService.swift](file://WordApp/Services/EnhancedWordSearchService.swift)

## 实际使用示例

以下是标签系统在实际场景中的应用示例。

### 通过标签过滤2018年真题词汇

用户可以通过组合`year`和`question_type`标签来筛选2018年真题中的阅读理解词汇。

```swift
// 1. 在视图中选择标签
@State private var selectedYears: Set<Int> = [2018]
@State private var selectedQuestionTypes: Set<String> = ["reading"]

// 2. 构建标签查询字典
let tags: [String: [String]] = [
    "year": ["2018"],
    "question_type": ["reading"]
]

// 3. 发起查询
let words = try wordRepository.getWordsByTags(tags: tags)
```

对应的SQL查询如下：
```sql
SELECT DISTINCT w.*
FROM words w
JOIN word_tags wt1 ON w.id = wt1.word_id
JOIN tags t1 ON wt1.tag_id = t1.id AND t1.type = 'year' AND wt1.value = '2018'
JOIN word_tags wt2 ON w.id = wt2.word_id
JOIN tags t2 ON wt2.tag_id = t2.id AND t2.type = 'question_type' AND wt2.value = 'reading';
```

**Section sources**
- [TagFilterView.swift](file://WordApp/Views/Components/TagFilterView.swift)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L30)
- [tag_system_design.md](file://docs/tag_system_design.md#52-sql-查询示例)

## 总结

本文档全面介绍了单词学习应用中的标签模型。`Tag`实体和`TagTypes`枚举共同构成了类型安全的标签系统，支持对词汇进行多维度（年份、题型、难度、频率）的分类。通过`words`、`tags`和`word_tags`三张表的巧妙设计，实现了单词与标签之间的多对多关系。系统通过精心设计的数据库索引和分层的查询服务，确保了标签筛选功能的高性能。该模型不仅满足了当前的需求，其扩展性设计也为未来添加新的标签类型（如主题、态度词等）奠定了坚实的基础。