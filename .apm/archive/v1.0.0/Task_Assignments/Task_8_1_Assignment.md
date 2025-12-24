---
task_ref: "Task 8.1 - 实现易忘词识别算法"
agent_assignment: "Agent_AlgorithmEngineer_Advanced"
memory_log_path: ".apm/Memory/Phase_08_易忘词自动沉淀/Task_8_1_实现易忘词识别算法.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现易忘词识别算法

## Task Reference
Implementation Plan: **Task 8.1 - 实现易忘词识别算法** assigned to **Agent_AlgorithmEngineer_Advanced**

## Context from Dependencies
基于 Task 6.2 的复习调度系统输出和 Task 5.2 的自评机制输出，使用以下关键资源：

**Task 6.2 输出参考：**
- ReviewScheduler：`WordApp/Services/ReviewScheduler.swift` - 复习调度服务
- 提供学习记录数据（复习历史）

**Task 5.2 输出参考：**
- UserFeedback：`WordApp/Models/UserFeedback.swift` - 用户反馈数据模型
- UserFeedbackService：`WordApp/Services/UserFeedbackService.swift` - 用户反馈服务
- 自评历史：记录用户的学习反馈（known/fuzzy/unknown）

**Task 3.4 输出参考：**
- WordRepository：`WordApp/Services/WordRepository.swift` - 单词数据访问层
- 支持查询单词和学习记录

**集成要点：**
- 易忘词识别需要扫描学习记录（自评历史）
- 需要统计连续失败次数和失败率
- 需要计算易忘程度评分
- 需要实现缓存机制提高性能

## Objective
实现易忘词识别算法，根据学习记录自动识别易忘单词，计算易忘程度评分，为易忘词词书生成提供数据。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **定义易忘词规则：** 
   - 创建 `WordApp/Services/DifficultWordDetector.swift` 文件
   - 定义易忘词识别规则：
     - **规则 1：连续失败次数 >= 2**
     - **规则 2：失败率 > 50%**
     - 规则可配置，使用 UserDefaults 存储配置
   - 创建 `DifficultWordConfig` 结构体（Codable）：
     - `consecutiveFailureThreshold: Int` - 连续失败次数阈值（默认 2）
     - `failureRateThreshold: Double` - 失败率阈值（默认 0.5）
     - `enableConsecutiveFailureRule: Bool` - 启用连续失败规则（默认 true）
     - `enableFailureRateRule: Bool` - 启用失败率规则（默认 true）
   - 创建 `DifficultWordConfigManager` 单例：
     - 使用 `@Published` 发布配置变化
     - 提供 `loadConfig()` 和 `saveConfig(_:)` 方法
     - 使用 UserDefaults 持久化存储（key: "DifficultWordConfig"）
     - 提供默认配置

2. **实现易忘词检测：** 
   - 在 DifficultWordDetector 中实现 `detectDifficultWords()` 方法：
     - 逻辑：
       - 查询所有单词
       - 对每个单词，查询其自评历史（使用 UserFeedbackService）
       - 统计连续失败次数和失败率
       - 根据规则识别易忘词
     - 返回：易忘词数组（[Word]）
   - 实现连续失败次数统计：
     - 扫描自评历史，查找连续 unknown 反馈的次数
     - 记录最长连续失败次数
   - 实现失败率统计：
     - 统计总反馈次数和 unknown 反馈次数
     - 计算失败率：unknown_count / total_count
   - 实现识别逻辑：
     - 如果启用连续失败规则：连续失败次数 >= 阈值
     - 如果启用失败率规则：失败率 > 阈值
     - 满足任一规则即识别为易忘词

3. **实现易忘词评分：** 
   - 在 DifficultWordDetector 中实现 `calculateDifficultyScore(word:)` 方法：
     - 输入：单词对象
     - 逻辑：
       - 综合考虑多个因素：
         - **连续失败次数**（权重 0.4）：连续失败次数越多，评分越高
         - **失败率**（权重 0.4）：失败率越高，评分越高
         - **最近失败时间**（权重 0.2）：最近失败时间越近，评分越高
       - 计算总分（0-100）：
         - 连续失败次数得分：min(连续失败次数 / 10 * 100, 100) * 0.4
         - 失败率得分：失败率 * 100 * 0.4
         - 最近失败时间得分：根据时间差计算（越近得分越高）* 0.2
         - 总分 = 连续失败次数得分 + 失败率得分 + 最近失败时间得分
     - 返回：易忘程度评分（0-100，越高越易忘）
   - 实现评分计算逻辑：
     - 查询单词的自评历史
     - 计算各项得分
     - 加权求和得到总分
     - 限制在 0-100 范围内

4. **实现易忘词排序：** 
   - 在 DifficultWordDetector 中实现 `sortByDifficulty(_:)` 方法：
     - 输入：易忘词数组
     - 逻辑：
       - 对每个单词计算易忘程度评分
       - 按评分降序排列（评分越高越易忘，越优先）
     - 返回：排序后的易忘词数组
   - 实现排序逻辑：
     - 使用 Swift 的 `sorted(by:)` 方法
     - 按 difficultyScore 降序排序
     - 处理评分相同的情况（按单词名称排序）

5. **实现易忘词缓存：** 
   - 在 DifficultWordDetector 中实现缓存机制：
     - 缓存易忘词列表和评分
     - 设置缓存过期时间（如 1 小时）
     - 使用 `@Published` 发布缓存变化
   - 实现缓存逻辑：
     - 创建 `DifficultWordCache` 结构体：
       - `words: [Word]` - 易忘词列表
       - `scores: [Int: Double]` - 单词 ID 到评分的映射
       - `lastUpdated: Date` - 最后更新时间
     - 检查缓存是否过期：
       - 如果缓存存在且未过期，直接返回缓存结果
       - 如果缓存不存在或已过期，重新计算
     - 更新缓存：
       - 重新计算易忘词列表和评分
       - 更新缓存时间戳
       - 保存缓存（可选，使用 UserDefaults 或内存缓存）

6. **创建 DifficultWordDetector 主类：** 
   - 在 DifficultWordDetector.swift 中创建 `DifficultWordDetector` 类：
     - 实现所有方法（检测、评分、排序、缓存）
     - 使用 `@MainActor` 确保主线程操作
     - 使用 UserFeedbackService 和 WordRepository 执行操作
   - 提供单例模式：
     - 使用单例模式（`DifficultWordDetector.shared`）
     - 确保线程安全（使用 @MainActor）
   - 注入依赖：
     - 在初始化方法中注入 UserFeedbackService 和 WordRepository
     - 支持依赖注入，便于单元测试

**技术实现：**
- 使用 Swift 实现易忘词识别算法
- 使用 UserFeedbackService 查询自评历史
- 使用 UserDefaults 持久化存储配置和缓存
- 使用 @MainActor 确保主线程更新
- 使用 Task 和 async/await 处理异步操作

**设计决策：**
- 易忘词规则：连续失败 2+ 次或失败率 > 50%，规则可配置
- 易忘词评分：综合考虑连续失败次数、失败率、最近失败时间，权重分别为 0.4、0.4、0.2
- 易忘词排序：按评分降序排列，评分越高越易忘
- 缓存机制：缓存易忘词列表和评分，设置过期时间（1 小时），提高性能

**特殊处理：**
- 规则配置：规则可配置，使用 UserDefaults 存储，提供默认值
- 评分计算：综合考虑多个因素，加权求和，限制在 0-100 范围内
- 缓存机制：缓存结果提高性能，设置过期时间避免数据过时
- 性能优化：批量查询自评历史，减少数据库操作次数

## Expected Output
- **主要交付物：** 
  - `WordApp/Services/DifficultWordDetector.swift` - 易忘词识别服务（400+ 行）
  - 易忘词检测功能
  - 易忘词评分功能
  - 易忘词排序功能
  - 易忘词缓存机制
- **成功标准：** 
  - 易忘词检测功能正常，根据规则识别易忘词
  - 易忘词评分功能正常，综合考虑多个因素计算评分
  - 易忘词排序功能正常，按评分降序排列
  - 易忘词缓存机制正常，提高性能，避免重复计算
  - 所有功能支持配置和错误处理
- **文件位置：** 
  - 主要文件：`WordApp/Services/DifficultWordDetector.swift`

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_08_易忘词自动沉淀/Task_8_1_实现易忘词识别算法.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

