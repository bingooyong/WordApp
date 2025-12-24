# Leitner算法服务

<cite>
**本文档引用的文件**   
- [LeitnerAlgorithm.swift](file://WordApp/Services/LeitnerAlgorithm.swift)
- [LearningTaskService.swift](file://WordApp/Services/LearningTaskService.swift)
- [ReviewPlanService.swift](file://WordApp/Services/ReviewPlanService.swift)
- [SM2Algorithm.swift](file://WordApp/Services/SM2Algorithm.swift)
- [ReviewScheduler.swift](file://WordApp/Services/ReviewScheduler.swift)
- [Word.swift](file://WordApp/Models/Word.swift)
- [LearningTask.swift](file://WordApp/Models/LearningTask.swift)
- [ReviewPlan.swift](file://WordApp/Models/ReviewPlan.swift)
- [UserFeedback.swift](file://WordApp/Models/UserFeedback.swift)
- [LearningView.swift](file://WordApp/Views/LearningView.swift)
- [ReviewPlanView.swift](file://WordApp/Views/ReviewPlanView.swift)
- [LeitnerAlgorithmTests.swift](file://WordApp/Tests/LeitnerAlgorithmTests.swift)
</cite>

## 目录
1. [简介](#简介)
2. [项目结构](#项目结构)
3. [核心组件](#核心组件)
4. [架构概述](#架构概述)
5. [详细组件分析](#详细组件分析)
6. [依赖分析](#依赖分析)
7. [性能考虑](#性能考虑)
8. [故障排除指南](#故障排除指南)
9. [结论](#结论)
10. [附录](#附录)（如有必要）

## 简介
本文档详细介绍了Leitner算法服务的实现，该服务是SM-2遗忘曲线算法的替代方案，用于管理单词学习和复习的调度。文档深入讲解了基于卡片盒分级系统的学习调度实现，包括箱体层级结构、单词升降级规则、每日学习任务生成逻辑及其可配置参数。通过实际代码逻辑展示用户交互后单词在不同箱体间的流转过程。说明该服务如何与ReviewPlanService和LearningTaskService协同工作以生成学习队列。对比SM-2算法的适用场景差异，并提供在UI中切换算法的配置方法。包含调试技巧和典型错误处理方式。

## 项目结构
本项目采用模块化设计，核心服务位于`WordApp/Services`目录下。Leitner算法服务作为学习调度系统的一部分，与学习任务服务、复习计划服务等紧密协作。数据模型定义在`WordApp/Models`目录中，视图和用户交互逻辑在`WordApp/Views`目录中实现。测试文件位于`WordApp/Tests`目录，确保算法逻辑的正确性。

```mermaid
graph TB
subgraph "服务层"
Leitner[LeitnerAlgorithm.swift]
SM2[SM2Algorithm.swift]
LearningTaskService[LearningTaskService.swift]
ReviewPlanService[ReviewPlanService.swift]
ReviewScheduler[ReviewScheduler.swift]
end
subgraph "模型层"
Word[Word.swift]
LearningTask[LearningTask.swift]
ReviewPlan[ReviewPlan.swift]
UserFeedback[UserFeedback.swift]
end
subgraph "视图层"
LearningView[LearningView.swift]
ReviewPlanView[ReviewPlanView.swift]
end
subgraph "测试层"
LeitnerTest[LeitnerAlgorithmTests.swift]
SM2Test[SM2AlgorithmTests.swift]
end
Leitner --> LearningTaskService
Leitner --> ReviewPlanService
Leitner --> ReviewScheduler
LearningTaskService --> Word
ReviewPlanService --> LearningTask
ReviewPlanService --> ReviewScheduler
ReviewScheduler --> Word
LearningView --> Leitner
LearningView --> LearningTaskService
LearningView --> ReviewPlanService
ReviewPlanView --> ReviewPlanService
LeitnerTest --> Leitner
SM2Test --> SM2
```

**图源**
- [LeitnerAlgorithm.swift](file://WordApp/Services/LeitnerAlgorithm.swift)
- [LearningTaskService.swift](file://WordApp/Services/LearningTaskService.swift)
- [ReviewPlanService.swift](file://WordApp/Services/ReviewPlanService.swift)
- [ReviewScheduler.swift](file://WordApp/Services/ReviewScheduler.swift)
- [Word.swift](file://WordApp/Models/Word.swift)
- [LearningTask.swift](file://WordApp/Models/LearningTask.swift)
- [ReviewPlan.swift](file://WordApp/Models/ReviewPlan.swift)
- [UserFeedback.swift](file://WordApp/Models/UserFeedback.swift)
- [LearningView.swift](file://WordApp/Views/LearningView.swift)
- [ReviewPlanView.swift](file://WordApp/Views/ReviewPlanView.swift)
- [LeitnerAlgorithmTests.swift](file://WordApp/Tests/LeitnerAlgorithmTests.swift)

**本节源码**
- [LeitnerAlgorithm.swift](file://WordApp/Services/LeitnerAlgorithm.swift)
- [project_structure](file://project_structure)

## 核心组件
Leitner算法服务的核心是`LeitnerAlgorithm`类，它实现了经典的Leitner盒子系统。该系统将单词分为5个盒子，每个盒子对应不同的复习间隔。单词根据用户的反馈在盒子间升降级。`AlgorithmConfigManager`类负责管理当前选择的算法（Leitner或SM-2），并将其持久化到UserDefaults中。`ReviewScheduler`类则负责根据算法计算出的下次复习时间生成复习队列。

**本节源码**
- [LeitnerAlgorithm.swift](file://WordApp/Services/LeitnerAlgorithm.swift#L65-L235)
- [SM2Algorithm.swift](file://WordApp/Services/SM2Algorithm.swift#L135-L325)
- [ReviewScheduler.swift](file://WordApp/Services/ReviewScheduler.swift#L39-L404)

## 架构概述
Leitner算法服务是整个学习系统的核心调度引擎。它与`LearningTaskService`协作，根据用户的学习任务生成每日学习计划。`ReviewPlanService`利用Leitner算法的调度逻辑，为用户提供未来几天的复习计划。当用户在`LearningView`中与单词卡片交互时，用户的反馈（认识、模糊、不认识）被传递给Leitner算法，算法据此更新单词的盒子索引和下次复习时间。

```mermaid
sequenceDiagram
participant LearningView as 学习视图
participant LeitnerAlgorithm as Leitner算法
participant WordRepository as 单词仓库
participant Database as 数据库
LearningView->>LeitnerAlgorithm : updateWordAfterReview(word, feedback)
LeitnerAlgorithm->>LeitnerAlgorithm : 根据feedback判断升级/降级/保持
alt feedback == known
LeitnerAlgorithm->>LeitnerAlgorithm : upgradeBox(word)
LeitnerAlgorithm->>LeitnerAlgorithm : boxIndex += 1 (上限4)
else feedback == unknown
LeitnerAlgorithm->>LeitnerAlgorithm : downgradeBox(word)
LeitnerAlgorithm->>LeitnerAlgorithm : boxIndex -= 1 (下限0)
else feedback == fuzzy
LeitnerAlgorithm->>LeitnerAlgorithm : 保持boxIndex不变
end
LeitnerAlgorithm->>LeitnerAlgorithm : 计算新的nextReviewTime
LeitnerAlgorithm->>WordRepository : updateWordReviewInfo(updatedWord)
WordRepository->>Database : 保存更新后的单词信息
Database-->>WordRepository : 成功
WordRepository-->>LeitnerAlgorithm : 成功
LeitnerAlgorithm-->>LearningView : 返回更新后的单词
```

**图源**
- [LeitnerAlgorithm.swift](file://WordApp/Services/LeitnerAlgorithm.swift#L114-L232)
- [LearningView.swift](file://WordApp/Views/LearningView.swift#L704-L790)

## 详细组件分析

### Leitner算法分析
Leitner算法服务实现了经典的5个盒子系统，每个盒子对应不同的复习间隔，以优化记忆效果。

#### 箱体层级结构
Leitner系统将单词分为5个盒子（索引0-4），每个盒子代表不同的记忆强度和复习频率。盒子索引越小，复习越频繁，表示单词记忆越不牢固。

| 盒子索引 | 复习间隔（天） | 记忆强度 | 说明 |
| :--- | :--- | :--- | :--- |
| 0 | 1 | 最弱 | 新学习的单词或经常忘记的单词 |
| 1 | 3 | 较弱 | 已经见过几次，但还不够熟悉 |
| 2 | 7 | 中等 | 有一定印象，但需要巩固 |
| 3 | 14 | 较强 | 记忆比较牢固，可以较长时间复习 |
| 4 | 30 | 最强 | 记忆非常牢固，可以一个月复习一次 |

```mermaid
classDiagram
class LeitnerAlgorithm {
+static shared : LeitnerAlgorithm
-databaseService : DatabaseService
-wordRepository : WordRepository
-boxIntervals : [Int]
+getBoxInterval(boxIndex : Int) : Int
+upgradeBox(word : Word) async throws -> Word
+downgradeBox(word : Word) async throws -> Word
+generateReviewQueue(beforeDate : Date) : [Word]
+updateWordAfterReview(word : Word, feedback : FeedbackType) async throws -> Word
}
class Word {
+id : Int?
+word : String
+frequency : Int
+tags : [String : [AnyCodable]]
+isMastered : Bool
+boxIndex : Int
+nextReviewTime : String?
+updatedAt : String?
}
LeitnerAlgorithm --> Word : "操作"
LeitnerAlgorithm --> WordRepository : "依赖"
WordRepository --> Database : "持久化"
```

**图源**
- [LeitnerAlgorithm.swift](file://WordApp/Services/LeitnerAlgorithm.swift#L65-L235)
- [Word.swift](file://WordApp/Models/Word.swift#L17-L97)

#### 单词升降级规则
单词的升降级完全由用户的反馈决定。系统通过`updateWordAfterReview`方法处理用户反馈，并相应地调整单词的盒子索引。

- **升级规则**：当用户反馈为“认识”时，单词的盒子索引增加1。如果单词已经在最高盒子（索引4），则索引保持不变。
- **降级规则**：当用户反馈为“不认识”时，单词的盒子索引减少1。如果单词已经在最低盒子（索引0），则索引保持不变。
- **保持规则**：当用户反馈为“模糊”时，单词的盒子索引保持不变。

```mermaid
flowchart TD
Start([开始]) --> Feedback{"用户反馈"}
Feedback --> |认识| Upgrade["升级盒子: boxIndex += 1"]
Feedback --> |模糊| Keep["保持盒子: boxIndex 不变"]
Feedback --> |不认识| Downgrade["降级盒子: boxIndex -= 1"]
Upgrade --> UpdateTime["计算新的 nextReviewTime"]
Keep --> UpdateTime
Downgrade --> UpdateTime
UpdateTime --> Save["保存到数据库"]
Save --> End([结束])
```

**图源**
- [LeitnerAlgorithm.swift](file://WordApp/Services/LeitnerAlgorithm.swift#L204-L229)

#### 每日学习任务生成逻辑
每日学习任务由`LearningTaskService`创建和管理。`LeitnerAlgorithm`本身不直接生成任务，但它为`ReviewScheduler`提供调度逻辑，`ReviewScheduler`再与`LearningTaskService`协作，生成每日的复习队列。

```mermaid
sequenceDiagram
participant LearningTaskService as 学习任务服务
participant ReviewScheduler as 复习调度器
participant LeitnerAlgorithm as Leitner算法
participant WordRepository as 单词仓库
LearningTaskService->>ReviewScheduler : getTodayReviewCount(taskId)
ReviewScheduler->>LeitnerAlgorithm : generateReviewQueue()
LeitnerAlgorithm->>WordRepository : getWordsForReview(beforeDate : today)
WordRepository-->>LeitnerAlgorithm : 返回需要复习的单词
LeitnerAlgorithm->>LeitnerAlgorithm : 按boxIndex排序
LeitnerAlgorithm-->>ReviewScheduler : 返回排序后的复习队列
ReviewScheduler-->>LearningTaskService : 返回今日待复习数量
```

**图源**
- [LearningTaskService.swift](file://WordApp/Services/LearningTaskService.swift#L109-L161)
- [ReviewScheduler.swift](file://WordApp/Services/ReviewScheduler.swift#L217-L271)
- [LeitnerAlgorithm.swift](file://WordApp/Services/LeitnerAlgorithm.swift#L176-L194)

### 算法配置与切换
系统支持在Leitner算法和SM-2算法之间切换，用户可以在UI中选择偏好。

#### 算法类型与配置
`AlgorithmType`枚举定义了两种可用的算法：`sm2`和`leitner`。`AlgorithmConfigManager`是一个单例，负责管理当前选择的算法，并将其存储在`UserDefaults`中。

```mermaid
classDiagram
class AlgorithmType {
+sm2 : AlgorithmType
+leitner : AlgorithmType
+displayName : String
}
class AlgorithmConfigManager {
+static shared : AlgorithmConfigManager
@Published +selectedAlgorithm : AlgorithmType
+getSelectedAlgorithm() : AlgorithmType
+setSelectedAlgorithm(algorithm : AlgorithmType)
}
AlgorithmConfigManager --> AlgorithmType : "使用"
```

**图源**
- [LeitnerAlgorithm.swift](file://WordApp/Services/LeitnerAlgorithm.swift#L12-L63)

#### UI中切换算法
虽然具体的UI代码未提供，但`AlgorithmConfigManager`的设计使得在UI中切换算法变得简单。UI组件可以绑定到`AlgorithmConfigManager.shared.selectedAlgorithm`，当用户选择不同的算法时，调用`setSelectedAlgorithm`方法即可。

**本节源码**
- [LeitnerAlgorithm.swift](file://WordApp/Services/LeitnerAlgorithm.swift#L12-L63)
- [LeitnerAlgorithm.swift](file://WordApp/Services/LeitnerAlgorithm.swift#L65-L235)

## 依赖分析
Leitner算法服务依赖于多个核心组件，形成了一个紧密协作的生态系统。

```mermaid
graph TD
LeitnerAlgorithm --> DatabaseService : "数据库操作"
LeitnerAlgorithm --> WordRepository : "单词数据访问"
LeitnerAlgorithm --> Word : "操作数据模型"
ReviewPlanService --> LeitnerAlgorithm : "获取复习队列"
ReviewPlanService --> LearningTaskService : "获取学习任务"
ReviewPlanService --> ReviewScheduler : "预测复习数量"
LearningView --> LeitnerAlgorithm : "提交用户反馈"
LearningView --> LearningTaskService : "获取学习任务"
LearningView --> ReviewPlanService : "显示复习计划"
```

**图源**
- [LeitnerAlgorithm.swift](file://WordApp/Services/LeitnerAlgorithm.swift#L73-L76)
- [ReviewPlanService.swift](file://WordApp/Services/ReviewPlanService.swift#L40-L44)
- [LearningView.swift](file://WordApp/Views/LearningView.swift#L70-L77)

**本节源码**
- [LeitnerAlgorithm.swift](file://WordApp/Services/LeitnerAlgorithm.swift#L73-L76)
- [ReviewPlanService.swift](file://WordApp/Services/ReviewPlanService.swift#L40-L44)
- [LearningView.swift](file://WordApp/Views/LearningView.swift#L70-L77)

## 性能考虑
Leitner算法的性能主要体现在复习队列的生成和排序上。`generateReviewQueue`方法从数据库查询所有需要复习的单词，然后按`boxIndex`进行排序。由于`boxIndex`的范围很小（0-4），排序操作的时间复杂度较低。数据库查询的性能取决于索引的使用情况，建议在`next_review_time`和`box_index`字段上建立索引以提高查询效率。

## 故障排除指南
在使用Leitner算法服务时，可能会遇到一些常见问题。

**本节源码**
- [LeitnerAlgorithm.swift](file://WordApp/Services/LeitnerAlgorithm.swift#L114-L232)
- [LeitnerAlgorithmTests.swift](file://WordApp/Tests/LeitnerAlgorithmTests.swift#L1-L118)

### 典型错误处理
- **计算下次复习时间失败**：在`upgradeBox`和`downgradeBox`方法中，如果`Calendar.current.date(byAdding: .day, ...)`返回`nil`，会抛出`DatabaseError.updateFailed`错误。这通常发生在日期计算逻辑异常时。
- **数据库操作失败**：所有与数据库交互的方法都使用`try`关键字，可能会抛出`DatabaseError`。应确保数据库连接正常，并处理相应的错误。
- **无效的盒子索引**：`getBoxInterval`方法对超出范围的`boxIndex`有边界检查，会返回默认值1，防止程序崩溃。

### 调试技巧
- **查看测试文件**：`LeitnerAlgorithmTests.swift`文件包含了对核心功能的单元测试，是理解算法预期行为的最佳途径。
- **检查UserDefaults**：使用`AlgorithmConfigManager`可以检查当前选择的算法是否正确保存。
- **日志输出**：在关键方法（如`updateWordAfterReview`）中添加日志，可以跟踪单词的`boxIndex`和`nextReviewTime`的变化。

## 结论
Leitner算法服务为单词学习提供了一个简单而有效的调度系统。通过5个盒子的分级机制，它能够根据用户的记忆情况动态调整复习频率。该服务与`LearningTaskService`和`ReviewPlanService`紧密集成，为用户提供了一个完整的学习体验。与SM-2算法相比，Leitner系统更简单直观，适合偏好明确复习计划的用户。开发者可以通过分析提供的代码和测试文件，深入了解其工作原理并进行定制。