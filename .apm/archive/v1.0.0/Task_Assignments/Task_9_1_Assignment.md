---
task_ref: "Task 9.1 - 实现核心功能单元测试"
agent_assignment: "Agent_AlgorithmEngineer_Advanced, Agent_SwiftDeveloper_Data"
memory_log_path: ".apm/Memory/Phase_09_测试与优化/Task_9_1_实现核心功能单元测试.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现核心功能单元测试

## Task Reference
Implementation Plan: **Task 9.1 - 实现核心功能单元测试** assigned to **Agent_AlgorithmEngineer_Advanced, Agent_SwiftDeveloper_Data**

## Context from Dependencies
基于所有功能阶段的完成输出，使用以下关键资源：

**Task 6.4 输出参考：**
- SM2AlgorithmTests：`WordApp/Tests/SM2AlgorithmTests.swift` - SM-2 算法单元测试
- LeitnerAlgorithmTests：`WordApp/Tests/LeitnerAlgorithmTests.swift` - Leitner 算法单元测试
- 测试方法：参考 Task 6.4 的测试方法

**Task 4.4 输出参考：**
- ImportTestReport：测试数据导入功能的测试方法
- 测试方法：参考 Task 4.4 的测试方法

**所有功能阶段输出参考：**
- 遗忘曲线算法（SM-2 和 Leitner）
- 数据导入功能（JSON 解析、数据库导入）
- 标签查询功能（多维度标签筛选）
- 熟练掌握标记（标记和排除逻辑）
- 易忘词识别（识别算法准确性）

**集成要点：**
- 需要测试所有核心功能的正确性
- 使用 XCTest 框架编写单元测试
- 需要覆盖所有核心功能模块

## Objective
实现核心功能的单元测试，验证遗忘曲线算法、数据导入、标签查询、熟练掌握标记和易忘词识别等功能的正确性。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **测试遗忘曲线算法：** 
   - 使用 Task 6.4 的测试方法
   - 测试 SM-2 算法：
     - 测试间隔时间计算准确性
     - 测试熟悉度更新正确性
     - 测试难度因子调整正确性
     - 使用 Task 6.4 的 SM2AlgorithmTests
   - 测试 Leitner 算法：
     - 测试盒子升级逻辑
     - 测试盒子降级逻辑
     - 测试盒子调度逻辑
     - 使用 Task 6.4 的 LeitnerAlgorithmTests
   - 验证算法正确性：
     - 与标准公式对比验证
     - 测试各种边界情况

2. **测试数据导入功能：** 
   - 使用 Task 4.4 的测试方法
   - 测试 JSON 解析：
     - 测试 JSON 文件读取和解析
     - 测试数据格式验证
     - 测试错误处理
   - 测试数据库导入：
     - 测试批量插入
     - 测试数据去重
     - 测试标签关联
     - 测试冲突处理
   - 验证数据完整性：
     - 验证导入的单词数量
     - 验证字段正确性
     - 验证标签关联正确性

3. **测试标签查询功能：** 
   - 创建 `WordApp/Tests/TagQueryTests.swift` 文件
   - 测试多维度标签筛选：
     - 测试按年份查询（getWordsByYear）
     - 测试按题型查询（getWordsByQuestionType）
     - 测试按难度查询（getWordsByDifficulty）
     - 测试组合查询（getWordsByTags）
   - 测试标签筛选准确性：
     - 验证查询结果正确性
     - 验证筛选条件正确应用
     - 测试边界情况（无结果、大量结果等）

4. **测试熟练掌握标记：** 
   - 创建 `WordApp/Tests/MasteredWordTests.swift` 文件
   - 测试标记逻辑：
     - 测试标记单词为已掌握
     - 测试取消标记
     - 测试批量标记
     - 测试标记状态查询
   - 测试排除逻辑：
     - 测试标记后不进入复习队列
     - 测试取消标记后重新进入复习队列
     - 验证排除逻辑正确性

5. **测试易忘词识别：** 
   - 创建 `WordApp/Tests/DifficultWordDetectorTests.swift` 文件
   - 测试识别规则：
     - 测试连续失败次数规则
     - 测试失败率规则
     - 测试规则配置
   - 测试评分计算：
     - 测试易忘程度评分计算
     - 验证评分公式正确性
     - 测试评分边界情况
   - 测试排序逻辑：
     - 测试按易忘程度排序
     - 验证排序结果正确性

**技术实现：**
- 使用 XCTest 框架编写单元测试
- 使用模拟数据测试功能
- 使用断言验证结果
- 生成测试报告

**设计决策：**
- 测试覆盖：覆盖所有核心功能模块
- 测试数据：使用模拟数据，确保测试可重复
- 测试隔离：每个测试用例独立，不依赖其他测试
- 测试报告：详细记录测试结果和问题

**特殊处理：**
- 测试数据清理：测试后清理测试数据
- 错误处理：测试错误情况的处理逻辑
- 性能测试：测量功能性能，确保满足要求

## Expected Output
- **主要交付物：** 
  - `WordApp/Tests/TagQueryTests.swift` - 标签查询单元测试
  - `WordApp/Tests/MasteredWordTests.swift` - 熟练掌握标记单元测试
  - `WordApp/Tests/DifficultWordDetectorTests.swift` - 易忘词识别单元测试
  - 单元测试代码覆盖核心功能模块
  - 测试报告确认功能正确性
- **成功标准：** 
  - 所有单元测试通过
  - 测试覆盖所有核心功能模块
  - 测试报告详细完整
- **文件位置：** 
  - 测试文件：`WordApp/Tests/` 目录

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_09_测试与优化/Task_9_1_实现核心功能单元测试.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

