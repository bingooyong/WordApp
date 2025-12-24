# 单词模型 (Word)

<cite>
**本文档引用文件**   
- [Word.swift](file://WordApp/Models/Word.swift)
- [Database_Design.md](file://WordApp/docs/Database_Design.md)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift)
- [Tag.swift](file://WordApp/Models/Tag.swift)
- [LearningTaskService.swift](file://WordApp/Services/LearningTaskService.swift)
- [AnyCodable.swift](file://WordApp/Models/AnyCodable.swift)
- [excluded_words.json](file://data/config/excluded_words.json)
</cite>

## 目录
1. [简介](#简介)
2. [核心结构与职责](#核心结构与职责)
3. [字段定义](#字段定义)
4. [数据验证规则](#数据验证规则)
5. [数据库表结构与ORM映射](#数据库表结构与orm映射)
6. [与其他模型的关系](#与其他模型的关系)
7. [访问模式与索引优化](#访问模式与索引优化)
8. [持久化与版本管理](#持久化与版本管理)
9. [结论](#结论)

## 简介

单词模型（Word）是本学习系统的核心数据单元，代表一个单词及其所有相关信息。该模型不仅存储单词的基本属性，如词性、释义和例句，还集成了学习算法（如SM-2和Leitner）所需的状态信息，以及用于多维度筛选的标签系统。作为系统中所有学习、复习和查询功能的基础，Word模型的设计旨在提供一个灵活、可扩展且高效的数据结构，以支持复杂的语言学习场景。

**Section sources**
- [Word.swift](file://WordApp/Models/Word.swift#L1-L155)

## 核心结构与职责

单词模型（`Word`）是一个遵循`Codable`、`Equatable`和`Identifiable`协议的Swift结构体，其主要职责是作为系统中单词数据的单一事实来源。它统一了来自JSON文件的输入数据、SQLite数据库的持久化数据以及应用程序内部的业务逻辑数据。

该模型的核心职责包括：
1.  **数据表示**：完整地表示一个单词，包括其文本、频率、释义、音标、例句等静态信息。
2.  **状态管理**：维护学习状态，如`isMastered`（是否已掌握）、`familiarityLevel`（熟悉度等级）、`interval`（复习间隔）和`nextReviewTime`（下次复习时间），这些是实现自适应学习算法的基础。
3.  **标签集成**：通过`tags`字典，将单词与多维度的元数据（如年份、题型）关联起来，支持高级筛选和分析。
4.  **数据转换**：利用`Codable`协议，无缝地在JSON格式（用于文件导入/导出）和数据库行格式（用于本地存储）之间进行转换。
5.  **向后兼容**：通过`pos`和`meanings`字段与旧版数据兼容，同时推荐使用结构更清晰的`posMeanings`字段。

```mermaid
classDiagram
class Word {
+id : Int?
+word : String
+frequency : Int
+tags : [String : [AnyCodable]]
+pos : [String]?
+meanings : [String]?
+posMeanings : [String : [String]]?
+phonetic : String?
+examples : [String]?
+isMastered : Bool
+createdAt : String?
+updatedAt : String?
+familiarityLevel : Int
+interval : Int
+easeFactor : Double
+nextReviewTime : String?
+consecutiveFailures : Int
+boxIndex : Int
}
Word --> AnyCodable : "使用"
Word --> Tag : "通过 tags 关联"
```

**Diagram sources **
- [Word.swift](file://WordApp/Models/Word.swift#L16-L155)
- [AnyCodable.swift](file://WordApp/Models/AnyCodable.swift#L14-L19)
- [Tag.swift](file://WordApp/Models/Tag.swift#L15-L45)

**Section sources**
- [Word.swift](file://WordApp/Models/Word.swift#L13-L155)

## 字段定义

单词模型包含多种类型的数据字段，可分为核心属性、学习状态、元数据和辅助字段。

### 核心属性
这些字段定义了单词的基本信息，是模型的必需组成部分。
- **`word`**: `String`类型，表示单词本身。**约束**：必须为小写，且不能为空。这是单词的唯一标识。
- **`frequency`**: `Int`类型，表示单词在语料库中的出现总次数。**约束**：必须为正整数（≥ 1）。
- **`isMastered`**: `Bool`类型，表示用户是否已标记该单词为“已掌握”。在数据库中存储为`INTEGER`（0=false, 1=true），默认值为`false`。

### 词义与发音
这些字段存储单词的详细解释和发音信息。
- **`posMeanings`**: `[String: [String]]?`类型，推荐使用的字段。键为词性（如"n."、"v."），值为该词性下的中文释义数组。例如：`["n.": ["能量", "活力"], "v.": ["使充满活力"]]`。
- **`pos`**: `[String]?`类型，向后兼容的词性数组。例如：`["n.", "adj."]`。
- **`meanings`**: `[String]?`类型，向后兼容的中文释义数组。例如：`["能量", "活力"]`。
- **`phonetic`**: `String?`类型，表示音标（支持英式/美式）。例如：`"/ˈɛnəd͡ʒi/"`。
- **`examples`**: `[String]?`类型，存储例句的数组。例如：`["The energy is important."]`。

### 标签系统
`tags`字段是模型灵活性的关键，支持多维度分类。
- **`tags`**: `[String: [AnyCodable]]`类型，一个字典，其中键为标签类型（如"year"、"question_type"），值为`AnyCodable`类型的数组。`AnyCodable`是一个自定义枚举，可以包装`String`、`Int`、`Bool`、`Array`或`Dictionary`，从而支持标签值的多样性。例如：`["year": [.int(2018), .int(2019)], "question_type": [.string("reading")]]`。

### 学习算法状态
这些字段由SM-2和Leitner等算法使用，用于计算复习计划。
- **`familiarityLevel`**: `Int`类型，熟悉度等级（0-5），默认0。
- **`interval`**: `Int`类型，下次复习的间隔天数，默认1。
- **`easeFactor`**: `Double`类型，难度因子（1.3-2.5），影响间隔的增长速度，默认2.5。
- **`nextReviewTime`**: `String?`类型，下次复习的ISO 8601时间戳。
- **`consecutiveFailures`**: `Int`类型，连续失败的次数，用于调整难度。
- **`boxIndex`**: `Int`类型，Leitner记忆系统中的盒子索引（0-4），默认0。

### 元数据
- **`id`**: `Int?`类型，数据库主键，在JSON中不存在。
- **`createdAt`**: `String?`类型，创建时间（ISO 8601格式）。
- **`updatedAt`**: `String?`类型，更新时间（ISO 8601格式）。

**Section sources**
- [Word.swift](file://WordApp/Models/Word.swift#L20-L97)

## 数据验证规则

为了确保数据的完整性和一致性，`Word`模型实现了严格的验证规则。这些规则在创建和更新实例时通过`validate()`方法执行。

- **`word`字段验证**:
  - **非空约束**: `word`不能为空字符串。
  - **小写约束**: `word`必须是小写形式。
  - **字符约束**: `word`只能包含字母（a-z），不能包含数字、空格或特殊符号。
- **`frequency`字段验证**:
  - **数值范围**: `frequency`必须是大于或等于1的正整数。
- **`tags`字段验证**:
  - **非空约束**: `tags`字典不能为空。
  - **格式约束**: 字典的每个键（标签类型）不能为空字符串。
- **数组字段验证**:
  - `pos`、`meanings`和`examples`数组中的每个元素都不能为空字符串。

如果任何验证失败，将抛出一个`ValidationError`枚举，明确指出错误类型，如`.wordEmpty`、`.frequencyInvalid`等。这确保了只有符合规范的数据才能被持久化到数据库中。

```mermaid
flowchart TD
Start([开始验证]) --> CheckWord["验证 word 字段"]
CheckWord --> WordValid{"有效?"}
WordValid --> |否| ErrorWord["抛出 ValidationError.wordEmpty"]
WordValid --> |是| CheckFrequency["验证 frequency 字段"]
CheckFrequency --> FreqValid{"≥1?"}
FreqValid --> |否| ErrorFreq["抛出 ValidationError.frequencyInvalid"]
FreqValid --> |是| CheckTags["验证 tags 字段"]
CheckTags --> TagsValid{"非空?"}
TagsValid --> |否| ErrorTags["抛出 ValidationError.tagsEmpty"]
TagsValid --> |是| CheckArray["验证数组元素"]
CheckArray --> ArrayValid{"元素非空?"}
ArrayValid --> |否| ErrorArray["抛出 ValidationError.*InvalidFormat"]
ArrayValid --> |是| Success([验证通过])
ErrorWord --> End([结束])
ErrorFreq --> End
ErrorTags --> End
ErrorArray --> End
Success --> End
```

**Diagram sources **
- [Word.swift](file://WordApp/Models/Word.swift#L441-L552)

**Section sources**
- [Word.swift](file://WordApp/Models/Word.swift#L441-L552)

## 数据库表结构与ORM映射

单词模型在SQLite数据库中对应`words`表，其结构经过精心设计以支持高效的查询和数据完整性。

### 数据库表结构
根据`Database_Design.md`文档，`words`表的结构如下：

| 字段名 | 类型 | 约束 | 说明 |
| :--- | :--- | :--- | :--- |
| `id` | INTEGER | PRIMARY KEY AUTOINCREMENT | 单词ID |
| `word` | TEXT | UNIQUE, NOT NULL | 单词（小写） |
| `frequency` | INTEGER | NOT NULL | 出现频率 |
| `pos` | TEXT | NULL | 词性数组（JSON格式） |
| `meanings` | TEXT | NULL | 中文释义数组（JSON格式） |
| `pos_meanings` | TEXT | NULL | 按词性分组的含义字典（JSON格式） |
| `phonetic` | TEXT | NULL | 音标 |
| `examples` | TEXT | NULL | 例句数组（JSON格式） |
| `is_mastered` | INTEGER | DEFAULT 0 | 是否已掌握 |
| `created_at` | TEXT | NOT NULL | 创建时间 |
| `updated_at` | TEXT | NOT NULL | 更新时间 |
| `familiarity_level` | INTEGER | DEFAULT 0 | 熟悉度等级 |
| `interval` | INTEGER | DEFAULT 1 | 间隔时间 |
| `ease_factor` | REAL | DEFAULT 2.5 | 难度因子 |
| `next_review_time` | TEXT | NULL | 下次复习时间 |
| `consecutive_failures` | INTEGER | DEFAULT 0 | 连续失败次数 |
| `box_index` | INTEGER | DEFAULT 0 | Leitner盒子索引 |

### ORM映射机制
`Word`模型通过`Codable`协议和自定义的`CodingKeys`枚举实现与数据库的映射。
- **JSON <-> Swift**: 使用`CodingKeys`处理字段名的映射，例如`pos_meanings`映射到`posMeanings`，`is_mastered`映射到`isMastered`。
- **Swift <-> 数据库**: 通过`toDatabaseRow()`和`fromDatabaseRow()`方法进行转换。数组和字典类型的字段（如`pos`, `meanings`, `examples`, `posMeanings`）在存入数据库前被序列化为JSON字符串，在读取时再反序列化。
- **标签映射**: `tags`字典在数据库中通过`word_tags`关联表实现。`Word`模型的`fromDatabaseRow`方法会查询`word_tags`表，并将结果转换为`[String: [AnyCodable]]`字典。

```mermaid
erDiagram
WORD ||--o{ WORD_TAGS : "包含"
TAG ||--o{ WORD_TAGS : "定义"
WORD ||--o{ WORD_DECKS : "属于"
WORD ||--o{ USER_FEEDBACK : "反馈"
WORD ||--o{ WORD_LEARNING_RECORDS : "记录"
WORD {
int id PK
string word UK
int frequency
text pos
text meanings
text pos_meanings
text phonetic
text examples
int is_mastered
text created_at
text updated_at
int familiarity_level
int interval
double ease_factor
text next_review_time
int consecutive_failures
int box_index
}
TAG {
int id PK
string name
string type UK
string description
}
WORD_TAGS {
int word_id FK
int tag_id FK
string value
}
WORD_DECKS {
int word_id FK
int deck_id FK
}
USER_FEEDBACK {
int id PK
int word_id FK
string feedback_type
text timestamp
}
WORD_LEARNING_RECORDS {
int id PK
int word_id FK
int deck_id FK
int familiarity_level
int memory_level
text last_reviewed_at
int review_count
int is_mastered
}
```

**Diagram sources **
- [Database_Design.md](file://WordApp/docs/Database_Design.md#L37-L58)
- [Word.swift](file://WordApp/Models/Word.swift#L306-L435)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L159-L197)

**Section sources**
- [Database_Design.md](file://WordApp/docs/Database_Design.md#L37-L58)
- [Word.swift](file://WordApp/Models/Word.swift#L306-L435)

## 与其他模型的关系

`Word`模型是整个数据模型的核心，与多个其他模型存在紧密的关联。

- **与`Tag`模型的关系**:
  - **关系类型**: 多对多。
  - **实现方式**: 通过`word_tags`关联表。一个`Word`可以有多个`Tag`（如年份、题型），一个`Tag`也可以应用于多个`Word`。
  - **职责**: `Word`模型中的`tags`字典是这种关系的内存表示，而`Tag`模型则定义了标签的类型和描述。

- **与`Deck`（词书）模型的关系**:
  - **关系类型**: 多对多。
  - **实现方式**: 通过`word_decks`关联表。一个`Word`可以属于多个`Deck`（如“2018年真题”、“高频词”），一个`Deck`包含多个`Word`。
  - **职责**: `Word`是`Deck`的组成单元，`Deck`是对`Word`的集合管理。

- **与`LearningTask`（学习任务）模型的关系**:
  - **关系类型**: 间接多对多。
  - **实现方式**: `LearningTask`关联一个`Deck`，而`Deck`包含多个`Word`。因此，一个`LearningTask`间接地管理一组`Word`的学习进度。
  - **职责**: `Word`是学习任务的具体操作对象，其`isMastered`和复习状态是衡量学习任务进度的依据。

- **与`WordLearningRecord`模型的关系**:
  - **关系类型**: 一对多。
  - **实现方式**: `WordLearningRecord`表记录了`Word`在特定`Deck`中的学习状态（如`familiarityLevel`、`memoryLevel`）。
  - **职责**: `Word`提供基础数据，`WordLearningRecord`提供上下文相关的学习状态。

```mermaid
graph TD
A[Word] --> B[Tag]
A --> C[Deck]
C --> D[LearningTask]
A --> E[WordLearningRecord]
A --> F[UserFeedback]
subgraph "核心数据"
A
end
subgraph "元数据与分类"
B
C
end
subgraph "学习状态与进度"
D
E
F
end
style A fill:#f9f,stroke:#333
style B fill:#bbf,stroke:#333
style C fill:#bbf,stroke:#333
style D fill:#f96,stroke:#333
style E fill:#f96,stroke:#333
style F fill:#f96,stroke:#333
```

**Diagram sources **
- [Database_Design.md](file://WordApp/docs/Database_Design.md#L388-L416)
- [LearningTask.swift](file://WordApp/Models/LearningTask.swift#L13-L48)
- [Deck.swift](file://WordApp/Models/Deck.swift#L13-L28)

**Section sources**
- [Database_Design.md](file://WordApp/docs/Database_Design.md#L388-L416)

## 访问模式与索引优化

`Word`模型在系统中被频繁访问，其访问模式决定了数据库的索引策略。

### 主要访问模式
1.  **按标签查询**: 用户根据年份、题型等标签筛选单词。例如，`getWordsByTags(tags: ["year": ["2018"]])`。
2.  **按掌握状态查询**: 获取已掌握或未掌握的单词列表。例如，`getUnmasteredWords()`。
3.  **按复习时间查询**: 获取需要复习的单词（`next_review_time <= now`）。这是学习队列生成的核心。
4.  **全文搜索**: 根据单词名称进行模糊搜索。例如，`searchWords(query: "ener")`。
5.  **分页查询**: 为了性能，大量数据的展示通常采用分页方式。

### 索引优化策略
为了优化上述查询，数据库在`words`表上建立了以下索引：
- **单列索引**: 在`is_mastered`字段上建立索引，极大加速了按掌握状态的查询。
- **复合索引**: 在`next_review_time`字段上建立索引，是高效查询待复习单词的关键。
- **全文搜索索引**: 虽然当前使用`LIKE`查询，但未来可考虑使用SQLite的FTS（全文搜索）模块来优化搜索性能。

此外，`word_tags`关联表上的复合索引`(tag_id, value)`和`(word_id, tag_id)`确保了多维度标签查询的高效性。

**Section sources**
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L29-L58)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L295-L303)

## 持久化与版本管理

`Word`模型的生命周期由`DatabaseService`和`WordRepository`共同管理。

- **持久化机制**:
  - **写入**: 当调用`WordRepository.insertWord(_:)`或`updateWord(_:)`时，`Word`实例通过`toDatabaseRow()`方法转换为字典，然后由`DatabaseService`执行SQL `INSERT`或`UPDATE`语句。
  - **读取**: 当从数据库查询时，`DatabaseService`返回行数据，`WordRepository`使用`fromDatabaseRow()`方法将其转换回`Word`实例。
  - **事务**: 批量操作（如导入）在数据库事务中执行，确保数据的一致性。

- **版本管理**:
  - **数据版本**: 系统通过`schema_version`表管理数据库的版本。当数据库结构升级时（如添加`pos_meanings`字段），会执行迁移脚本，确保旧数据能兼容新模型。
  - **数据排除**: 系统通过`excluded_words.json`配置文件定义了一组基础单词（如冠词、代词），这些单词在导入时会被自动过滤，避免冗余学习。

**Section sources**
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L107-L133)
- [excluded_words.json](file://data/config/excluded_words.json#L1-L53)

## 结论

单词模型（Word）是本学习系统的基石，它不仅是一个简单的数据容器，更是一个集成了业务逻辑、状态管理和数据验证的复杂实体。通过对核心属性、学习状态和标签系统的精心设计，该模型为实现高效、个性化的语言学习体验提供了坚实的基础。其与`Tag`、`Deck`、`LearningTask`等模型的清晰关系，以及经过优化的数据库访问模式，共同构成了一个可扩展且高性能的系统架构。未来，该模型可以进一步扩展，以支持更多学习算法或更复杂的标签体系。