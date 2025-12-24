---
task_ref: "Task 6.4 - 测试遗忘曲线算法"
agent_assignment: "Agent_AlgorithmEngineer_Core"
memory_log_path: ".apm/Memory/Phase_06_遗忘曲线算法实现/Task_6_4_测试遗忘曲线算法.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 测试遗忘曲线算法

## Task Reference
Implementation Plan: **Task 6.4 - 测试遗忘曲线算法** assigned to **Agent_AlgorithmEngineer_Core**

## Context from Dependencies
基于 Task 6.2 的复习调度系统输出和 Task 6.1 的 SM-2 算法输出，使用以下关键资源：

**Task 6.2 输出参考：**
- ReviewScheduler：`WordApp/Services/ReviewScheduler.swift` - 复习调度服务
- 复习队列生成、优先级排序、复习统计功能

**Task 6.1 输出参考：**
- SM2Algorithm：`WordApp/Services/SM2Algorithm.swift` - SM-2 算法实现
- SM2ConfigManager：`WordApp/Services/SM2ConfigManager.swift` - 算法配置管理器

**Task 6.3 输出参考（如果已完成）：**
- LeitnerAlgorithm：`WordApp/Services/LeitnerAlgorithm.swift` - Leitner 算法实现

**Task 3.3 输出参考：**
- DatabaseService：`WordApp/Services/DatabaseService.swift` - 数据库服务层

**集成要点：**
- 需要测试 SM-2 和 Leitner 算法的准确性
- 需要测试间隔时间计算的准确性（与标准公式对比）
- 需要测试边界情况和性能
- 需要使用 XCTest 框架编写单元测试

## Objective
全面测试遗忘曲线算法（SM-2 和 Leitner），验证算法准确性、性能和边界情况处理，生成测试报告。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **创建算法单元测试：** 
   - 创建 `WordApp/Tests/SM2AlgorithmTests.swift` 文件
   - 使用 XCTest 框架编写单元测试
   - 测试间隔时间计算准确性：
     - 测试首次学习：interval = 1
     - 测试标准公式：interval = previous_interval * ease_factor
     - 验证计算结果与标准 SM-2 公式一致
   - 测试熟悉度更新：
     - 测试 known 反馈：familiarityLevel + 1
     - 测试 fuzzy 反馈：familiarityLevel + 0
     - 测试 unknown 反馈：familiarityLevel - 1
     - 验证边界检查（0-5 范围）
   - 测试难度因子调整：
     - 测试成功时：ease_factor += 0.1
     - 测试失败时：ease_factor -= 0.2
     - 验证边界检查（1.3-2.5 范围）
   - 测试各种熟悉度等级：
     - 测试熟悉度 0-5 的所有情况
     - 验证边界情况处理

2. **创建 Leitner 算法单元测试：** 
   - 创建 `WordApp/Tests/LeitnerAlgorithmTests.swift` 文件（如果 Task 6.3 已完成）
   - 测试盒子升级逻辑：
     - 测试正确回答后：box_index + 1
     - 测试最高盒子（box_index = 4）：保持不变
   - 测试盒子降级逻辑：
     - 测试错误回答后：box_index - 1
     - 测试最低盒子（box_index = 0）：保持不变
   - 测试盒子调度逻辑：
     - 测试按 box_index 排序
     - 验证排序结果正确

3. **模拟学习数据测试：** 
   - 创建 `WordApp/Tests/AlgorithmSimulationTests.swift` 文件
   - 生成模拟学习记录：
     - 创建 100+ 单词的测试数据
     - 设置不同的熟悉度等级（0-5）
     - 设置不同的复习时间（过去、现在、未来）
   - 测试算法在不同数据下的表现：
     - 测试复习队列生成
     - 测试优先级排序
     - 验证算法逻辑正确性
   - 测试学习进度模拟：
     - 模拟多天的学习过程
     - 验证熟悉度等级变化
     - 验证复习时间更新

4. **测试边界情况：** 
   - 在单元测试中添加边界情况测试：
     - **熟悉度 0/5：**
       - 测试熟悉度 0 时的处理
       - 测试熟悉度 5 时的处理（已掌握）
     - **长时间未复习（>30 天）：**
       - 测试 next_review_time 超过 30 天的单词
       - 验证算法处理逻辑
     - **连续失败 10+ 次：**
       - 测试连续失败多次的情况
       - 验证难度因子调整
       - 验证熟悉度等级变化
   - 测试极端情况：
     - 测试所有单词都需要复习的情况
     - 测试没有单词需要复习的情况
     - 测试大量单词（1000+）的情况

5. **性能测试：** 
   - 创建 `WordApp/Tests/AlgorithmPerformanceTests.swift` 文件
   - 测试大量单词的调度性能：
     - 创建 1000+ 单词的测试数据
     - 测量复习队列生成时间
     - 测量排序时间
     - 确保性能满足要求（<100ms）
   - 测试算法计算性能：
     - 测量熟悉度等级计算时间
     - 测量间隔时间计算时间
     - 测量难度因子调整时间
   - 使用 XCTest 的性能测试功能：
     - 使用 `measure` 块测量性能
     - 设置性能基准
     - 验证性能优化效果

6. **生成算法测试报告：** 
   - 创建 `WordApp/Tests/AlgorithmTestReport.md` 文件
   - 包含测试结果：
     - 单元测试通过率
     - 性能测试结果
     - 边界情况测试结果
   - 包含测试数据：
     - 测试用例数量
     - 测试覆盖范围
     - 性能基准数据
   - 包含问题清单：
     - 发现的问题
     - 修复建议
     - 优化建议

**技术实现：**
- 使用 XCTest 框架编写单元测试
- 使用模拟数据测试算法
- 使用性能测试功能测量性能
- 生成详细的测试报告

**设计决策：**
- 测试覆盖：覆盖所有核心功能和边界情况
- 性能基准：设置合理的性能基准（<100ms）
- 测试数据：使用模拟数据，确保测试可重复
- 测试报告：详细记录测试结果和问题

**特殊处理：**
- 测试隔离：每个测试用例独立，不依赖其他测试
- 数据清理：测试后清理测试数据
- 错误处理：测试错误情况的处理逻辑
- 性能优化：根据测试结果优化算法性能

## Expected Output
- **主要交付物：** 
  - `WordApp/Tests/SM2AlgorithmTests.swift` - SM-2 算法单元测试
  - `WordApp/Tests/LeitnerAlgorithmTests.swift` - Leitner 算法单元测试（如果 Task 6.3 已完成）
  - `WordApp/Tests/AlgorithmSimulationTests.swift` - 算法模拟测试
  - `WordApp/Tests/AlgorithmPerformanceTests.swift` - 算法性能测试
  - `WordApp/Tests/AlgorithmTestReport.md` - 算法测试报告
- **成功标准：** 
  - 所有单元测试通过
  - 性能测试满足要求（<100ms）
  - 边界情况测试通过
  - 测试报告详细完整
- **文件位置：** 
  - 测试文件：`WordApp/Tests/` 目录
  - 测试报告：`WordApp/Tests/AlgorithmTestReport.md`

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_06_遗忘曲线算法实现/Task_6_4_测试遗忘曲线算法.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

