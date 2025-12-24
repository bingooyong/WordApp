# CRUD操作接口

<cite>
**本文引用的文件**
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift)
- [Word.swift](file://WordApp/Models/Word.swift)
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

## 简介
本文件聚焦于 WordRepository 的 CRUD 操作接口，特别是 insertWord、updateWord 和 deleteWord 三个核心方法。文档将从参数约束、事务处理机制、错误传播策略、返回值设计意图、并发一致性保障、异常类型分类与处理建议等维度进行系统化说明，并提供成功与失败场景的使用参考路径，帮助开发者在实际业务中正确、安全地调用这些接口。

## 项目结构
- WordRepository 作为仓库层，面向上层提供统一的单词数据访问接口，内部委托 DatabaseService 执行底层数据库操作。
- DatabaseService 负责数据库连接、表结构初始化、CRUD 与查询、事务控制、迁移与版本管理等。
- Word 模型负责单词数据结构、序列化/反序列化、数据库行转换与数据校验。

```mermaid
graph TB
WR["WordRepository<br/>仓库层"] --> DS["DatabaseService<br/>数据库服务层"]
WR --> M["Word<br/>模型"]
DS --> DB["SQLite 数据库"]
```

图表来源
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L309-L331)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L540-L860)
- [Word.swift](file://WordApp/Models/Word.swift#L1-L120)

章节来源
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L309-L331)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L540-L860)
- [Word.swift](file://WordApp/Models/Word.swift#L1-L120)

## 核心组件
- WordRepository 协议与实现：定义并实现 CRUD 接口，封装数据库调用，向上抛出统一的 DatabaseError。
- DatabaseService：提供数据库连接、CRUD、事务、标签关联维护、迁移与版本管理。
- Word：定义单词结构、数据库行转换、数据校验规则。

章节来源
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L13-L92)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L15-L53)
- [Word.swift](file://WordApp/Models/Word.swift#L1-L120)

## 架构总览
下图展示了 CRUD 方法在仓库层与服务层之间的调用链路与事务边界：

```mermaid
sequenceDiagram
participant Caller as "调用方"
participant Repo as "WordRepositoryImpl"
participant Svc as "DatabaseService"
participant Conn as "Connection"
participant DB as "SQLite"
Caller->>Repo : 调用 insertWord(word)
Repo->>Svc : 转发调用
Svc->>Conn : 获取连接
Svc->>Svc : 校验 Word.validate()
Svc->>Conn : 开启事务
Svc->>DB : 插入 words 行
Svc->>DB : 插入 word_tags 关联
DB-->>Svc : 返回新行ID
Svc-->>Repo : 返回 Int64 新ID
Repo-->>Caller : 返回 Int64 新ID
Caller->>Repo : 调用 updateWord(word)
Repo->>Svc : 转发调用
Svc->>Conn : 获取连接
Svc->>Svc : 校验 Word.validate()
Svc->>Conn : 开启事务
Svc->>DB : 更新 words 行
Svc->>DB : 删除旧 word_tags
Svc->>DB : 插入新 word_tags
DB-->>Svc : 成功
Svc-->>Repo : 成功
Repo-->>Caller : 成功
Caller->>Repo : 调用 deleteWord(id)
Repo->>Svc : 转发调用
Svc->>Conn : 获取连接
Svc->>Conn : 开启事务
Svc->>DB : 删除 words 行CASCADE 删除 word_tags
DB-->>Svc : 成功
Svc-->>Repo : 成功
Repo-->>Caller : 成功
```

图表来源
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L309-L331)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L540-L860)

## 详细组件分析

### insertWord 方法
- 方法签名与职责
  - 原型：insertWord(_ word: Word) throws -> Int64
  - 职责：向 words 表插入一条单词记录，并返回自增生成的新 ID；同时维护 word_tags 关联。
- 参数约束
  - 必须传入完整 Word 对象，且需通过 validate() 校验：
    - word 非空、小写、仅字母组成
    - frequency ≥ 1
    - tags 非空且键非空
    - 可选数组字段（pos、meanings、examples）若提供，元素非空
- 事务处理机制
  - 使用 connection.transaction 包裹插入与标签关联写入，保证原子性。
  - 若任一步骤失败，事务回滚，避免半成品数据。
- 错误传播策略
  - 任何阶段抛出异常均包装为 DatabaseError.insertFailed 或 DatabaseError.transactionFailed，并向上抛出。
- 返回值设计意图
  - 返回 Int64 新 ID，便于上层立即获得持久化后的实体标识，减少一次查询成本。
  - 该 ID 由 SQLite 自动生成（words 表主键 autoincrement），确保全局唯一性。
- 并发一致性保障
  - 事务确保插入与标签写入的原子性；SQLite 的 autoincrement 主键在事务内生成，避免并发冲突导致的 ID 冲突。
- 使用示例参考路径
  - 成功场景：[DatabaseImportService.swift](file://WordApp/Services/DatabaseImportService.swift#L470-L480)
  - 失败场景：当 Word.validate() 校验失败或数据库写入失败时，捕获 DatabaseError 并处理。

章节来源
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L309-L316)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L540-L592)
- [Word.swift](file://WordApp/Models/Word.swift#L440-L555)

### updateWord 方法
- 方法签名与职责
  - 原型：updateWord(_ word: Word) throws
  - 职责：根据 Word.id 更新 words 表对应行，并同步更新 word_tags 关联。
- 参数约束
  - 必须包含 id（Int），否则直接抛出 DatabaseError.updateFailed。
  - Word.validate() 校验通过后才允许更新。
- 事务处理机制
  - 使用 connection.transaction 包裹更新 words 行与标签关联维护，保证一致性。
- 错误传播策略
  - 任一步骤失败均包装为 DatabaseError.updateFailed 或 DatabaseError.transactionFailed。
- 并发一致性保障
  - 事务确保更新与标签替换的原子性；SQLite 的主键约束保证按 id 更新的唯一性。
- 使用示例参考路径
  - 成功场景：[DatabaseImportService.swift](file://WordApp/Services/DatabaseImportService.swift#L510-L520)
  - 失败场景：当 Word.id 为空或数据库更新失败时，捕获 DatabaseError 并处理。

章节来源
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L318-L324)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L773-L825)
- [Word.swift](file://WordApp/Models/Word.swift#L440-L555)

### deleteWord 方法
- 方法签名与职责
  - 原型：deleteWord(id: Int64) throws
  - 职责：删除 words 表中指定 id 的单词记录；通过外键 CASCADE 自动删除 word_tags 关联。
- 参数约束
  - 必须提供有效 Int64 id。
- 事务处理机制
  - 使用 connection.transaction 包裹删除操作，保证原子性。
- 错误传播策略
  - 任一步骤失败均包装为 DatabaseError.deleteFailed 或 DatabaseError.transactionFailed。
- 并发一致性保障
  - 事务确保删除的原子性；SQLite 的 CASCADE 约束保证关联清理的一致性。
- 使用示例参考路径
  - 成功场景：[DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L843-L860)
  - 失败场景：当数据库删除失败时，捕获 DatabaseError 并处理。

章节来源
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L325-L330)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L843-L860)

### 事务边界与标签维护细节
- 插入流程
  - 先插入 words 行，再插入 word_tags 关联；任一步失败回滚。
- 更新流程
  - 先更新 words 行，再删除旧标签并插入新标签；任一步失败回滚。
- 删除流程
  - 删除 words 行，依赖 CASCADE 删除 word_tags；任一步失败回滚。

章节来源
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L540-L592)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L773-L825)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L843-L860)

### 与 DatabaseService 的依赖关系
- WordRepositoryImpl 通过依赖注入持有 DatabaseService 实例，所有 CRUD 调用最终委派给 DatabaseService。
- DatabaseService 负责：
  - 数据库连接管理（单例共享连接）
  - 表结构初始化与迁移
  - CRUD 与标签关联维护
  - 事务控制与错误包装

章节来源
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L94-L106)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L55-L103)

### 并发环境下的数据一致性保障
- 事务隔离
  - 所有 CRUD 操作均在事务中执行，避免部分写入导致的数据不一致。
- 主键与外键约束
  - words.id 为主键，确保唯一性；word_tags 通过外键关联，配合 CASCADE 删除，保证引用完整性。
- 自动增量主键
  - words.id 使用 SQLite autoincrement，避免并发写入导致的 ID 冲突。
- 建议
  - 在高并发场景下，尽量将多个相关操作合并到单个事务中，减少锁竞争与中间状态暴露。

章节来源
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L159-L216)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L540-L592)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L773-L825)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L843-L860)

### 异常类型 DatabaseError 的分类与处理建议
- 分类
  - connectionFailed：数据库连接失败
  - initializationFailed：数据库初始化失败
  - schemaFileNotFound：Schema SQL 文件未找到
  - schemaExecutionFailed：Schema 执行失败
  - migrationFailed：数据库迁移失败
  - insertFailed：插入数据失败
  - updateFailed：更新数据失败
  - deleteFailed：删除数据失败
  - queryFailed：查询数据失败
  - transactionFailed：事务处理失败
- 处理建议
  - 连接失败：重试连接或提示用户网络/权限问题
  - 初始化失败：检查 Schema 文件与权限，必要时触发重置数据库
  - 迁移失败：回滚到上一版本或修复迁移脚本
  - CRUD 失败：根据具体错误类型决定重试、补偿或回滚
  - 事务失败：捕获后回滚，记录日志并提示用户稍后重试

章节来源
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L15-L53)

## 依赖关系分析
- 组件耦合
  - WordRepositoryImpl 与 DatabaseService 强耦合（依赖注入），便于替换与测试。
  - DatabaseService 与 SQLite.swift 强耦合，负责底层 SQL 操作与事务。
- 依赖可视化

```mermaid
classDiagram
class WordRepository {
+getAllWords() throws -> [Word]
+getWord(id : Int64) throws -> Word?
+searchWords(query : String) throws -> [Word]
+getWordsByFrequency(min,max) throws -> [Word]
+getWordsByTags(tags) throws -> [Word]
+getWordsByYear(year) throws -> [Word]
+getWordsByQuestionType(type) throws -> [Word]
+getMasteredWords() throws -> [Word]
+getUnmasteredWords() throws -> [Word]
+getWords(limit,offset) throws -> [Word]
+insertWord(word) throws -> Int64
+updateWord(word) throws
+deleteWord(id : Int64) throws
+getWordsForReview(beforeDate) throws -> [Word]
+updateWordReviewInfo(word) async throws
+getWordsByBoxIndex(boxIndex) throws -> [Word]
+markWordsAsMastered(wordIds) async throws
+unmarkWordsAsMastered(wordIds) async throws
+getMasteredWordCount() throws -> Int
+getUnmasteredWordCount() throws -> Int
+getMasteredWordStatistics() throws -> MasteredWordStatistics
+getExcludedWordCount() throws -> Int
+searchWordsWithFilters(query,tags,masteryStatus) throws -> [Word]
}
class WordRepositoryImpl {
-databaseService : DatabaseService
+insertWord(word) throws -> Int64
+updateWord(word) throws
+deleteWord(id : Int64) throws
...
}
class DatabaseService {
+initialize() throws
+getConnection() throws -> Connection
+insertWord(word) throws -> Int64
+updateWord(word) throws
+deleteWord(id : Int64) throws
...
}
class Word {
+validate() throws
+toDatabaseRow() -> [String : Any]
...
}
WordRepository <|.. WordRepositoryImpl
WordRepositoryImpl --> DatabaseService : "依赖"
DatabaseService --> Word : "使用"
```

图表来源
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L13-L92)
- [WordRepository.swift](file://WordApp/Services/WordRepository.swift#L94-L120)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L55-L103)
- [Word.swift](file://WordApp/Models/Word.swift#L440-L555)

## 性能考量
- 事务批处理
  - 插入与更新均采用事务，减少多次提交带来的开销与锁竞争。
- 索引与查询
  - words 表存在多处索引（如 is_mastered、frequency 等），有助于查询与过滤性能。
- 标签关联
  - 标签写入采用批量插入（INSERT OR IGNORE），避免重复写入与冲突。
- 建议
  - 大批量导入时，建议分批执行并复用同一事务，降低锁粒度与回滚成本。

章节来源
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L159-L216)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L594-L644)

## 故障排查指南
- 常见错误定位
  - 插入失败：检查 Word.validate() 校验是否通过；确认数据库连接可用；查看事务是否被回滚。
  - 更新失败：确认 Word.id 是否存在；检查标签类型是否存在；查看事务回滚原因。
  - 删除失败：确认 id 是否有效；检查外键约束与 CASCADE 行为。
- 日志与诊断
  - DatabaseService 在调试模式下输出关键信息，可用于快速定位问题。
- 处理步骤
  - 捕获 DatabaseError 后，区分错误类型采取相应措施（重试、补偿、回滚、提示用户）。
  - 必要时调用 resetDatabase() 重置数据库并重新初始化。

章节来源
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L15-L53)
- [DatabaseService.swift](file://WordApp/Services/DatabaseService.swift#L1818-L1837)

## 结论
- insertWord 返回自增 ID 的设计，简化了上层调用流程，避免二次查询，提升用户体验与性能。
- updateWord 对必填字段 id 的严格校验，确保更新操作的确定性与安全性。
- 三者均采用事务包裹，结合 SQLite 的主键与外键约束，提供了可靠的并发一致性保障。
- DatabaseError 的明确分类与传播策略，使得错误处理更加清晰可控。