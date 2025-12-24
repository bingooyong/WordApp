# UI组件

<cite>
**本文档引用的文件**   
- [LearningView.swift](file://WordApp/Views/LearningView.swift)
- [ImportView.swift](file://WordApp/Views/ImportView.swift)
- [WordCardView.swift](file://WordApp/Views/WordCardView.swift)
- [DeckManagementView.swift](file://WordApp/Views/DeckManagementView.swift)
- [CardView.swift](file://WordApp/Views/Components/CardView.swift)
- [Theme.swift](file://WordApp/Services/Theme.swift)
- [Word.swift](file://WordApp/Models/Word.swift)
- [Deck.swift](file://WordApp/Models/Deck.swift)
- [UserFeedback.swift](file://WordApp/Models/UserFeedback.swift)
</cite>

## 目录
1. [简介](#简介)
2. [核心组件](#核心组件)
3. [学习视图 (LearningView)](#学习视图-learningview)
4. [导入视图 (ImportView)](#导入视图-importview)
5. [单词卡片视图 (WordCardView)](#单词卡片视图-wordcardview)
6. [词书管理视图 (DeckManagementView)](#词书管理视图-deckmanagementview)
7. [基础组件与服务](#基础组件与服务)
8. [结论](#结论)

## 简介
本UI组件文档详细介绍了单词学习应用中的四个核心界面：学习视图（LearningView）、导入视图（ImportView）、单词卡片视图（WordCardView）和词书管理视图（DeckManagementView）。文档将深入分析每个组件的视觉外观、用户交互模式、属性参数、事件处理和自定义选项。同时，文档也会涵盖应用的主题系统、通用卡片组件以及核心数据模型，为开发者提供全面的参考。

**Section sources**
- [LearningView.swift](file://WordApp/Views/LearningView.swift#L1-L1656)
- [ImportView.swift](file://WordApp/Views/ImportView.swift#L1-L657)
- [WordCardView.swift](file://WordApp/Views/WordCardView.swift#L1-L1020)
- [DeckManagementView.swift](file://WordApp/Views/DeckManagementView.swift#L1-L389)

## 核心组件
本节将对四个核心UI组件进行深度分析，包括它们的视觉设计、行为逻辑、状态管理和用户交互流程。

**Section sources**
- [LearningView.swift](file://WordApp/Views/LearningView.swift#L1-L1656)
- [ImportView.swift](file://WordApp/Views/ImportView.swift#L1-L657)
- [WordCardView.swift](file://WordApp/Views/WordCardView.swift#L1-L1020)
- [DeckManagementView.swift](file://WordApp/Views/DeckManagementView.swift#L1-L389)

## 学习视图 (LearningView)
学习视图是应用的核心学习界面，它整合了单词卡片、自评机制和学习队列，为用户提供完整的学习流程。

### 视觉外观与行为
学习视图采用垂直布局，从上至下依次展示学习任务卡片、复习计划入口、学习统计卡片、易忘词强化入口、学习阶段指示器、学习进度、学习统计和主要的单词卡片。主卡片采用3D翻转动画，正面显示单词，背面显示完整的词性、释义和例句。用户通过点击卡片进行翻转，并在翻转后选择自评结果。

### 用户交互模式
1.  **开始学习**：视图加载时，自动初始化学习队列。
2.  **查看单词**：点击卡片正面查看单词。
3.  **翻转卡片**：再次点击已翻转的卡片可返回正面。
4.  **提交自评**：在卡片正面选择“认识”、“模糊”或“不认识”按钮，选择后卡片自动翻转并显示确认按钮。
5.  **确认或重选**：在卡片背面，用户可以点击“确认”提交自评，或点击“重新选择”更改自评。
6.  **导航**：通过“上一张”和“下一张”按钮在队列中移动。

### 属性与状态
- `@StateObject private var queueService: LearningQueueService`：管理学习队列的核心服务。
- `@State private var currentQueueType: QueueType = .new`：当前学习的队列类型（新词或复习）。
- `@State private var isFlipped = false`：控制卡片的3D翻转状态。
- `@State private var pendingFeedbackType: FeedbackType? = nil`：暂存用户选择的自评类型，在翻转后等待确认。

```mermaid
flowchart TD
A[视图加载] --> B[初始化学习队列]
B --> C[显示单词卡片]
C --> D{用户点击卡片?}
D --> |是| E[翻转卡片]
E --> F{用户选择自评?}
F --> |认识/模糊/不认识| G[暂存自评, 翻转卡片]
G --> H{用户确认?}
H --> |确认| I[提交自评, 更新队列]
H --> |重新选择| J[返回选择状态]
I --> K[加载下一个单词]
K --> C
```

**Diagram sources **
- [LearningView.swift](file://WordApp/Views/LearningView.swift#L107-L800)

**Section sources**
- [LearningView.swift](file://WordApp/Views/LearningView.swift#L1-L1656)

## 导入视图 (ImportView)
导入视图提供了一个完整的数据导入工作流，允许用户从JSON文件导入单词数据。

### 视觉外观与行为
视图分为四个主要区域：文件选择、导入选项、导入操作和导入结果。文件选择区域允许用户通过系统文件对话框选择一个JSON文件。导入选项区域提供一个分段控件来选择冲突处理策略（更新或跳过）。导入操作区域包含一个带有进度条的导入按钮。导入完成后，会显示详细的导入结果，包括成功、失败、跳过和更新的统计信息。

### 用户交互模式
1.  **选择文件**：用户点击“选择文件”按钮，打开文件选择器。
2.  **配置选项**：用户选择冲突处理策略。
3.  **开始导入**：点击“开始导入”按钮，触发异步导入流程。
4.  **查看结果**：导入完成后，结果显示在“导入结果”卡片中，用户可以点击查看错误、警告和冲突的详细信息。
5.  **查看历史**：用户可以查看最近的导入历史记录。

### 属性与状态
- `@State private var selectedFilePath: String? = nil`：存储用户选择的文件路径。
- `@State private var conflictResolution: ConflictResolution = .update`：用户的冲突处理策略选择。
- `@State private var importStatus: ImportStatus = .idle`：当前导入状态（空闲、解析中、导入中、完成、失败）。
- `@State private var importProgress: Double = 0.0`：导入进度（0.0-1.0）。

```mermaid
sequenceDiagram
participant User as 用户
participant ImportView as 导入视图
participant JSONService as JSON导入服务
participant DBService as 数据库导入服务
User->>ImportView : 点击"选择文件"
ImportView->>User : 打开文件选择器
User->>ImportView : 选择文件
ImportView->>ImportView : 设置selectedFilePath
User->>ImportView : 点击"开始导入"
ImportView->>ImportView : 设置importStatus为parsing
ImportView->>JSONService : importFromFile(filePath, progressCallback)
JSONService->>ImportView : 通过回调更新进度和状态
JSONService-->>ImportView : 返回解析结果
alt 解析成功
ImportView->>ImportView : 设置importStatus为importing
ImportView->>DBService : importWords(words, repository, progressCallback)
DBService->>ImportView : 通过回调更新进度和状态
DBService-->>ImportView : 返回导入结果
ImportView->>ImportView : 保存导入历史
ImportView->>ImportView : 显示导入结果
else 解析失败
ImportView->>ImportView : 设置importStatus为failed
ImportView->>ImportView : 显示错误信息
end
```

**Diagram sources **
- [ImportView.swift](file://WordApp/Views/ImportView.swift#L85-L657)

**Section sources**
- [ImportView.swift](file://WordApp/Views/ImportView.swift#L1-L657)

## 单词卡片视图 (WordCardView)
单词卡片视图是一个独立的、可复用的组件，用于浏览和学习单词列表中的所有单词。

### 视觉外观与行为
该视图提供了一个更自由的学习模式，用户可以浏览所有单词。它包含一个可翻转的卡片、自评按钮、标记为已掌握的按钮、自评统计和导航控件。与学习视图不同，自评后卡片不会自动翻转，用户可以手动控制。

### 用户交互模式
1.  **浏览单词**：使用“上一张”、“下一张”或“随机”按钮在单词列表中导航。
2.  **翻转卡片**：点击卡片或按空格键来翻转，查看完整信息。
3.  **提交自评**：在卡片正面点击“认识”、“模糊”或“不认识”按钮。
4.  **标记掌握**：点击“标记为已掌握”按钮，将单词标记为已掌握。
5.  **键盘快捷键**：支持空格键翻转、左右箭头键导航。

### 属性与状态
- `@State private var words: [Word] = []`：从仓库加载的单词列表。
- `@State private var currentIndex: Int = 0`：当前显示的单词在列表中的索引。
- `@State private var autoFlipAfterFeedback = true`：一个可配置的选项，决定自评后是否自动翻转卡片。

```mermaid
classDiagram
class WordCardView {
-words : [Word]
-currentIndex : Int
-isFlipped : Bool
-autoFlipAfterFeedback : Bool
+body : some View
+loadWords()
+flipCard()
+previousCard()
+nextCard()
+randomCard()
+submitFeedback(type : FeedbackType)
+toggleMasteredStatus()
}
class CardView {
-content : Content
-style : CardStyle
+body : some View
}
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
}
WordCardView --> CardView : "使用"
WordCardView --> Word : "显示"
```

**Diagram sources **
- [WordCardView.swift](file://WordApp/Views/WordCardView.swift#L135-L800)
- [CardView.swift](file://WordApp/Views/Components/CardView.swift#L54-L87)
- [Word.swift](file://WordApp/Models/Word.swift#L16-L136)

**Section sources**
- [WordCardView.swift](file://WordApp/Views/WordCardView.swift#L1-L1020)

## 词书管理视图 (DeckManagementView)
词书管理视图允许用户查看、创建和删除词书。

### 视觉外观与行为
视图以列表形式展示所有词书，每个词书以卡片形式呈现，显示名称、描述、单词数量和创建时间。右上角有一个菜单按钮，提供“创建自定义词书”和“按年份创建词书”的选项。每个词书卡片都有“查看”和“删除”按钮。

### 用户交互模式
1.  **查看词书**：点击词书卡片上的“查看”按钮，进入词书详情视图。
2.  **创建词书**：
    -   点击右上角的“+”按钮，选择“创建自定义词书”来创建一个新词书。
    -   选择“按年份创建词书”来根据单词的年份标签自动生成多个词书。
3.  **删除词书**：点击词书卡片上的“删除”按钮，会弹出确认对话框，确认后删除词书。

### 属性与状态
- `@StateObject private var deckService: DeckService`：管理词书创建、读取、更新和删除的服务。
- `@State private var decks: [Deck] = []`：从服务加载的词书列表。
- `@State private var showCreateDeck = false`：控制“创建词书”表单的显示。
- `@State private var deckToDelete: Deck? = nil`：存储待删除的词书，用于触发删除确认对话框。

```mermaid
flowchart TD
A[视图加载] --> B[调用deckService.getAllDecks()]
B --> C{加载成功?}
C --> |是| D[显示词书列表]
C --> |否| E[显示错误信息]
D --> F{用户点击+按钮?}
F --> |是| G[显示创建菜单]
G --> H{选择"创建自定义"?}
H --> |是| I[显示CreateDeckView]
G --> J{选择"按年份创建"?}
J --> |是| K[调用createDecksFromYears()]
D --> L{用户点击"删除"?}
L --> |是| M[设置deckToDelete, 显示确认对话框]
M --> N{用户确认?}
N --> |是| O[调用deckService.deleteDeck()]
O --> P[重新加载词书列表]
```

**Diagram sources **
- [DeckManagementView.swift](file://WordApp/Views/DeckManagementView.swift#L43-L389)
- [Deck.swift](file://WordApp/Models/Deck.swift#L13-L47)

**Section sources**
- [DeckManagementView.swift](file://WordApp/Views/DeckManagementView.swift#L1-L389)

## 基础组件与服务
本节介绍支撑核心UI组件的基础组件和数据模型。

### 通用卡片组件 (CardView)
`CardView` 是一个可复用的容器组件，用于创建具有统一视觉风格的卡片。它支持三种预设样式：`.default`（默认）、`.compact`（紧凑）和`.rounded`（圆角）。这些样式通过`CardStyle`结构体定义，包含圆角半径、阴影、内边距等属性。核心UI组件广泛使用此组件来构建其界面。

**Section sources**
- [CardView.swift](file://WordApp/Views/Components/CardView.swift#L1-L146)

### 主题系统 (Theme)
`Theme` 结构体定义了应用的全局样式常量，包括颜色、字体、布局间距和按钮样式。它确保了整个应用UI的一致性。颜色（如`Theme.Colors.primary`）和字体（如`Theme.Fonts.headline`）在所有视图中被统一引用。

**Section sources**
- [Theme.swift](file://WordApp/Services/Theme.swift#L1-L321)

### 核心数据模型
- **Word**: 定义了单词的核心属性，包括`word`（单词）、`frequency`（频率）、`tags`（标签）、`posMeanings`（词性与释义）等。它是所有单词相关操作的基础。
- **Deck**: 定义了词书的属性，包括`name`（名称）、`description`（描述）和`isAutoGenerated`（是否自动生成）。
- **UserFeedback**: 定义了用户自评反馈的模型，包含`wordId`（关联的单词ID）和`feedbackType`（反馈类型：认识、模糊、不认识）。

**Section sources**
- [Word.swift](file://WordApp/Models/Word.swift#L16-L136)
- [Deck.swift](file://WordApp/Models/Deck.swift#L13-L47)
- [UserFeedback.swift](file://WordApp/Models/UserFeedback.swift#L11-L159)

## 结论
本文档详细介绍了单词学习应用的四个核心UI组件及其依赖的基础服务和数据模型。`LearningView` 提供了结构化的学习流程，`ImportView` 实现了健壮的数据导入功能，`WordCardView` 提供了灵活的单词浏览模式，而 `DeckManagementView` 则管理了学习内容的组织。这些组件共同构成了一个功能完整、用户体验良好的学习应用界面。开发者可以基于此文档理解现有功能，并在此基础上进行扩展和优化。