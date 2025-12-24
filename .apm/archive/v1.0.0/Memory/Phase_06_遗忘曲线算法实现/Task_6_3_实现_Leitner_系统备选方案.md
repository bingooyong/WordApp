---
agent: Agent_AlgorithmEngineer_Advanced
task_ref: Task 6.3 - 实现 Leitner 系统备选方案
status: Completed
ad_hoc_delegation: false
compatibility_issues: false
important_findings: false
---

# Task Log: Task 6.3 - 实现 Leitner 系统备选方案

## Summary
成功实现了 Leitner 盒子系统作为 SM-2 算法的备选方案，包括扩展 Word 模型添加 box_index 字段、扩展数据库 Schema 到版本 5、实现盒子升级/降级逻辑、盒子调度逻辑和单词更新逻辑，并创建了算法切换功能。

## Details
1. **扩展 Word 数据模型**：
   - 在 `WordApp/Models/Word.swift` 中添加 `boxIndex: Int` 字段（默认 0）
   - 更新 `toDatabaseRow()` 和 `init(fromDatabaseRow:)` 方法支持新字段
   - 更新初始化方法添加 boxIndex 参数

2. **扩展数据库 Schema**：
   - 在 `WordApp/Services/DatabaseService.swift` 中更新数据库版本从 4 升级到 5
   - 添加版本 4 到 5 的迁移逻辑：使用 `ALTER TABLE` 添加 `box_index INTEGER DEFAULT 0` 字段
   - 创建索引 `idx_words_box_index` 优化查询性能
   - 更新跨版本迁移逻辑支持从旧版本直接升级到版本 5

3. **实现 Leitner 盒子系统**：
   - 创建 `WordApp/Services/LeitnerAlgorithm.swift` 文件
   - 定义盒子间隔配置：盒子 0（1 天）、盒子 1（3 天）、盒子 2（7 天）、盒子 3（14 天）、盒子 4（30 天）
   - 实现 `getBoxInterval(boxIndex:)` 方法获取盒子间隔

4. **实现盒子升级逻辑**：
   - `upgradeBox(word:)` 方法：如果 box_index < 4，则 box_index + 1；否则保持不变
   - 计算新的 next_review_time = current_time + box_interval
   - 保存到数据库

5. **实现盒子降级逻辑**：
   - `downgradeBox(word:)` 方法：如果 box_index > 0，则 box_index - 1；否则保持不变
   - 计算新的 next_review_time = current_time + box_interval
   - 保存到数据库

6. **实现盒子调度逻辑**：
   - `generateReviewQueue(beforeDate:)` 方法：筛选需要复习的单词（next_review_time <= beforeDate）
   - 按 box_index 升序排序（越小越优先）
   - 返回排序后的单词数组

7. **实现单词更新逻辑**：
   - `updateWordAfterReview(word:feedback:)` 方法：
     - 如果反馈为 `known`（认识）：调用 upgradeBox()
     - 如果反馈为 `fuzzy`（模糊）：保持当前盒子，更新 next_review_time
     - 如果反馈为 `unknown`（不认识）：调用 downgradeBox()
   - 保存到数据库

8. **添加算法切换功能**：
   - 创建 `AlgorithmType` 枚举：`sm2` 和 `leitner`
   - 创建 `AlgorithmConfigManager` 单例：使用 `@Published` 发布算法选择变化
   - 提供 `getSelectedAlgorithm()` 和 `setSelectedAlgorithm(_:)` 方法
   - 使用 UserDefaults 持久化存储（key: "SelectedAlgorithm"）
   - 默认值：SM-2 算法

9. **扩展 WordRepository**：
   - 在协议中添加 `getWordsByBoxIndex(_:)` 方法
   - 在 `WordRepositoryImpl` 中实现按盒子索引查询
   - 在 `MockWordRepository` 中也实现该方法（用于单元测试）
   - 更新 `updateWordReviewInfo` 方法支持 box_index 字段更新

## Output
- **主要文件**：
  - `WordApp/Services/LeitnerAlgorithm.swift` (约 250 行)
  - 更新了 `WordApp/Models/Word.swift` - 添加 boxIndex 字段
  - 更新了 `WordApp/Services/DatabaseService.swift` - 扩展数据库 Schema（版本 5）
  - 更新了 `WordApp/Services/WordRepository.swift` - 添加按盒子查询方法和 box_index 字段更新支持
- **功能实现**：
  - Leitner 盒子系统（5 个盒子，间隔分别为 1/3/7/14/30 天）
  - 盒子升级功能（upgradeBox）
  - 盒子降级功能（downgradeBox）
  - 盒子调度功能（generateReviewQueue）
  - 单词更新逻辑（updateWordAfterReview）
  - 算法切换功能（AlgorithmType, AlgorithmConfigManager）

## Issues
None

## Next Steps
- 在设置界面添加算法选择 UI（Picker）
- 集成到学习队列管理系统中
- 添加单元测试验证功能正确性
- 测试数据库迁移功能（从版本 4 升级到版本 5）

