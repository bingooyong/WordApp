# WordRepository API

<cite>
**本文引用的文件**
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift)
- [Word.swift](file://WordApp/Models/Word.swift)
- [Tag.swift](file://WordApp/Models/Tag.swift)
- [AnyCodable.swift](file://WordApp/Models/AnyCodable.swift)
- [EnhancedWordSearchService.swift](file://WordApp/Services/EnhancedWordSearchService.swift)
</cite>

## 目录
1. [简介](#简介)
2. [项目结构](#项目结构)
3. [核心组件](#核心组件)
4. [架构总览](#架构总览)
5. [详细组件分析](#详细组件分析)
6. [依赖关系分析](#依赖关系分析)
7. [性能考虑](#性能考虑)
8. [故障排查指南](#故障排查指南)
9. [结论](#结论)
10. [附录](#附录)

## 简介
本文件面向开发者与测试人员，系统化梳理 WordRepository 的 API 文档，覆盖协议定义与实现类 WordRepositoryImpl 的方法签名、参数、返回值、异常处理机制。文档重点解释数据访问抽象层的设计目的与 Repository 模式如何封装数据库操作，帮助读者理解如何通过统一接口进行单词查询、标签筛选、熟练掌握标记、复习计划查询与批量更新等操作。同时提供增强搜索 searchWordsWithFilters 的组合查询逻辑说明、分页查询与事务处理的最佳实践，并给出性能优化建议（索引使用与避免 N+1 查询）。

## 项目结构
- 服务层
  - WordRepository 协议与实现类 WordRepositoryImpl：对外暴露统一的数据访问接口，屏蔽底层 SQLite 查询细节。
  - DatabaseService：负责数据库连接、表结构初始化、CRUD 与查询、事务与迁移。
  - EnhancedWordSearchService：提供增强搜索能力，整合文本搜索、标签筛选与掌握程度筛选。
- 模型层
  - Word：单词实体，包含词频、标签、SM-2/Leitner 复习相关字段等。
  - Tag：标签实体，支持多类型标签值（字符串、整数、布尔）。
  - AnyCodable：标签值的多态包装，支持字符串、整数、布尔、数组、字典。

```mermaid
graph TB
WR["WordRepository 协议<br/>对外接口"] --> WRI["WordRepositoryImpl 实现<br/>封装 DatabaseService"]
WRI --> DB["DatabaseService<br/>SQLite 连接/迁移/事务"]
WR --> ESS["EnhancedWordSearchService<br/>组合查询入口"]
ESS --> WRI
DB --> MWord["Word 模型"]
DB --> MTag["Tag 模型"]
DB --> MAC["AnyCodable 模型"]
```

图表来源
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L1-L120)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L540-L825)
- [EnhancedWordSearchService.swift](file://WordApp/Services/EnhancedWordSearchService.swift#L38-L124)
- [Word.swift](file://WordApp/Models/Word.swift#L1-L160)
- [Tag.swift](file://WordApp/Models/Tag.swift#L1-L83)
- [AnyCodable.swift](file://WordApp/Models/AnyCodable.swift#L1-L129)

章节来源
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L1-L120)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L540-L825)
- [EnhancedWordSearchService.swift](file://WordApp/Services/EnhancedWordSearchService.swift#L38-L124)
- [Word.swift](file://WordApp/Models/Word.swift#L1-L160)
- [Tag.swift](file://WordApp/Models/Tag.swift#L1-L83)
- [AnyCodable.swift](file://WordApp/Models/AnyCodable.swift#L1-L129)

## 核心组件
- WordRepository 协议
  - 定义数据访问抽象接口，便于单元测试与依赖注入。
  - 覆盖基础查询（获取全部、按 ID 获取）、条件查询（按词名、频率、标签、年份、题型、掌握状态）、分页查询、CRUD、复习相关查询、批量标记与统计。
- WordRepositoryImpl
  - 作为 Repository 模式的具体实现，委托 DatabaseService 执行底层数据库操作。
  - 提供增强搜索 searchWordsWithFilters 的组合查询逻辑。
- DatabaseService
  - 负责数据库连接、Schema 初始化、索引创建、CRUD、事务、迁移与统计。
- 模型与工具
  - Word/Tag/AnyCodable：支撑标签多态、SM-2/Leitner 字段与数据库行转换。

章节来源
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L1-L120)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L540-L825)
- [Word.swift](file://WordApp/Models/Word.swift#L1-L160)
- [Tag.swift](file://WordApp/Models/Tag.swift#L1-L83)
- [AnyCodable.swift](file://WordApp/Models/AnyCodable.swift#L1-L129)

## 架构总览
Repository 模式将业务层与数据层解耦，业务层通过 WordRepository 协议调用，具体实现由 WordRepositoryImpl 提供，后者内部委托 DatabaseService 完成实际的 SQLite 查询与事务控制。增强搜索服务 EnhancedWordSearchService 通过依赖注入的方式复用 Repository 的组合查询能力。

```mermaid
classDiagram
class WordRepository {
+getAllWords() throws -> [Word]
+getWord(id : Int64) throws -> Word?
+searchWords(query : String) throws -> [Word]
+getWordsByFrequency(min : Int?, max : Int?) throws -> [Word]
+getWordsByTags(tags : [String : [String]]) throws -> [Word]
+getWordsByYear(year : Int) throws -> [Word]
+getWordsByQuestionType(type : String) throws -> [Word]
+getMasteredWords() throws -> [Word]
+getUnmasteredWords() throws -> [Word]
+getWords(limit : Int, offset : Int) throws -> [Word]
+insertWord(word : Word) throws -> Int64
+updateWord(word : Word) throws
+deleteWord(id : Int64) throws
+getWordsForReview(beforeDate : Date) throws -> [Word]
+updateWordReviewInfo(word : Word) async throws
+getWordsByBoxIndex(boxIndex : Int) throws -> [Word]
+markWordsAsMastered(wordIds : [Int]) async throws
+unmarkWordsAsMastered(wordIds : [Int]) async throws
+getMasteredWordCount() throws -> Int
+getUnmasteredWordCount() throws -> Int
+getMasteredWordStatistics() throws -> MasteredWordStatistics
+getExcludedWordCount() throws -> Int
+searchWordsWithFilters(query : String?, tags : [String : [String]]?, masteryStatus : Bool?) throws -> [Word]
}
class WordRepositoryImpl {
-databaseService : DatabaseService
+init(databaseService : DatabaseService)
+getAllWords() throws -> [Word]
+getWord(id : Int64) throws -> Word?
+searchWords(query : String) throws -> [Word]
+getWordsByFrequency(min : Int?, max : Int?) throws -> [Word]
+getWordsByTags(tags : [String : [String]]) throws -> [Word]
+getWordsByYear(year : Int) throws -> [Word]
+getWordsByQuestionType(type : String) throws -> [Word]
+getMasteredWords() throws -> [Word]
+getUnmasteredWords() throws -> [Word]
+getWords(limit : Int, offset : Int) throws -> [Word]
+insertWord(word : Word) throws -> Int64
+updateWord(word : Word) throws
+deleteWord(id : Int64) throws
+getWordsForReview(beforeDate : Date) throws -> [Word]
+updateWordReviewInfo(word : Word) async throws
+getWordsByBoxIndex(boxIndex : Int) throws -> [Word]
+markWordsAsMastered(wordIds : [Int]) async throws
+unmarkWordsAsMastered(wordIds : [Int]) async throws
+getMasteredWordCount() throws -> Int
+getUnmasteredWordCount() throws -> Int
+getMasteredWordStatistics() throws -> MasteredWordStatistics
+getExcludedWordCount() throws -> Int
+searchWordsWithFilters(query : String?, tags : [String : [String]]?, masteryStatus : Bool?) throws -> [Word]
}
class DatabaseService {
+initialize() throws
+getConnection() throws -> Connection
+getAllWords() throws -> [Word]
+getWord(id : Int64) throws -> Word?
+getWordsByTags(tags : [String : [String]]) throws -> [Word]
+getWordsByTag(type : String, value : String) throws -> [Word]
+getWordsByYear(year : Int) throws -> [Word]
+getWordsByQuestionType(type : String) throws -> [Word]
+insertWord(word : Word) throws -> Int64
+updateWord(word : Word) throws
+deleteWord(id : Int64) throws
+migrate() throws
+getDataStatistics() throws -> DataStatistics
...
}
WordRepository <|.. WordRepositoryImpl
WordRepositoryImpl --> DatabaseService : "依赖"
```

图表来源
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L1-L120)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L94-L630)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L540-L825)

## 详细组件分析

### 协议与实现概览
- 协议职责
  - 定义统一的数据访问接口，隔离上层业务与底层数据库实现。
  - 明确方法语义与异常类型，便于契约式编程与测试。
- 实现要点
  - WordRepositoryImpl 将每个查询委托给 DatabaseService，必要时在内存中做二次过滤（如增强搜索）。
  - 对外保持线程安全与一致性，关键更新操作使用事务包裹。

章节来源
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L1-L120)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L94-L630)

### 增强搜索 searchWordsWithFilters 组合查询逻辑
- 输入参数
  - query：可选的文本关键词（模糊匹配单词名）。
  - tags：可选的标签筛选字典，键为标签类型，值为标签值数组。
  - masteryStatus：可选的掌握程度筛选（true=已掌握，false=未掌握，nil=不限制）。
- 执行流程
  1) 若提供 masteryStatus：
     - true：先取已掌握单词集合；
     - false：先取未掌握单词集合；
     - nil：先取全部单词集合。
  2) 若提供 tags：
     - 通过 getWordsByTags 获取满足任一标签值的单词集合；
     - 与当前结果取交集（AND 逻辑）。
  3) 若提供 query：
     - 通过 searchWords 获取匹配单词集合；
     - 与当前结果取交集（AND 逻辑）。
- 返回值
  - 符合所有筛选条件的 Word 对象数组。
- 异常处理
  - 任何阶段查询失败均抛出 DatabaseError.queryFailed 或相应错误类型。
- 性能提示
  - 当前实现采用“先取集合再求交集”的策略，适合中小规模数据；大规模数据建议在数据库层实现更高效的联结与索引策略。

```mermaid
flowchart TD
Start(["开始"]) --> Init["根据 masteryStatus 初始化候选集<br/>true: 已掌握<br/>false: 未掌握<br/>nil: 全部"]
Init --> TagsProvided{"是否提供标签筛选？"}
TagsProvided --> |是| GetTags["调用 getWordsByTags 获取满足任一标签值的单词集合"]
GetTags --> IntersectTags["与候选集取交集"]
TagsProvided --> |否| QueryProvided{"是否提供文本关键词？"}
IntersectTags --> QueryProvided
QueryProvided --> |是| GetText["调用 searchWords 获取匹配单词集合"]
GetText --> IntersectText["与候选集取交集"]
QueryProvided --> |否| ReturnRes["返回最终结果"]
IntersectText --> ReturnRes
```

图表来源
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L580-L630)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L932-L977)

章节来源
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L580-L630)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L932-L977)

### 分页查询与事务处理最佳实践
- 分页查询
  - getWords(limit: Int, offset: Int)：通过 SQLite.limit/offset 实现分页，避免一次性加载大量数据。
  - 建议结合索引（如按频率、创建时间）与合理的 limit 控制内存占用。
- 事务处理
  - 批量标记/取消标记：markWordsAsMastered/unmarkWordsAsMastered 使用 connection.transaction 包裹，保证原子性。
  - 单词 CRUD：DatabaseService 的 insertWord/updateWord/deleteWord 使用事务，确保标签关联的一致性。
  - 建议：在 UI 层对批量操作增加确认与进度反馈，避免长时间阻塞主线程。

章节来源
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L197-L224)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L453-L519)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L540-L825)

### 复习相关查询与更新
- getWordsForReview(beforeDate: Date)
  - 默认排除已标记为已掌握的单词（is_mastered = true）。
  - 内部通过 ISO8601 字符串比较 next_review_time <= beforeDate。
- updateWordReviewInfo(word: Word)
  - 异步方法，更新熟悉度等级、间隔时间、难度因子、下次复习时间、连续失败次数、盒子索引与更新时间。
  - 使用事务更新 words 表字段，确保一致性。
- 盒子索引查询
  - getWordsByBoxIndex(boxIndex: Int)：基于 Leitner 系统的盒子索引筛选。

章节来源
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L332-L424)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L425-L451)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L773-L825)

### 标签查询与统计
- getWordsByTags(tags: [String: [String]])
  - 多维度标签筛选：对每个标签类型-值组合执行 getWordsByTag，取交集。
- getMasteredWordStatistics()
  - 基于 getMasteredWordCount 与 getUnmasteredWordCount 计算总数与百分比。
- getExcludedWordCount()
  - 返回已标记单词数量（排除策略）。

章节来源
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L932-L977)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L521-L579)

### 使用示例与代码片段路径
以下为常见场景的调用路径示例（请参考对应源码行）：
- 获取所有单词
  - 路径：[getAllWords](file://WordApp/Services/WordRepository.swift#L112-L114)
- 搜索单词（按名称）
  - 路径：[searchWords](file://WordApp/Services/WordRepository.swift#L126-L155)
- 按频率范围查询
  - 路径：[getWordsByFrequency](file://WordApp/Services/WordRepository.swift#L157-L195)
- 分页查询
  - 路径：[getWords](file://WordApp/Services/WordRepository.swift#L197-L224)
- 按标签查询
  - 路径：[getWordsByTags](file://WordApp/Services/WordRepository.swift#L228-L234)
- 获取已掌握/未掌握单词
  - 路径：[getMasteredWords](file://WordApp/Services/WordRepository.swift#L254-L279)、[getUnmasteredWords](file://WordApp/Services/WordRepository.swift#L281-L306)
- 批量标记为已掌握
  - 路径：[markWordsAsMastered](file://WordApp/Services/WordRepository.swift#L455-L486)
- 批量取消标记
  - 路径：[unmarkWordsAsMastered](file://WordApp/Services/WordRepository.swift#L488-L519)
- 增强搜索（组合查询）
  - 路径：[searchWordsWithFilters](file://WordApp/Services/WordRepository.swift#L580-L629)
- 复习相关查询与更新
  - 路径：[getWordsForReview](file://WordApp/Services/WordRepository.swift#L334-L381)、[updateWordReviewInfo](file://WordApp/Services/WordRepository.swift#L383-L424)

章节来源
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L112-L114)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L126-L155)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L157-L195)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L197-L224)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L228-L234)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L254-L306)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L455-L519)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L580-L629)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L334-L424)

## 依赖关系分析
- 依赖链
  - 上层业务通过 WordRepository 协议调用；
  - WordRepositoryImpl 依赖 DatabaseService；
  - DatabaseService 依赖 SQLite.swift 进行连接、迁移、索引与事务；
  - 模型层（Word/Tag/AnyCodable）支撑标签多态与数据库行转换。
- 耦合与内聚
  - 协议与实现分离，提高可测试性与可替换性；
  - DatabaseService 承担了较多职责（初始化、CRUD、迁移、统计），可进一步拆分为更细粒度的服务（如 SchemaService、TransactionService）以提升内聚性。

```mermaid
graph LR
Business["业务层"] --> WR["WordRepository 协议"]
WR --> WRI["WordRepositoryImpl"]
WRI --> DB["DatabaseService"]
DB --> SQLite["SQLite.swift"]
DB --> Model["Word/Tag/AnyCodable"]
```

图表来源
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L1-L120)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L94-L630)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L540-L825)
- [Word.swift](file://WordApp/Models/Word.swift#L1-L160)
- [Tag.swift](file://WordApp/Models/Tag.swift#L1-L83)
- [AnyCodable.swift](file://WordApp/Models/AnyCodable.swift#L1-L129)

章节来源
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L1-L120)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L94-L630)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L540-L825)
- [Word.swift](file://WordApp/Models/Word.swift#L1-L160)
- [Tag.swift](file://WordApp/Models/Tag.swift#L1-L83)
- [AnyCodable.swift](file://WordApp/Models/AnyCodable.swift#L1-L129)

## 性能考虑
- 索引设计
  - DatabaseService 在 words、word_tags、user_feedback、word_decks、learning_tasks、review_rounds、user_profiles、daily_learning_records、check_in_records、reminder_settings 等表创建了索引，覆盖常用查询字段（如 is_mastered、next_review_time、frequency、word_id、tag_id、value、date、task_id、user_id 等）。
  - 建议：针对高频组合查询（如 masteryStatus + tags + query）评估是否需要复合索引，避免全表扫描。
- 避免 N+1 查询
  - 当前实现中，Repository 层在某些查询后会逐条回查 getWord 获取完整对象，这可能导致 N+1 问题。建议：
    - 在数据库层使用 JOIN 或子查询一次性获取完整数据；
    - 或者在内存层使用批量查询（如一次性获取所有需要的 Word 对象）。
- 分页与批量操作
  - 使用 getWords(limit, offset) 控制每次加载的数据量；
  - 批量标记/取消标记使用事务，减少多次往返数据库的开销。
- 增强搜索优化
  - 当前实现先取集合再求交集，适合中小规模数据；大规模数据建议在数据库层实现更高效的联结与索引策略，或引入缓存中间结果。

章节来源
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L294-L407)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L1130-L1165)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L1480-L1491)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L197-L224)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L453-L519)

## 故障排查指南
- 常见错误类型
  - DatabaseError.connectionFailed：数据库连接失败，检查数据库路径与权限。
  - DatabaseError.queryFailed：查询失败，检查 SQL 语法与表结构是否存在。
  - DatabaseError.updateFailed：更新失败，检查字段约束与事务状态。
  - DatabaseError.deleteFailed：删除失败，检查外键约束与级联行为。
  - DatabaseError.transactionFailed：事务失败，检查事务块内的多条语句是否一致。
- 定位步骤
  - 确认 DatabaseService.initialize() 成功执行，Schema 初始化与索引创建完成。
  - 检查 migrate() 是否成功，版本号与当前代码版本一致。
  - 在调用 Repository 方法前后打印关键参数（如查询条件、标签字典、日期格式），定位异常点。
- 事务与一致性
  - 批量更新（标记/取消标记）务必使用事务，避免部分成功导致状态不一致。
  - 单词更新时，先校验 Word.validate()，再进入事务更新。

章节来源
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L16-L52)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L108-L133)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L997-L1040)
- [Word.swift](file://WordApp/Models/Word.swift#L440-L555)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L453-L519)

## 结论
WordRepository 通过协议与实现分离，有效封装了 SQLite 数据库操作，提供了统一的查询与更新接口。增强搜索 searchWordsWithFilters 将掌握程度、标签与文本搜索组合，满足复杂筛选需求。配合事务与索引，可在保证一致性的同时提升性能。建议在后续迭代中进一步拆分 DatabaseService 的职责、优化 N+1 查询与复合索引策略，以应对更大规模的数据与更复杂的查询场景。

## 附录
- 调用序列图：批量标记单词为已掌握
```mermaid
sequenceDiagram
participant Caller as "调用方"
participant Repo as "WordRepositoryImpl"
participant DB as "DatabaseService"
participant Conn as "SQLite 连接"
participant Words as "words 表"
Caller->>Repo : "markWordsAsMastered(wordIds)"
Repo->>DB : "getConnection()"
DB-->>Repo : "Connection"
Repo->>Conn : "transaction()"
loop 遍历 wordIds
Repo->>Conn : "更新 is_mastered=1 与 updated_at"
Conn-->>Repo : "影响行数"
end
Repo-->>Caller : "完成无异常"
```

图表来源
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L455-L486)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L540-L825)