# API参考

<cite>
**本文引用的文件**
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift)
- [LearningQueueService.swift](file://WordApp/Services/LearningQueueService.swift)
- [DeckService.swift](file://WordApp/Services/DeckService.swift)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift)
- [Word.swift](file://WordApp/Models/Word.swift)
- [Deck.swift](file://WordApp/Models/Deck.swift)
- [LearningQueue.swift](file://WordApp/Models/LearningQueue.swift)
- [ReviewScheduler.swift](file://WordApp/Services/ReviewScheduler.swift)
- [SM2Algorithm.swift](file://WordApp/Services/SM2Algorithm.swift)
- [UserFeedbackService.swift](file://WordApp/Services/UserFeedbackService.swift)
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
本文件面向客户端开发者与集成方，系统化梳理 WordRepository、LearningQueueService 与 DeckService 的API定义、参数与返回值、异常处理策略，并提供调用序列图、典型使用场景与最佳实践。文档严格依据仓库源码，确保术语与实现一致。

## 项目结构
- 服务层：WordRepository、LearningQueueService、DeckService、ReviewScheduler、SM2Algorithm、UserFeedbackService、DatabaseService
- 模型层：Word、Deck、LearningQueue
- 数据库层：DatabaseService（SQLite）

```mermaid
graph TB
subgraph "服务层"
WR["WordRepository"]
LQS["LearningQueueService"]
DS["DeckService"]
RS["ReviewScheduler"]
SM2["SM2Algorithm"]
UFS["UserFeedbackService"]
DB["DatabaseService"]
end
subgraph "模型层"
W["Word"]
Dk["Deck"]
LQ["LearningQueue"]
end
WR --> DB
LQS --> WR
LQS --> DS
LQS --> RS
LQS --> UFS
DS --> WR
DS --> DB
RS --> WR
RS --> SM2
SM2 --> WR
UFS --> DB
```

图表来源
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L1-L120)
- [LearningQueueService.swift](file://WordApp/Services/LearningQueueService.swift#L1-L120)
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L1-L120)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L1-L120)
- [ReviewScheduler.swift](file://WordApp/Services/ReviewScheduler.swift#L1-L120)
- [SM2Algorithm.swift](file://WordApp/Services/SM2Algorithm.swift#L1-L120)
- [UserFeedbackService.swift](file://WordApp/Services/UserFeedbackService.swift#L1-L83)
- [Word.swift](file://WordApp/Models/Word.swift#L1-L120)
- [Deck.swift](file://WordApp/Models/Deck.swift#L1-L100)
- [LearningQueue.swift](file://WordApp/Models/LearningQueue.swift#L1-L120)

章节来源
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L1-L120)
- [LearningQueueService.swift](file://WordApp/Services/LearningQueueService.swift#L1-L120)
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L1-L120)

## 核心组件
- WordRepository：数据访问抽象，封装数据库操作，提供单词查询、标签筛选、掌握标记、复习信息更新、批量标记等能力。
- LearningQueueService：学习队列管理，负责生成新词队列与复习队列、进度持久化与恢复、队列切换与查询。
- DeckService：词书管理，支持创建、查询、增删词书单词、按年份生成词书等。

章节来源
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L1-L120)
- [LearningQueueService.swift](file://WordApp/Services/LearningQueueService.swift#L1-L120)
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L1-L120)

## 架构总览
三者之间的交互围绕“数据模型（Word/Deck）”与“数据库服务（DatabaseService）”展开，LearningQueueService还依赖 ReviewScheduler 与 SM2Algorithm 进行复习队列生成与复习完成后的复习信息更新。

```mermaid
sequenceDiagram
participant Client as "客户端"
participant LQS as "LearningQueueService"
participant WR as "WordRepository"
participant DS as "DeckService"
participant RS as "ReviewScheduler"
participant SM2 as "SM2Algorithm"
participant DB as "DatabaseService"
Client->>LQS : 生成学习队列(newGoal, reviewGoal, deckIds?)
LQS->>DS : 获取词书单词(可选)
LQS->>WR : 获取未掌握单词/按标签/按年份(可选)
LQS->>RS : 生成复习队列(基于 next_review_time)
RS->>WR : 查询需要复习的单词
WR->>DB : 查询 words 表
LQS-->>Client : 返回 LearningQueue
Client->>LQS : 自评后更新队列(wordId, type)
LQS->>WR : 更新复习信息(异步)
WR->>DB : 更新 words 表字段
LQS-->>Client : 队列进度/切换
Client->>DS : 创建/查询/更新/删除 词书
DS->>DB : CRUD 操作
DS->>WR : 读取单词详情(按需)
```

图表来源
- [LearningQueueService.swift](file://WordApp/Services/LearningQueueService.swift#L206-L320)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L332-L424)
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L95-L160)
- [ReviewScheduler.swift](file://WordApp/Services/ReviewScheduler.swift#L89-L120)
- [SM2Algorithm.swift](file://WordApp/Services/SM2Algorithm.swift#L187-L200)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L1-L120)

## 详细组件分析

### WordRepository API 文档
- 协议与实现
  - 协议：定义统一的数据访问接口，便于依赖注入与测试。
  - 实现：WordRepositoryImpl，封装 DatabaseService，提供多种查询与更新能力。
- 主要方法与签名
  - getAllWords() throws -> [Word]
  - getWord(id: Int64) throws -> Word?
  - searchWords(query: String) throws -> [Word]
  - getWordsByFrequency(min: Int?, max: Int?) throws -> [Word]
  - getWordsByTags(tags: [String: [String]]) throws -> [Word]
  - getWordsByYear(_ year: Int) throws -> [Word]
  - getWordsByQuestionType(_ type: String) throws -> [Word]
  - getMasteredWords() throws -> [Word]
  - getUnmasteredWords() throws -> [Word]
  - getWords(limit: Int, offset: Int) throws -> [Word]
  - insertWord(_ word: Word) throws -> Int64
  - updateWord(_ word: Word) throws
  - deleteWord(id: Int64) throws
  - getWordsForReview(beforeDate: Date) throws -> [Word]
  - updateWordReviewInfo(_ word: Word) async throws
  - getWordsByBoxIndex(_ boxIndex: Int) throws -> [Word]
  - markWordsAsMastered(wordIds: [Int]) async throws
  - unmarkWordsAsMastered(wordIds: [Int]) async throws
  - getMasteredWordCount() throws -> Int
  - getUnmasteredWordCount() throws -> Int
  - getMasteredWordStatistics() throws -> MasteredWordStatistics
  - getExcludedWordCount() throws -> Int
  - searchWordsWithFilters(query: String?, tags: [String: [String]]?, masteryStatus: Bool?) throws -> [Word]
- 异常处理
  - 抛出 DatabaseError，包含连接失败、初始化失败、查询失败、更新失败、删除失败、事务失败等细分类型。
- 使用示例与代码片段路径
  - 查询未掌握单词：[getUnmasteredWords](file://WordApp/Services/WordRepository.swift#L281-L306)
  - 按频率范围查询：[getWordsByFrequency](file://WordApp/Services/WordRepository.swift#L157-L195)
  - 批量标记为已掌握：[markWordsAsMastered](file://WordApp/Services/WordRepository.swift#L455-L486)
  - 更新复习信息（异步）：[updateWordReviewInfo](file://WordApp/Services/WordRepository.swift#L383-L424)
  - 组合过滤搜索：[searchWordsWithFilters](file://WordApp/Services/WordRepository.swift#L580-L630)
- 典型场景
  - 生成学习队列前筛选未掌握单词
  - 复习队列生成时排除已掌握单词
  - 批量更新掌握状态与复习时间
- 最佳实践
  - 使用事务批量更新掌握状态，保证一致性
  - 复习信息更新采用异步，避免阻塞主线程
  - 组合过滤时注意 AND 逻辑的交集计算
- 常见错误
  - 查询失败：检查数据库连接与表结构
  - 更新失败：确认字段合法性与外键约束
  - 批量更新失败：检查输入 ID 与事务回滚

章节来源
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L1-L630)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L1-L120)
- [Word.swift](file://WordApp/Models/Word.swift#L1-L120)

### LearningQueueService API 文档
- 协议与实现
  - 协议：generateLearningQueue、updateQueueAfterFeedback、getCurrentWord、getNextWord、getProgress、saveLearningProgress、restoreLearningQueue。
  - 实现：LearningQueueService，聚合多个服务，负责队列生成、持久化与恢复。
- 主要方法与签名
  - generateNewWordsQueue(goal: Int, deckIds: [Int]?) async throws -> [Word]
  - generateReviewWordsQueue(goal: Int, deckIds: [Int]? = nil) async throws -> [Word]
  - generateLearningQueue(newGoal: Int, reviewGoal: Int, deckIds: [Int]?) async throws -> LearningQueue
  - updateQueueAfterFeedback(wordId: Int, type: QueueType) async throws
  - getCurrentWord(type: QueueType) -> Word?
  - getNextWord(type: QueueType) -> Word?
  - getProgress(type: QueueType) -> (completed: Int, total: Int)
  - saveLearningProgress() async throws
  - restoreLearningQueue() async throws -> LearningQueue
- 异常处理
  - 抛出 DatabaseError；持久化失败时捕获并返回空进度以触发重新生成。
- 使用示例与代码片段路径
  - 生成学习队列：[generateLearningQueue](file://WordApp/Services/LearningQueueService.swift#L206-L237)
  - 自评后更新队列：[updateQueueAfterFeedback](file://WordApp/Services/LearningQueueService.swift#L241-L265)
  - 保存学习进度：[saveLearningProgress](file://WordApp/Services/LearningQueueService.swift#L323-L391)
  - 恢复学习队列：[restoreLearningQueue](file://WordApp/Services/LearningQueueService.swift#L447-L512)
- 典型场景
  - 每日生成新词与复习队列，自动保存进度
  - 恢复上次学习进度，若过期或无效则重新生成
  - 切换队列类型（新词/复习）并查询当前与下一个单词
- 最佳实践
  - 生成队列时对词书 ID 去重，避免重复单词
  - 复习队列优先级：next_review_time 越早越优先，其次熟悉度越低越优先
  - 持久化采用单条记录覆盖策略，简化恢复流程
- 常见错误
  - 表不存在或查询失败：捕获异常并返回空进度，触发重新生成
  - 队列索引越界：validateQueue 校验索引与 ID 有效性

```mermaid
sequenceDiagram
participant Client as "客户端"
participant LQS as "LearningQueueService"
participant DS as "DeckService"
participant WR as "WordRepository"
participant RS as "ReviewScheduler"
participant DB as "DatabaseService"
Client->>LQS : 生成学习队列(newGoal, reviewGoal, deckIds?)
alt 指定词书
LQS->>DS : getDeckWords(deckId)
DS->>DB : 查询 word_decks
DS-->>LQS : [Word]
else 未指定词书
LQS->>WR : getUnmasteredWords()
end
LQS->>RS : generateReviewQueue()
RS->>WR : getWordsForReview(beforeDate)
WR->>DB : 查询 words
LQS-->>Client : 返回 LearningQueue
Client->>LQS : 自评后更新队列(wordId, type)
LQS->>LQS : removeCurrentWord(type)
LQS-->>Client : 进度/切换
Client->>LQS : 保存学习进度
LQS->>DB : 写入 learning_progress 表
LQS-->>Client : 完成
```

图表来源
- [LearningQueueService.swift](file://WordApp/Services/LearningQueueService.swift#L95-L237)
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L242-L273)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L332-L381)
- [ReviewScheduler.swift](file://WordApp/Services/ReviewScheduler.swift#L89-L120)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L1-L120)

章节来源
- [LearningQueueService.swift](file://WordApp/Services/LearningQueueService.swift#L1-L573)
- [LearningQueue.swift](file://WordApp/Models/LearningQueue.swift#L1-L270)
- [ReviewScheduler.swift](file://WordApp/Services/ReviewScheduler.swift#L89-L120)

### DeckService API 文档
- 协议与实现
  - 协议：createDeck、createDeckFromYear、getAllDecks、getDeck、getDeckWords、addWordsToDeck、removeWordsFromDeck、updateDeck、deleteDeck。
  - 实现：DeckService，依赖 DatabaseService 与 WordRepository。
- 主要方法与签名
  - createDeck(name: String, description: String?, isAutoGenerated: Bool) async throws -> Deck
  - createDeckFromYear(_ year: Int) async throws -> Deck
  - getAllDecks() async throws -> [Deck]
  - getDeck(id: Int) async throws -> Deck?
  - getDeckWords(deckId: Int) async throws -> [Word]
  - addWordsToDeck(deckId: Int, wordIds: [Int]) async throws
  - addWordsToDeckFromList(deckId: Int, wordList: [String]) async throws -> WordImportResult
  - removeWordsFromDeck(deckId: Int, wordIds: [Int]) async throws
  - updateDeck(_ deck: Deck) async throws
  - deleteDeck(id: Int) async throws
- 异常处理
  - 抛出 DatabaseError；更新/删除时校验 ID 非空。
- 使用示例与代码片段路径
  - 按年份创建词书：[createDeckFromYear](file://WordApp/Services/DeckService.swift#L131-L159)
  - 获取词书单词：[getDeckWords](file://WordApp/Services/DeckService.swift#L242-L273)
  - 批量添加单词：[addWordsToDeck](file://WordApp/Services/DeckService.swift#L275-L300)
  - 批量移除单词：[removeWordsFromDeck](file://WordApp/Services/DeckService.swift#L321-L340)
- 典型场景
  - 自动生成“某年真题”词书，自动填充该年份单词
  - 从单词列表导入并添加到词书
  - 查询词书单词数量（通过关联表计数）
- 最佳实践
  - 批量插入使用 OR IGNORE 避免重复
  - 删除词书时依赖数据库级联删除关联记录
- 常见错误
  - 词书不存在：getDeck 返回 nil
  - 更新失败：检查 ID 是否存在
  - 导入失败：检查单词列表与导入服务链路

```mermaid
flowchart TD
Start(["开始"]) --> CreateDeck["创建词书(createDeck)"]
CreateDeck --> AddWords["批量添加单词(addWordsToDeck)"]
AddWords --> GetWords["查询词书单词(getDeckWords)"]
GetWords --> UpdateDeck["更新词书(updateDeck)"]
UpdateDeck --> DeleteDeck["删除词书(deleteDeck)"]
DeleteDeck --> End(["结束"])
```

图表来源
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L95-L160)
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L242-L340)

章节来源
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L1-L389)
- [Deck.swift](file://WordApp/Models/Deck.swift#L1-L109)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L1-L120)

## 依赖关系分析
- WordRepository 依赖 DatabaseService，提供基础 CRUD 与查询能力。
- LearningQueueService 依赖 WordRepository、DeckService、ReviewScheduler、UserFeedbackService，负责队列生成、持久化与恢复。
- DeckService 依赖 DatabaseService 与 WordRepository，提供词书 CRUD 与单词集合管理。
- ReviewScheduler 依赖 WordRepository 与 SM2Algorithm，负责复习队列生成与复习完成后的复习信息更新。
- SM2Algorithm 依赖 DatabaseService 与 WordRepository，提供复习算法计算与配置管理。
- UserFeedbackService 依赖 DatabaseService，提供用户反馈的持久化与统计。

```mermaid
classDiagram
class WordRepository {
+getAllWords()
+getWord(id)
+searchWords(query)
+getWordsByFrequency(min,max)
+getWordsByTags(tags)
+getMasteredWords()
+getUnmasteredWords()
+getWords(limit,offset)
+insertWord(word)
+updateWord(word)
+deleteWord(id)
+getWordsForReview(beforeDate)
+updateWordReviewInfo(word)
+getWordsByBoxIndex(boxIndex)
+markWordsAsMastered(wordIds)
+unmarkWordsAsMastered(wordIds)
+getMasteredWordCount()
+getUnmasteredWordCount()
+getMasteredWordStatistics()
+getExcludedWordCount()
+searchWordsWithFilters(query,tags,masteryStatus)
}
class LearningQueueService {
+generateNewWordsQueue(goal,deckIds)
+generateReviewWordsQueue(goal,deckIds)
+generateLearningQueue(newGoal,reviewGoal,deckIds)
+updateQueueAfterFeedback(wordId,type)
+getCurrentWord(type)
+getNextWord(type)
+getProgress(type)
+saveLearningProgress()
+restoreLearningQueue()
}
class DeckService {
+createDeck(name,description,isAutoGenerated)
+createDeckFromYear(year)
+getAllDecks()
+getDeck(id)
+getDeckWords(deckId)
+addWordsToDeck(deckId,wordIds)
+addWordsToDeckFromList(deckId,wordList)
+removeWordsFromDeck(deckId,wordIds)
+updateDeck(deck)
+deleteDeck(id)
}
class ReviewScheduler {
+generateReviewQueue(beforeDate)
+sortByPriority(words)
+calculateDailyReviewCount(goal,availableTime)
+completeReview(word,feedback)
+completeReviews(words,feedbacks)
}
class SM2Algorithm {
+calculateFamiliarityLevel(currentLevel,feedback)
+calculateInterval(currentInterval,easeFactor,isFirstTime)
+updateWordAfterReview(word,feedback)
}
class UserFeedbackService {
+saveFeedback(wordId,feedbackType)
+getFeedback(wordId)
+getStats()
+getAllFeedback(limit,offset)
}
class DatabaseService
class Word
class Deck
class LearningQueue
WordRepository --> DatabaseService : "使用"
LearningQueueService --> WordRepository : "使用"
LearningQueueService --> DeckService : "使用"
LearningQueueService --> ReviewScheduler : "使用"
LearningQueueService --> UserFeedbackService : "使用"
DeckService --> WordRepository : "使用"
DeckService --> DatabaseService : "使用"
ReviewScheduler --> WordRepository : "使用"
ReviewScheduler --> SM2Algorithm : "使用"
SM2Algorithm --> WordRepository : "使用"
UserFeedbackService --> DatabaseService : "使用"
```

图表来源
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L1-L120)
- [LearningQueueService.swift](file://WordApp/Services/LearningQueueService.swift#L1-L120)
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L1-L120)
- [ReviewScheduler.swift](file://WordApp/Services/ReviewScheduler.swift#L1-L120)
- [SM2Algorithm.swift](file://WordApp/Services/SM2Algorithm.swift#L1-L120)
- [UserFeedbackService.swift](file://WordApp/Services/UserFeedbackService.swift#L1-L83)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L1-L120)
- [Word.swift](file://WordApp/Models/Word.swift#L1-L120)
- [Deck.swift](file://WordApp/Models/Deck.swift#L1-L100)
- [LearningQueue.swift](file://WordApp/Models/LearningQueue.swift#L1-L120)

章节来源
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L1-L120)
- [LearningQueueService.swift](file://WordApp/Services/LearningQueueService.swift#L1-L120)
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L1-L120)

## 性能考量
- 查询优化
  - 复习队列生成依赖 getWordsForReview，建议确保 next_review_time 字段建立索引（由数据库初始化阶段负责）。
  - 标签筛选与组合过滤在内存中进行，建议控制输入规模或分页处理。
- 批量操作
  - 批量标记/取消标记采用事务，避免逐条更新带来的性能损耗。
- 异步更新
  - 复习信息更新为异步，避免阻塞主线程；建议在 UI 线程中观察更新结果。
- 持久化策略
  - 学习进度表采用单条记录覆盖，减少写入冲突；恢复时先加载再校验有效性，避免频繁重建。

[本节为通用指导，无需列出具体文件来源]

## 故障排查指南
- 数据库连接失败
  - 检查 DatabaseService.initialize 是否成功；确认应用支持目录权限。
  - 参考：[DatabaseService.initialize](file://WordApp/Services/DatabaseService.swift#L107-L133)
- 查询失败
  - 检查表是否存在与字段映射；查看 DatabaseError.queryFailed。
  - 参考：[WordRepository.searchWords](file://WordApp/Services/WordRepository.swift#L124-L156)
- 更新失败
  - 检查 ID 是否存在、字段类型是否匹配；查看 DatabaseError.updateFailed。
  - 参考：[DeckService.updateDeck](file://WordApp/Services/DeckService.swift#L342-L369)
- 批量更新失败
  - 检查 wordIds 是否为空、事务是否回滚；查看 DatabaseError.updateFailed。
  - 参考：[WordRepository.markWordsAsMastered](file://WordApp/Services/WordRepository.swift#L455-L486)
- 队列恢复失败
  - 检查 learning_progress 表是否存在、JSON 解析是否成功；必要时触发重新生成。
  - 参考：[LearningQueueService.restoreLearningQueue](file://WordApp/Services/LearningQueueService.swift#L447-L512)

章节来源
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L1-L120)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L455-L486)
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L342-L369)
- [LearningQueueService.swift](file://WordApp/Services/LearningQueueService.swift#L447-L512)

## 结论
本文档系统化梳理了 WordRepository、LearningQueueService 与 DeckService 的API边界、异常处理与典型使用流程。结合模型层与数据库层，三者协同实现了从词书管理、学习队列生成到复习信息更新的完整闭环。建议在生产环境中遵循事务与异步更新原则，配合合理的索引与分页策略，确保性能与稳定性。

[本节为总结性内容，无需列出具体文件来源]

## 附录
- 关键模型
  - Word：单词实体，包含频率、标签、掌握标记、复习算法相关字段等。
  - Deck：词书实体，包含名称、描述、是否自动生成、创建时间与单词数量。
  - LearningQueue：学习队列，包含新词队列、复习队列、当前索引与每日目标。
- 相关服务
  - ReviewScheduler：复习调度，生成复习队列并排序。
  - SM2Algorithm：复习算法，计算熟悉度等级与间隔时间。
  - UserFeedbackService：用户反馈持久化与统计。

章节来源
- [Word.swift](file://WordApp/Models/Word.swift#L1-L120)
- [Deck.swift](file://WordApp/Models/Deck.swift#L1-L109)
- [LearningQueue.swift](file://WordApp/Models/LearningQueue.swift#L1-L120)
- [ReviewScheduler.swift](file://WordApp/Services/ReviewScheduler.swift#L89-L120)
- [SM2Algorithm.swift](file://WordApp/Services/SM2Algorithm.swift#L161-L200)
- [UserFeedbackService.swift](file://WordApp/Services/UserFeedbackService.swift#L1-L83)