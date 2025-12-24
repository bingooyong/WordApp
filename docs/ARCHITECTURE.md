# 技术架构文档

本文档详细说明 MBA 考研英语背单词 App 的技术架构、系统设计、API 文档和数据库设计。

**版本**: 1.0  
**创建日期**: 2024-01-15  
**维护者**: Agent_DataArchitect

---

## 目录

1. [系统架构概述](#系统架构概述)
2. [架构模式](#架构模式)
3. [模块说明](#模块说明)
4. [数据流图](#数据流图)
5. [API 文档](#api-文档)
6. [数据库设计](#数据库设计)
7. [服务层设计](#服务层设计)
8. [数据模型](#数据模型)

---

## 系统架构概述

### 整体架构

WordApp 采用 **MVVM (Model-View-ViewModel)** 架构模式，结合 **Repository Pattern** 和 **Service Layer** 设计：

```
┌─────────────────────────────────────────────────────────┐
│                      Presentation Layer                 │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐ │
│  │   MainView   │  │ LearningView │  │  ImportView  │ │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘ │
│         │                 │                  │          │
│  ┌──────▼─────────────────▼──────────────────▼──────┐  │
│  │           ViewModels (Business Logic)            │  │
│  └───────────────────────┬──────────────────────────┘  │
└──────────────────────────┼─────────────────────────────┘
                           │
┌──────────────────────────▼─────────────────────────────┐
│                    Service Layer                       │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐ │
│  │   Repository │  │   Algorithm  │  │   Import    │ │
│  │    Service   │  │   Service   │  │   Service   │ │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘ │
│         │                 │                  │          │
│  ┌──────▼─────────────────▼──────────────────▼──────┐  │
│  │            DatabaseService (Data Access)          │  │
│  └───────────────────────┬──────────────────────────┘  │
└──────────────────────────┼─────────────────────────────┘
                           │
┌──────────────────────────▼─────────────────────────────┐
│                    Data Layer                          │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐ │
│  │   SQLite     │  │    Models    │  │   JSON       │ │
│  │  Database    │  │   (Codable)  │  │   Files      │ │
│  └──────────────┘  └──────────────┘  └──────────────┘ │
└────────────────────────────────────────────────────────┘
```

### 技术栈

- **编程语言**: Swift 5.9+
- **UI 框架**: SwiftUI
- **数据库**: SQLite.swift (0.15.0+)
- **架构模式**: MVVM + Repository Pattern
- **最低系统版本**: macOS 14.0
- **开发工具**: Xcode 15.0+

---

## 架构模式

### MVVM 模式

**Model-View-ViewModel** 模式将业务逻辑与 UI 分离：

- **Model**: 数据模型（`Word`, `Tag`, `UserFeedback` 等）
- **View**: SwiftUI 视图（`LearningView`, `ImportView` 等）
- **ViewModel**: 视图模型（通过 `@StateObject` 和 `@EnvironmentObject` 注入）

### Repository Pattern

**Repository Pattern** 提供数据访问抽象层：

- **WordRepository**: 定义数据访问接口
- **WordRepositoryImpl**: 实现具体的数据访问逻辑
- **MockWordRepository**: 用于单元测试的模拟实现

### Service Layer

**Service Layer** 封装业务逻辑：

- **DatabaseService**: 数据库连接和 CRUD 操作
- **WordRepository**: 高级查询接口
- **LearningQueueService**: 学习队列管理
- **ReviewScheduler**: 复习调度系统
- **SM2Algorithm / LeitnerAlgorithm**: 遗忘曲线算法
- **UserFeedbackService**: 用户反馈管理
- **DeckService**: 词书管理
- **DifficultWordDetector**: 易忘词识别

---

## 模块说明

### 1. Models（数据模型层）

位置: `WordApp/Models/`

#### Word.swift
- 单词数据模型
- 实现 `Codable` 协议，支持 JSON 序列化/反序列化
- 包含 SM-2 和 Leitner 算法相关字段

#### Tag.swift
- 标签数据模型
- 支持多维度标签（年份、题型、难度等）

#### TagTypes.swift
- 标签类型枚举定义
- `QuestionType`, `Difficulty`, `TagType`

#### UserFeedback.swift
- 用户反馈数据模型
- 支持三种反馈类型：`known`, `fuzzy`, `unknown`

#### LearningQueue.swift
- 学习队列数据模型
- 包含新词队列和复习队列

#### Deck.swift
- 词书数据模型
- 支持年度词书和自定义词书

#### LearningPlan.swift
- 学习计划数据模型
- 包含每日目标和词书选择

### 2. Views（视图层）

位置: `WordApp/Views/`

#### MainView.swift
- 应用主视图
- 使用 `NavigationSplitView` 创建侧边栏布局
- 管理导航和路由

#### LearningView.swift
- 学习主界面
- 单词卡片展示
- 自评反馈处理
- 学习进度显示

#### ImportView.swift
- 数据导入界面
- JSON 文件选择
- 导入进度显示
- 导入结果统计

#### WordCardView.swift
- 单词卡片组件
- 支持 3D 翻转动画
- 显示单词详细信息

#### WordListView.swift
- 单词列表组件
- 支持搜索和筛选
- 多维度标签筛选

#### DeckManagementView.swift
- 词书管理界面
- 创建、查看、管理词书

#### MasteredWordManagementView.swift
- 熟练掌握词库管理界面
- 查看、添加、删除已掌握单词

### 3. Services（服务层）

位置: `WordApp/Services/`

#### DatabaseService.swift
- 数据库连接管理
- 表结构初始化和迁移
- 基础 CRUD 操作
- 事务管理

#### WordRepository.swift
- 数据访问抽象层
- 高级查询接口
- 标签查询
- 熟练掌握标记查询

#### LearningQueueService.swift
- 学习队列管理
- 新词队列生成
- 复习队列生成
- 队列持久化

#### ReviewScheduler.swift
- 复习调度系统
- 复习队列生成
- 优先级排序
- 复习统计

#### SM2Algorithm.swift
- SM-2 算法实现
- 熟悉度等级计算
- 间隔时间计算
- 难度因子调整

#### LeitnerAlgorithm.swift
- Leitner 系统实现
- 盒子升级/降级逻辑
- 复习间隔计算

#### UserFeedbackService.swift
- 用户反馈管理
- 反馈保存和查询
- 反馈统计

#### DeckService.swift
- 词书管理服务
- 词书创建和查询
- 单词关联管理

#### DifficultWordDetector.swift
- 易忘词识别算法
- 基于连续失败次数和失败率
- 难度评分计算

#### DifficultWordDeckService.swift
- 易忘词词书自动生成
- 定期更新易忘词词书

#### DatabaseImportService.swift
- 数据库导入服务
- 批量插入
- 去重处理
- 冲突解决

#### JSONImportService.swift
- JSON 解析服务
- 格式验证
- 数据解析

### 4. ViewModels（视图模型层）

位置: `WordApp/ViewModels/`

#### BaseViewModel.swift
- 基础视图模型协议
- 通用状态管理
- 错误处理

---

## 数据流图

### 数据导入流程

```
JSON File
    │
    ▼
JSONImportService (验证和解析)
    │
    ▼
DatabaseImportService (去重和冲突处理)
    │
    ▼
DatabaseService (批量插入)
    │
    ▼
SQLite Database
```

### 学习流程

```
User Interaction (LearningView)
    │
    ▼
UserFeedbackService (保存反馈)
    │
    ▼
SM2Algorithm / LeitnerAlgorithm (计算复习间隔)
    │
    ▼
WordRepository (更新单词信息)
    │
    ▼
DatabaseService (保存到数据库)
    │
    ▼
SQLite Database
```

### 复习调度流程

```
ReviewScheduler.generateReviewQueue()
    │
    ▼
WordRepository.getWordsForReview() (排除已掌握)
    │
    ▼
ReviewScheduler.sortByPriority() (按优先级排序)
    │
    ▼
LearningQueueService (生成复习队列)
    │
    ▼
LearningView (展示复习单词)
```

---

## API 文档

### WordRepository Protocol

#### 基础查询

```swift
/// 获取所有单词
func getAllWords() throws -> [Word]

/// 获取单个单词（通过 ID）
func getWord(id: Int64) throws -> Word?

/// 搜索单词（按单词名称）
func searchWords(query: String) throws -> [Word]
```

#### 标签查询

```swift
/// 按年份查询单词
func getWordsByYear(_ year: Int) throws -> [Word]

/// 按题型查询单词
func getWordsByQuestionType(_ type: String) throws -> [Word]

/// 按标签查询单词（多维度筛选）
func getWordsByTags(tags: [String: [String]]) throws -> [Word]
```

#### 熟练掌握标记

```swift
/// 获取已掌握的单词
func getMasteredWords() throws -> [Word]

/// 获取未掌握的单词
func getUnmasteredWords() throws -> [Word]

/// 批量标记单词为已掌握
func markWordsAsMastered(wordIds: [Int]) async throws

/// 批量取消标记
func unmarkWordsAsMastered(wordIds: [Int]) async throws

/// 获取标记统计信息
func getMasteredWordStatistics() throws -> MasteredWordStatistics
```

#### 复习相关

```swift
/// 获取需要复习的单词（自动排除已掌握）
func getWordsForReview(beforeDate: Date) throws -> [Word]

/// 更新单词的复习信息
func updateWordReviewInfo(_ word: Word) async throws
```

### LearningQueueService Protocol

```swift
/// 生成学习队列
func generateLearningQueue(
    newGoal: Int, 
    reviewGoal: Int, 
    deckIds: [Int]?
) async throws -> LearningQueue

/// 自评后更新队列
func updateQueueAfterFeedback(
    wordId: Int, 
    type: QueueType
) async throws

/// 获取当前单词
func getCurrentWord(type: QueueType) -> Word?

/// 获取进度
func getProgress(type: QueueType) -> (completed: Int, total: Int)
```

### ReviewScheduler

```swift
/// 生成复习队列
func generateReviewQueue(beforeDate: Date) -> [Word]

/// 完成复习
func completeReview(word: Word, feedback: FeedbackType) async throws

/// 获取复习统计
func getReviewStatistics() -> ReviewStatistics
```

### SM2Algorithm

```swift
/// 计算熟悉度等级
func calculateFamiliarityLevel(
    currentLevel: Int, 
    feedback: FeedbackType
) -> Int

/// 计算间隔时间
func calculateInterval(
    familiarityLevel: Int, 
    easeFactor: Double
) -> TimeInterval

/// 调整难度因子
func adjustEaseFactor(
    currentEaseFactor: Double, 
    feedback: FeedbackType
) -> Double

/// 更新单词复习信息
func updateWordAfterReview(
    word: Word, 
    feedback: FeedbackType
) -> Word
```

### DeckService Protocol

```swift
/// 创建词书
func createDeck(
    name: String, 
    description: String?, 
    isAutoGenerated: Bool
) async throws -> Deck

/// 按年份创建词书
func createDeckFromYear(_ year: Int) async throws -> Deck

/// 获取所有词书
func getAllDecks() async throws -> [Deck]

/// 获取词书中的单词
func getDeckWords(deckId: Int) async throws -> [Word]

/// 添加单词到词书
func addWordsToDeck(deckId: Int, wordIds: [Int]) async throws
```

---

## 数据库设计

### 表结构

#### words（单词表）

| 字段名 | 类型 | 说明 | 约束 |
|--------|------|------|------|
| id | INTEGER | 主键 | PRIMARY KEY AUTOINCREMENT |
| word | TEXT | 单词（小写） | UNIQUE NOT NULL |
| frequency | INTEGER | 出现频率 | NOT NULL |
| pos | TEXT | 词性数组（JSON） | |
| meanings | TEXT | 中文释义数组（JSON） | |
| phonetic | TEXT | 音标 | |
| examples | TEXT | 例句数组（JSON） | |
| is_mastered | INTEGER | 熟练掌握标记 | NOT NULL DEFAULT 0 |
| familiarity_level | INTEGER | 熟悉度等级（SM-2） | DEFAULT 0 |
| interval | INTEGER | 间隔时间（秒） | DEFAULT 0 |
| ease_factor | REAL | 难度因子（SM-2） | DEFAULT 2.5 |
| next_review_time | TEXT | 下次复习时间（ISO 8601） | |
| consecutive_failures | INTEGER | 连续失败次数 | DEFAULT 0 |
| box_index | INTEGER | 盒子索引（Leitner） | DEFAULT 0 |
| created_at | TEXT | 创建时间（ISO 8601） | NOT NULL |
| updated_at | TEXT | 更新时间（ISO 8601） | NOT NULL |

**索引**:
- `idx_words_is_mastered`: `is_mastered`
- `idx_words_frequency`: `frequency`
- `idx_words_word`: `word`
- `idx_words_box_index`: `box_index`

#### tags（标签类型表）

| 字段名 | 类型 | 说明 | 约束 |
|--------|------|------|------|
| id | INTEGER | 主键 | PRIMARY KEY AUTOINCREMENT |
| name | TEXT | 标签类型名称 | NOT NULL |
| type | TEXT | 标签类型标识 | NOT NULL UNIQUE |
| description | TEXT | 标签类型描述 | |

**索引**:
- `idx_tags_type`: `type` (UNIQUE)

#### word_tags（单词-标签关联表）

| 字段名 | 类型 | 说明 | 约束 |
|--------|------|------|------|
| word_id | INTEGER | 单词 ID | NOT NULL |
| tag_id | INTEGER | 标签 ID | NOT NULL |
| value | TEXT | 标签值 | NOT NULL |
| PRIMARY KEY | (word_id, tag_id, value) | 复合主键 | |

**索引**:
- `idx_word_tags_word_tag`: `(word_id, tag_id)`
- `idx_word_tags_tag_value`: `(tag_id, value)`
- `idx_word_tags_word_id`: `word_id`
- `idx_word_tags_tag_id`: `tag_id`

#### user_feedback（用户反馈表）

| 字段名 | 类型 | 说明 | 约束 |
|--------|------|------|------|
| id | INTEGER | 主键 | PRIMARY KEY AUTOINCREMENT |
| word_id | INTEGER | 单词 ID | NOT NULL |
| feedback_type | TEXT | 反馈类型 | NOT NULL |
| timestamp | TEXT | 反馈时间（ISO 8601） | NOT NULL |
| created_at | TEXT | 创建时间（ISO 8601） | NOT NULL |

**索引**:
- `idx_user_feedback_word_id`: `word_id`
- `idx_user_feedback_timestamp`: `timestamp`

#### decks（词书表）

| 字段名 | 类型 | 说明 | 约束 |
|--------|------|------|------|
| id | INTEGER | 主键 | PRIMARY KEY AUTOINCREMENT |
| name | TEXT | 词书名称 | NOT NULL |
| description | TEXT | 词书描述 | |
| is_auto_generated | INTEGER | 是否自动生成 | NOT NULL DEFAULT 0 |
| created_at | TEXT | 创建时间（ISO 8601） | NOT NULL |

#### word_decks（单词-词书关联表）

| 字段名 | 类型 | 说明 | 约束 |
|--------|------|------|------|
| word_id | INTEGER | 单词 ID | NOT NULL |
| deck_id | INTEGER | 词书 ID | NOT NULL |
| PRIMARY KEY | (word_id, deck_id) | 复合主键 | |

**索引**:
- `idx_word_decks_deck_id`: `deck_id`
- `idx_word_decks_word_id`: `word_id`

### 数据库版本管理

当前数据库版本: **5**

版本历史:
- **v1**: 初始版本（words, tags, word_tags 表）
- **v2**: 添加 user_feedback 表
- **v3**: 添加 learning_progress 表（已废弃）
- **v4**: 添加 SM-2 算法相关字段（familiarity_level, interval, ease_factor, next_review_time, consecutive_failures）
- **v5**: 添加 Leitner 系统字段（box_index）

---

## 服务层设计

### DatabaseService

**职责**: 数据库连接管理、表结构初始化、基础 CRUD 操作

**主要方法**:
- `getConnection() throws -> Connection`: 获取数据库连接
- `initializeDatabase() throws`: 初始化数据库
- `insertWord(_ word: Word) throws -> Int64`: 插入单词
- `updateWord(_ word: Word) throws`: 更新单词
- `deleteWord(id: Int64) throws`: 删除单词
- `getAllWords() throws -> [Word]`: 获取所有单词

### WordRepository

**职责**: 数据访问抽象层，提供高级查询接口

**主要方法**:
- 基础查询：`getAllWords()`, `getWord(id:)`, `searchWords(query:)`
- 标签查询：`getWordsByYear(_:)`, `getWordsByQuestionType(_:)`, `getWordsByTags(_:)`
- 熟练掌握标记：`getMasteredWords()`, `markWordsAsMastered(_:)`
- 复习相关：`getWordsForReview(_:)`, `updateWordReviewInfo(_:)`

### LearningQueueService

**职责**: 学习队列管理，生成新词队列和复习队列

**主要方法**:
- `generateLearningQueue(newGoal:reviewGoal:deckIds:)`: 生成学习队列
- `updateQueueAfterFeedback(wordId:type:)`: 更新队列
- `getCurrentWord(type:)`: 获取当前单词
- `getProgress(type:)`: 获取进度

### ReviewScheduler

**职责**: 复习调度系统，生成复习队列和优先级排序

**主要方法**:
- `generateReviewQueue(beforeDate:)`: 生成复习队列
- `completeReview(word:feedback:)`: 完成复习
- `getReviewStatistics()`: 获取复习统计

### SM2Algorithm / LeitnerAlgorithm

**职责**: 遗忘曲线算法实现

**SM-2 算法**:
- `calculateFamiliarityLevel(_:feedback:)`: 计算熟悉度等级
- `calculateInterval(_:easeFactor:)`: 计算间隔时间
- `adjustEaseFactor(_:feedback:)`: 调整难度因子

**Leitner 系统**:
- `upgradeBox(_:)`: 升级盒子
- `downgradeBox(_:)`: 降级盒子
- `getBoxInterval(_:)`: 获取盒子间隔时间

---

## 数据模型

### Word

```swift
public struct Word: Codable, Equatable, Identifiable {
    public var id: Int?
    public let word: String
    public let frequency: Int
    public var tags: [String: [AnyCodable]]
    public var pos: [String]?
    public var meanings: [String]?
    public var phonetic: String?
    public var examples: [String]?
    public var isMastered: Bool
    public var familiarityLevel: Int
    public var interval: TimeInterval
    public var easeFactor: Double
    public var nextReviewTime: String?
    public var consecutiveFailures: Int
    public var boxIndex: Int
    public var createdAt: String?
    public var updatedAt: String?
}
```

### Tag

```swift
public struct Tag: Codable, Equatable, Identifiable {
    public var id: Int?
    public let name: String
    public let type: String
    public let description: String?
}
```

### UserFeedback

```swift
public struct UserFeedback: Codable, Equatable, Identifiable {
    public var id: Int?
    public let wordId: Int
    public let feedbackType: FeedbackType
    public let timestamp: String
    public var createdAt: String?
}
```

### Deck

```swift
public struct Deck: Codable, Equatable, Identifiable {
    public var id: Int?
    public let name: String
    public let description: String?
    public let isAutoGenerated: Bool
    public var createdAt: String?
}
```

---

## 性能优化

### 数据库优化

1. **索引策略**: 为常用查询字段创建索引
2. **批量操作**: 使用事务进行批量插入/更新
3. **查询优化**: 使用复合索引优化多条件查询

### UI 优化

1. **LazyVStack**: 使用 `LazyVStack` 延迟加载列表项
2. **异步加载**: 使用 `Task` 和 `async/await` 进行异步操作
3. **状态管理**: 使用 `@StateObject` 和 `@EnvironmentObject` 管理状态

### 算法优化

1. **缓存机制**: 易忘词检测结果缓存
2. **排序优化**: 复习队列排序使用稳定的排序算法
3. **批量处理**: 批量更新单词复习信息

---

## 扩展性设计

### 标签系统扩展

- 通过 `tags` 表和 `word_tags` 关联表支持动态标签类型
- 无需修改表结构即可添加新标签类型

### 算法扩展

- 通过协议定义算法接口
- 可以轻松添加新的遗忘曲线算法

### 数据格式扩展

- JSON 格式支持可选字段扩展
- 向后兼容的版本管理

---

**文档版本**: 1.0  
**最后更新**: 2024-01-15

