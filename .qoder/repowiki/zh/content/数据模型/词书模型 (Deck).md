# 词书模型（Deck）

<cite>
**本文引用的文件**
- [Deck.swift](file://WordApp/Models/Deck.swift)
- [DeckService.swift](file://WordApp/Services/DeckService.swift)
- [Word.swift](file://WordApp/Models/Word.swift)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift)
- [Database_Design.md](file://WordApp/docs/Database_Design.md)
- [CreateDeckView.swift](file://WordApp/Views/CreateDeckView.swift)
- [DeckDetailView.swift](file://WordApp/Views/DeckDetailView.swift)
- [2018_words.json](file://data/processed/json/2018_words.json)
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
10. [附录](#附录)

## 简介
本文件围绕词书模型（Deck）进行系统化说明，重点阐述其作为“单词集合容器”的核心职责与统一建模能力。文档覆盖字段构成、与 Word 的多对多关联、与 LearningPlan 的协作关系、学习任务生成中的角色、增删改查的数据约束、数据库表结构与外键关系，并给出大规模词书加载的性能优化建议（懒加载与分页策略）。

## 项目结构
- 模型层：Deck、Word、LearningPlan 等数据模型定义于 Models 目录。
- 服务层：DeckService 负责词书的 CRUD、按年份创建、词书单词查询与批量添加/移除等；WordRepository 提供单词查询与过滤能力；DatabaseService 提供底层数据库连接与迁移。
- 视图层：CreateDeckView 与 DeckDetailView 提供词书创建与详情展示，驱动 DeckService 与 WordRepository 的调用。
- 数据源：data/processed/json/2018_words.json 提供年度词书数据样本，体现“年度词书”在系统中的统一建模方式。

```mermaid
graph TB
subgraph "模型层"
M1["Deck<br/>词书模型"]
M2["Word<br/>单词模型"]
M3["LearningPlan<br/>学习计划"]
end
subgraph "服务层"
S1["DeckService<br/>词书服务"]
S2["WordRepository<br/>单词仓库"]
S3["DatabaseService<br/>数据库服务"]
end
subgraph "视图层"
V1["CreateDeckView<br/>创建词书"]
V2["DeckDetailView<br/>词书详情"]
end
subgraph "数据源"
D1["2018_words.json<br/>年度词书数据"]
end
V1 --> S1
V2 --> S1
S1 --> S2
S1 --> S3
S2 --> S3
M1 --- M2
M3 --> M1
D1 --> S2
```

图表来源
- [Deck.swift](file://WordApp/Models/Deck.swift#L1-L109)
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L1-L389)
- [Word.swift](file://WordApp/Models/Word.swift#L1-L555)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L1-L938)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L1-L800)
- [CreateDeckView.swift](file://WordApp/Views/CreateDeckView.swift#L1-L519)
- [DeckDetailView.swift](file://WordApp/Views/DeckDetailView.swift#L1-L226)
- [2018_words.json](file://data/processed/json/2018_words.json#L1-L200)

章节来源
- [Deck.swift](file://WordApp/Models/Deck.swift#L1-L109)
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L1-L389)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L1-L938)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L1-L800)
- [Database_Design.md](file://WordApp/docs/Database_Design.md#L127-L160)
- [CreateDeckView.swift](file://WordApp/Views/CreateDeckView.swift#L1-L519)
- [DeckDetailView.swift](file://WordApp/Views/DeckDetailView.swift#L1-L226)
- [2018_words.json](file://data/processed/json/2018_words.json#L1-L200)

## 核心组件
- Deck（词书）：承载词书元数据（名称、描述、是否自动生成、创建时间、单词数量），并提供数据库行转换与 JSON 映射。
- DeckService（词书服务）：提供词书 CRUD、按年份创建词书、查询词书单词、批量添加/移除单词、更新与删除等。
- Word（单词）：承载单词元数据与 SM-2/Leitner 相关字段，支持标签体系与 JSON 序列化。
- WordRepository（单词仓库）：封装数据库查询，提供按年份、题型、标签、掌握状态等多维筛选与分页。
- DatabaseService（数据库服务）：负责数据库连接、表结构初始化、迁移、CRUD 与查询。
- 视图层：CreateDeckView 与 DeckDetailView 驱动 DeckService 与 WordRepository 的调用，支撑用户交互。

章节来源
- [Deck.swift](file://WordApp/Models/Deck.swift#L1-L109)
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L1-L389)
- [Word.swift](file://WordApp/Models/Word.swift#L1-L555)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L1-L938)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L1-L800)
- [CreateDeckView.swift](file://WordApp/Views/CreateDeckView.swift#L1-L519)
- [DeckDetailView.swift](file://WordApp/Views/DeckDetailView.swift#L1-L226)

## 架构总览
Deck 作为“单词集合容器”，通过多对多关联表 word_decks 与 Word 建立联系；同时，学习计划 LearningPlan 通过 selectedDeckIds 引用 Deck，学习任务生成时以 Deck 为单位组织每日新词/复习目标。

```mermaid
erDiagram
DECKS {
integer id PK
string name
string description
integer is_auto_generated
string created_at
}
WORDS {
integer id PK
string word UK
integer frequency
string pos
string meanings
string pos_meanings
string phonetic
string examples
integer is_mastered
string created_at
string updated_at
}
WORD_DECKS {
integer word_id FK
integer deck_id FK
}
LEARNING_TASKS {
integer id PK
integer deck_id FK
integer daily_new_word_goal
integer daily_review_goal
integer daily_review_limit
string start_date
integer current_progress
integer total_words
integer is_active
string created_at
string updated_at
}
DECKS ||--o{ WORD_DECKS : "包含"
WORDS ||--o{ WORD_DECKS : "属于"
DECKS ||--o{ LEARNING_TASKS : "生成任务"
```

图表来源
- [Database_Design.md](file://WordApp/docs/Database_Design.md#L127-L160)
- [Database_Design.md](file://WordApp/docs/Database_Design.md#L163-L224)
- [Database_Design.md](file://WordApp/docs/Database_Design.md#L227-L274)

章节来源
- [Database_Design.md](file://WordApp/docs/Database_Design.md#L127-L160)
- [Database_Design.md](file://WordApp/docs/Database_Design.md#L163-L224)
- [Database_Design.md](file://WordApp/docs/Database_Design.md#L227-L274)

## 详细组件分析

### 组件一：Deck（词书模型）
- 字段组成
  - id：数据库主键（可选，用于持久化）
  - name：词书名称（如“2018年真题”）
  - description：词书描述（可选）
  - isAutoGenerated：是否自动生成（true=自动生成，false=用户创建）
  - createdAt：创建时间（ISO 8601 字符串）
  - wordCount：单词数量（计算属性，来源于数据库查询）
- 数据库映射
  - 与 decks 表一一对应，支持 fromDatabaseRow 与 toDatabaseRow 转换。
- JSON 映射
  - CodingKeys 将 is_auto_generated、created_at、word_count 等字段映射到 JSON 键。
- 统一建模
  - 支持“自定义词书”（isAutoGenerated=false）与“年度词书”（isAutoGenerated=true，如 2018_words.json 中的年份标签）统一建模，二者共享同一表结构与关联关系。

```mermaid
classDiagram
class Deck {
+Int? id
+String name
+String? description
+Bool isAutoGenerated
+String createdAt
+Int? wordCount
+init(id,name,description,isAutoGenerated,createdAt,wordCount)
+fromDatabaseRow(row)
+toDatabaseRow()
}
```

图表来源
- [Deck.swift](file://WordApp/Models/Deck.swift#L1-L109)

章节来源
- [Deck.swift](file://WordApp/Models/Deck.swift#L1-L109)
- [Database_Design.md](file://WordApp/docs/Database_Design.md#L127-L160)

### 组件二：DeckService（词书服务）
- 能力概览
  - 创建词书：支持自定义词书与年度词书（按年份创建）
  - 查询词书：获取所有词书、按 ID 获取、获取词书单词
  - 维护词书单词：批量添加、批量移除
  - 更新与删除：更新词书元数据、删除词书（级联删除 word_decks 关联）
- 关键流程
  - 按年份创建词书：先检查是否已存在同名自动生成词书，若不存在则通过 WordRepository 获取当年单词，创建词书并批量添加单词。
  - 获取词书单词：通过 word_decks 关联查询，再委托 WordRepository 获取 Word 对象列表。

```mermaid
sequenceDiagram
participant UI as "视图层"
participant DS as "DeckService"
participant WR as "WordRepository"
participant DB as "DatabaseService"
UI->>DS : "createDeckFromYear(year)"
DS->>DS : "getAllDecks()"
DS->>DS : "若存在同名自动生成词书则返回"
DS->>WR : "getWordsByYear(year)"
WR->>DB : "查询 words按标签 year"
DB-->>WR : "[Word]"
WR-->>DS : "[Word]"
DS->>DS : "createDeck(name, description, isAutoGenerated=true)"
DS->>DS : "addWordsToDeck(deckId, wordIds)"
DS-->>UI : "Deck"
```

图表来源
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L131-L159)
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L242-L273)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L236-L251)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L1-L800)

章节来源
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L1-L389)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L1-L938)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L1-L800)

### 组件三：与 Word 的关系
- 多对多关联：通过 word_decks 表建立 decks.id 与 words.id 的关联。
- 查询路径：DeckService.getDeckWords 通过 word_decks 过滤出 word_id 列表，再逐个调用 WordRepository.getWord 获取 Word 对象。
- 标签与筛选：WordRepository 提供按年份、题型、标签、掌握状态等多维筛选，支持年度词书的统一建模。

```mermaid
flowchart TD
Start(["开始"]) --> Q1["查询 word_decks 表<br/>按 deck_id 过滤"]
Q1 --> R1{"查询结果？"}
R1 --> |否| E1["返回空列表"]
R1 --> |是| L1["收集 word_id 列表"]
L1 --> Q2["逐个调用 WordRepository.getWord(id)"]
Q2 --> R2{"获取成功？"}
R2 --> |否| E2["跳过并继续"]
R2 --> |是| A1["加入 Word 列表"]
A1 --> End(["结束"])
```

图表来源
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L242-L273)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L116-L155)

章节来源
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L242-L273)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L116-L155)
- [Database_Design.md](file://WordApp/docs/Database_Design.md#L143-L160)

### 组件四：与 LearningPlan 的关系与学习任务生成
- LearningPlan 通过 selectedDeckIds 指定参与学习的词书集合。
- 学习任务生成：以 Deck 为单位创建 learning_tasks，每日新词/复习目标由 LearningPlan 配置决定。
- 关系图：decks 与 learning_tasks 通过外键关联，形成“以词书为单位的学习任务”。

```mermaid
classDiagram
class LearningPlan {
+Int dailyNewWordGoal
+Int dailyReviewGoal
+[Int] selectedDeckIds
+String lastUpdated
}
class Deck
class LearningTask
LearningPlan --> Deck : "引用"
Deck --> LearningTask : "生成任务"
```

图表来源
- [LearningPlan.swift](file://WordApp/Models/LearningPlan.swift#L1-L128)
- [Database_Design.md](file://WordApp/docs/Database_Design.md#L163-L224)

章节来源
- [LearningPlan.swift](file://WordApp/Models/LearningPlan.swift#L1-L128)
- [Database_Design.md](file://WordApp/docs/Database_Design.md#L163-L224)

### 组件五：年度词书（如 2018_words）的统一建模
- 数据来源：data/processed/json/2018_words.json 中的单词带有 year 标签，题型标签用于筛选。
- 创建流程：DeckService.createDeckFromYear 通过 WordRepository.getWordsByYear(year) 获取当年单词，创建自动生成词书并批量添加单词。
- 统一性：自定义词书与年度词书共享同一表结构与关联关系，区别仅在于 isAutoGenerated 标记与创建来源。

```mermaid
sequenceDiagram
participant DS as "DeckService"
participant WR as "WordRepository"
participant DB as "DatabaseService"
participant FS as "文件系统"
DS->>FS : "读取 2018_words.json"
FS-->>DS : "JSON 数据"
DS->>WR : "getWordsByYear(2018)"
WR->>DB : "按标签 year=2018 查询"
DB-->>WR : "[Word]"
WR-->>DS : "[Word]"
DS->>DS : "createDeck(name='2018年真题', isAutoGenerated=true)"
DS->>DS : "addWordsToDeck(deckId, wordIds)"
```

图表来源
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L131-L159)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L236-L251)
- [2018_words.json](file://data/processed/json/2018_words.json#L1-L200)

章节来源
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L131-L159)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L236-L251)
- [2018_words.json](file://data/processed/json/2018_words.json#L1-L200)

### 组件六：增删改查与数据约束
- 创建词书
  - 输入：name、description、isAutoGenerated、createdAt（可选）
  - 约束：decks.name 非空；createdAt 默认当前时间
- 按年份创建词书
  - 约束：若已存在同名自动生成词书，则直接返回，避免重复创建
- 查询词书
  - getAllDecks：按创建时间倒序，同时统计 word_count
  - getDeck：按 ID 查询并统计 word_count
- 维护词书单词
  - addWordsToDeck：批量插入 word_decks，使用 OR IGNORE 避免重复
  - removeWordsFromDeck：按 deck_id 与 word_id 删除关联
- 更新与删除
  - updateDeck：要求提供 id，更新 name 与 description
  - deleteDeck：删除 decks 记录（word_decks 由外键级联删除）

章节来源
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L95-L129)
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L131-L159)
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L161-L204)
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L206-L241)
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L242-L273)
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L275-L340)
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L342-L387)
- [Database_Design.md](file://WordApp/docs/Database_Design.md#L127-L160)
- [Database_Design.md](file://WordApp/docs/Database_Design.md#L143-L160)

## 依赖关系分析
- DeckService 依赖 DatabaseService 与 WordRepository，负责业务编排与事务控制。
- WordRepository 依赖 DatabaseService，提供高级查询与分页。
- 视图层 CreateDeckView 与 DeckDetailView 注入 DeckService 与 WordRepository，驱动用户交互与数据展示。
- 数据库层：decks 与 word_decks 通过外键关联，learning_tasks 亦关联 decks。

```mermaid
graph LR
CDV["CreateDeckView"] --> DS["DeckService"]
DDV["DeckDetailView"] --> DS
DS --> WR["WordRepository"]
WR --> DB["DatabaseService"]
DS --> DB
WR --> DB
```

图表来源
- [CreateDeckView.swift](file://WordApp/Views/CreateDeckView.swift#L1-L519)
- [DeckDetailView.swift](file://WordApp/Views/DeckDetailView.swift#L1-L226)
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L1-L389)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L1-L938)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L1-L800)

章节来源
- [CreateDeckView.swift](file://WordApp/Views/CreateDeckView.swift#L1-L519)
- [DeckDetailView.swift](file://WordApp/Views/DeckDetailView.swift#L1-L226)
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L1-L389)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L1-L938)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L1-L800)

## 性能考量
- 懒加载与分页
  - 词书详情页面在首次进入时才加载单词列表，避免一次性拉取大量数据。
  - 单词列表采用分页查询（WordRepository.getWords(limit, offset)）以降低内存占用与网络/IO 压力。
- 索引与查询优化
  - word_decks 表对 deck_id 与 word_id 建有索引，提升按词书查询单词与去重效率。
  - words 表对 is_mastered 建有索引，利于复习与掌握状态筛选。
- 批量操作
  - addWordsToDeck 使用事务与 OR IGNORE，减少重复插入开销与异常处理成本。
- 大规模年度词书
  - 年度词书通常包含数千单词，建议：
    - 使用分页加载与虚拟列表渲染
    - 仅在需要时请求单词详情
    - 利用标签与掌握状态筛选减少传输与渲染量

章节来源
- [DeckDetailView.swift](file://WordApp/Views/DeckDetailView.swift#L180-L201)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L197-L224)
- [Database_Design.md](file://WordApp/docs/Database_Design.md#L143-L160)
- [Database_Design.md](file://WordApp/docs/Database_Design.md#L390-L416)

## 故障排查指南
- 常见错误类型
  - DatabaseError：连接失败、初始化失败、迁移失败、插入/更新/删除/查询/事务失败
- 定位要点
  - 检查数据库连接路径与权限（Application Support 目录）
  - 确认 schema_version 与当前版本一致，必要时执行迁移
  - 核对 decks 与 word_decks 表结构与索引是否存在
- 建议步骤
  - 重新初始化数据库并重建表结构
  - 检查 createDeckFromYear 流程中是否已存在同名自动生成词书
  - 在 addWordsToDeck 时确认 wordIds 与 deckId 有效且无重复

章节来源
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L1-L80)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L88-L133)
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L131-L159)
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L275-L340)

## 结论
Deck 作为词书模型，承担“单词集合容器”的核心职责，通过 decks 与 word_decks 的多对多关联，实现了自定义词书与年度词书（如 2018_words）的统一建模。DeckService 提供完善的 CRUD 与批量维护能力，结合 WordRepository 的多维筛选与分页查询，满足大规模词书场景下的性能与可用性需求。配合 LearningPlan 与学习任务生成机制，Deck 在整个学习闭环中发挥关键作用。

## 附录
- 数据库表结构与外键关系参见 Database_Design.md
- 年度词书数据样本参见 2018_words.json
- 视图层交互参考 CreateDeckView 与 DeckDetailView

章节来源
- [Database_Design.md](file://WordApp/docs/Database_Design.md#L127-L160)
- [Database_Design.md](file://WordApp/docs/Database_Design.md#L143-L160)
- [2018_words.json](file://data/processed/json/2018_words.json#L1-L200)
- [CreateDeckView.swift](file://WordApp/Views/CreateDeckView.swift#L1-L519)
- [DeckDetailView.swift](file://WordApp/Views/DeckDetailView.swift#L1-L226)