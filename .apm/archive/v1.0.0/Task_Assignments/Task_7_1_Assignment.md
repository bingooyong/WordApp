---
task_ref: "Task 7.1 - 实现熟练掌握标记数据模型"
agent_assignment: "Agent_SwiftDeveloper_Data"
memory_log_path: ".apm/Memory/Phase_07_熟练掌握标记功能/Task_7_1_实现熟练掌握标记数据模型.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现熟练掌握标记数据模型

## Task Reference
Implementation Plan: **Task 7.1 - 实现熟练掌握标记数据模型** assigned to **Agent_SwiftDeveloper_Data**

## Context from Dependencies
基于 Task 3.2 的数据模型层输出，使用以下关键资源：

**Task 3.2 输出参考：**
- Word 模型：`WordApp/Models/Word.swift` - 单词数据模型
- Word 模型已包含 `is_mastered: Bool` 字段（Task 3.2 已实现）
- 需要验证字段在数据库中的存储和查询

**Task 3.3 输出参考：**
- DatabaseService：`WordApp/Services/DatabaseService.swift` - 数据库服务层
- 数据库 Schema 已包含 `is_mastered` 字段

**Task 3.4 输出参考：**
- WordRepository：`WordApp/Services/WordRepository.swift` - 单词数据访问层
- 需要扩展查询方法，支持按 is_mastered 筛选

**集成要点：**
- Word 模型已包含 is_mastered 字段，需要验证和扩展功能
- 需要实现标记状态查询、批量标记、标记撤销和统计功能
- 需要扩展 WordRepository，添加熟练掌握标记相关的查询方法

## Objective
实现熟练掌握标记的数据模型和查询接口，支持标记状态查询、批量标记、标记撤销和统计功能。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **验证 Word 模型：** 
   - 检查 `WordApp/Models/Word.swift` 文件
   - 确保 Word 模型支持 `is_mastered: Bool` 字段
   - 验证字段在 `toDatabaseRow()` 和 `init(fromDatabaseRow:)` 方法中正确处理
   - 验证字段在数据库中的存储和查询：
     - 检查数据库 Schema 是否包含 `is_mastered` 字段
     - 测试字段的读写操作

2. **实现标记状态查询：** 
   - 更新 `WordApp/Services/WordRepository.swift` 文件
   - 在协议中添加查询方法（如果尚未添加）：
     - `getMasteredWords()` - 获取已标记的单词（is_mastered = true）
     - `getUnmasteredWords()` - 获取未标记的单词（is_mastered = false）
   - 在 `WordRepositoryImpl` 中实现这些方法：
     - 使用 DatabaseService 查询数据库
     - 使用 SQLite.swift 执行查询
     - 支持筛选条件（可选，如按年份、题型等）
   - 在 `MockWordRepository` 中也实现这些方法（用于单元测试）

3. **实现批量标记接口：** 
   - 在 WordRepository 协议中添加方法：
     - `markWordsAsMastered(wordIds: [Int])` - 批量标记单词为已掌握
   - 在 `WordRepositoryImpl` 中实现批量标记：
     - 接收单词 ID 数组
     - 使用事务确保数据一致性（BEGIN TRANSACTION）
     - 批量更新 `is_mastered = true`
     - 使用 `UPDATE words SET is_mastered = true WHERE id IN (?)` SQL 语句
     - 提交事务（COMMIT）
   - 实现错误处理：
     - 处理事务失败情况
     - 提供友好的错误提示

4. **实现标记撤销接口：** 
   - 在 WordRepository 协议中添加方法：
     - `unmarkWordsAsMastered(wordIds: [Int])` - 批量取消标记
   - 在 `WordRepositoryImpl` 中实现标记撤销：
     - 接收单词 ID 数组
     - 使用事务确保数据一致性
     - 批量更新 `is_mastered = false`
     - 使用 `UPDATE words SET is_mastered = false WHERE id IN (?)` SQL 语句
     - 提交事务
   - 实现单个撤销方法（可选）：
     - `unmarkWordAsMastered(wordId: Int)` - 单个取消标记
   - 实现错误处理

5. **实现标记统计：** 
   - 在 WordRepository 协议中添加方法：
     - `getMasteredWordCount()` - 获取已标记单词数量
     - `getUnmasteredWordCount()` - 获取未标记单词数量
     - `getMasteredWordStatistics()` - 获取标记统计信息
   - 在 `WordRepositoryImpl` 中实现统计功能：
     - 使用 `COUNT(*)` SQL 查询统计数量
     - 查询 `is_mastered = true` 的单词数量
     - 查询 `is_mastered = false` 的单词数量
     - 返回统计结果
   - 创建 `MasteredWordStatistics` 结构体（可选）：
     - `masteredCount: Int` - 已标记数量
     - `unmasteredCount: Int` - 未标记数量
     - `totalCount: Int` - 总数量
     - `masteredPercentage: Double` - 已标记百分比
   - 实现实时更新：
     - 使用 Task 和 async/await 异步查询
     - 支持实时计算并返回统计结果

6. **创建 MasteredWordService（可选）：** 
   - 创建 `WordApp/Services/MasteredWordService.swift` 文件（可选，如果选择独立服务）
   - 封装熟练掌握标记相关的业务逻辑：
     - 标记单词
     - 取消标记
     - 查询标记状态
     - 统计标记数量
   - 使用 WordRepository 执行数据库操作
   - 提供高级接口，简化调用

**技术实现：**
- 使用 Swift 实现熟练掌握标记功能
- 使用 SQLite.swift 执行数据库操作
- 使用事务确保数据一致性
- 使用 @MainActor 确保主线程更新
- 使用 Task 和 async/await 处理异步操作

**设计决策：**
- 标记状态查询：支持查询已标记/未标记单词，支持筛选条件
- 批量标记：支持一次性标记多个单词，使用事务确保数据一致性
- 标记撤销：支持单个和批量撤销，更新 is_mastered = false
- 标记统计：实时计算已标记单词数量，支持百分比统计
- 服务封装：可选择独立服务或集成到 WordRepository

**特殊处理：**
- 事务处理：批量操作使用事务，确保数据一致性
- 错误处理：操作失败时显示友好的错误提示
- 性能优化：批量操作使用 IN 子句，优化查询性能
- 实时更新：统计功能支持实时计算，自动更新

## Expected Output
- **主要交付物：** 
  - 更新了 `WordApp/Services/WordRepository.swift` - 添加熟练掌握标记相关查询方法
  - 标记状态查询功能（getMasteredWords, getUnmasteredWords）
  - 批量标记功能（markWordsAsMastered）
  - 标记撤销功能（unmarkWordsAsMastered）
  - 标记统计功能（getMasteredWordCount, getMasteredWordStatistics）
  - 可选：`WordApp/Services/MasteredWordService.swift` - 熟练掌握标记服务
- **成功标准：** 
  - 标记状态查询功能正常，支持查询已标记/未标记单词
  - 批量标记功能正常，支持一次性标记多个单词，使用事务确保数据一致性
  - 标记撤销功能正常，支持单个和批量撤销
  - 标记统计功能正常，实时计算并返回统计结果
  - 所有功能支持错误处理和性能优化
- **文件位置：** 
  - 主要文件：`WordApp/Services/WordRepository.swift`
  - 可选文件：`WordApp/Services/MasteredWordService.swift`

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_07_熟练掌握标记功能/Task_7_1_实现熟练掌握标记数据模型.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

