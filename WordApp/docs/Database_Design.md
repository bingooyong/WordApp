# WordApp 数据库设计文档

## 概述

本文档描述了 WordApp 的 SQLite 数据库结构设计，包括所有表、字段、索引、外键关系以及对应的 Swift 数据模型。

**数据库版本**: 10  
**最后更新**: 2024-01-15

---

## 数据库版本历史

| 版本 | 说明 | 新增表/字段 |
|------|------|------------|
| 1-5 | 基础功能 | words, tags, word_tags, user_feedback, decks, word_decks |
| 6 | 学习任务管理 | learning_tasks |
| 7 | 学习记录和复习轮次 | word_learning_records, review_rounds |
| 8 | 用户和打卡系统 | user_profiles, daily_learning_records, check_in_records, reminder_settings |
| 9 | 多用户扩展 | 为 learning_tasks, daily_learning_records, check_in_records, word_learning_records 添加 user_id 字段 |
| 10 | 词性含义优化 | 为 words 表添加 pos_meanings 字段 |

---

## 表结构

### 1. schema_version（版本管理表）

用于跟踪数据库版本，支持迁移管理。

| 字段名 | 类型 | 约束 | 说明 |
|--------|------|------|------|
| version | INTEGER | PRIMARY KEY | 数据库版本号 |

---

### 2. words（单词表）

存储所有单词的基本信息。

| 字段名 | 类型 | 约束 | 说明 |
|--------|------|------|------|
| id | INTEGER | PRIMARY KEY AUTOINCREMENT | 单词 ID |
| word | TEXT | UNIQUE, NOT NULL | 单词（小写） |
| frequency | INTEGER | NOT NULL | 出现频率 |
| pos | TEXT | NULL | 词性数组（JSON 格式，向后兼容） |
| meanings | TEXT | NULL | 中文释义数组（JSON 格式，向后兼容） |
| pos_meanings | TEXT | NULL | 按词性分组的含义字典（JSON 格式，推荐使用） |
| phonetic | TEXT | NULL | 音标 |
| examples | TEXT | NULL | 例句数组（JSON 格式） |
| is_mastered | INTEGER | DEFAULT 0 | 是否已掌握（0=false, 1=true） |
| created_at | TEXT | NOT NULL | 创建时间（ISO 8601） |
| updated_at | TEXT | NOT NULL | 更新时间（ISO 8601） |

**索引**:
- `is_mastered` (单列索引)

**对应 Swift 模型**: `Word`

---

### 3. tags（标签类型表）

存储标签类型定义。

| 字段名 | 类型 | 约束 | 说明 |
|--------|------|------|------|
| id | INTEGER | PRIMARY KEY AUTOINCREMENT | 标签类型 ID |
| name | TEXT | NOT NULL | 标签名称 |
| type | TEXT | UNIQUE, NOT NULL | 标签类型（如 "year", "question_type"） |
| description | TEXT | NULL | 标签描述 |

**初始标签类型**:
- `year`: 单词出现的年份
- `question_type`: 单词出现的题型（阅读、翻译、完型填空等）
- `difficulty`: 单词难度等级
- `is_high_frequency`: 是否为高频词

---

### 4. word_tags（单词标签关联表）

多对多关系表，关联单词和标签。

| 字段名 | 类型 | 约束 | 说明 |
|--------|------|------|------|
| word_id | INTEGER | NOT NULL, FK → words.id | 单词 ID |
| tag_id | INTEGER | NOT NULL, FK → tags.id | 标签类型 ID |
| value | TEXT | NOT NULL | 标签值（字符串形式） |

**主键**: (word_id, tag_id, value)  
**外键**:
- `word_id` → `words.id` (CASCADE DELETE)
- `tag_id` → `tags.id` (CASCADE DELETE)

**索引**:
- (word_id, tag_id) (复合索引)
- (tag_id, value) (复合索引)
- word_id (单列索引)
- tag_id (单列索引)

---

### 5. user_feedback（用户反馈表）

存储用户对单词的自评反馈。

| 字段名 | 类型 | 约束 | 说明 |
|--------|------|------|------|
| id | INTEGER | PRIMARY KEY AUTOINCREMENT | 反馈 ID |
| word_id | INTEGER | NOT NULL, FK → words.id | 单词 ID |
| feedback_type | TEXT | NOT NULL | 反馈类型（"known", "fuzzy", "unknown"） |
| timestamp | TEXT | NOT NULL | 时间戳（ISO 8601） |
| created_at | TEXT | NOT NULL | 创建时间（ISO 8601） |

**外键**:
- `word_id` → `words.id` (CASCADE DELETE)

**索引**:
- word_id (单列索引)
- timestamp (单列索引)

**对应 Swift 模型**: `UserFeedback`

---

### 6. decks（词书表）

存储词书信息。

| 字段名 | 类型 | 约束 | 说明 |
|--------|------|------|------|
| id | INTEGER | PRIMARY KEY AUTOINCREMENT | 词书 ID |
| name | TEXT | NOT NULL | 词书名称 |
| description | TEXT | NULL | 词书描述 |
| is_auto_generated | INTEGER | DEFAULT 0 | 是否自动生成（0=false, 1=true） |
| created_at | TEXT | NOT NULL | 创建时间（ISO 8601） |

**对应 Swift 模型**: `Deck`

---

### 7. word_decks（单词-词书关联表）

多对多关系表，关联单词和词书。

| 字段名 | 类型 | 约束 | 说明 |
|--------|------|------|------|
| word_id | INTEGER | NOT NULL, FK → words.id | 单词 ID |
| deck_id | INTEGER | NOT NULL, FK → decks.id | 词书 ID |

**主键**: (word_id, deck_id)  
**外键**:
- `word_id` → `words.id` (CASCADE DELETE)
- `deck_id` → `decks.id` (CASCADE DELETE)

**索引**:
- deck_id (单列索引)
- word_id (单列索引)

---

### 8. learning_tasks（学习任务表）

存储基于词书的学习任务。

| 字段名 | 类型 | 约束 | 说明 |
|--------|------|------|------|
| id | INTEGER | PRIMARY KEY AUTOINCREMENT | 任务 ID |
| deck_id | INTEGER | NOT NULL, FK → decks.id | 词书 ID |
| daily_new_word_goal | INTEGER | NOT NULL | 每日新词目标 |
| daily_review_goal | INTEGER | NOT NULL | 每日复习目标 |
| daily_review_limit | INTEGER | NULL | 每日复习上限（可选） |
| start_date | TEXT | NOT NULL | 开始日期（ISO 8601，YYYY-MM-DD） |
| current_progress | INTEGER | DEFAULT 0 | 当前进度（已背单词数量） |
| total_words | INTEGER | NOT NULL | 总单词数量 |
| is_active | INTEGER | DEFAULT 0 | 是否激活（0=false, 1=true） |
| created_at | TEXT | NOT NULL | 创建时间（ISO 8601） |
| updated_at | TEXT | NOT NULL | 更新时间（ISO 8601） |
| user_id | INTEGER | NULL, FK → user_profiles.id | 用户 ID（多用户扩展） |

**外键**:
- `deck_id` → `decks.id` (CASCADE DELETE)
- `user_id` → `user_profiles.id` (可选)

**索引**:
- deck_id (单列索引)
- is_active (单列索引)
- user_id (单列索引)

**对应 Swift 模型**: `LearningTask`

---

### 9. word_learning_records（单词学习记录表）

追踪每个单词在特定词书中的学习状态。

| 字段名 | 类型 | 约束 | 说明 |
|--------|------|------|------|
| id | INTEGER | PRIMARY KEY AUTOINCREMENT | 记录 ID |
| word_id | INTEGER | NOT NULL, FK → words.id | 单词 ID |
| deck_id | INTEGER | NOT NULL, FK → decks.id | 词书 ID |
| familiarity_level | INTEGER | DEFAULT 0 | 熟悉度等级（0-5） |
| memory_level | INTEGER | DEFAULT 0 | 记忆度（0-100） |
| last_reviewed_at | TEXT | NULL | 最后复习时间（ISO 8601） |
| review_count | INTEGER | DEFAULT 0 | 复习次数 |
| is_mastered | INTEGER | DEFAULT 0 | 是否已掌握（0=false, 1=true） |
| created_at | TEXT | NOT NULL | 创建时间（ISO 8601） |
| updated_at | TEXT | NOT NULL | 更新时间（ISO 8601） |
| user_id | INTEGER | NULL, FK → user_profiles.id | 用户 ID（多用户扩展） |

**外键**:
- `word_id` → `words.id` (CASCADE DELETE)
- `deck_id` → `decks.id` (CASCADE DELETE)
- `user_id` → `user_profiles.id` (可选)

**索引**:
- (word_id, deck_id) (复合索引)
- (deck_id, familiarity_level) (复合索引)
- (deck_id, memory_level) (复合索引)
- user_id (单列索引)

**对应 Swift 模型**: `WordLearningRecord`

---

### 10. review_rounds（复习轮次表）

存储每日复习轮次信息。

| 字段名 | 类型 | 约束 | 说明 |
|--------|------|------|------|
| id | INTEGER | PRIMARY KEY AUTOINCREMENT | 轮次 ID |
| task_id | INTEGER | NOT NULL, FK → learning_tasks.id | 学习任务 ID |
| round_number | INTEGER | NOT NULL | 轮次编号（1, 2, 3...） |
| word_ids | TEXT | NOT NULL | 单词 ID 列表（JSON 格式） |
| completed_count | INTEGER | DEFAULT 0 | 已完成数量 |
| target_count | INTEGER | DEFAULT 50 | 目标数量 |
| started_at | TEXT | NULL | 开始时间（ISO 8601） |
| completed_at | TEXT | NULL | 完成时间（ISO 8601） |
| created_at | TEXT | NOT NULL | 创建时间（ISO 8601） |
| updated_at | TEXT | NOT NULL | 更新时间（ISO 8601） |

**外键**:
- `task_id` → `learning_tasks.id` (CASCADE DELETE)

**索引**:
- (task_id, round_number) (复合索引)

**对应 Swift 模型**: `ReviewRound`

---

### 11. user_profiles（用户信息表）

存储用户基本信息。

| 字段名 | 类型 | 约束 | 说明 |
|--------|------|------|------|
| id | INTEGER | PRIMARY KEY AUTOINCREMENT | 用户 ID（主键，作为用户标识） |
| username | TEXT | NOT NULL | 用户名 |
| avatar | TEXT | NULL | 头像路径或 URL |
| email | TEXT | NULL | 邮箱 |
| created_at | TEXT | NOT NULL | 创建时间（ISO 8601） |
| updated_at | TEXT | NOT NULL | 更新时间（ISO 8601） |

**索引**:
- username (单列索引)

**对应 Swift 模型**: `UserProfile`

**注意**: `id` 字段就是用户标识，其他表通过 `user_id` 字段关联到此表的 `id`。

---

### 12. daily_learning_records（每日学习记录表）

追踪每天的学习数据。

| 字段名 | 类型 | 约束 | 说明 |
|--------|------|------|------|
| id | INTEGER | PRIMARY KEY AUTOINCREMENT | 记录 ID |
| date | TEXT | NOT NULL | 日期（ISO 8601，YYYY-MM-DD） |
| task_id | INTEGER | NOT NULL, FK → learning_tasks.id | 学习任务 ID |
| new_word_count | INTEGER | DEFAULT 0 | 新学单词数量 |
| review_word_count | INTEGER | DEFAULT 0 | 复习单词数量 |
| study_duration | INTEGER | DEFAULT 0 | 学习时长（分钟） |
| is_checked_in | INTEGER | DEFAULT 0 | 是否已打卡（0=false, 1=true） |
| achievements | TEXT | DEFAULT "[]" | 成就列表（JSON 格式） |
| created_at | TEXT | NOT NULL | 创建时间（ISO 8601） |
| updated_at | TEXT | NOT NULL | 更新时间（ISO 8601） |
| user_id | INTEGER | NULL, FK → user_profiles.id | 用户 ID（多用户扩展） |

**外键**:
- `task_id` → `learning_tasks.id` (CASCADE DELETE)
- `user_id` → `user_profiles.id` (可选)

**索引**:
- (date, task_id) (复合索引)
- (task_id, date) (复合索引)
- user_id (单列索引)

**对应 Swift 模型**: `DailyLearningRecord`

---

### 13. check_in_records（打卡记录表）

存储用户打卡记录。

| 字段名 | 类型 | 约束 | 说明 |
|--------|------|------|------|
| id | INTEGER | PRIMARY KEY AUTOINCREMENT | 记录 ID |
| date | TEXT | NOT NULL | 日期（ISO 8601，YYYY-MM-DD） |
| task_id | INTEGER | NOT NULL, FK → learning_tasks.id | 学习任务 ID |
| is_makeup | INTEGER | DEFAULT 0 | 是否补卡（0=false, 1=true） |
| created_at | TEXT | NOT NULL | 创建时间（ISO 8601） |
| user_id | INTEGER | NULL, FK → user_profiles.id | 用户 ID（多用户扩展） |

**外键**:
- `task_id` → `learning_tasks.id` (CASCADE DELETE)
- `user_id` → `user_profiles.id` (可选)

**索引**:
- (date, task_id) (复合索引)
- (task_id, date) (复合索引)
- user_id (单列索引)

**对应 Swift 模型**: `CheckInRecord`

---

### 14. reminder_settings（提醒设置表）

存储学习提醒配置。

| 字段名 | 类型 | 约束 | 说明 |
|--------|------|------|------|
| id | INTEGER | PRIMARY KEY AUTOINCREMENT | 设置 ID |
| enabled | INTEGER | DEFAULT 0 | 是否启用提醒（0=false, 1=true） |
| reminder_time | TEXT | NOT NULL | 提醒时间（HH:mm 格式，如 "09:00"） |
| reminder_days | TEXT | NOT NULL | 提醒日期（JSON 格式，周一到周日，1-7） |
| user_id | INTEGER | NULL, FK → user_profiles.id | 用户 ID（多用户扩展） |
| created_at | TEXT | NOT NULL | 创建时间（ISO 8601） |
| updated_at | TEXT | NOT NULL | 更新时间（ISO 8601） |

**外键**:
- `user_id` → `user_profiles.id` (可选)

**索引**:
- user_id (单列索引)

**对应 Swift 模型**: `ReminderSettings`

---

## 数据模型映射

### Swift 模型与数据库表的对应关系

| Swift 模型 | 数据库表 | 说明 |
|-----------|----------|------|
| `Word` | `words` | 单词基本信息 |
| `Tag` | `tags` + `word_tags` | 标签类型和关联 |
| `Deck` | `decks` | 词书信息 |
| `UserFeedback` | `user_feedback` | 用户反馈 |
| `LearningTask` | `learning_tasks` | 学习任务 |
| `WordLearningRecord` | `word_learning_records` | 单词学习记录 |
| `ReviewRound` | `review_rounds` | 复习轮次 |
| `UserProfile` | `user_profiles` | 用户信息 |
| `DailyLearningRecord` | `daily_learning_records` | 每日学习记录 |
| `CheckInRecord` | `check_in_records` | 打卡记录 |
| `ReminderSettings` | `reminder_settings` | 提醒设置 |

### 其他 Swift 模型（非数据库表）

以下模型用于业务逻辑，不直接对应数据库表：

- `LearningQueue`: 学习队列（内存数据结构）
- `LearningPlan`: 学习计划（存储在 UserDefaults）
- `LearningStatistics`: 学习统计（计算得出）
- `ReviewPlan`: 复习计划（计算得出）
- `MasteryFilter`: 掌握程度筛选枚举

---

## 表关系图

```
user_profiles (id)
    ├── learning_tasks (user_id)
    ├── daily_learning_records (user_id)
    ├── check_in_records (user_id)
    ├── word_learning_records (user_id)
    └── reminder_settings (user_id)

decks (id)
    ├── learning_tasks (deck_id)
    ├── word_decks (deck_id)
    └── word_learning_records (deck_id)

words (id)
    ├── word_tags (word_id)
    ├── word_decks (word_id)
    ├── user_feedback (word_id)
    └── word_learning_records (word_id)

tags (id)
    └── word_tags (tag_id)

learning_tasks (id)
    ├── review_rounds (task_id)
    ├── daily_learning_records (task_id)
    └── check_in_records (task_id)
```

---

## 字段命名规范

### 数据库字段命名
- 使用 `snake_case`（下划线分隔）
- 布尔值使用 `is_` 前缀，存储为 INTEGER (0/1)
- 外键使用 `_id` 后缀
- 时间字段使用 `_at` 后缀

### Swift 属性命名
- 使用 `camelCase`（驼峰命名）
- 布尔值使用 `is` 前缀
- 通过 `CodingKeys` 映射到数据库字段名

---

## 数据类型映射

| SQLite 类型 | Swift 类型 | 说明 |
|------------|-----------|------|
| INTEGER | Int / Int? | 整数，可选字段使用 Int? |
| TEXT | String / String? | 字符串，可选字段使用 String? |
| INTEGER (0/1) | Bool | 布尔值，存储为 0 或 1 |
| TEXT (JSON) | Array / Dictionary | JSON 格式存储的数组或字典 |

---

## 多用户扩展设计

为支持未来的多用户功能，以下表包含可选的 `user_id` 字段：

- `learning_tasks.user_id`
- `daily_learning_records.user_id`
- `check_in_records.user_id`
- `word_learning_records.user_id`
- `reminder_settings.user_id`

**注意**: 
- `user_profiles.id` 是用户的主标识符
- 其他表的 `user_id` 字段关联到 `user_profiles.id`
- 当前版本中，`user_id` 可以为 NULL（单用户模式）

---

## 索引策略

### 单列索引
- 主键自动创建索引
- 外键字段创建索引以提高 JOIN 性能
- 常用查询字段创建索引（如 `is_mastered`, `is_active`）

### 复合索引
- 多字段查询创建复合索引（如 `(word_id, deck_id)`）
- 排序和筛选组合创建复合索引（如 `(date, task_id)`）

---

## 迁移管理

数据库版本通过 `schema_version` 表管理。迁移逻辑在 `DatabaseService.performMigration()` 中实现。

**迁移原则**:
1. 每个版本只添加新表或新字段，不删除现有结构
2. 使用 `ALTER TABLE` 添加新字段
3. 使用 `CREATE TABLE IF NOT EXISTS` 创建新表
4. 迁移过程支持从任意旧版本升级到最新版本

---

## 注意事项

1. **日期格式**: 所有日期字段使用 ISO 8601 格式字符串存储
2. **JSON 字段**: 数组和字典类型字段以 JSON 字符串形式存储
3. **布尔值**: 布尔值存储为 INTEGER (0=false, 1=true)
4. **外键约束**: 使用 CASCADE DELETE 确保数据一致性
5. **唯一约束**: `words.word` 字段有唯一约束，防止重复单词
6. **可选字段**: 多用户扩展相关的 `user_id` 字段当前为可选

---

## 维护建议

1. **定期备份**: 数据库文件位于 `~/Library/Application Support/[BundleID]/wordapp.db`
2. **版本升级**: 修改数据库结构时，必须更新版本号并添加迁移逻辑
3. **索引优化**: 根据实际查询模式调整索引策略
4. **数据清理**: 考虑添加数据归档机制，避免表过大

---

**文档版本**: 1.0  
**最后更新**: 2024-01-15  
**维护者**: WordApp Development Team

