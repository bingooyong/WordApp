# LearningQueueService API

<cite>
**本文档引用的文件**   
- [LearningQueueService.swift](file://WordApp/Services/LearningQueueService.swift)
- [LearningQueue.swift](file://WordApp/Models/LearningQueue.swift)
- [ReviewScheduler.swift](file://WordApp/Services/ReviewScheduler.swift)
- [DeckService.swift](file://WordApp/Services/DeckService.swift)
- [UserFeedbackService.swift](file://WordApp/Services/UserFeedbackService.swift)
- [SM2Algorithm.swift](file://WordApp/Services/SM2Algorithm.swift)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift)
</cite>

## 目录
1. [简介](#简介)
2. [队列生成机制](#队列生成机制)
3. [队列更新与持久化](#队列更新与持久化)
4. [队列恢复逻辑](#队列恢复逻辑)
5. [状态查询方法](#状态查询方法)
6. [集成关系](#集成关系)

## 简介
LearningQueueService 是学习队列管理服务，负责新词队列和复习队列的生成、更新和持久化。该服务实现了 `LearningQueueServiceProtocol` 协议，提供了一系列方法来管理学习流程，包括生成学习队列、处理用户反馈、保存和恢复学习进度等。服务通过依赖注入方式与 `DatabaseService`、`WordRepository`、`UserFeedbackService` 和 `DeckService` 等组件协作，确保数据的一致性和完整性。

**Section sources**
- [LearningQueueService.swift](file://WordApp/Services/LearningQueueService.swift#L1-L577)

## 队列生成机制

### generateLearningQueue 方法
`generateLearningQueue` 方法用于生成完整的学习队列，包含新词队列和复习队列。该方法接受每日新词目标、每日复习目标和可选的词书 ID 列表作为参数。

**参数说明**：
- `newGoal`: 每日新词目标数量
- `reviewGoal`: 每日复习目标数量
- `deckIds`: 选中的词书 ID 列表（可选）

该方法首先调用 `generateNewWordsQueue` 生成新词队列，然后调用 `generateReviewWordsQueue` 生成复习队列，最后创建并返回 `LearningQueue` 对象。在生成队列后，会自动调用 `saveLearningProgress` 方法保存当前队列状态。

```mermaid
flowchart TD
A["generateLearningQueue"] --> B["generateNewWordsQueue"]
A --> C["generateReviewWordsQueue"]
B --> D["创建 LearningQueue 对象"]
C --> D
D --> E["保存学习进度"]
E --> F["返回 LearningQueue"]
```

**Diagram sources**
- [LearningQueueService.swift](file://WordApp/Services/LearningQueueService.swift#L213-L239)

### generateNewWordsQueue 方法
`generateNewWordsQueue` 方法用于生成新词队列。该方法根据是否提供了词书 ID 列表来决定获取单词的范围。

**参数说明**：
- `goal`: 每日新词目标数量
- `deckIds`: 选中的词书 ID 列表（可选）

当提供了词书 ID 时，从指定的词书中获取单词；否则获取所有未掌握的单词。然后筛选出未学习过的单词（即不在 `user_feedback` 表中的单词），并按优先级排序。

**优先级排序规则**：
1. 首先按频率降序排列
2. 如果频率相同，则按年份降序排列（从标签中提取年份）
3. 如果年份不存在，则按频率高的优先

排序完成后，取前 `goal` 个单词作为新词队列。

```mermaid
flowchart TD
A["generateNewWordsQueue"] --> B{"是否提供词书ID?"}
B --> |是| C["从指定词书中获取单词"]
B --> |否| D["获取所有未掌握的单词"]
C --> E["筛选未学习过的单词"]
D --> E
E --> F["按优先级排序"]
F --> G["取前goal个单词"]
G --> H["返回新词队列"]
```

**Diagram sources**
- [LearningQueueService.swift](file://WordApp/Services/LearningQueueService.swift#L101-L167)

### generateReviewWordsQueue 方法
`generateReviewWordsQueue` 方法用于生成复习队列。该方法使用 `ReviewScheduler` 服务来生成复习队列，并自动排除已标记为已掌握的单词。

**参数说明**：
- `goal`: 每日复习目标数量
- `deckIds`: 选中的词书 ID 列表（可选）

该方法首先调用 `ReviewScheduler.shared.generateReviewQueue()` 获取所有需要复习的单词，然后根据提供的词书 ID 筛选出属于这些词书的单词。最后取前 `goal` 个单词作为复习队列。

```mermaid
flowchart TD
A["generateReviewWordsQueue"] --> B["调用ReviewScheduler生成复习队列"]
B --> C{"是否提供词书ID?"}
C --> |是| D["筛选属于指定词书的单词"]
C --> |否| E["使用所有复习单词"]
D --> F["取前goal个单词"]
E --> F
F --> G["返回复习队列"]
```

**Diagram sources**
- [LearningQueueService.swift](file://WordApp/Services/LearningQueueService.swift#L175-L204)
- [ReviewScheduler.swift](file://WordApp/Services/ReviewScheduler.swift#L93-L101)

## 队列更新与持久化

### updateQueueAfterFeedback 方法
`updateQueueAfterFeedback` 方法用于在用户自评后更新队列。该方法接受单词 ID 和队列类型作为参数。

**参数说明**：
- `wordId`: 单词 ID
- `type`: 队列类型（新词或复习）

该方法首先调用 `currentQueue.removeCurrentWord(type: type)` 移除已学习的单词，然后自动调用 `saveLearningProgress()` 保存更新后的学习进度。

```mermaid
flowchart TD
A["updateQueueAfterFeedback"] --> B["移除当前单词"]
B --> C["自动保存学习进度"]
C --> D["完成"]
```

**Section sources**
- [LearningQueueService.swift](file://WordApp/Services/LearningQueueService.swift#L248-L267)

### saveLearningProgress 方法
`saveLearningProgress` 方法用于将学习进度持久化到 `learning_progress` 表中。该方法将当前队列状态转换为 `LearningProgress` 对象，并将其序列化为 JSON 存储。

**持久化过程**：
1. 创建 `LearningProgress` 对象，从当前队列获取状态
2. 将新词队列和复习队列的 ID 列表序列化为 JSON 字符串
3. 检查 `learning_progress` 表中是否已存在记录
4. 如果不存在，则插入新记录；如果存在，则更新现有记录

```mermaid
flowchart TD
A["saveLearningProgress"] --> B["创建LearningProgress对象"]
B --> C["序列化队列ID列表为JSON"]
C --> D{"是否存在记录?"}
D --> |否| E["插入新记录"]
D --> |是| F["更新现有记录"]
E --> G["完成"]
F --> G
```

**Diagram sources**
- [LearningQueueService.swift](file://WordApp/Services/LearningQueueService.swift#L327-L393)

## 队列恢复逻辑

### restoreLearningQueue 方法
`restoreLearningQueue` 方法用于恢复学习队列。该方法首先尝试从数据库加载持久化的学习进度，然后根据加载的结果进行相应处理。

**恢复逻辑**：
1. 调用 `loadLearningProgress()` 加载学习进度
2. 如果数据不存在，则生成新的队列
3. 如果队列已过期（超过一天），则重新生成队列
4. 根据保存的 word_id 列表，从 `WordRepository` 查询对应的 `Word` 对象
5. 验证队列有效性，如果无效则重新生成队列

```mermaid
flowchart TD
A["restoreLearningQueue"] --> B["加载学习进度"]
B --> C{"数据是否存在?"}
C --> |否| D["生成新队列"]
C --> |是| E{"队列是否过期?"}
E --> |是| F["重新生成队列"]
E --> |否| G["恢复队列"]
G --> H{"队列是否有效?"}
H --> |否| F
H --> |是| I["保存当前队列"]
I --> J["返回队列"]
```

**Diagram sources**
- [LearningQueueService.swift](file://WordApp/Services/LearningQueueService.swift#L452-L516)

### 过期验证机制
`LearningProgress` 结构体中的 `isExpired()` 方法用于检查队列是否过期。该方法通过比较当前时间和最后更新时间来判断队列是否超过一天。

```mermaid
flowchart TD
A["isExpired()"] --> B["解析最后更新时间"]
B --> C{"解析成功?"}
C --> |否| D["返回true"]
C --> |是| E["计算时间差"]
E --> F{"时间差>=1天?"}
F --> |是| G["返回true"]
F --> |否| H["返回false"]
```

**Section sources**
- [LearningQueueService.swift](file://WordApp/Services/LearningQueueService.swift#L464-L471)
- [LearningQueue.swift](file://WordApp/Models/LearningQueue.swift#L267-L283)

## 状态查询方法

### getCurrentWord 方法
`getCurrentWord` 方法用于获取当前单词。该方法接受队列类型作为参数，返回当前队列中的当前单词。

**参数说明**：
- `type`: 队列类型（新词或复习）

```mermaid
flowchart TD
A["getCurrentWord"] --> B{"队列类型?"}
B --> |新词| C["返回newWords[currentNewWordIndex]"]
B --> |复习| D["返回reviewWords[currentReviewWordIndex]"]
```

**Section sources**
- [LearningQueueService.swift](file://WordApp/Services/LearningQueueService.swift#L305-L307)

### getNextWord 方法
`getNextWord` 方法用于获取下一个单词。该方法接受队列类型作为参数，返回当前队列中的下一个单词。

**参数说明**：
- `type`: 队列类型（新词或复习）

```mermaid
flowchart TD
A["getNextWord"] --> B{"队列类型?"}
B --> |新词| C["返回newWords[currentNewWordIndex+1]"]
B --> |复习| D["返回reviewWords[currentReviewWordIndex+1]"]
```

**Section sources**
- [LearningQueueService.swift](file://WordApp/Services/LearningQueueService.swift#L313-L314)

### 使用示例
```swift
// 获取当前新词
if let currentWord = learningQueueService.getCurrentWord(type: .new) {
    print("当前单词: \(currentWord.word)")
}

// 获取下一个复习词
if let nextWord = learningQueueService.getNextWord(type: .review) {
    print("下一个复习词: \(nextWord.word)")
}
```

## 集成关系

### 与 ReviewScheduler 的集成
`LearningQueueService` 通过 `ReviewScheduler.shared` 实例与 `ReviewScheduler` 服务集成，用于生成复习队列。`ReviewScheduler` 使用 SM-2 算法计算复习时间，并按优先级排序单词。

```mermaid
classDiagram
class LearningQueueService {
+databaseService : DatabaseService
+wordRepository : WordRepository
+userFeedbackService : UserFeedbackServiceProtocol
+deckService : DeckService
+currentQueue : LearningQueue
}
class ReviewScheduler {
+wordRepository : WordRepository
+sm2Algorithm : SM2Algorithm
+learningTaskService : LearningTaskService
+deckService : DeckService
+wordLearningRecordService : WordLearningRecordService
}
LearningQueueService --> ReviewScheduler : "使用"
ReviewScheduler --> SM2Algorithm : "使用"
```

**Diagram sources**
- [LearningQueueService.swift](file://WordApp/Services/LearningQueueService.swift#L178-L179)
- [ReviewScheduler.swift](file://WordApp/Services/ReviewScheduler.swift#L41-L85)

### 与 DeckService 的集成
`LearningQueueService` 通过 `deckService` 属性与 `DeckService` 服务集成，用于获取词书中的单词。当生成队列时，如果提供了词书 ID 列表，则从这些词书中获取单词。

```mermaid
classDiagram
class LearningQueueService {
+deckService : DeckService
}
class DeckService {
+databaseService : DatabaseService
+wordRepository : WordRepository
}
LearningQueueService --> DeckService : "依赖"
DeckService --> WordRepository : "依赖"
```

**Diagram sources**
- [LearningQueueService.swift](file://WordApp/Services/LearningQueueService.swift#L69-L89)
- [DeckService.swift](file://WordApp/Services/DeckService.swift#L76-L91)

### 与 UserFeedbackService 的集成
`LearningQueueService` 通过 `userFeedbackService` 属性与 `UserFeedbackService` 服务集成，用于获取用户反馈数据。在生成新词队列时，会查询 `user_feedback` 表以筛选出未学习过的单词。

```mermaid
classDiagram
class LearningQueueService {
+userFeedbackService : UserFeedbackServiceProtocol
}
class UserFeedbackService {
+databaseService : DatabaseService
}
LearningQueueService --> UserFeedbackService : "依赖"
UserFeedbackService --> DatabaseService : "依赖"
```

**Diagram sources**
- [LearningQueueService.swift](file://WordApp/Services/LearningQueueService.swift#L66-L89)
- [UserFeedbackService.swift](file://WordApp/Services/UserFeedbackService.swift#L30-L36)