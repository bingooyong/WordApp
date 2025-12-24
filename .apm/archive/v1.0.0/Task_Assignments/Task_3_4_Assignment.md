---
task_ref: "Task 3.4 - 实现 Repository 模式"
agent_assignment: "Agent_SwiftDeveloper_Data"
memory_log_path: ".apm/Memory/Phase_03_Swift_App_基础框架/Task_3_4_实现_Repository_模式.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现 Repository 模式

## Task Reference
Implementation Plan: **Task 3.4 - 实现 Repository 模式** assigned to **Agent_SwiftDeveloper_Data**

## Context from Dependencies
基于 Task 3.3 的数据库服务层输出，使用以下关键资源：

**Task 3.3 输出参考：**
- DatabaseService 类：`WordApp/Services/DatabaseService.swift`（800+ 行）
- 数据库连接管理：单例模式（DatabaseService.shared）
- CRUD 操作：
  - `insertWord(_ word: Word)` - 创建单词
  - `getWord(id: Int64)` - 获取单个单词
  - `getAllWords()` - 获取所有单词
  - `updateWord(_ word: Word)` - 更新单词
  - `deleteWord(id: Int64)` - 删除单词
- 标签查询功能：
  - `getWordsByTag(type: String, value: String)` - 按单个标签查询
  - `getWordsByTags(tags: [String: [String]])` - 多维度标签筛选
  - `getWordsByYear(_ year: Int)` - 按年份查询（便捷方法）
  - `getWordsByQuestionType(_ type: String)` - 按题型查询（便捷方法）
- 错误处理：DatabaseError 枚举，所有方法使用 throws

**集成要点：**
- Repository 模式必须封装 DatabaseService，提供高级查询接口
- 必须支持按条件查询、分页查询、多维度标签筛选
- 熟练掌握标记查询必须支持 is_mastered 筛选
- Repository 接口设计必须便于单元测试（可注入依赖）

## Objective
实现 Repository 模式，提供数据访问抽象层，封装数据库操作，支持单词查询、标签查询和熟练掌握标记查询。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **创建 WordRepository.swift：** 
   - 在 `WordApp/Services/` 目录下创建 `WordRepository.swift` 文件
   - 创建 WordRepository 协议，定义数据访问接口：
     - `func getAllWords() throws -> [Word]`
     - `func getWord(id: Int64) throws -> Word?`
     - `func searchWords(query: String) throws -> [Word]`
     - `func getWordsByFrequency(min: Int?, max: Int?) throws -> [Word]`
     - `func getWordsByTags(tags: [String: [String]]) throws -> [Word]`
     - `func getWordsByYear(_ year: Int) throws -> [Word]`
     - `func getWordsByQuestionType(_ type: String) throws -> [Word]`
     - `func getMasteredWords() throws -> [Word]`
     - `func getUnmasteredWords() throws -> [Word]`
     - `func getWords(limit: Int, offset: Int) throws -> [Word]`
     - `func insertWord(_ word: Word) throws -> Int64`
     - `func updateWord(_ word: Word) throws`
     - `func deleteWord(id: Int64) throws`
   - 创建 WordRepositoryImpl 类，实现 WordRepository 协议
   - 注入 DatabaseService 依赖（通过初始化方法或属性）
   - 所有方法委托给 DatabaseService 的相应方法

2. **实现单词查询接口：** 
   - **按条件查询：** 实现 `searchWords(query: String)` 方法
     - 在单词名称中搜索（使用 SQL LIKE 查询）
     - 支持模糊匹配
     - 返回匹配的 Word 数组
   - **按频率范围查询：** 实现 `getWordsByFrequency(min: Int?, max: Int?)` 方法
     - 支持最小频率、最大频率或范围查询
     - 使用 DatabaseService.getAllWords() 然后过滤，或直接使用 SQL WHERE 条件
     - 返回符合条件的 Word 数组
   - **分页查询：** 实现 `getWords(limit: Int, offset: Int)` 方法
     - 支持 limit 和 offset 参数
     - 使用 SQL LIMIT 和 OFFSET 子句
     - 返回指定范围的 Word 数组
   - 所有查询方法返回 Word 数组，使用 throws 处理错误

3. **实现标签查询接口：** 
   - **多维度标签筛选：** 实现 `getWordsByTags(tags: [String: [String]])` 方法
     - 委托给 DatabaseService.getWordsByTags() 方法
     - 支持组合查询（如年份+题型+难度）
     - 返回满足所有标签条件的 Word 数组
   - **按年份查询：** 实现 `getWordsByYear(_ year: Int)` 方法
     - 委托给 DatabaseService.getWordsByYear() 方法
     - 返回指定年份的 Word 数组
   - **按题型查询：** 实现 `getWordsByQuestionType(_ type: String)` 方法
     - 委托给 DatabaseService.getWordsByQuestionType() 方法
     - 返回指定题型的 Word 数组
   - 所有标签查询方法封装复杂查询逻辑，提供简洁的接口

4. **实现熟练掌握标记查询：** 
   - **查询已掌握单词：** 实现 `getMasteredWords()` 方法
     - 查询 is_mastered = true 的单词
     - 使用 DatabaseService.getAllWords() 然后过滤，或直接使用 SQL WHERE 条件
     - 返回已标记为熟练掌握的 Word 数组
   - **查询未掌握单词：** 实现 `getUnmasteredWords()` 方法
     - 查询 is_mastered = false 的单词
     - 使用 DatabaseService.getAllWords() 然后过滤，或直接使用 SQL WHERE 条件
     - 返回未标记为熟练掌握的 Word 数组
   - 两个方法都支持与其他查询条件组合（如未掌握的高频词）

5. **实现 Repository 测试接口：** 
   - 设计 WordRepository 协议便于单元测试
   - 支持依赖注入（DatabaseService 通过初始化方法注入）
   - 创建 MockWordRepository 类（可选，用于测试）：
     - 实现 WordRepository 协议
     - 使用内存数据结构（如 Dictionary）存储数据
     - 模拟所有 Repository 方法的行为
   - 确保 Repository 接口设计清晰，便于 Mock 实现

**重要约束：**
- Repository 模式必须封装 DatabaseService，提供高级查询接口
- 必须支持按条件查询、分页查询、多维度标签筛选
- 熟练掌握标记查询必须支持 is_mastered 筛选
- Repository 接口设计必须便于单元测试（可注入依赖）
- 所有方法使用 throws 处理错误

**技术提示：**
- 使用协议定义 Repository 接口，便于测试和扩展
- 使用依赖注入，将 DatabaseService 作为依赖传入
- 封装复杂查询逻辑，提供简洁的高级接口
- 考虑添加查询结果缓存（可选，提高性能）
- 所有方法应该委托给 DatabaseService，而不是直接操作数据库

## Expected Output
- **主要交付物：** 
  - `WordApp/Services/WordRepository.swift` 文件
  - Repository 接口和实现，提供数据访问抽象
  - 支持单元测试的接口设计
- **成功标准：** 
  - WordRepository 协议定义清晰，包含所有必要的查询方法
  - WordRepositoryImpl 类实现所有协议方法
  - 所有查询接口可以正常工作（按条件查询、分页查询、标签查询、熟练掌握标记查询）
  - Repository 接口支持依赖注入，便于单元测试
  - 所有方法正确处理错误（使用 throws）
- **文件位置：** `WordApp/Services/WordRepository.swift`

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_03_Swift_App_基础框架/Task_3_4_实现_Repository_模式.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

