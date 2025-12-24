# 学习计划模型 (LearningPlan)

<cite>
**本文档引用的文件**  
- [LearningPlan.swift](file://WordApp/Models/LearningPlan.swift)
- [DailyLearningRecord.swift](file://WordApp/Models/DailyLearningRecord.swift)
- [LearningTask.swift](file://WordApp/Models/LearningTask.swift)
- [UserProfile.swift](file://WordApp/Models/UserProfile.swift)
- [Deck.swift](file://WordApp/Models/Deck.swift)
- [ReviewPlan.swift](file://WordApp/Models/ReviewPlan.swift)
- [DailyLearningRecordService.swift](file://WordApp/Services/DailyLearningRecordService.swift)
- [LearningTaskService.swift](file://WordApp/Services/LearningTaskService.swift)
- [ReviewPlanService.swift](file://WordApp/Services/ReviewPlanService.swift)
- [LearningPlanView.swift](file://WordApp/Views/LearningPlanView.swift)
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

## 简介
学习计划模型（LearningPlan）是单词学习应用中的核心配置模型，用于定义用户的学习路径。该模型通过设置每日学习目标、选择学习词书等参数，驱动每日学习记录（DailyLearningRecord）的生成和学习任务（LearningTask）的调度。本文档深入分析该模型的属性、业务规则、状态机以及与其他核心组件（如UserProfile、Deck、ReviewPlan）的关系，全面阐述其在应用中的作用和实现机制。

## 项目结构
学习计划模型及相关服务位于应用的Models和Services目录下，其结构清晰，职责分明。

```mermaid
graph TB
subgraph "Models"
LearningPlan[LearningPlan.swift]
DailyLearningRecord[DailyLearningRecord.swift]
LearningTask[LearningTask.swift]
UserProfile[UserProfile.swift]
Deck[Deck.swift]
ReviewPlan[ReviewPlan.swift]
end
subgraph "Services"
DailyLearningRecordService[DailyLearningRecordService.swift]
LearningTaskService[LearningTaskService.swift]
ReviewPlanService[ReviewPlanService.swift]
end
subgraph "Views"
LearningPlanView[LearningPlanView.swift]
end
LearningPlanView --> LearningPlan
LearningPlan --> DailyLearningRecord
LearningPlan --> LearningTask
LearningPlan --> Deck
DailyLearningRecordService --> DailyLearningRecord
LearningTaskService --> LearningTask
ReviewPlanService --> ReviewPlan
```

**Diagram sources**
- [LearningPlan.swift](file://WordApp/Models/LearningPlan.swift)
- [DailyLearningRecord.swift](file://WordApp/Models/DailyLearningRecord.swift)
- [LearningTask.swift](file://WordApp/Models/LearningTask.swift)
- [ReviewPlan.swift](file://WordApp/Models/ReviewPlan.swift)
- [DailyLearningRecordService.swift](file://WordApp/Services/DailyLearningRecordService.swift)
- [LearningTaskService.swift](file://WordApp/Services/LearningTaskService.swift)
- [ReviewPlanService.swift](file://WordApp/Services/ReviewPlanService.swift)
- [LearningPlanView.swift](file://WordApp/Views/LearningPlanView.swift)

**Section sources**
- [LearningPlan.swift](file://WordApp/Models/LearningPlan.swift)
- [DailyLearningRecord.swift](file://WordApp/Models/DailyLearningRecord.swift)
- [LearningTask.swift](file://WordApp/Models/LearningTask.swift)
- [ReviewPlan.swift](file://WordApp/Models/ReviewPlan.swift)

## 核心组件
学习计划模型（LearningPlan）是用户学习路径的顶层设计，它不直接参与学习过程，而是作为配置中心，为后续生成具体的学习任务（LearningTask）提供基础参数。其核心属性包括每日新词目标、每日复习目标和选中的词书列表。该模型通过单例模式的LearningPlanManager进行管理，确保应用内配置的一致性，并持久化存储在UserDefaults中。

**Section sources**
- [LearningPlan.swift](file://WordApp/Models/LearningPlan.swift)
- [LearningPlanView.swift](file://WordApp/Views/LearningPlanView.swift)

## 架构概述
学习计划模型是整个学习流程的起点。用户在LearningPlanView中配置学习计划后，该配置被保存。当用户开始学习时，系统会根据当前的LearningPlan创建一个具体的LearningTask。这个LearningTask继承了LearningPlan中的目标，并关联到具体的词书和起始日期。DailyLearningRecordService则根据激活的LearningTask来创建和更新每日的学习记录，而ReviewPlanService利用LearningTask的信息来生成复习计划。

```mermaid
sequenceDiagram
participant User as "用户"
participant LPView as "LearningPlanView"
participant LPMgr as "LearningPlanManager"
participant LTService as "LearningTaskService"
participant DLRService as "DailyLearningRecordService"
participant RPService as "ReviewPlanService"
User->>LPView : 配置学习计划
LPView->>LPMgr : 保存计划
LPMgr-->>LPView : 保存成功
User->>LTService : 开始学习任务
LTService->>LPMgr : 获取当前计划
LPMgr-->>LTService : 返回LearningPlan
LTService->>LTService : 创建LearningTask
LTService-->>User : 任务创建成功
loop 每日学习
User->>DLRService : 学习单词
DLRService->>LTService : 获取激活任务
LTService-->>DLRService : 返回LearningTask
DLRService->>DLRService : 创建/更新DailyLearningRecord
end
User->>RPService : 查看复习计划
RPService->>LTService : 获取激活任务
LTService-->>RPService : 返回LearningTask
RPService->>RPService : 生成ReviewPlan
RPService-->>User : 显示复习计划
```

**Diagram sources**
- [LearningPlan.swift](file://WordApp/Models/LearningPlan.swift)
- [LearningPlanView.swift](file://WordApp/Views/LearningPlanView.swift)
- [LearningTaskService.swift](file://WordApp/Services/LearningTaskService.swift)
- [DailyLearningRecordService.swift](file://WordApp/Services/DailyLearningRecordService.swift)
- [ReviewPlanService.swift](file://WordApp/Services/ReviewPlanService.swift)

## 详细组件分析
### LearningPlan 模型分析
LearningPlan模型是一个简单的数据结构，用于存储用户的学习偏好。它不包含复杂的业务逻辑，而是作为一个配置容器。

```mermaid
classDiagram
class LearningPlan {
+dailyNewWordGoal : Int
+dailyReviewGoal : Int
+selectedDeckIds : [Int]
+lastUpdated : String
+init(dailyNewWordGoal : Int, dailyReviewGoal : Int, selectedDeckIds : [Int], lastUpdated : String?)
+static default : LearningPlan
}
class LearningPlanManager {
+shared : LearningPlanManager
+currentPlan : LearningPlan
-planKey : String
+savePlan(_ plan : LearningPlan) Bool
+loadPlan() LearningPlan
-loadPlanFromUserDefaults() LearningPlan?
+clearPlan() void
}
LearningPlanManager --> LearningPlan : "拥有"
```

**Diagram sources**
- [LearningPlan.swift](file://WordApp/Models/LearningPlan.swift#L13-L125)

**Section sources**
- [LearningPlan.swift](file://WordApp/Models/LearningPlan.swift#L1-L125)

### LearningTask 模型分析
LearningTask是学习计划的具体执行实例。它由LearningPlan配置生成，但包含了更丰富的运行时信息，如开始日期、当前进度和是否激活。

```mermaid
classDiagram
class LearningTask {
+id : Int?
+deckId : Int
+dailyNewWordGoal : Int
+dailyReviewGoal : Int
+dailyReviewLimit : Int?
+startDate : String
+currentProgress : Int
+totalWords : Int
+isActive : Bool
+createdAt : String
+updatedAt : String
+init(id : Int?, deckId : Int, dailyNewWordGoal : Int, dailyReviewGoal : Int, dailyReviewLimit : Int?, startDate : String?, currentProgress : Int, totalWords : Int, isActive : Bool, createdAt : String?, updatedAt : String?, userId : Int?)
}
class LearningTaskService {
+createLearningTask(deckId : Int, dailyNewWordGoal : Int, dailyReviewGoal : Int) async throws -> LearningTask
+getAllLearningTasks() async throws -> [LearningTask]
+getLearningTask(id : Int) async throws -> LearningTask?
+getActiveLearningTask() async throws -> LearningTask?
+updateLearningTask(_ task : LearningTask) async throws
+deleteLearningTask(id : Int) async throws
+activateLearningTask(id : Int) async throws
+deactivateLearningTask(id : Int) async throws
+updateProgress(taskId : Int, progress : Int) async throws
+calculateProgress(taskId : Int) async throws -> Int
}
LearningTaskService --> LearningTask : "创建/管理"
LearningTask --> Deck : "关联"
```

**Diagram sources**
- [LearningTask.swift](file://WordApp/Models/LearningTask.swift#L13-L98)
- [LearningTaskService.swift](file://WordApp/Services/LearningTaskService.swift#L13-L434)

**Section sources**
- [LearningTask.swift](file://WordApp/Models/LearningTask.swift#L1-L98)
- [LearningTaskService.swift](file://WordApp/Services/LearningTaskService.swift#L1-L434)

### DailyLearningRecord 模型分析
DailyLearningRecord用于追踪用户每天的学习成果，是学习数据统计的基础。

```mermaid
classDiagram
class DailyLearningRecord {
+id : Int?
+date : String
+taskId : Int
+newWordCount : Int
+reviewWordCount : Int
+studyDuration : Int
+isCheckedIn : Bool
+achievements : [String]
+createdAt : String
+updatedAt : String
+userId : Int?
+init(id : Int?, date : String?, taskId : Int, newWordCount : Int, reviewWordCount : Int, studyDuration : Int, isCheckedIn : Bool, achievements : [String], createdAt : String?, updatedAt : String?, userId : Int?)
}
class DailyLearningRecordService {
+createOrUpdateRecord(date : String, taskId : Int, newWordCount : Int?, reviewWordCount : Int?, studyDuration : Int?) async throws -> DailyLearningRecord
+getRecord(date : String, taskId : Int) async throws -> DailyLearningRecord?
+getRecords(taskId : Int?, startDate : String?, endDate : String?) async throws -> [DailyLearningRecord]
+getNewWords(date : String, taskId : Int) async throws -> [Word]
+getReviewWords(date : String, taskId : Int) async throws -> [Word]
+updateCheckInStatus(date : String, taskId : Int, isCheckedIn : Bool) async throws
}
DailyLearningRecordService --> DailyLearningRecord : "创建/管理"
DailyLearningRecord --> LearningTask : "关联"
```

**Diagram sources**
- [DailyLearningRecord.swift](file://WordApp/Models/DailyLearningRecord.swift#L13-L92)
- [DailyLearningRecordService.swift](file://WordApp/Services/DailyLearningRecordService.swift#L13-L415)

**Section sources**
- [DailyLearningRecord.swift](file://WordApp/Models/DailyLearningRecord.swift#L1-L92)
- [DailyLearningRecordService.swift](file://WordApp/Services/DailyLearningRecordService.swift#L1-L415)

## 依赖分析
学习计划模型（LearningPlan）本身依赖较少，主要通过LearningPlanManager与UserDefaults交互。但其生成的LearningTask则与多个组件紧密耦合。LearningTask依赖于Deck来获取学习内容，依赖于DailyLearningRecord来记录每日学习情况，并依赖于ReviewPlanService来生成复习安排。UserProfile作为用户信息的载体，为这些组件提供了上下文。

```mermaid
graph TD
LearningPlan --> LearningPlanManager
LearningPlanManager --> UserDefaults
LearningTask --> Deck
LearningTask --> DailyLearningRecord
LearningTask --> ReviewPlan
LearningTask --> UserProfile
DailyLearningRecord --> LearningTask
ReviewPlan --> LearningTask
UserProfile --> LearningTask
```

**Diagram sources**
- [LearningPlan.swift](file://WordApp/Models/LearningPlan.swift)
- [LearningTask.swift](file://WordApp/Models/LearningTask.swift)
- [Deck.swift](file://WordApp/Models/Deck.swift)
- [DailyLearningRecord.swift](file://WordApp/Models/DailyLearningRecord.swift)
- [ReviewPlan.swift](file://WordApp/Models/ReviewPlan.swift)
- [UserProfile.swift](file://WordApp/Models/UserProfile.swift)

**Section sources**
- [LearningPlan.swift](file://WordApp/Models/LearningPlan.swift)
- [LearningTask.swift](file://WordApp/Models/LearningTask.swift)
- [Deck.swift](file://WordApp/Models/Deck.swift)
- [DailyLearningRecord.swift](file://WordApp/Models/DailyLearningRecord.swift)
- [ReviewPlan.swift](file://WordApp/Models/ReviewPlan.swift)
- [UserProfile.swift](file://WordApp/Models/UserProfile.swift)

## 性能考虑
学习计划模型的性能开销极低，因为其数据量小且存储在本地UserDefaults中，读写速度快。LearningTask和DailyLearningRecord存储在SQLite数据库中，通过索引优化查询性能。例如，DailyLearningRecordService在查询记录时使用了日期和任务ID的组合索引，确保了高效的数据检索。ReviewPlanService在生成计划时，会批量获取数据，减少数据库交互次数。

## 故障排除指南
如果学习计划无法保存，首先检查LearningPlanManager的savePlan方法是否成功。如果学习任务无法激活，检查LearningTaskService的activateLearningTask方法是否正确地停用了其他任务。如果每日学习记录未生成，检查DailyLearningRecordService的createOrUpdateRecord方法是否被正确调用，并确认LearningTask处于激活状态。

**Section sources**
- [LearningPlan.swift](file://WordApp/Models/LearningPlan.swift#L75-L88)
- [LearningTaskService.swift](file://WordApp/Services/LearningTaskService.swift#L344-L365)
- [DailyLearningRecordService.swift](file://WordApp/Services/DailyLearningRecordService.swift#L110-L169)

## 结论
学习计划模型（LearningPlan）是单词学习应用的核心配置组件，它通过简洁的属性定义了用户的学习路径。该模型通过与LearningTask、DailyLearningRecord和ReviewPlan等组件的协同工作，实现了从计划到执行再到反馈的完整学习闭环。其设计遵循了单一职责原则，将配置与执行分离，使得系统结构清晰，易于维护和扩展。