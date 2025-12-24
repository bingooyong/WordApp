# 词书CRUD操作

<cite>
**本文引用的文件**
- [DeckService.swift](file://WordApp/Services/DeckService.swift)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift)
- [Deck.swift](file://WordApp/Models/Deck.swift)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift)
- [Word.swift](file://WordApp/Models/Word.swift)
</cite>

## 目录
1. [简介](#简介)
2. [项目结构](#项目结构)
3. [核心组件](#核心组件)
4. [架构总览](#架构总览)
5. [详细组件分析](#详细组件分析)
6. [依赖关系分析](#依赖关系分析)
7. [性能考量](#性能考量)
8. [故障排查指南](#故障排查指南)
9. [结论](#结论)

## 简介
本文聚焦于词书（Deck）的创建、读取、更新与删除（CRUD）实现，围绕 DeckService 的关键方法展开，解释：
- createDeck 如何通过 SQLite 插入新词书记录并返回包含 ID 的 Deck 对象；
- createDeckFromYear 如何检查同名自动生成词书以避免重复创建；
- getAllDecks 与 getDeck 如何在查询结果中集成单词数量统计；
- updateDeck 的字段更新机制；
- deleteDeck 的事务性删除及级联效应；
- 各方法的调用示例与错误处理策略，包括 DatabaseError 的抛出场景与恢复建议。

## 项目结构
- 词书服务位于 Services/DeckService.swift，负责词书的 CRUD 与关联操作；
- 数据库服务位于 Services/DatabaseService.swift，提供 SQLite 连接、表结构初始化、CRUD 与查询；
- 词书模型位于 Models/Deck.swift，提供从数据库行构造与转回数据库行的能力；
- 单词仓库位于 Services/WordRepository.swift，封装与单词相关的查询与导入；
- 单词模型位于 Models/Word.swift，支撑词书与单词的关联查询。

```mermaid
graph TB
subgraph "应用层"
DS["DeckService"]
WR["WordRepository"]
end
subgraph "数据层"
DB["DatabaseService"]
SQLite["SQLite 引擎"]
end
subgraph "模型层"
DeckM["Deck 模型"]
WordM["Word 模型"]
end
DS --> DB
DS --> WR
WR --> DB
DB --> SQLite
DS --> DeckM
WR --> WordM
```

图表来源
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L93-L389)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L1-L200)
- [Deck.swift](file://WordApp/Models/Deck.swift#L1-L109)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L1-L120)
- [Word.swift](file://WordApp/Models/Word.swift#L1-L120)

章节来源
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L93-L389)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L1-L200)

## 核心组件
- DeckService：提供词书的创建、查询、更新、删除与词书-单词关联管理；
- DatabaseService：提供 SQLite 连接、表结构初始化、CRUD 与查询；
- Deck 模型：承载词书的元数据与数据库行转换；
- WordRepository：提供按年份等维度查询单词的能力，供 createDeckFromYear 使用；
- Word 模型：支撑 getDeckWords 等查询。

章节来源
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L93-L389)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L1-L200)
- [Deck.swift](file://WordApp/Models/Deck.swift#L1-L109)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L1-L120)
- [Word.swift](file://WordApp/Models/Word.swift#L1-L120)

## 架构总览
下图展示词书 CRUD 的端到端流程，包括数据库连接、查询与事务控制。

```mermaid
sequenceDiagram
participant Caller as "调用方"
participant DS as "DeckService"
participant DB as "DatabaseService"
participant SQLite as "SQLite 引擎"
Caller->>DS : 调用 CRUD 方法
DS->>DB : getConnection()
DB-->>DS : Connection
DS->>SQLite : 执行 SQLINSERT/SELECT/UPDATE/DELETE
SQLite-->>DS : 返回结果或异常
DS-->>Caller : 返回结果或抛出 DatabaseError
```

图表来源
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L102-L129)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L91-L103)

## 详细组件分析

### createDeck：创建词书并返回含 ID 的对象
- 功能要点
  - 通过 DatabaseService 获取连接；
  - 使用 SQLite.swift 的 Table/Expression API 构造插入语句；
  - 插入 name、description、is_auto_generated、created_at 字段；
  - 从插入结果获取自增 ID，并构造包含 id 的 Deck 对象返回。
- 关键实现位置
  - [createDeck 方法](file://WordApp/Services/DeckService.swift#L102-L129)
  - [DatabaseService.getConnection](file://WordApp/Services/DatabaseService.swift#L91-L103)
- 调用示例（路径）
  - [调用示例路径：createDeck](file://WordApp/Services/DeckService.swift#L102-L129)

章节来源
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L102-L129)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L91-L103)

### createDeckFromYear：按年份创建词书并避免重复
- 功能要点
  - 先调用 getAllDecks 检查是否存在同名且 is_auto_generated 为真的词书；
  - 若存在则直接返回现有词书，避免重复创建；
  - 若不存在，则通过 WordRepository.getWordsByYear 获取该年份单词；
  - 调用 createDeck 创建词书；
  - 使用 addWordsToDeck 将单词批量加入词书。
- 关键实现位置
  - [createDeckFromYear 方法](file://WordApp/Services/DeckService.swift#L135-L159)
  - [getAllDecks](file://WordApp/Services/DeckService.swift#L164-L204)
  - [WordRepository.getWordsByYear](file://WordApp/Services/WordRepository.swift#L236-L242)
  - [addWordsToDeck](file://WordApp/Services/DeckService.swift#L280-L299)
- 调用示例（路径）
  - [调用示例路径：createDeckFromYear](file://WordApp/Services/DeckService.swift#L135-L159)

章节来源
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L135-L159)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L236-L242)

### getAllDecks 与 getDeck：查询并集成单词数量统计
- 功能要点
  - 通过遍历 decks 表构建结果；
  - 使用 word_decks 表按 deck_id 统计单词数量；
  - 将统计结果写入行字典，再由 Deck(fromDatabaseRow:) 构造对象；
  - getDeck 对单条记录做相同处理。
- 关键实现位置
  - [getAllDecks](file://WordApp/Services/DeckService.swift#L164-L204)
  - [getDeck](file://WordApp/Services/DeckService.swift#L210-L240)
  - [Deck.init(fromDatabaseRow:)](file://WordApp/Models/Deck.swift#L74-L107)
- 调用示例（路径）
  - [调用示例路径：getAllDecks](file://WordApp/Services/DeckService.swift#L164-L204)
  - [调用示例路径：getDeck](file://WordApp/Services/DeckService.swift#L210-L240)

章节来源
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L164-L240)
- [Deck.swift](file://WordApp/Models/Deck.swift#L74-L107)

### updateDeck：字段更新机制
- 功能要点
  - 校验传入 Deck 的 id 是否存在；
  - 通过 DatabaseService.getConnection 获取连接；
  - 使用 UPDATE 语句更新 name 与 description；
  - 捕获异常并抛出 DatabaseError.updateFailed。
- 关键实现位置
  - [updateDeck 方法](file://WordApp/Services/DeckService.swift#L342-L368)
  - [DatabaseError.updateFailed](file://WordApp/Services/DatabaseService.swift#L16-L52)
- 调用示例（路径）
  - [调用示例路径：updateDeck](file://WordApp/Services/DeckService.swift#L342-L368)

章节来源
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L342-L368)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L16-L52)

### deleteDeck：事务性删除与级联效应
- 功能要点
  - 通过 DatabaseService.getConnection 获取连接；
  - 使用事务包裹删除操作；
  - 删除 decks 表对应记录；
  - 由于 word_decks 与 decks 的外键均设置为 CASCADE，删除 decks 会自动删除其关联的 word_decks 记录；
  - 捕获异常并抛出 DatabaseError.deleteFailed。
- 关键实现位置
  - [deleteDeck 方法](file://WordApp/Services/DeckService.swift#L369-L387)
  - [DatabaseService 嵌入式 Schema（decks/word_decks 外键与 CASCADE）](file://WordApp/Services/DatabaseService.swift#L234-L262)
- 调用示例（路径）
  - [调用示例路径：deleteDeck](file://WordApp/Services/DeckService.swift#L369-L387)

章节来源
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L369-L387)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L234-L262)

### getDeckWords：查询词书中的单词
- 功能要点
  - 通过 word_decks 表过滤 deck_id 获取 word_id 列表；
  - 逐个调用 WordRepository.getWord 获取完整单词对象；
  - 返回单词数组。
- 关键实现位置
  - [getDeckWords 方法](file://WordApp/Services/DeckService.swift#L242-L273)
  - [WordRepository.getWord](file://WordApp/Services/WordRepository.swift#L116-L122)
- 调用示例（路径）
  - [调用示例路径：getDeckWords](file://WordApp/Services/DeckService.swift#L242-L273)

章节来源
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L242-L273)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L116-L122)

### addWordsToDeck / removeWordsFromDeck：批量关联维护
- 功能要点
  - addWordsToDeck：在事务中逐条插入 word_decks 记录，使用 INSERT OR IGNORE 避免重复；
  - removeWordsFromDeck：在事务中按 word_id 与 deck_id 删除对应记录。
- 关键实现位置
  - [addWordsToDeck](file://WordApp/Services/DeckService.swift#L280-L299)
  - [removeWordsFromDeck](file://WordApp/Services/DeckService.swift#L321-L340)
- 调用示例（路径）
  - [调用示例路径：addWordsToDeck](file://WordApp/Services/DeckService.swift#L280-L299)
  - [调用示例路径：removeWordsFromDeck](file://WordApp/Services/DeckService.swift#L321-L340)

章节来源
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L280-L340)

## 依赖关系分析
- DeckService 依赖 DatabaseService 提供数据库连接与事务；
- DeckService 依赖 WordRepository 提供按年份查询单词；
- Deck 模型提供数据库行与对象之间的转换；
- 数据库层通过嵌入式 Schema 定义 decks 与 word_decks 表，并建立 CASCADE 外键约束。

```mermaid
classDiagram
class DeckService {
+createDeck(name, description, isAutoGenerated)
+createDeckFromYear(year)
+getAllDecks()
+getDeck(id)
+getDeckWords(deckId)
+addWordsToDeck(deckId, wordIds)
+removeWordsFromDeck(deckId, wordIds)
+updateDeck(deck)
+deleteDeck(id)
}
class DatabaseService {
+getConnection()
+initialize()
}
class WordRepository {
+getWordsByYear(year)
+getWord(id)
}
class Deck {
+fromDatabaseRow(row)
+toDatabaseRow()
}
class Word
DeckService --> DatabaseService : "使用"
DeckService --> WordRepository : "使用"
DeckService --> Deck : "构造/解析"
WordRepository --> DatabaseService : "使用"
WordRepository --> Word : "返回"
```

图表来源
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L93-L389)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L1-L200)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L1-L120)
- [Deck.swift](file://WordApp/Models/Deck.swift#L1-L109)
- [Word.swift](file://WordApp/Models/Word.swift#L1-L120)

## 性能考量
- 查询统计：getAllDecks 与 getDeck 对每条词书分别执行一次 word_decks.count 查询，若词书数量较多，建议：
  - 在 decks 表上增加 word_count 缓存字段并在变更时同步更新；
  - 或在应用层聚合统计，减少多次 scalar 查询。
- 批量插入：addWordsToDeck 使用事务包裹，避免逐条提交带来的开销；
- 索引：word_decks 表已创建索引，有助于按 deck_id 或 word_id 快速查找。

[本节为通用指导，不直接分析具体文件]

## 故障排查指南
- DatabaseError 抛出场景
  - 连接失败：DatabaseService.getConnection 抛出 DatabaseError.connectionFailed；
  - 查询失败：getAllDecks/getDeck/getDeckWords/updateDeck/deleteDeck 等捕获异常并抛出 DatabaseError.queryFailed/updateFailed/deleteFailed；
  - 事务失败：数据库层事务相关错误统一包装为 DatabaseError.transactionFailed。
- 恢复建议
  - 连接失败：检查数据库文件路径与权限，确认 DatabaseService.initialize 成功；
  - 查询失败：核对表结构与字段名，确认 Schema 初始化完成；
  - 更新/删除失败：检查输入参数（如 id 是否存在），确认事务边界；
  - 事务失败：重试或回滚后再次执行，必要时重建数据库（resetDatabase）。
- 相关实现位置
  - [DatabaseError 枚举与描述](file://WordApp/Services/DatabaseService.swift#L16-L52)
  - [DatabaseService.getConnection](file://WordApp/Services/DatabaseService.swift#L91-L103)
  - [各方法中的错误抛出点](file://WordApp/Services/DeckService.swift#L164-L204)

章节来源
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L16-L52)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L91-L103)
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L164-L204)

## 结论
- createDeck 通过 SQLite 插入并返回包含 ID 的 Deck 对象；
- createDeckFromYear 通过检查同名自动生成词书避免重复创建，并批量关联单词；
- getAllDecks 与 getDeck 在查询中集成单词数量统计；
- updateDeck 仅更新 name 与 description；
- deleteDeck 使用事务并依赖 CASCADE 外键实现级联删除；
- 错误处理统一通过 DatabaseError 抛出，便于上层捕获与恢复。