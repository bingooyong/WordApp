# MBA 考研英语背单词 App – Implementation Plan

**Memory Strategy:** Dynamic-MD (directory structure with Markdown logs)  
**Last Modification:** 2024-12-24 by Setup Agent - Enhanced plan with detailed task specifications (Objective, Output, Guidance) for all 8 phases and 31 tasks  
**Project Overview:** v1.0.1 修复优化版本，包含核心学习系统优化、终身词库功能、打卡与数据追溯系统、统计模块开发等 8 个主要阶段的改进。项目采用 MVVM + Repository 架构，数据库版本从 10 升级到 11，保持向后兼容。

---

## Implementation Agent 团队

- **Agent_DatabaseArchitect**: 数据库架构与模型设计
- **Agent_AlgorithmEngineer**: 算法与业务逻辑实现
- **Agent_ServiceDeveloper_LearningQueue**: 学习队列服务开发（任务隔离、配置对齐、学习顺序）
- **Agent_ServiceDeveloper_Core**: 核心服务开发（每日日志、计划计算、终身词库）
- **Agent_UIDesigner**: UI/UX 设计与实现

---

## Phase 1: 数据库架构升级 - Agent_DatabaseArchitect

### 目标
升级数据库到版本 11，创建新表（lifelong_words, daily_word_logs），修改现有表（learning_tasks, word_learning_records），实现完整的迁移逻辑。

### 任务列表

### Task 1.1 – 创建 `lifelong_words` 表和模型 │ Agent_DatabaseArchitect

- **Objective:** 创建终身词库数据模型和对应的数据库表，支持记录用户从搜索、手动添加或学习任务中接触到的所有单词明细，实现全局唯一的单词记录和交互次数累加功能。
- **Output:** 
  - `WordApp/Models/LifelongWord.swift` - 完整的 `LifelongWord` 模型类，实现 `Codable`, `Identifiable`, `Equatable` 协议，包含 `toDatabaseRow()` 和 `init(fromDatabaseRow:)` 方法
  - `DatabaseService.swift` 中的 `lifelong_words` 表创建逻辑（在 `executeEmbeddedSchema()` 方法中）
  - `DatabaseService.swift` 中的三个 CRUD 方法：`insertLifelongWord(_:)`, `getLifelongWord(wordId:)`, `getAllLifelongWords()`
  - `.apm/Data/schema.sql` 文件中 `lifelong_words` 表的完整 SQL 定义
- **Guidance:** 
  - 模型字段必须包括：`id` (Int?), `wordId` (Int), `source` (String: search/manual/task), `status` (Int: 0-见过, 1-学过, 2-记住), `interactionCount` (Int), `firstSeenAt` (String, ISO 8601), `lastActiveAt` (String, ISO 8601)
  - 表结构必须包含外键约束关联 `words` 表，创建索引：`word_id`, `source`, `status`
  - `insertLifelongWord` 必须实现 upsert 逻辑（如果记录已存在则更新，否则插入），确保一个单词在多个任务中出现时，此表仅保留一条记录，但会累加 `interaction_count`
  - 遵循现有数据模型的编码规范，使用 ISO 8601 格式存储日期

1. **创建 LifelongWord 模型:** 在 `Models/` 目录创建 `LifelongWord.swift` 文件，实现完整的 `LifelongWord` 模型类，包含所有必需字段和数据库操作方法。
2. **实现表创建逻辑:** 在 `DatabaseService.swift` 的 `executeEmbeddedSchema()` 方法中添加 `lifelong_words` 表创建逻辑，包含所有字段定义、外键约束和索引。
3. **实现 CRUD 方法:** 在 `DatabaseService.swift` 中实现三个基础 CRUD 方法，确保 `insertLifelongWord` 实现 upsert 逻辑。
4. **更新 Schema 文档:** 更新 `.apm/Data/schema.sql` 文件，添加 `lifelong_words` 表的完整 SQL 定义，确保与代码实现一致。

### Task 1.2 – 创建 `daily_word_logs` 表和模型 │ Agent_DatabaseArchitect

- **Objective:** 创建每日单词日志数据模型和对应的数据库表，支持追溯某天具体学了哪些词，记录每个单词的学习类型（新学/复习）和时间戳。
- **Output:**
  - `WordApp/Models/DailyWordLog.swift` - 完整的 `DailyWordLog` 模型类，实现 `Codable`, `Identifiable`, `Equatable` 协议，包含 `toDatabaseRow()` 和 `init(fromDatabaseRow:)` 方法
  - `DatabaseService.swift` 中的 `daily_word_logs` 表创建逻辑（在 `executeEmbeddedSchema()` 方法中）
  - `DatabaseService.swift` 中的三个 CRUD 方法：`insertDailyWordLog(_:)`, `getDailyWordLogs(date:)`, `getDailyWordLogs(taskId:date:)`
  - `.apm/Data/schema.sql` 文件中 `daily_word_logs` 表的完整 SQL 定义
- **Guidance:**
  - 模型字段必须包括：`id` (Int?), `wordId` (Int), `taskId` (Int), `date` (String, YYYY-MM-DD), `actionType` (Int: 0-新学, 1-复习), `timestamp` (String, ISO 8601)
  - 表结构必须包含外键约束关联 `words` 和 `learning_tasks` 表，创建索引：`word_id`, `task_id`, `date`（支持高效的按日期和任务查询）
  - 遵循现有数据模型的编码规范，使用 ISO 8601 格式存储时间戳，使用 YYYY-MM-DD 格式存储日期

1. **创建 DailyWordLog 模型:** 在 `Models/` 目录创建 `DailyWordLog.swift` 文件，实现完整的 `DailyWordLog` 模型类，包含所有必需字段和数据库操作方法。
2. **实现表创建逻辑:** 在 `DatabaseService.swift` 的 `executeEmbeddedSchema()` 方法中添加 `daily_word_logs` 表创建逻辑，包含所有字段定义、外键约束和索引。
3. **实现 CRUD 方法:** 在 `DatabaseService.swift` 中实现三个基础 CRUD 方法，支持按日期和任务查询。
4. **更新 Schema 文档:** 更新 `.apm/Data/schema.sql` 文件，添加 `daily_word_logs` 表的完整 SQL 定义，确保与代码实现一致。

### Task 1.3 – 修改 `learning_tasks` 表添加 `learning_order` 字段 │ Agent_DatabaseArchitect

- **Objective:** 在 `learning_tasks` 表中添加 `learning_order` 字段，支持配置背词顺序（按词频排序、随机打乱、字母顺序），为学习队列生成提供排序依据。
- **Output:**
  - 更新后的 `WordApp/Models/LearningTask.swift`，包含 `learningOrder` 字段和更新的数据库操作方法
  - `DatabaseService.swift` 中版本 10→11 的迁移逻辑，添加 `learning_order` 字段
  - `.apm/Data/schema.sql` 文件中 `learning_tasks` 表的更新定义
- **Guidance:**
  - `learningOrder` 字段类型为 `String?`（可选），默认值为 `"recommended"`
  - 支持的值：`"recommended"`（按词频排序，默认）、`"random"`（随机打乱）、`"alphabetical_asc"`（字母升序）、`"alphabetical_desc"`（字母降序）
  - 迁移逻辑必须使用 `ALTER TABLE learning_tasks ADD COLUMN learning_order TEXT DEFAULT 'recommended'` 语句，确保现有数据的兼容性
  - 必须更新 `toDatabaseRow()` 和 `init(fromDatabaseRow:)` 方法以支持新字段

1. **更新 LearningTask 模型:** 在 `Models/LearningTask.swift` 中添加 `learningOrder` 字段，更新所有相关的数据库操作方法。
2. **实现迁移逻辑:** 在 `DatabaseService.swift` 的 `performMigration()` 方法中添加版本 10→11 的迁移逻辑，使用 ALTER TABLE 语句添加新字段。
3. **更新 Schema 文档:** 更新 `.apm/Data/schema.sql` 文件，在 `learning_tasks` 表定义中添加 `learning_order` 字段。

### Task 1.4 – 扩展 `word_learning_records` 表添加 SM-2 字段 │ Agent_DatabaseArchitect

- **Objective:** 在 `word_learning_records` 表中添加 SM-2 算法相关字段（`interval` 和 `next_review_time`），支持将 SM-2 算法的复习间隔和下次复习时间持久化到数据库，实现学习状态的完整保存和恢复。
- **Output:**
  - 更新后的 `WordApp/Models/WordLearningRecord.swift`，包含 `interval` 和 `nextReviewTime` 字段和更新的数据库操作方法
  - `DatabaseService.swift` 中版本 10→11 的迁移逻辑，添加两个新字段
  - `.apm/Data/schema.sql` 文件中 `word_learning_records` 表的更新定义
- **Guidance:**
  - `interval` 字段类型为 `Int`，表示间隔时间（天数），默认值为 0
  - `nextReviewTime` 字段类型为 `String?`（可选），存储 ISO 8601 格式的下次复习时间
  - 迁移逻辑必须使用两个 ALTER TABLE 语句分别添加字段，确保现有数据的兼容性（现有记录的 `interval` 默认为 0，`next_review_time` 为 NULL）
  - 必须更新 `toDatabaseRow()` 和 `init(fromDatabaseRow:)` 方法以支持新字段
  - Depends on: Task 1.3 的输出（需要迁移逻辑框架）

1. **更新 WordLearningRecord 模型:** 在 `Models/WordLearningRecord.swift` 中添加 `interval` 和 `nextReviewTime` 字段，更新所有相关的数据库操作方法。
2. **实现迁移逻辑:** 在 `DatabaseService.swift` 的 `performMigration()` 方法中添加版本 10→11 的迁移逻辑，使用两个 ALTER TABLE 语句分别添加新字段。
3. **更新 Schema 文档:** 更新 `.apm/Data/schema.sql` 文件，在 `word_learning_records` 表定义中添加新字段。

### Task 1.5 – 实现数据库版本 11 迁移逻辑 │ Agent_DatabaseArchitect

- **Objective:** 实现完整的数据库版本 10→11 迁移逻辑，整合所有新表和字段的创建，确保迁移过程安全、幂等且向后兼容，现有数据不受影响。
- **Output:**
  - 更新后的 `DatabaseService.swift`，包含版本号更新（从 10 到 11）和完整的迁移逻辑
  - 迁移逻辑必须整合 Task 1.1-1.4 的所有变更：创建 `lifelong_words` 表、创建 `daily_word_logs` 表、添加 `learning_order` 字段、添加 SM-2 字段
  - 验证测试确保迁移成功且数据完整性
- **Guidance:**
  - 迁移逻辑必须是幂等的（可以安全地多次执行，不会重复创建表或字段）
  - 必须添加完善的错误处理和回滚机制，确保迁移失败时数据库状态可恢复
  - 必须确保现有数据完全不受影响（向后兼容），所有新字段对现有记录使用合理的默认值
  - 迁移顺序：先创建新表，再添加字段，确保外键约束正确
  - Depends on: Task 1.1, 1.2, 1.3, 1.4 的输出（需要所有新表和字段的创建逻辑完成）

1. **更新版本号:** 在 `DatabaseService.swift` 中将 `currentVersion` 常量从 10 更新为 11。
2. **实现迁移逻辑:** 在 `performMigration()` 方法中实现版本 10→11 的完整迁移逻辑，整合所有新表和字段的创建，确保幂等性和错误处理。
3. **验证迁移:** 测试从版本 10 升级到版本 11 的完整流程，确保现有数据不受影响，所有新表和字段正确创建。

### Task 1.6 – 更新 Schema SQL 文件和文档 │ Agent_DatabaseArchitect

- **Objective:** 更新数据库 Schema SQL 文件和模型清单文档，确保文档与代码实现完全一致，为后续开发和维护提供准确的参考。
- **Output:**
  - 更新后的 `.apm/Data/schema.sql` 文件，包含所有新表（`lifelong_words`, `daily_word_logs`）和字段（`learning_order`, `interval`, `next_review_time`）的完整 SQL 定义
  - 更新后的 `WordApp/docs/Data_Models_Inventory.md` 文档，添加 `LifelongWord` 和 `DailyWordLog` 的详细说明
- **Guidance:**
  - Schema SQL 文件必须包含完整的表定义、字段类型、约束、索引和外键关系
  - 文档更新必须包括：字段说明、数据类型、约束条件、关系说明（与其他表的关系）、使用场景
  - 确保文档格式与现有文档保持一致，遵循项目的文档规范
  - Depends on: Task 1.1, 1.2, 1.3, 1.4, 1.5 的输出（需要所有变更完成）

- 更新 `.apm/Data/schema.sql` 文件，包含所有新表和字段的完整定义，确保与代码实现完全一致
- 更新 `WordApp/docs/Data_Models_Inventory.md` 文档，添加 `LifelongWord` 和 `DailyWordLog` 的详细说明，包括字段说明、关系说明和使用场景

### Phase 1 依赖关系

- Task 1.5 依赖 Task 1.1, 1.2, 1.3, 1.4 的输出（需要所有新表和字段创建完成）
- Task 1.6 依赖 Task 1.1, 1.2, 1.3, 1.4, 1.5 的输出（需要所有变更完成）
- Phase 2, 3, 4, 6 依赖 Phase 1 的输出（需要数据库 Schema 升级完成）

---

## Phase 2: 核心 Bug 修复 - Agent_AlgorithmEngineer, Agent_ServiceDeveloper_LearningQueue

### 目标
修复任务隔离、配置对齐、日期偏移等核心 bug，确保学习队列正确工作。

### 任务列表

### Task 2.1 – 修复 `LearningQueueService` 任务隔离逻辑 │ Agent_ServiceDeveloper_LearningQueue

- **Objective:** 修复学习队列服务中的任务隔离 bug，确保每个学习任务只能从关联的词书中获取单词，任务 A 绝对不会出现任务 B 的词，实现严格的任务隔离机制。
- **Output:**
  - 更新后的 `WordApp/Services/LearningQueueService.swift`，包含修复后的 `generateNewWordsQueue()` 和 `generateReviewWordsQueue()` 方法
  - 方法签名更新：添加 `taskId` 参数，从 `LearningTaskService` 获取任务的 `deckId` 并用于过滤单词
  - 单元测试文件，验证任务隔离逻辑正确性
- **Guidance:**
  - 必须通过 `taskId` 从 `LearningTaskService` 获取任务的 `deckId`，不能依赖传入的 `deckIds` 参数
  - 在查询逻辑中，必须确保只从任务关联的 `deck_id` 对应的词书中获取单词
  - 新词队列和复习队列都必须实现任务隔离，确保不同任务的单词完全隔离
  - 必须添加单元测试，创建两个不同任务（不同词书）的测试用例，验证单词不会混淆
  - Depends on: Phase 1 的输出（需要数据库 Schema 升级完成）

1. **分析现有实现:** 分析 `LearningQueueService.generateNewWordsQueue()` 和 `generateReviewWordsQueue()` 方法，检查当前实现中是否从任务关联的 `deck_id` 过滤单词，识别任务隔离逻辑的缺陷。
2. **更新方法签名:** 修改方法签名，添加 `taskId` 参数，在方法内部通过 `taskId` 从 `LearningTaskService` 获取任务的 `deckId`。
3. **实现任务隔离逻辑:** 在查询逻辑中，确保只从任务关联的 `deck_id` 对应的词书中获取单词，确保任务 A 绝对不会出现任务 B 的词。
4. **添加单元测试:** 创建测试用例：两个不同任务，不同词书，确保单词不会混淆，验证新词队列和复习队列都正确隔离。

### Task 2.2 – 修复 `LearningQueueService` 配置对齐逻辑 │ Agent_ServiceDeveloper_LearningQueue

- **Objective:** 修复学习队列服务中的配置对齐 bug，消除所有硬编码的数量限制，确保从 `LearningTask` 的配置（`dailyNewWordGoal` 和 `dailyReviewGoal`）读取限制数量，实现配置驱动的队列生成。
- **Output:**
  - 更新后的 `WordApp/Services/LearningQueueService.swift`，移除所有硬编码的数量限制
  - 更新后的 `generateLearningQueue()` 方法，从 `LearningTask` 配置读取限制数量
  - 单元测试文件，验证配置对齐逻辑正确性
- **Guidance:**
  - 必须查找并移除所有硬编码的数量限制（如 `20`, `50` 等数字）
  - 必须从 `LearningTaskService` 获取任务的 `dailyNewWordGoal` 和 `dailyReviewGoal`，使用这些配置值替代硬编码
  - 必须添加单元测试，创建不同任务配置不同目标数量的测试用例，验证生成的学习队列数量与配置一致
  - 确保配置变更后，队列生成立即生效，无需重启应用

1. **查找硬编码:** 在 `LearningQueueService` 中搜索所有硬编码的数量限制（如 `20`, `50` 等），识别所有应该从配置读取的地方。
2. **实现配置读取:** 修改 `generateLearningQueue()` 方法，更新方法签名添加 `taskId` 参数，从 `LearningTaskService` 获取任务的配置值，使用这些配置值替代硬编码的数量限制。
3. **添加单元测试:** 创建测试用例：不同任务配置不同的目标数量，验证生成的学习队列数量与配置一致。

### Task 2.3 – 修复 `StudyCalendarView` 日期偏移 bug │ Agent_UIDesigner

- **Objective:** 修复学习日历视图中的日期偏移 bug，确保日历显示"今天"为正确的系统日期，修正 `Calendar` 计算逻辑中的时区或索引偏移问题。
- **Output:**
  - 更新后的 `WordApp/Views/StudyCalendarView.swift`，包含修复后的日期计算逻辑
  - 更新后的 `DayCellView`，包含修复后的 `isToday` 判断逻辑
  - 验证测试确保日期显示正确
- **Guidance:**
  - 必须确保 `Calendar.current` 使用系统本地区域设置，在 `StudyCalendarView` 初始化时设置 `Calendar.current.locale = Locale.current`
  - 必须使用 `Calendar.current.isDateInToday(_:)` 方法判断是否为今天，不能使用简单的日期字符串比较
  - 必须确保所有日期计算都使用正确的时区，避免时区偏移导致的日期错误
  - 必须测试验证"今天"标记正确显示在当前日期，日历显示的日期与系统日期一致

1. **分析日期计算逻辑:** 分析 `StudyCalendarView` 和 `DayCellView` 中的日期计算逻辑，检查 `Calendar.current` 的使用方式和 `isToday` 的判断逻辑。
2. **修复时区设置:** 确保 `Calendar.current` 使用系统本地区域设置，在 `StudyCalendarView` 初始化时设置正确的 locale，确保所有日期计算都使用正确的时区。
3. **修复 isToday 判断:** 使用 `Calendar.current.isDateInToday(_:)` 方法判断是否为今天，修复 `DayCellView` 中的日期比较逻辑。
4. **验证修复:** 测试验证"今天"标记正确显示在当前日期，验证日历显示的日期与系统日期一致。

### Phase 2 依赖关系

- Task 2.1 和 2.2 可以并行执行（都修改 `LearningQueueService`，但修改不同方法）
- Task 2.3 独立执行（修改不同的文件）
- Phase 2 依赖 Phase 1 的输出（需要数据库 Schema 升级完成）

---

## Phase 3: 记忆算法持久化 - Agent_AlgorithmEngineer, Agent_ServiceDeveloper_LearningQueue

### 目标
实现 SM-2 算法持久化到 `WordLearningRecord`，确保学习状态正确保存和恢复。

### 任务列表

### Task 3.1 – 实现 SM-2 算法持久化逻辑 │ Agent_AlgorithmEngineer

- **Objective:** 实现 SM-2 算法持久化到 `WordLearningRecord`，确保学习状态（熟悉度等级、间隔时间、下次复习时间）正确保存和恢复，实现完整的记忆算法数据闭环。
- **Output:**
  - 更新后的 `WordApp/Services/SM2Algorithm.swift`，包含同步更新 `WordLearningRecord` 的逻辑
  - 更新后的 `WordApp/Services/WordRepository.swift`，包含 `updateWordLearningRecordReviewInfo(_:)` 方法
  - 更新后的 `WordApp/Services/ReviewScheduler.swift`，包含调用持久化逻辑的代码
  - 单元测试文件，验证 SM-2 算法持久化正确性
- **Guidance:**
  - 必须在更新 `Word` 的 SM-2 字段后，同步更新 `WordLearningRecord` 的 `interval` 和 `nextReviewTime` 字段
  - 必须确保 `familiarityLevel` 和 `memoryLevel` 同步更新，保持数据一致性
  - 必须在 `ReviewScheduler.completeReview()` 方法中调用持久化逻辑，确保完成复习后数据正确保存
  - 必须添加单元测试，验证 `WordLearningRecord` 的 SM-2 字段正确更新并保存到数据库
  - Depends on: Phase 1 的输出（需要 `word_learning_records` 表包含 SM-2 字段）

1. **修改 SM-2 算法:** 修改 `SM2Algorithm.updateWordAfterReview()` 方法，在更新 `Word` 的 SM-2 字段后，同步更新 `WordLearningRecord` 的 `interval` 和 `nextReviewTime` 字段，确保 `familiarityLevel` 和 `memoryLevel` 同步更新。
2. **实现持久化方法:** 在 `WordRepository` 中添加 `updateWordLearningRecordReviewInfo(_:)` 方法，实现更新 `WordLearningRecord` SM-2 字段的逻辑。
3. **集成持久化逻辑:** 修改 `ReviewScheduler.completeReview()` 方法，在完成复习后调用持久化逻辑，同时更新 `Word` 和 `WordLearningRecord` 的 SM-2 字段，确保数据一致性。
4. **添加单元测试:** 添加单元测试验证 SM-2 算法持久化，测试更新 `WordLearningRecord` 的 SM-2 字段，验证数据正确保存到数据库。

### Task 3.2 – 实现新词和复习的双路径逻辑 │ Agent_ServiceDeveloper_LearningQueue

- **Objective:** 实现新词和复习的双路径逻辑，基于 `WordLearningRecord` 的 SM-2 字段（`familiarityLevel` 和 `nextReviewTime`）准确区分新词和复习词，确保学习队列生成逻辑正确。
- **Output:**
  - 更新后的 `WordApp/Services/LearningQueueService.swift`，包含基于 `WordLearningRecord` 的新词和复习判断逻辑
  - 更新后的 `generateNewWordsQueue()` 方法，使用 `WordLearningRecord` 判断新词
  - 更新后的 `generateReviewWordsQueue()` 方法，使用 `WordLearningRecord.nextReviewTime` 判断复习词
  - 单元测试文件，验证双路径逻辑正确性
- **Guidance:**
  - 新词定义：`WordLearningRecord` 不存在或 `familiarityLevel = 0` 的词
  - 复习定义：`nextReviewTime <= 当前时间` 且 `is_mastered = 0` 的词
  - 必须使用 `WordLearningRecord` 的 SM-2 字段进行判断，不能依赖 `Word` 表的字段
  - 必须添加单元测试，验证新词队列只包含未学习的词，复习队列只包含需要复习的词
  - Depends on: Phase 1, Task 3.1 的输出（需要 `word_learning_records` 表包含 SM-2 字段，且 SM-2 算法已持久化）

1. **实现新词判断逻辑:** 修改 `LearningQueueService` 中的新词判断逻辑，更新 `generateNewWordsQueue()` 方法，使用 `WordLearningRecord` 判断（新词定义：`WordLearningRecord` 不存在或 `familiarityLevel = 0`）。
2. **实现复习判断逻辑:** 修改 `LearningQueueService` 中的复习判断逻辑，更新 `generateReviewWordsQueue()` 方法，使用 `WordLearningRecord.nextReviewTime` 判断（复习定义：`nextReviewTime <= 当前时间` 且 `is_mastered = 0`）。
3. **添加单元测试:** 添加单元测试验证双路径逻辑，测试新词队列生成（确保只包含未学习的词），测试复习队列生成（确保只包含需要复习的词）。

### Phase 3 依赖关系

- Task 3.1 和 3.2 可以并行执行（修改不同的方法）
- Phase 3 依赖 Phase 1 的输出（需要数据库 Schema 升级完成）

---

## Phase 4: 打卡系统重构 - Agent_ServiceDeveloper_Core, Agent_UIDesigner

### 目标
实现每日单词日志、补卡 UI 美化、打卡统计逻辑重构。

### 任务列表

### Task 4.1 – 实现每日单词日志 Hook │ Agent_ServiceDeveloper_Core

- **Objective:** 实现每日单词日志的自动记录功能，在用户学习单词时自动插入 `DailyWordLog` 记录，支持追溯某天具体学了哪些词，解决数据颗粒度不足的问题。
- **Output:**
  - 更新后的 `WordApp/Views/LearningView.swift`，包含在确认反馈时插入 `DailyWordLog` 记录的逻辑
  - 新建的 `WordApp/Services/DailyWordLogService.swift` 服务类，包含完整的 CRUD 方法
  - 单元测试文件，验证每日单词日志功能正确性
- **Guidance:**
  - 必须在用户确认反馈后立即插入 `DailyWordLog` 记录，记录 `wordId`, `taskId`, `date` (YYYY-MM-DD), `actionType` (0-新学, 1-复习), `timestamp` (ISO 8601)
  - 必须创建 `DailyWordLogService` 服务类，实现 `insertDailyWordLog(_:)`, `getDailyWordLogs(date:)`, `getDailyWordLogs(taskId:date:)` 方法
  - 必须添加单元测试，验证插入日志记录和按日期查询日志的功能
  - Depends on: Phase 1 的输出（需要 `daily_word_logs` 表）

1. **实现 Hook 逻辑:** 修改 `LearningView` 的确认逻辑，在更新进度的同时插入 `DailyWordLog` 记录，在用户确认反馈后调用 `DatabaseService.insertDailyWordLog()` 方法。
2. **创建服务类:** 创建 `DailyWordLogService.swift` 服务类，实现 `insertDailyWordLog(_:)` 方法（插入记录）、`getDailyWordLogs(date:)` 方法（按日期查询）、`getDailyWordLogs(taskId:date:)` 方法（按任务和日期查询）。
3. **添加单元测试:** 添加单元测试验证每日单词日志功能，测试插入日志记录和按日期查询日志。

### Task 4.2 – 实现 `DailyWordListView` 详情页 │ Agent_UIDesigner

- **Objective:** 创建每日单词列表详情页，支持查看某天具体学了哪些词，显示单词、简要释义、学习类型，并提供清空记录功能。
- **Output:**
  - 新建的 `WordApp/Views/DailyWordListView.swift` 文件，包含完整的每日单词列表视图
  - 更新后的 `WordApp/Views/StudyCalendarView.swift`，包含"查看当天单词"按钮和跳转逻辑
  - 清空记录功能，支持物理删除指定日期的日志记录
- **Guidance:**
  - 必须实现按日期显示单词列表的视图，显示单词、简要释义、学习类型（新学/复习）
  - 必须在 `StudyCalendarView` 中添加"查看当天单词"按钮，点击后跳转或弹出 `DailyWordListView`，传递选中的日期参数
  - 必须在 `DailyWordListView` 顶部添加"清空今日记录"功能，实现物理删除该日期下的 `daily_word_logs` 记录，同时删除对应的 `check_in` 状态（如果存在）
  - 遵循现代化布局设计规范，使用 `GlassCardView` 等组件保持 UI 一致性
  - Depends on: Task 4.1 的输出（需要 `DailyWordLogService`）- by Agent_ServiceDeveloper_Core

1. **创建详情页视图:** 创建 `DailyWordListView.swift` 文件，实现按日期显示单词列表的视图，显示单词、简要释义、学习类型（新学/复习）。
2. **集成到日历视图:** 在 `StudyCalendarView` 中添加"查看当天单词"按钮，点击按钮跳转或弹出 `DailyWordListView`，传递选中的日期参数。
3. **实现清空功能:** 在 `DailyWordListView` 顶部添加"清空今日记录"功能，实现物理删除该日期下的 `daily_word_logs` 记录，同时删除对应的 `check_in` 状态（如果存在）。

### Task 4.3 – 重构补卡 UI 和打卡统计逻辑 │ Agent_UIDesigner, Agent_AlgorithmEngineer

- **Objective:** 美化补卡页面 UI，实现精准的打卡统计逻辑，提供重置功能，解决补卡 UI 简陋和"累计打卡天数"缺乏精准逻辑支持的问题。
- **Output:**
  - 更新后的补卡页面 UI，使用 `.ultraThinMaterial` 打造半透明毛玻璃弹窗
  - 更新后的 `WordApp/Services/CheckInService.swift`，包含精准的打卡统计方法
  - 重置功能接口，支持清空所有打卡记录
- **Guidance:**
  - 必须使用 `.ultraThinMaterial` 打造半透明毛玻璃补卡弹窗，参考万词王风格
  - 必须增加"补卡后可恢复连击次数"的提示，优化 UI 布局和交互体验
  - 必须实现 `calculateTotalCheckInDays()` 方法：统计 `check_in_records` 中不重复日期的总数
  - 必须实现 `calculateConsecutiveDays()` 方法：逻辑计算截止到昨天的最长连续打卡天数（不是从今天开始计算）
  - 必须提供重置功能（危险操作接口），实现 `resetAllCheckInRecords()` 方法，添加确认对话框防止误操作

1. **美化补卡页面:** 美化补卡页面（参考万词王风格），使用 `.ultraThinMaterial` 打造半透明毛玻璃补卡弹窗，增加"补卡后可恢复连击次数"的提示，优化 UI 布局和交互体验。
2. **实现统计逻辑:** 在 `CheckInService` 中实现精准打卡统计逻辑，实现 `calculateTotalCheckInDays()` 方法（统计不重复日期的总数）和 `calculateConsecutiveDays()` 方法（计算截止到昨天的最长连续打卡天数）。
3. **提供重置功能:** 提供重置功能（危险操作接口），实现 `resetAllCheckInRecords()` 方法，允许用户清空所有打卡记录并重置天数，添加确认对话框防止误操作。

### Task 4.4 – 在首页集成坚持天数显示 │ Agent_UIDesigner

- **Objective:** 在首页（`StudyDashboardView`）集成坚持天数显示，使用"燃烧的火焰"图标实时显示连续打卡天数，确保补卡成功后立即刷新。
- **Output:**
  - 更新后的 `WordApp/Views/StudyDashboardView.swift`，包含"燃烧的火焰"图标和坚持天数显示
  - 状态同步机制，确保补卡成功后首页天数立即刷新
- **Guidance:**
  - 必须在 `StudyDashboardView` 的顶部英雄区或个人数据区，增加"燃烧的火焰"图标，实时显示"已坚持 X 天"（使用 `CheckInService.getConsecutiveDays()`）
  - 必须使用动画效果增强视觉反馈，提升用户体验
  - 必须使用 `@Published` 或 `Combine` 实现状态同步，确保补卡成功后，首页的天数能立即刷新
  - 遵循现代化布局设计规范，与现有 UI 风格保持一致

1. **集成坚持天数显示:** 在 `StudyDashboardView` 的顶部英雄区或个人数据区，增加"燃烧的火焰"图标，实时显示"已坚持 X 天"（使用 `CheckInService.getConsecutiveDays()`），使用动画效果增强视觉反馈。
2. **实现状态同步:** 确保补卡成功后，首页的天数能立即刷新，使用 `@Published` 或 `Combine` 实现状态同步，在补卡成功后触发首页数据刷新。

### Phase 4 依赖关系

- Task 4.1 依赖 Phase 1 的输出（需要 `daily_word_logs` 表）
- Task 4.2 依赖 Task 4.1 的输出（需要 `DailyWordLogService`）- by Agent_ServiceDeveloper_Core
- Task 4.3 和 4.4 可以并行执行
- Phase 4 依赖 Phase 1 的输出（需要数据库 Schema 升级完成）

---

## Phase 5: 看板 UI 升级 - Agent_UIDesigner, Agent_ServiceDeveloper_Core

### 目标
升级看板 UI、任务卡片、统计栏，实现万词王风格的设计。

### 任务列表

### Task 5.1 – 重构 `StudyDashboardView` 任务卡片 │ Agent_UIDesigner

- **Objective:** 重构学习看板的任务卡片 UI，展示两个独立的大按钮（背新词和复习），增加查询词表功能，实现万词王风格的设计。
- **Output:**
  - 更新后的 `WordApp/Views/StudyDashboardView.swift`，包含重构后的任务卡片 UI
  - 两个独立的大按钮：**[来背 \(N\) 个新词]** 和 **[复习 \(M\) 个单词]**（显示实际数量）
  - **[查询词表]** 小按钮，支持跳转到词书详情页
- **Guidance:**
  - 必须在任务卡片中展示两个独立的大按钮，显示实际新词数量和复习数量（从 `LearningQueueService` 获取）
  - 必须增加 **[查询词表]** 小按钮，点击跳转至该词书的 `DeckWordListView`，使用较小的按钮样式，不影响主要操作
  - 必须参考万词王风格，使用现代化设计，优化任务卡片的布局和样式，确保按钮大小和间距合理
  - 遵循现代化布局设计规范，使用 `GlassCardView` 等组件

1. **实现大按钮:** 在任务卡片中展示两个独立的大按钮，**[来背 \(N\) 个新词]** 按钮（显示实际新词数量）和 **[复习 \(M\) 个单词]** 按钮（显示实际复习数量）。
2. **添加查询按钮:** 增加 **[查询词表]** 小按钮，点击跳转至该词书的 `DeckWordListView`，使用较小的按钮样式，不影响主要操作。
3. **优化布局样式:** 优化任务卡片的布局和样式，参考万词王风格，使用现代化设计，确保按钮大小和间距合理。

### Task 5.2 – 实现计划计算器功能 │ Agent_ServiceDeveloper_Core

- **Objective:** 实现学习计划计算器功能，根据词书总数和每日背词数动态计算预计完成日期，帮助用户规划学习进度。
- **Output:**
  - 更新后的计划修改界面，包含预计完成日期的实时计算和显示
  - 更新后的 `WordApp/Services/LearningTaskService.swift`，包含 `calculateEstimatedCompletionDate(taskId:)` 方法
- **Guidance:**
  - 计算公式：`预计完成日期 = 开始日期 + ((词书总数 - 已完成进度) / 每日背词数) 天`
  - 必须考虑已完成的进度，调整计算逻辑（剩余单词数 = 词书总数 - 已完成进度）
  - 必须实时更新显示，当用户修改每日背词数时，预计完成日期立即更新
  - 必须处理边界情况（如每日背词数为 0 或已完成所有单词）

1. **实现计算逻辑:** 在 `LearningTaskService` 中添加 `calculateEstimatedCompletionDate(taskId:)` 方法，根据词书总数、已完成进度和每日背词数计算预计完成日期。
2. **集成到 UI:** 在修改计划界面，根据"词书总数 / 每日背词数"动态计算"预计完成日期"，实时更新显示。

### Task 5.3 – 升级"我的数据"统计栏 │ Agent_UIDesigner

- **Objective:** 将"我的数据"四个色块升级为万词王风格的顶部横向统计栏，展示"见、学、记"三个核心指标，实现点击跳转到终身词库详情页。
- **Output:**
  - 更新后的 `WordApp/Views/StudyDashboardView.swift`，包含升级后的统计栏 UI
  - 万词王风格的顶部横向统计栏，展示"见、学、记"三个核心指标
  - 点击跳转功能，支持跳转到 `LifelongWordListView`
- **Guidance:**
  - 必须将"我的数据"四个色块升级为万词王风格的顶部横向统计栏，展示"见、学、记"三个核心指标
  - 必须使用更大的数字和更清晰的视觉层次，提升视觉冲击力
  - 必须实现点击穿透功能，点击统计栏区域跳转至 `LifelongWordListView`（Phase 6 实现），使用适当的点击区域和视觉反馈
  - 数据来源：从 `LifelongWordService` 获取统计数据（如果 Phase 6 已完成），否则使用 `LearningStatisticsService`

1. **重构统计栏 UI:** 将"我的数据"四个色块升级为万词王风格的顶部横向统计栏，展示"见、学、记"三个核心指标，使用更大的数字和更清晰的视觉层次。
2. **实现点击跳转:** 实现点击穿透功能，点击统计栏区域跳转至 `LifelongWordListView`（Phase 6 实现），使用适当的点击区域和视觉反馈。

### Phase 5 依赖关系

- Task 5.1, 5.2, 5.3 可以并行执行
- Phase 5 依赖 Phase 2, Phase 3 的输出（需要核心功能完成）

---

## Phase 6: 终身词库功能 - Agent_DatabaseArchitect, Agent_ServiceDeveloper_Core, Agent_UIDesigner

### 目标
实现终身词库数据模型、服务层和 UI，建立完整的数据闭环。

### 任务列表

### Task 6.1 – 实现 `LifelongWordService` 服务类 │ Agent_ServiceDeveloper_Core

- **Objective:** 创建终身词库服务类，实现自动采集、CRUD 操作和聚合查询功能，建立完整的数据闭环，确保所有学习行为实时注入终身词库。
- **Output:**
  - 新建的 `WordApp/Services/LifelongWordService.swift` 文件，包含完整的服务类实现
  - `upsertLifelongWord(wordId:source:status:)` 方法（自动采集，实现 upsert 逻辑）
  - CRUD 方法：`updateLifelongWord(_:)`, `deleteLifelongWord(_:)`, `resetLifelongWord(_:)`
  - 聚合查询方法：`getLifelongWordsByDate()` 按日期分组查询
  - 更新后的 `UserFeedbackService` 和 `WordRepository`，包含 Hook 调用
- **Guidance:**
  - 必须实现 `upsertLifelongWord` 方法，确保一个单词在多个任务中出现时，此表仅保留一条记录，但会累加 `interaction_count`
  - 必须在 `UserFeedbackService.saveFeedback()` 方法中添加 Hook，自动调用 `LifelongWordService.upsertLifelongWord()`，确保所有学习行为实时注入终身词库
  - 必须在搜索单词和手动添加单词时，也调用 `upsertLifelongWord()` 方法，在 `WordRepository` 的搜索方法中添加 Hook
  - 必须使用 `ObservableObject` 和 `@Published` 实现状态同步，支持实时刷新
  - Depends on: Phase 1 的输出（需要 `lifelong_words` 表）

1. **创建服务类:** 创建 `LifelongWordService.swift` 文件，实现 `upsertLifelongWord(wordId:source:status:)` 方法（自动采集，实现 upsert 逻辑），实现 CRUD 支持：`updateLifelongWord(_:)`, `deleteLifelongWord(_:)`, `resetLifelongWord(_:)`，实现聚合查询：`getLifelongWordsByDate()` 按日期分组查询。
2. **添加学习行为 Hook:** 在 `UserFeedbackService` 中添加 Hook，在 `saveFeedback()` 方法中自动调用 `LifelongWordService.upsertLifelongWord()`，确保所有学习行为实时注入终身词库。
3. **添加搜索和添加 Hook:** 在搜索单词和手动添加单词时，也调用 `upsertLifelongWord()` 方法，在 `WordRepository` 的搜索方法中添加 Hook，在手动添加单词的功能中添加 Hook。

### Task 6.2 – 实现 `LifelongWordListView` 明细页 │ Agent_UIDesigner

- **Objective:** 创建终身词库明细页，展示"见过/学过/记住"的统计数据和按日期倒序排列的单词流，支持编辑、重置、删除和搜索功能。
- **Output:**
  - 新建的 `WordApp/Views/LifelongWordListView.swift` 文件，包含完整的明细页视图
  - 顶部统计区域，展示"见过/学过/记住"的巨型数字
  - 按日期倒序排列的单词流列表
  - 操作功能：编辑、重置、删除和搜索
- **Guidance:**
  - 必须顶部展示"见过/学过/记住"的巨型数字，使用视觉冲击力强的设计
  - 必须下方按日期倒序排列的单词流，使用分组显示（按日期分组）
  - 必须实现右键或侧滑支持：编辑详细信息、重置该词记忆进度、从终身词库彻底删除
  - 必须实现搜索功能，支持在终身词库内进行二次检索，搜索响应快速
  - 必须参考万词王风格，使用现代化设计，确保列表滚动流畅
  - Depends on: Task 6.1 的输出（需要 `LifelongWordService`）- by Agent_ServiceDeveloper_Core

1. **创建明细页视图:** 创建 `LifelongWordListView.swift` 文件，顶部展示"见过/学过/记住"的巨型数字，下方是按日期倒序排列的单词流。
2. **实现操作功能:** 实现右键或侧滑支持：编辑详细信息、重置该词记忆进度、从终身词库彻底删除，实现搜索功能，支持在终身词库内进行二次检索。
3. **优化 UI 体验:** 优化 UI 布局和交互体验，参考万词王风格，使用现代化设计，确保列表滚动流畅，搜索响应快速。

### Task 6.3 – 集成终身词库到统计面板 │ Agent_UIDesigner

- **Objective:** 将终身词库数据集成到统计面板，实现实时显示"见过/学过/记住"的数量，确保学习后统计面板立即更新。
- **Output:**
  - 更新后的 `WordApp/Views/StudyDashboardView.swift`，使用 `LifelongWordService` 的数据
  - 实时刷新机制，使用 `@Published` 或 `Combine` 实现状态同步
- **Guidance:**
  - 必须在 `StudyDashboardView` 的统计栏中，使用 `LifelongWordService` 的数据，实时显示"见过/学过/记住"的数量
  - 必须使用 `@Published` 或 `Combine` 实现实时刷新，确保学习后统计面板立即更新
  - 必须在 `LifelongWordService` 中使用 `ObservableObject` 和 `@Published`，在 `StudyDashboardView` 中监听数据变化
  - 必须确保数据更新及时，用户体验流畅
  - Depends on: Task 6.1, 6.2 的输出 - by Agent_ServiceDeveloper_Core

1. **集成数据源:** 在 `StudyDashboardView` 的统计栏中，使用 `LifelongWordService` 的数据，实时显示"见过/学过/记住"的数量，使用 `@Published` 或 `Combine` 实现实时刷新。
2. **实现状态同步:** 确保学习后，统计面板立即更新，在 `LifelongWordService` 中使用 `ObservableObject` 和 `@Published`，在 `StudyDashboardView` 中监听数据变化。

### Phase 6 依赖关系

- Task 6.1 依赖 Phase 1 的输出（需要 `lifelong_words` 表）
- Task 6.2 依赖 Task 6.1 的输出（需要 `LifelongWordService`）- by Agent_ServiceDeveloper_Core
- Task 6.3 依赖 Task 6.1, 6.2 的输出 - by Agent_ServiceDeveloper_Core
- Phase 6 依赖 Phase 1 的输出（需要数据库 Schema 升级完成）

---

## Phase 7: 学习流程优化 - Agent_ServiceDeveloper_LearningQueue, Agent_UIDesigner

### 目标
实现任务感知、进度闭环、快捷键支持，优化学习体验。

### 任务列表

### Task 7.1 – 实现任务感知的学习流程 │ Agent_ServiceDeveloper_LearningQueue

- **Objective:** 实现任务感知的学习流程，使 `LearningView` 由 `taskId` 驱动，根据用户点击的"背新词"或"复习"自动过滤队列内容，实现进度闭环。
- **Output:**
  - 更新后的 `WordApp/Views/LearningView.swift`，包含任务感知逻辑
  - 更新后的 `WordApp/Services/LearningTaskService.swift`，包含 `updateProgress(taskId:increment:)` 方法
  - 单元测试文件，验证任务感知逻辑正确性
- **Guidance:**
  - 必须修改 `LearningView`，使其由 `taskId` 驱动，进入学习时根据用户点击的是"背新词"还是"复习"，自动过滤队列内容
  - 必须使用 `LearningQueueService.generateLearningQueue(taskId:newGoal:reviewGoal:)` 方法生成队列
  - 必须实现进度闭环，每确认一个新词，实时更新 `learning_tasks.current_progress`，在 `LearningView` 中调用 `LearningTaskService.updateProgress(taskId:increment:)` 方法
  - 必须添加单元测试，测试不同任务的学习流程，验证进度更新正确
  - Depends on: Phase 2, Phase 3 的输出（需要核心功能完成）

1. **实现任务感知:** 修改 `LearningView`，使其由 `taskId` 驱动，进入学习时根据用户点击的是"背新词"还是"复习"，自动过滤队列内容，使用 `LearningQueueService.generateLearningQueue(taskId:newGoal:reviewGoal:)` 方法。
2. **实现进度闭环:** 实现进度闭环，每确认一个新词，实时更新 `learning_tasks.current_progress`，在 `LearningView` 中调用 `LearningTaskService.updateProgress(taskId:increment:)` 方法。
3. **添加单元测试:** 添加单元测试验证任务感知逻辑，测试不同任务的学习流程，验证进度更新正确。

### Task 7.2 – 实现学习顺序配置功能 │ Agent_ServiceDeveloper_LearningQueue

- **Objective:** 实现学习顺序配置功能，支持按词频排序、随机打乱、字母顺序等多种学习顺序，允许用户在任务配置中选择学习顺序。
- **Output:**
  - 更新后的 `WordApp/Services/LearningQueueService.swift`，包含学习顺序逻辑
  - 更新后的任务配置界面，包含学习顺序选择器
  - 学习队列生成时应用学习顺序配置
- **Guidance:**
  - 必须在 `LearningQueueService` 中实现学习顺序逻辑，支持 `recommended`（按词频排序，默认）、`random`（随机打乱）、`alphabetical_asc/desc`（字母顺序）
  - 必须在任务配置界面添加学习顺序选择器，允许用户选择学习顺序，保存到 `LearningTask.learningOrder` 字段
  - 必须在生成学习队列时，根据 `LearningTask.learningOrder` 的值，对单词进行排序或打乱
  - 必须确保学习顺序配置立即生效，无需重启应用
  - Depends on: Phase 1 的输出（需要 `learning_tasks` 表包含 `learning_order` 字段）

1. **实现排序逻辑:** 在 `LearningQueueService` 中实现学习顺序逻辑，支持 `recommended`（按词频排序，默认）、`random`（随机打乱）、`alphabetical_asc/desc`（字母顺序）。
2. **添加配置界面:** 在任务配置界面添加学习顺序选择器，允许用户选择学习顺序，保存到 `LearningTask.learningOrder` 字段。
3. **应用配置:** 在生成学习队列时，根据 `LearningTask.learningOrder` 的值，对单词进行排序或打乱。

### Task 7.3 – 实现快捷键与焦点管理 │ Agent_UIDesigner

- **Objective:** 实现键盘快捷键和焦点管理，提升学习体验，支持快速操作（翻转卡片、切换卡片、选择反馈等），确保快捷键立即生效。
- **Output:**
  - 更新后的 `WordApp/Views/LearningView.swift`，包含完整的键盘快捷键支持
  - 焦点管理逻辑，确保学习界面获得焦点后快捷键立即生效
  - 快捷键提示（可选），帮助用户了解可用的快捷键
- **Guidance:**
  - 必须在 `LearningView` 中实现键盘快捷键，强制按钮绑定 `.keyboardShortcut("1", modifiers: [])` 等，实现空格键翻转卡片、左右箭头切换卡片等快捷键
  - 必须在 `onAppear` 时通过 `makeFirstResponder` 确保键盘焦点处于学习区域，使用 `NSWindow.makeFirstResponder()` 方法，确保学习界面获得焦点后，快捷键立即生效
  - 可以添加快捷键提示（可选），在 UI 中显示快捷键提示，确保用户了解可用的快捷键
  - 必须确保快捷键响应及时，不影响用户体验

1. **实现快捷键:** 在 `LearningView` 中实现键盘快捷键，强制按钮绑定 `.keyboardShortcut("1", modifiers: [])` 等，实现空格键翻转卡片、左右箭头切换卡片等快捷键。
2. **实现焦点管理:** 在 `onAppear` 时通过 `makeFirstResponder` 确保键盘焦点处于学习区域，使用 `NSWindow.makeFirstResponder()` 方法，确保学习界面获得焦点后，快捷键立即生效。
3. **添加快捷键提示:** 添加快捷键提示（可选），在 UI 中显示快捷键提示，确保用户了解可用的快捷键。

### Phase 7 依赖关系

- Task 7.1, 7.2, 7.3 可以并行执行
- Phase 7 依赖 Phase 2, Phase 3 的输出（需要核心功能完成）

---

## 总结

### 项目统计

- **总阶段数**: 8 个
- **总任务数**: 31 个
- **Implementation Agent 数量**: 5 个
  - Agent_DatabaseArchitect: 6 个任务
  - Agent_AlgorithmEngineer: 3 个任务
  - Agent_ServiceDeveloper_LearningQueue: 5 个任务
  - Agent_ServiceDeveloper_Core: 8 个任务
  - Agent_UIDesigner: 9 个任务

### 跨阶段依赖

- Phase 2, 3, 4, 6 依赖 Phase 1 的输出（数据库 Schema 升级）- by Agent_DatabaseArchitect
- Phase 5, 7 依赖 Phase 2, Phase 3 的输出（核心功能完成）- by Agent_ServiceDeveloper_LearningQueue, Agent_AlgorithmEngineer

### 优先级排序

- **P0 - 高优先级**: Phase 1（数据库架构升级）、Phase 2（核心 Bug 修复）、Phase 3（记忆算法持久化）
- **P1 - 高优先级**: Phase 4（打卡系统重构）
- **P2 - 中优先级**: Phase 5（看板 UI 升级）、Phase 6（终身词库功能）
- **P3 - 低优先级**: Phase 7（学习流程优化）、Phase 8（统计模块开发）

---

## Phase 8: 统计模块开发 - Agent_UIDesigner, Agent_ServiceDeveloper_Core

### 目标
构建"多维学习洞察面板"，实现数据可视化、统计分析和智能预测功能。

### 任务列表

### Task 8.1 – 实现顶层统计摘要 │ Agent_ServiceDeveloper_Core

- **Objective:** 实现统计模块的顶层统计摘要，展示四个核心指标（终身词数、记忆健康度、总学习时长、平均正确率），提供数据聚合逻辑和实时更新机制。
- **Output:**
  - 新建的 `WordApp/ViewModels/StatisticsViewModel.swift` 文件，包含完整的数据聚合逻辑
  - 更新后的 `WordApp/Views/StatisticsView.swift`，包含四个核心指标卡片
  - 数据绑定和实时更新机制
- **Guidance:**
  - 必须实现数据聚合逻辑，从 SQLite 数据库查询统计数据：`getLifelongWordCount()`（从 `lifelong_words` 表统计总数）、`getMemoryHealthScore()`（计算已掌握单词占总学习词数的百分比）、`getTotalStudyDuration()`（累加所有学习记录的时间）、`getAverageAccuracy()`（基于 feedback 的 known/total 比例）
  - 必须在 `StatisticsView.swift` 中实现四个核心指标卡片：【终身词数】、【记忆健康度】（显示百分比）、【总学习时长】（格式化显示）、【平均正确率】（显示百分比）
  - 必须使用 `GlassCardView` 组件，参考 `StudyDashboardView` 的卡片风格，保持 UI 一致性
  - 必须使用 `@StateObject` 绑定 `StatisticsViewModel`，实现数据刷新逻辑
  - Depends on: Phase 1 的输出（需要数据库表存在）

1. **创建 ViewModel:** 创建 `StatisticsViewModel.swift` 文件，实现数据聚合逻辑，从 SQLite 数据库查询统计数据，实现所有统计方法。
2. **实现统计卡片:** 在 `StatisticsView.swift` 中实现四个核心指标卡片，使用 `GlassCardView` 组件，参考 `StudyDashboardView` 的卡片风格。
3. **实现数据绑定:** 实现数据绑定和实时更新，使用 `@StateObject` 绑定 `StatisticsViewModel`，实现数据刷新逻辑。

### Task 8.2 – 实现记忆状态分布图 │ Agent_UIDesigner

- **Objective:** 使用 `SwiftUI.Charts` 创建记忆状态分布圆环图，展示单词在不同记忆阶段（未开始、熟悉中、巩固中、已掌握）的分布情况，使用蓝色到绿色的渐变配色。
- **Output:**
  - 更新后的 `StatisticsViewModel.swift`，包含 `getMemoryStageDistribution()` 方法
  - 更新后的 `StatisticsView.swift`，包含记忆状态分布圆环图
  - 平滑的入场动画效果
- **Guidance:**
  - 必须在 `StatisticsViewModel` 中实现 `getMemoryStageDistribution()` 方法，状态分类：未开始 (New, familiarityLevel=0), 熟悉中 (level 1-2), 巩固中 (level 3-4), 已掌握 (level 5)，从 `word_learning_records` 表查询数据
  - 必须在 `StatisticsView` 中使用 `SwiftUI.Charts` 创建圆环图（Donut Chart），使用 `Chart` 和 `SectorMark` 创建，配色方案使用蓝色到绿色的渐变
  - 必须添加图例说明各个状态的含义，确保用户理解图表内容
  - 必须实现平滑的入场动画，使用 `.animation()` 修饰符，实现图表数据的渐入动画效果
  - Depends on: Task 8.1 的输出（需要 `StatisticsViewModel`）

1. **实现数据聚合:** 在 `StatisticsViewModel` 中实现记忆状态数据聚合，实现 `getMemoryStageDistribution()` 方法，从 `word_learning_records` 表查询数据。
2. **创建圆环图:** 在 `StatisticsView` 中使用 `SwiftUI.Charts` 创建圆环图（Donut Chart），使用 `Chart` 和 `SectorMark`，配色方案使用蓝色到绿色的渐变，添加图例说明。
3. **实现动画:** 实现平滑的入场动画，使用 `.animation()` 修饰符，实现图表数据的渐入动画效果。

### Task 8.3 – 实现学习活动热力图与趋势 │ Agent_UIDesigner, Agent_ServiceDeveloper_Core

- **Objective:** 实现学习活动趋势图和热力图，展示最近 14 天的每日单词产出（新学词数和复习词数），使用折线图和热力图可视化学习活动密度。
- **Output:**
  - 更新后的 `StatisticsViewModel.swift`，包含 `getActivityTrends(days:)` 方法
  - 更新后的 `StatisticsView.swift`，包含折线图和热力图
  - 数据可视化组件，支持最近 14 天的学习活动展示
- **Guidance:**
  - 必须在 `StatisticsViewModel` 中实现 `getActivityTrends(days:)` 方法（最近 14 天），从 `daily_learning_records` 表查询每日新学词数和复习词数，返回日期和对应的数据点
  - 必须在 `StatisticsView` 中使用 `SwiftUI.Charts` 创建组合图表，蓝色柱状图表示新学词数，橙色折线表示复习词数，添加 X 轴（日期）和 Y 轴（数量）标签
  - 必须实现学习活动热力图，参考 GitHub 贡献图的设计，使用颜色深浅表示学习密度，展示最近 14 天的学习活动热力图
  - 必须确保图表响应式，在不同窗口大小下正常显示
  - Depends on: Task 8.1 的输出（需要 `StatisticsViewModel`）

1. **实现趋势数据聚合:** 在 `StatisticsViewModel` 中实现趋势数据聚合，实现 `getActivityTrends(days:)` 方法（最近 14 天），从 `daily_learning_records` 表查询每日新学词数和复习词数。
2. **创建折线图:** 在 `StatisticsView` 中创建折线图展示趋势，使用 `SwiftUI.Charts` 创建组合图表，蓝色柱状图表示新学词数，橙色折线表示复习词数。
3. **实现热力图:** 实现学习活动热力图，参考 GitHub 贡献图的设计，使用颜色深浅表示学习密度，展示最近 14 天的学习活动热力图。

### Task 8.4 – 实现智能复习预测 │ Agent_ServiceDeveloper_Core

- **Objective:** 实现智能复习预测功能，基于 `word_learning_records.next_review_time` 字段聚合，展示未来 7 天每日待复习单词的预测数量，帮助用户提前感知复习压力。
- **Output:**
  - 更新后的 `StatisticsViewModel.swift`，包含 `getReviewForecast(days:)` 方法
  - 更新后的 `StatisticsView.swift`，包含复习预测卡片和可视化展示
- **Guidance:**
  - 必须在 `StatisticsViewModel` 中实现 `getReviewForecast(days:)` 方法（未来 7 天），基于 `word_learning_records.next_review_time` 字段聚合，按日期分组统计每日待复习单词数量
  - 必须在 `StatisticsView` 中创建预测卡片，显示未来 7 天的每日待复习单词数量，使用可视化方式（如柱状图或列表）展示预测数据
  - 必须添加提示信息，帮助用户提前感知复习压力，例如"明天需要复习 50 个单词"
  - 必须确保预测数据准确，基于 SM-2 算法的 `next_review_time` 字段
  - Depends on: Phase 1, Phase 3 的输出（需要 `word_learning_records` 表包含 SM-2 字段，且 SM-2 算法已持久化）

1. **实现预测逻辑:** 在 `StatisticsViewModel` 中实现复习预测逻辑，实现 `getReviewForecast(days:)` 方法（未来 7 天），基于 `word_learning_records.next_review_time` 字段聚合，按日期分组统计每日待复习单词数量。
2. **展示预测数据:** 在 `StatisticsView` 中展示复习预测，创建预测卡片，显示未来 7 天的每日待复习单词数量，使用可视化方式（如柱状图或列表）展示预测数据，添加提示信息。

### Task 8.5 – 实现攻克榜单 │ Agent_UIDesigner, Agent_ServiceDeveloper_Core

- **Objective:** 实现攻克榜单功能，展示前 10 个最难记忆词（`feedback_type='unknown'` 频次最高的词），支持点击跳转到单词详情页，帮助用户识别和强化学习难点。
- **Output:**
  - 更新后的 `StatisticsViewModel.swift`，包含 `getTopDifficultWords(limit:)` 方法
  - 更新后的 `StatisticsView.swift`，包含攻克榜单卡片和列表
  - 点击跳转功能，支持跳转到 `WordDetailView`
- **Guidance:**
  - 必须在 `StatisticsViewModel` 中实现 `getTopDifficultWords(limit:)` 方法（前 10 个），从 `user_feedback` 表查询 `feedback_type='unknown'` 频次最高的词，返回单词列表和失败次数
  - 必须在 `StatisticsView` 中创建榜单卡片，显示前 10 个最难记忆词，显示单词、失败次数、难度等级
  - 必须实现点击跳转功能，点击单词跳转到 `WordDetailView`，提供快速访问单词详情的功能
  - 必须使用现代化列表设计，添加排名标识和视觉反馈，提升用户体验
  - Depends on: Phase 1 的输出（需要 `user_feedback` 表）

1. **实现查询逻辑:** 在 `StatisticsViewModel` 中实现最难记忆词查询，实现 `getTopDifficultWords(limit:)` 方法（前 10 个），从 `user_feedback` 表查询 `feedback_type='unknown'` 频次最高的词。
2. **展示榜单:** 在 `StatisticsView` 中展示攻克榜单，创建榜单卡片，显示前 10 个最难记忆词，显示单词、失败次数、难度等级，实现点击跳转功能。
3. **优化 UI 设计:** 优化榜单 UI 设计，使用现代化列表设计，添加排名标识和视觉反馈。

### Task 8.6 – 实现整体 UI 集成和优化 │ Agent_UIDesigner

- **Objective:** 整合所有统计组件，创建完整的 `StatisticsView`，实现响应式布局、背景渐变一致性和平滑入场动画，确保视觉风格统一和用户体验流畅。
- **Output:**
  - 完整的 `WordApp/Views/StatisticsView.swift` 文件，包含所有统计组件
  - 响应式布局，支持不同窗口大小
  - 背景 MeshGradient 渐变一致性
  - 所有图表的平滑入场动画
- **Guidance:**
  - 必须创建完整的 `StatisticsView.swift` 文件，整合所有统计组件（摘要、图表、预测、榜单），使用响应式布局，确保在不同窗口大小下正常显示
  - 必须遵循"现代化布局设计规范 v1.2.0"，使用 `GlassCardView` 等组件，保持 UI 一致性
  - 必须实现背景 MeshGradient 渐变一致性，使用与 `StudyDashboardView` 一致的背景渐变，确保视觉风格统一
  - 必须实现所有图表的平滑入场动画，为所有图表添加 `.animation()` 修饰符，实现数据加载时的渐入效果
  - Depends on: Task 8.1-8.5 的输出（需要所有组件完成）

1. **整合所有组件:** 创建完整的 `StatisticsView.swift` 文件，整合所有统计组件（摘要、图表、预测、榜单），使用响应式布局，确保在不同窗口大小下正常显示，遵循"现代化布局设计规范 v1.2.0"。
2. **实现背景一致性:** 实现背景 MeshGradient 渐变一致性，使用与 `StudyDashboardView` 一致的背景渐变，确保视觉风格统一。
3. **实现动画效果:** 实现所有图表的平滑入场动画，为所有图表添加 `.animation()` 修饰符，实现数据加载时的渐入效果。

### Phase 8 依赖关系

- Task 8.1 依赖 Phase 1 的输出（需要数据库表存在）
- Task 8.2 依赖 Task 8.1 的输出（需要 `StatisticsViewModel`）
- Task 8.3 依赖 Task 8.1 的输出（需要 `StatisticsViewModel`）
- Task 8.4 依赖 Phase 1, Phase 3 的输出（需要 `word_learning_records` 表和 SM-2 字段）
- Task 8.5 依赖 Phase 1 的输出（需要 `user_feedback` 表）
- Task 8.6 依赖 Task 8.1-8.5 的输出（需要所有组件完成）
- Phase 8 依赖 Phase 1, Phase 3 的输出（需要数据库 Schema 和 SM-2 算法完成）

---

### 更新后的项目统计

- **总阶段数**: 8 个
- **总任务数**: 31 个
- **Implementation Agent 数量**: 5 个
  - Agent_DatabaseArchitect: 6 个任务
  - Agent_AlgorithmEngineer: 3 个任务
  - Agent_ServiceDeveloper_LearningQueue: 5 个任务
  - Agent_ServiceDeveloper_Core: 8 个任务（新增 3 个）
  - Agent_UIDesigner: 9 个任务（新增 3 个）

