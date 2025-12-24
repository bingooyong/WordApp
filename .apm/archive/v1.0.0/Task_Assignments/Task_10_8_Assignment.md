---
task_ref: "Task 10.8 - 集成和测试"
agent_assignment: "Agent_IntegrationEngineer"
memory_log_path: ".apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_8_集成和测试.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 集成和测试

## Task Reference
Implementation Plan: **Task 10.8 - 集成和测试** assigned to **Agent_IntegrationEngineer**

## Context from Dependencies
This task depends on Task 10.1, 10.2, 10.3, 10.4, 10.5, 10.6, 10.7 Output (所有新功能):

**Integration Steps (complete in one response):**
1. Review all Task 10.1-10.7 Memory Logs to understand what was implemented
2. Read all created files from Task 10.1-10.7 to understand the implementation details
3. Test the complete learning workflow: create learning task → learn new words → review → view progress → switch deck
4. Verify all integrations are working correctly

**Producer Output Summary:**
- **Task 10.1:** LearningTask model, LearningTaskService, LearningTaskView, switch deck, view word list
- **Task 10.2:** WordLearningRecord model, WordLearningRecordService, memory level calculation
- **Task 10.3:** ReviewPlan model, ReviewPlanService, ReviewPlanView, review plan visualization
- **Task 10.4:** ReviewRound model, ReviewRoundService, ReviewRoundView, multi-round review
- **Task 10.5:** Enhanced LearningView with all features integrated
- **Task 10.6:** Optimized ReviewScheduler with smart review count calculation
- **Task 10.7:** Memory level categorization and visualization

**Integration Requirements:**
- Ensure all features are correctly integrated into LearningView
- Test complete learning workflow end-to-end
- Verify data consistency across all features
- Test performance with large datasets (1000+ words)
- Generate comprehensive test report

**User Clarification Protocol:**
If integration issues are found during testing, ask User about:
- Priority of issues to fix (critical vs minor)
- Whether to proceed with fixes or document for later
- Performance requirements and acceptable thresholds

## Objective
集成所有新功能到学习主界面，进行全面测试，确保功能正确性和用户体验。

## Detailed Instructions
完成以下所有子任务：

1. **集成所有功能：**
   - 确保学习任务管理、学习进度追踪、智能复习计划、分轮复习、记忆度分类正确集成到学习主界面
   - 验证所有功能可以正常访问和使用
   - 检查数据同步是否正确（学习任务变化时更新相关数据）

2. **测试学习任务管理：**
   - 测试创建学习任务功能：
     - 创建新学习任务，关联到词书
     - 验证任务正确创建和保存
   - 测试更新学习任务功能：
     - 更新每日目标、进度等
     - 验证更新正确保存
   - 测试删除学习任务功能：
     - 删除学习任务
     - 验证删除正确执行
   - 测试切换学习任务功能：
     - 切换激活的学习任务
     - 验证切换后数据正确更新
   - 测试换书功能：
     - 切换到其他词书创建新任务
     - 验证换书功能正常
   - 测试查看词表功能：
     - 查看词书中的所有单词
     - 验证搜索和筛选功能正常

3. **测试学习进度追踪：**
   - 测试学习记录的创建和更新：
     - 学习新词时创建学习记录
     - 复习时更新学习记录
     - 验证记录正确创建和更新
   - 测试记忆度计算：
     - 验证 memoryLevel = (familiarityLevel / 5) * 100 计算正确
     - 验证记忆度范围 0-100
   - 测试学习进度统计：
     - 验证已背单词数、已掌握单词数、总单词数统计正确
     - 验证按词书统计功能正常

4. **测试智能复习计划：**
   - 测试复习计划生成：
     - 生成未来 5 天的复习计划
     - 验证计划数据正确
   - 测试复习计划可视化：
     - 验证柱状图或列表正确显示
     - 验证按记忆度分类显示正确
   - 测试复习数量计算和预测：
     - 验证今日待复习数量计算正确
     - 验证未来几天复习数量预测正确

5. **测试分轮复习：**
   - 测试分轮复习功能的正确性：
     - 创建复习轮次
     - 验证分轮逻辑正确（每轮 50 个词）
     - 验证优先级排序正确（记忆度低优先，next_review_time 早优先）
   - 测试轮次管理：
     - 完成当前轮次
     - 验证下一轮提示正确
     - 验证所有轮次完成后提示正确

6. **测试记忆度分类：**
   - 测试记忆度分类功能：
     - 验证三类分类正确（≥80, 60-79, <60）
     - 验证颜色映射正确（绿色、黄色、红色）
   - 测试记忆度可视化：
     - 验证复习计划视图按颜色正确显示
     - 验证复习轮次视图按颜色正确显示
   - 测试记忆度筛选：
     - 验证词表查看界面按记忆度筛选功能正常

7. **性能测试：**
   - 测试大量单词（1000+）下的响应速度：
     - 测试学习任务查询性能
     - 测试学习记录查询性能
     - 测试复习计划生成性能
     - 测试分轮复习生成性能
     - 确保性能满足要求（<100ms）

8. **生成测试报告：**
   - 创建测试报告文件（`WordApp/Tests/Phase10_Integration_Test_Report.md`）
   - 包含测试结果：
     - 每个功能的测试结果（通过/失败）
     - 性能测试数据
     - 问题清单（如有问题）
     - 修复方案（如有问题）

**重要设计注意事项：**
- **术语统一：** 统一使用"词书"（Deck），不使用"单词本"
- **测试覆盖：** 必须测试所有功能，确保功能正确性
- **性能要求：** 大量单词下响应速度 <100ms

## Expected Output
- **主要文件：**
  - 更新了 `WordApp/Views/LearningView.swift` - 集成所有功能的学习主界面
  - 创建了 `WordApp/Tests/Phase10_Integration_Test_Report.md` - 测试报告
- **功能特性：**
  - 所有功能正确集成到学习主界面
  - 完整的学习流程测试通过
  - 性能测试通过（<100ms）
- **成功标准：**
  - 代码可以编译运行
  - 所有功能测试通过
  - 性能满足要求
  - 测试报告完整

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_10_学习界面优化与智能复习计划/Task_10_8_集成和测试.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

