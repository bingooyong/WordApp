# SM-2算法服务

<cite>
**本文引用的文件**
- [SM2Algorithm.swift](file://WordApp/Services/SM2Algorithm.swift)
- [ReviewScheduler.swift](file://WordApp/Services/ReviewScheduler.swift)
- [LearningQueueService.swift](file://WordApp/Services/LearningQueueService.swift)
- [WordLearningRecordService.swift](file://WordApp/Services/WordLearningRecordService.swift)
- [WordLearningRecord.swift](file://WordApp/Models/WordLearningRecord.swift)
- [Word.swift](file://WordApp/Models/Word.swift)
- [UserFeedback.swift](file://WordApp/Models/UserFeedback.swift)
- [SM2AlgorithmTests.swift](file://WordApp/Tests/SM2AlgorithmTests.swift)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift)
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
本文件面向“SM-2算法服务”的实现与集成，聚焦于单词记忆调度中的SM-2遗忘曲线算法。文档系统性阐述算法核心逻辑（熟悉度等级、难度因子、间隔时间、下次复习时间）、参数配置（初始难度因子、增减幅度、上下限）、接口定义与调用流程，并结合代码示例说明如何依据用户反馈更新复习间隔。同时，阐明该服务与ReviewScheduler、LearningQueueService、WordLearningRecordService的协作关系，提供常见问题排查与性能优化建议，确保在大规模词汇库下的高效调度。

## 项目结构
SM-2算法服务位于应用的服务层，围绕“单词”模型与“学习记录”模型展开，配合调度与队列服务完成复习计划的生成与执行。

```mermaid
graph TB
subgraph "服务层"
SM2["SM2Algorithm<br/>SM-2算法实现"]
RS["ReviewScheduler<br/>复习调度"]
LQS["LearningQueueService<br/>学习队列管理"]
WLR["WordLearningRecordService<br/>单词学习记录服务"]
DB["DatabaseService<br/>数据库服务"]
end
subgraph "模型层"
Word["Word<br/>单词模型"]
WLRModel["WordLearningRecord<br/>学习记录模型"]
FB["UserFeedback<br/>用户反馈模型"]
end
SM2 --> Word
SM2 --> DB
RS --> SM2
RS --> Word
RS --> WLR
LQS --> RS
LQS --> Word
WLR --> Word
WLR --> DB
Word --> DB
FB --> DB
```

图表来源
- [SM2Algorithm.swift](file://WordApp/Services/SM2Algorithm.swift#L135-L323)
- [ReviewScheduler.swift](file://WordApp/Services/ReviewScheduler.swift#L40-L214)
- [LearningQueueService.swift](file://WordApp/Services/LearningQueueService.swift#L56-L237)
- [WordLearningRecordService.swift](file://WordApp/Services/WordLearningRecordService.swift#L112-L231)
- [Word.swift](file://WordApp/Models/Word.swift#L72-L155)
- [WordLearningRecord.swift](file://WordApp/Models/WordLearningRecord.swift#L12-L85)
- [UserFeedback.swift](file://WordApp/Models/UserFeedback.swift#L11-L52)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L56-L133)

章节来源
- [SM2Algorithm.swift](file://WordApp/Services/SM2Algorithm.swift#L1-L323)
- [ReviewScheduler.swift](file://WordApp/Services/ReviewScheduler.swift#L1-L404)
- [LearningQueueService.swift](file://WordApp/Services/LearningQueueService.swift#L1-L573)
- [WordLearningRecordService.swift](file://WordApp/Services/WordLearningRecordService.swift#L1-L545)
- [Word.swift](file://WordApp/Models/Word.swift#L1-L555)
- [WordLearningRecord.swift](file://WordApp/Models/WordLearningRecord.swift#L1-L158)
- [UserFeedback.swift](file://WordApp/Models/UserFeedback.swift#L1-L159)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L1-L200)

## 核心组件
- SM2Algorithm：SM-2算法实现，负责熟悉度等级计算、难度因子调整、间隔时间计算、下次复习时间计算以及单词复习信息的更新。
- ReviewScheduler：基于SM-2计算的复习时间生成复习队列，支持优先级排序、每日复习数量估算、批量完成复习、复习统计等。
- LearningQueueService：学习队列管理，生成新词队列与复习队列，维护队列进度与持久化。
- WordLearningRecordService：单词学习记录服务，维护每个单词在特定词书中的学习状态、记忆度与统计。
- Word/WordLearningRecord：数据模型，承载SM-2相关字段与学习记录字段。
- UserFeedback：用户反馈类型，驱动SM-2算法更新。
- DatabaseService：数据库连接与错误类型定义，为各服务提供数据访问能力。

章节来源
- [SM2Algorithm.swift](file://WordApp/Services/SM2Algorithm.swift#L135-L323)
- [ReviewScheduler.swift](file://WordApp/Services/ReviewScheduler.swift#L40-L214)
- [LearningQueueService.swift](file://WordApp/Services/LearningQueueService.swift#L56-L237)
- [WordLearningRecordService.swift](file://WordApp/Services/WordLearningRecordService.swift#L112-L231)
- [Word.swift](file://WordApp/Models/Word.swift#L72-L155)
- [WordLearningRecord.swift](file://WordApp/Models/WordLearningRecord.swift#L12-L85)
- [UserFeedback.swift](file://WordApp/Models/UserFeedback.swift#L11-L52)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L16-L52)

## 架构总览
SM-2算法服务贯穿“输入反馈—计算更新—持久化—调度—队列—展示”的闭环流程。ReviewScheduler与LearningQueueService分别承担“计划生成/统计”和“队列生成/持久化”的职责；WordLearningRecordService提供学习记录的CRUD与统计能力；DatabaseService统一提供数据库连接与错误类型。

```mermaid
sequenceDiagram
participant U as "用户"
participant V as "界面/视图"
participant LQS as "LearningQueueService"
participant RS as "ReviewScheduler"
participant SM2 as "SM2Algorithm"
participant WRepo as "WordRepository"
participant DB as "DatabaseService"
U->>V : "点击完成复习并提交反馈"
V->>RS : "completeReview(word, feedback)"
RS->>SM2 : "updateWordAfterReview(word, feedback)"
SM2->>WRepo : "updateWordReviewInfo(updatedWord)"
WRepo->>DB : "写入数据库"
DB-->>WRepo : "成功/失败"
WRepo-->>SM2 : "返回更新后的Word"
SM2-->>RS : "返回更新后的Word"
RS-->>V : "返回更新后的Word"
V-->>U : "显示更新后的复习信息"
```

图表来源
- [ReviewScheduler.swift](file://WordApp/Services/ReviewScheduler.swift#L176-L191)
- [SM2Algorithm.swift](file://WordApp/Services/SM2Algorithm.swift#L258-L322)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L16-L52)

## 详细组件分析

### SM2Algorithm：SM-2算法实现
- 参数配置
  - 初始难度因子、成功/失败增减幅度、难度因子上下限、间隔上下限。
  - 配置管理器负责加载/保存配置至UserDefaults，并提供默认配置与重置能力。
- 核心逻辑
  - 熟悉度等级计算：根据反馈类型对当前等级进行+1/-1，边界限制在0-5。
  - 难度因子调整：成功+increase，失败−decrease，边界限制在min/max。
  - 间隔时间计算：首次学习固定为最小间隔；非首次学习使用SM-2公式并向上取整，再做边界钳制。
  - 下次复习时间：在当前时间基础上加上间隔天数，返回ISO 8601字符串。
  - 单词更新：综合上述计算，更新熟悉度等级、间隔、难度因子、下次复习时间、连续失败次数、更新时间；若熟悉度等级≥5则标记为已掌握；最终持久化更新。
- 关键接口
  - calculateFamiliarityLevel
  - adjustEaseFactor
  - calculateInterval
  - calculateNextReviewTime
  - updateWordAfterReview

```mermaid
flowchart TD
Start(["开始：收到用户反馈"]) --> CheckFirst["判断是否首次学习"]
CheckFirst --> |是| SetMin["设置间隔为最小值"]
CheckFirst --> |否| CalcNew["使用SM-2公式计算新间隔"]
CalcNew --> Round["向上取整"]
Round --> ClampI["钳制到[最小间隔,最大间隔]"]
SetMin --> ClampI
ClampI --> UpdateEF["根据反馈调整难度因子"]
UpdateEF --> ClampEF["钳制到[最小难度因子,最大难度因子]"]
ClampEF --> UpdateFL["根据反馈更新熟悉度等级"]
UpdateFL --> ClampFL["钳制到[0,5]"]
ClampFL --> NextRT["计算下次复习时间"]
NextRT --> Save["持久化更新后的单词信息"]
Save --> Done(["结束"])
```

图表来源
- [SM2Algorithm.swift](file://WordApp/Services/SM2Algorithm.swift#L161-L322)

章节来源
- [SM2Algorithm.swift](file://WordApp/Services/SM2Algorithm.swift#L12-L55)
- [SM2Algorithm.swift](file://WordApp/Services/SM2Algorithm.swift#L135-L323)
- [SM2AlgorithmTests.swift](file://WordApp/Tests/SM2AlgorithmTests.swift#L1-L276)

### ReviewScheduler：复习调度与统计
- 复习队列生成：查询“next_review_time ≤ 截止日期”的单词，按优先级排序（next_review_time早优先，其次familiarityLevel低优先，最后按单词名称稳定排序）。
- 复习数量估算：基于用户目标与可用时间估算每日可复习数量（每单词约半分钟）。
- 完成复习：调用SM2Algorithm更新单词，随后持久化更新。
- 批量完成：校验数组长度一致后逐条更新。
- 统计与预测：支持预测某日需复习数量（可限定学习任务词书），并提供复习统计（完成率、平均熟悉度、待复习数、已掌握数）。
- 任务分配：支持按每日上限分配复习任务，超限部分推迟到次日。

```mermaid
sequenceDiagram
participant RS as "ReviewScheduler"
participant Repo as "WordRepository"
participant SM2 as "SM2Algorithm"
participant DB as "DatabaseService"
RS->>Repo : "getWordsForReview(beforeDate)"
Repo-->>RS : "[Word]"
RS->>RS : "sortByPriority([...])"
RS-->>RS : "返回排序后的队列"
RS->>SM2 : "updateWordAfterReview(word, feedback)"
SM2->>Repo : "updateWordReviewInfo(updatedWord)"
Repo->>DB : "写入数据库"
DB-->>Repo : "成功/失败"
Repo-->>SM2 : "返回更新后的Word"
SM2-->>RS : "返回更新后的Word"
RS-->>RS : "统计/预测/分配"
```

图表来源
- [ReviewScheduler.swift](file://WordApp/Services/ReviewScheduler.swift#L89-L141)
- [ReviewScheduler.swift](file://WordApp/Services/ReviewScheduler.swift#L154-L173)
- [ReviewScheduler.swift](file://WordApp/Services/ReviewScheduler.swift#L176-L213)
- [ReviewScheduler.swift](file://WordApp/Services/ReviewScheduler.swift#L215-L358)
- [ReviewScheduler.swift](file://WordApp/Services/ReviewScheduler.swift#L360-L403)

章节来源
- [ReviewScheduler.swift](file://WordApp/Services/ReviewScheduler.swift#L1-L404)

### LearningQueueService：学习队列管理
- 新词队列：从词书或全部未掌握单词中筛选未学习过的单词（依据用户反馈表），按频率与年份排序，取前goal个。
- 复习队列：委托ReviewScheduler生成，自动排除已标记为已掌握的单词。
- 队列持久化：将当前队列（新词/复习队列ID列表、索引、目标等）序列化并写入learning_progress表，支持恢复与过期检测。
- 进度与切换：提供当前单词、下个单词、进度查询；在队列完成后自动切换到另一个队列。

```mermaid
classDiagram
class LearningQueueService {
+generateLearningQueue(newGoal, reviewGoal, deckIds) LearningQueue
+generateNewWordsQueue(goal, deckIds) [Word]
+generateReviewWordsQueue(goal, deckIds) [Word]
+updateQueueAfterFeedback(wordId, type) void
+getCurrentWord(type) Word?
+getNextWord(type) Word?
+getProgress(type) (completed,total)
+saveLearningProgress() void
+restoreLearningQueue() LearningQueue
+validateQueue(queue) Bool
}
class ReviewScheduler {
+generateReviewQueue(beforeDate) [Word]
+sortByPriority(words) [Word]
}
class WordRepository {
+getWordsForReview(beforeDate) [Word]
+updateWordReviewInfo(word) void
}
LearningQueueService --> ReviewScheduler : "生成复习队列"
LearningQueueService --> WordRepository : "查询/持久化"
```

图表来源
- [LearningQueueService.swift](file://WordApp/Services/LearningQueueService.swift#L93-L237)
- [ReviewScheduler.swift](file://WordApp/Services/ReviewScheduler.swift#L89-L141)
- [LearningQueueService.swift](file://WordApp/Services/LearningQueueService.swift#L322-L512)

章节来源
- [LearningQueueService.swift](file://WordApp/Services/LearningQueueService.swift#L1-L573)

### WordLearningRecordService：学习记录服务
- 学习记录CRUD：创建、更新、查询指定单词在指定词书的学习记录；支持删除。
- 记忆度计算：基于熟悉度等级计算记忆度（0-100）。
- 统计：提供已背单词数、已掌握单词数、总单词数与学习进度。
- 分类：按记忆度高低中低分类单词ID集合。
- 颜色映射：根据记忆度类别返回主题颜色。

```mermaid
classDiagram
class WordLearningRecordService {
+createLearningRecord(wordId, deckId) WordLearningRecord
+updateLearningRecord(record) void
+getLearningRecord(wordId, deckId) WordLearningRecord?
+getLearningRecords(deckId) [WordLearningRecord]
+getLearningRecords(wordId) [WordLearningRecord]
+deleteLearningRecord(id) void
+calculateMemoryLevel(familiarityLevel) Int
+getWordsLearnedCount(deckId) Int
+getWordsMasteredCount(deckId) Int
+getTotalWordsCount(deckId) Int
+getLearningProgress(deckId) WordLearningProgress
+categorizeByMemoryLevel(wordIds, deckId) MemoryLevelCategories
+getMemoryLevelCategory(memoryLevel) Category
+getMemoryLevelColor(memoryLevel) Color
}
class WordLearningRecord {
+familiarityLevel
+memoryLevel
+isMastered
+reviewCount
+lastReviewedAt
}
WordLearningRecordService --> WordLearningRecord : "管理"
```

图表来源
- [WordLearningRecordService.swift](file://WordApp/Services/WordLearningRecordService.swift#L112-L545)
- [WordLearningRecord.swift](file://WordApp/Models/WordLearningRecord.swift#L12-L85)

章节来源
- [WordLearningRecordService.swift](file://WordApp/Services/WordLearningRecordService.swift#L1-L545)
- [WordLearningRecord.swift](file://WordApp/Models/WordLearningRecord.swift#L1-L158)

### 数据模型与反馈
- Word模型：包含SM-2相关字段（familiarityLevel、interval、easeFactor、nextReviewTime、consecutiveFailures）。
- WordLearningRecord模型：记录单词在词书中的学习状态、记忆度、复习次数与掌握状态。
- UserFeedback模型：反馈类型枚举（known/fuzzy/unknown），用于驱动SM-2算法更新。

章节来源
- [Word.swift](file://WordApp/Models/Word.swift#L72-L155)
- [WordLearningRecord.swift](file://WordApp/Models/WordLearningRecord.swift#L12-L85)
- [UserFeedback.swift](file://WordApp/Models/UserFeedback.swift#L11-L52)

## 依赖关系分析
- SM2Algorithm依赖：
  - SM2ConfigManager（配置）
  - WordRepository（持久化）
  - DatabaseService（数据库连接）
- ReviewScheduler依赖：
  - WordRepository（查询/更新）
  - SM2Algorithm（复习更新）
  - LearningTaskService/DeckService/WordLearningRecordService（任务/词书/记录）
- LearningQueueService依赖：
  - DatabaseService（持久化）
  - WordRepository（查询）
  - UserFeedbackService/DeckService（新词队列筛选）
- WordLearningRecordService依赖：
  - DatabaseService/DeckService/SM2Algorithm/WordRepository（CRUD与统计）

```mermaid
graph LR
SM2["SM2Algorithm"] --> CFG["SM2ConfigManager"]
SM2 --> WR["WordRepository"]
SM2 --> DB["DatabaseService"]
RS["ReviewScheduler"] --> WR
RS --> SM2
RS --> LTS["LearningTaskService"]
RS --> DS["DeckService"]
RS --> WLR["WordLearningRecordService"]
LQS["LearningQueueService"] --> DB
LQS --> WR
LQS --> UFS["UserFeedbackService"]
LQS --> DS
WLR["WordLearningRecordService"] --> DB
WLR --> DS
WLR --> SM2
WLR --> WR
```

图表来源
- [SM2Algorithm.swift](file://WordApp/Services/SM2Algorithm.swift#L135-L159)
- [ReviewScheduler.swift](file://WordApp/Services/ReviewScheduler.swift#L40-L85)
- [LearningQueueService.swift](file://WordApp/Services/LearningQueueService.swift#L56-L91)
- [WordLearningRecordService.swift](file://WordApp/Services/WordLearningRecordService.swift#L112-L143)

章节来源
- [SM2Algorithm.swift](file://WordApp/Services/SM2Algorithm.swift#L135-L159)
- [ReviewScheduler.swift](file://WordApp/Services/ReviewScheduler.swift#L40-L85)
- [LearningQueueService.swift](file://WordApp/Services/LearningQueueService.swift#L56-L91)
- [WordLearningRecordService.swift](file://WordApp/Services/WordLearningRecordService.swift#L112-L143)

## 性能考量
- 复杂度与边界控制
  - SM-2算法计算均为O(1)常数时间，整体开销极低。
  - 复习队列排序采用稳定排序，时间复杂度O(n log n)，其中n为待复习单词数；可通过数据库索引优化查询阶段。
- 数据访问优化
  - 使用数据库连接池与单例DatabaseService避免频繁建立连接。
  - 复习队列生成与学习队列生成均通过Repository层查询，建议在words表上建立索引（如next_review_time、familiarity_level、is_mastered）。
- 批量更新
  - ReviewScheduler支持批量完成复习，内部逐条调用updateWordAfterReview；如需更高吞吐，可在Repository层引入事务或批量写入以减少往返。
- 队列持久化
  - LearningQueueService将队列ID列表序列化后写入learning_progress表，建议定期清理过期记录并压缩JSON大小。
- 时间计算
  - SM-2算法使用Calendar与ISO8601格式，注意跨时区与夏令时影响；建议统一使用UTC存储时间并在UI层转换显示。

[本节为通用性能建议，无需具体文件分析]

## 故障排查指南
- 复习计划偏差
  - 现象：复习队列顺序不符合预期。
  - 排查：确认sortByPriority的优先级逻辑（next_review_time早优先、familiarityLevel低优先、名称稳定排序）；检查数据库中next_review_time与familiarityLevel字段是否正确更新。
  - 参考：ReviewScheduler.sortByPriority与ReviewScheduler.generateReviewQueue。
- 间隔计算异常
  - 现象：间隔时间超出范围或为负数。
  - 排查：核对SM2ConfigManager配置（minInterval、maxInterval、minEaseFactor、maxEaseFactor）；检查adjustEaseFactor与calculateInterval的边界钳制逻辑。
  - 参考：SM2Algorithm.calculateInterval与adjustEaseFactor。
- 用户反馈未生效
  - 现象：完成复习后单词状态未更新。
  - 排查：确认completeReview调用链是否正确；检查updateWordAfterReview是否被调用；核对Repository.updateWordReviewInfo是否成功；查看DatabaseError错误描述。
  - 参考：ReviewScheduler.completeReview与SM2Algorithm.updateWordAfterReview。
- 学习记录缺失或不准确
  - 现象：记忆度/统计不正确。
  - 排查：确认WordLearningRecordService的CRUD操作；检查createLearningRecord是否在首次学习时创建；核对calculateMemoryLevel与统计方法。
  - 参考：WordLearningRecordService.calculateMemoryLevel与统计方法。
- 队列恢复失败
  - 现象：恢复学习队列为空或无效。
  - 排查：检查learning_progress表是否存在且未过期；验证队列ID对应单词仍存在；必要时触发重新生成队列。
  - 参考：LearningQueueService.restoreLearningQueue与validateQueue。

章节来源
- [ReviewScheduler.swift](file://WordApp/Services/ReviewScheduler.swift#L89-L141)
- [ReviewScheduler.swift](file://WordApp/Services/ReviewScheduler.swift#L176-L213)
- [SM2Algorithm.swift](file://WordApp/Services/SM2Algorithm.swift#L187-L211)
- [SM2Algorithm.swift](file://WordApp/Services/SM2Algorithm.swift#L213-L239)
- [SM2Algorithm.swift](file://WordApp/Services/SM2Algorithm.swift#L258-L322)
- [WordLearningRecordService.swift](file://WordApp/Services/WordLearningRecordService.swift#L146-L231)
- [LearningQueueService.swift](file://WordApp/Services/LearningQueueService.swift#L447-L512)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L16-L52)

## 结论
SM-2算法服务通过清晰的参数配置、严格的边界控制与稳定的接口设计，实现了高效的单词记忆调度。ReviewScheduler与LearningQueueService分别承担“计划与统计”和“队列与持久化”，WordLearningRecordService提供学习记录支撑，四者协同形成完整的复习闭环。结合合理的数据库索引与批量更新策略，可在大规模词汇库场景下保持良好性能与用户体验。

[本节为总结性内容，无需具体文件分析]

## 附录

### 接口定义与调用流程（摘要）
- SM2Algorithm
  - calculateFamiliarityLevel(currentLevel, feedback) -> Int
  - adjustEaseFactor(currentEaseFactor, feedback, consecutiveFailures) -> Double
  - calculateInterval(currentInterval, easeFactor, isFirstTime) -> Int
  - calculateNextReviewTime(currentTime, interval) -> String
  - updateWordAfterReview(word, feedback) async throws -> Word
- ReviewScheduler
  - generateReviewQueue(beforeDate) async throws -> [Word]
  - sortByPriority(words) -> [Word]
  - completeReview(word, feedback) async throws -> Word
  - completeReviews(words, feedbacks) async throws -> [Word]
  - getTodayReviewCount(taskId) async throws -> Int
  - predictReviewCount(taskId, date) async throws -> Int
  - getWordsForReviewByDate(taskId, date) async throws -> [Word]
  - allocateReviewTasks(taskId, limit) async throws -> [Word]
  - getReviewStatistics() async throws -> ReviewStatistics
- LearningQueueService
  - generateLearningQueue(newGoal, reviewGoal, deckIds) async throws -> LearningQueue
  - generateNewWordsQueue(goal, deckIds) async throws -> [Word]
  - generateReviewWordsQueue(goal, deckIds) async throws -> [Word]
  - updateQueueAfterFeedback(wordId, type) async throws
  - saveLearningProgress() async throws
  - restoreLearningQueue() async throws -> LearningQueue
- WordLearningRecordService
  - createLearningRecord(wordId, deckId) async throws -> WordLearningRecord
  - updateLearningRecord(record) async throws
  - getLearningRecord(wordId, deckId) async throws -> WordLearningRecord?
  - getLearningRecords(deckId) [WordLearningRecord]
  - getLearningRecords(wordId) [WordLearningRecord]
  - deleteLearningRecord(id) async throws
  - calculateMemoryLevel(familiarityLevel) -> Int
  - getLearningProgress(deckId) async throws -> WordLearningProgress

章节来源
- [SM2Algorithm.swift](file://WordApp/Services/SM2Algorithm.swift#L161-L322)
- [ReviewScheduler.swift](file://WordApp/Services/ReviewScheduler.swift#L89-L213)
- [LearningQueueService.swift](file://WordApp/Services/LearningQueueService.swift#L93-L237)
- [WordLearningRecordService.swift](file://WordApp/Services/WordLearningRecordService.swift#L112-L231)