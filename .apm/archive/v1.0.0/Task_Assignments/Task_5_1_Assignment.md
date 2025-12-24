---
task_ref: "Task 5.1 - 实现单词卡片视图"
agent_assignment: "Agent_SwiftDeveloper_UI"
memory_log_path: ".apm/Memory/Phase_05_核心学习功能/Task_5_1_实现单词卡片视图.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 实现单词卡片视图

## Task Reference
Implementation Plan: **Task 5.1 - 实现单词卡片视图** assigned to **Agent_SwiftDeveloper_UI**

## Context from Dependencies
基于 Task 3.6 的基础 UI 框架输出，使用以下关键资源：

**Task 3.6 输出参考：**
- MainView：`WordApp/Views/MainView.swift` - 主界面，使用 NavigationSplitView
- WordDetailView：`WordApp/Views/WordDetailView.swift` - 单词详情视图，展示单词完整信息
- WordListView：`WordApp/Views/Components/WordListView.swift` - 单词列表视图，支持搜索和筛选
- CardView：`WordApp/Views/Components/CardView.swift` - 可复用的卡片组件
- Theme：`WordApp/Services/Theme.swift` - 主题样式系统，包含颜色、字体、布局常量
- NavigationCoordinator：`WordApp/Services/NavigationCoordinator.swift` - 导航管理

**Task 3.2 输出参考：**
- Word 模型：`WordApp/Models/Word.swift` - 单词数据模型，包含 word, frequency, tags, pos, meanings, phonetic, examples, isMastered 等字段
- Tag 模型：`WordApp/Models/Tag.swift` - 标签数据模型
- TagTypes：`WordApp/Models/TagTypes.swift` - 标签类型枚举

**Task 3.4 输出参考：**
- WordRepository：`WordApp/Services/WordRepository.swift` - 数据访问层，提供单词查询接口

**集成要点：**
- 单词卡片视图应该集成到 MainView 的导航菜单中
- 使用 Theme 系统确保样式一致性
- 使用 WordRepository 获取单词数据
- 卡片样式应该支持深色模式（通过 Theme 系统）

## Objective
实现单词卡片视图组件，支持卡片翻转、导航和信息展示，提供流畅的学习体验。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **创建单词卡片组件：** 
   - 创建 `WordApp/Views/WordCardView.swift` 文件
   - 创建 WordCardView 结构体，遵循 View 协议
   - 使用 ZStack 布局实现卡片正反面：
     - **正面：** 显示单词（大字体，居中），使用 Theme 的标题字体
     - **背面：** 显示单词的完整信息：
       - 音标（phonetic）- 使用斜体或特殊字体
       - 词性（pos）- 使用标签样式显示
       - 释义（meanings）- 列表显示，每个释义一行
       - 例句（examples）- 列表显示，每个例句一行，使用引用样式
   - 使用 CardView 组件作为卡片容器，确保样式统一
   - 卡片应该有合适的尺寸（建议宽度 400-500pt，高度 300-400pt）
   - 卡片应该有阴影和圆角，使用 Theme 的卡片样式

2. **实现卡片翻转动画：** 
   - 使用 SwiftUI 的 `rotation3DEffect` 实现 3D 翻转动画：
     - 定义翻转角度状态（@State var isFlipped: Bool）
     - 使用 `rotation3DEffect` 根据 isFlipped 状态旋转卡片
     - 翻转角度：0°（正面）和 180°（背面）
     - 翻转轴：Y 轴（.rotation3DEffect(.degrees(isFlipped ? 180 : 0), axis: (x: 0, y: 1, z: 0))）
   - 支持点击触发翻转：
     - 在卡片上添加 `.onTapGesture` 修改器
     - 点击时切换 isFlipped 状态
     - 使用 `withAnimation` 包装状态切换，实现流畅动画
   - 动画应该流畅自然：
     - 使用 `.easeInOut` 动画曲线
     - 动画时长：0.6-0.8 秒
     - 翻转时隐藏背面内容，避免内容重叠
   - 可选：支持手势触发翻转（使用 DragGesture）

3. **实现卡片导航：** 
   - 实现卡片导航功能：
     - **上一张：** 显示上一个单词（索引 -1）
     - **下一张：** 显示下一个单词（索引 +1）
     - **随机：** 随机选择一个单词
   - 使用按钮实现导航：
     - 创建导航按钮（上一张、下一张、随机）
     - 按钮样式使用 Theme 的按钮样式
     - 按钮应该清晰易用，支持图标和文字
   - 支持键盘快捷键：
     - 左方向键（←）：上一张
     - 右方向键（→）：下一张
     - 空格键：翻转卡片
     - 使用 `.onKeyPress` 或 `.keyboardShortcut` 实现
   - 更新当前单词索引：
     - 使用 @State 管理当前单词索引（currentIndex）
     - 导航时更新索引，确保不越界（0 <= currentIndex < words.count）
     - 索引更新时自动翻转回正面（isFlipped = false）
   - 显示当前进度（如 "3 / 50"）：
     - 在卡片底部或顶部显示当前单词位置
     - 使用 Theme 的次要文本样式

4. **实现卡片信息展示：** 
   - 展示单词的完整信息（使用 Task 3.2 的 Word 模型数据）：
     - **音标（phonetic）：** 
       - 如果存在，显示在单词下方
       - 使用斜体或特殊字体（如 "Times New Roman"）
       - 格式：/phonetic/ 或 [phonetic]
     - **词性（pos）：** 
       - 如果存在，显示为标签列表
       - 每个词性一个标签，使用 Theme 的标签样式
       - 格式：noun, verb, adj 等
     - **释义（meanings）：** 
       - 如果存在，列表显示所有释义
       - 每个释义一行，使用编号或项目符号
       - 格式：1. 释义1\n2. 释义2
     - **例句（examples）：** 
       - 如果存在，列表显示所有例句
       - 每个例句一行，使用引用样式（斜体或缩进）
       - 格式：• "例句1"\n• "例句2"
   - 格式化显示：
     - 音标、例句换行显示
     - 使用合适的间距和布局
     - 空值处理：如果字段为空，不显示该部分
   - 使用 Theme 的文本样式确保一致性：
     - 标题使用 Theme.titleFont
     - 正文使用 Theme.bodyFont
     - 次要信息使用 Theme.secondaryTextColor

5. **添加卡片样式定制：** 
   - 实现卡片样式定制功能：
     - **字体大小：** 支持小、中、大三种字体大小
     - **颜色主题：** 支持浅色、深色主题（自动跟随系统，或手动切换）
   - 使用 UserDefaults 存储用户偏好：
     - 创建 CardStyleSettings 结构体（Codable）
     - 包含 fontSize（String: "small", "medium", "large"）和 colorTheme（String: "light", "dark", "auto"）
     - 使用 UserDefaults 存储和读取设置
     - 创建 CardStyleManager 单例管理样式设置
   - 实时应用样式更改：
     - 使用 @AppStorage 或 @State 监听设置变化
     - 设置更改时立即更新卡片样式
     - 字体大小影响单词和文本的字体大小
     - 颜色主题影响卡片的背景色和文本颜色
   - 在设置界面中提供样式选择器（可选）：
     - 可以在 MainView 或单独的设置视图中添加样式选择器
     - 使用 Picker 或 SegmentedControl 选择字体大小和颜色主题

6. **集成到主界面：** 
   - 在 MainView 的导航菜单中添加"单词卡片"选项：
     - 添加 NavigationItem.wordCard 枚举值
     - 在 detailView 中添加 WordCardView 的路由
   - 传递必要的参数：
     - 传递 WordRepository 实例（使用 @EnvironmentObject）
     - 传递单词列表或单词查询条件
     - 传递初始单词索引（可选）

**技术实现：**
- 使用 SwiftUI 的 ZStack 实现卡片正反面
- 使用 rotation3DEffect 实现 3D 翻转动画
- 使用 @State 管理卡片状态（isFlipped, currentIndex）
- 使用 @EnvironmentObject 访问 WordRepository
- 使用 UserDefaults 存储样式设置
- 使用 Theme 系统确保样式一致性
- 支持键盘快捷键（.onKeyPress 或 .keyboardShortcut）
- 使用 CardView 组件作为容器

**设计决策：**
- 卡片尺寸：宽度 400-500pt，高度 300-400pt（可根据屏幕调整）
- 翻转动画：使用 rotation3DEffect，Y 轴旋转 180°，动画时长 0.6-0.8 秒
- 导航方式：按钮 + 键盘快捷键，支持上一张、下一张、随机
- 样式定制：字体大小（小、中、大）和颜色主题（浅色、深色、自动）
- 信息展示：正面显示单词，背面显示完整信息（音标、词性、释义、例句）

**特殊处理：**
- 空值处理：如果字段为空（如 phonetic、examples），不显示该部分
- 数组字段：pos、meanings、examples 是数组，需要列表显示
- 索引边界：导航时确保索引不越界（0 <= currentIndex < words.count）
- 翻转状态：导航时自动翻转回正面，避免显示错误内容
- 键盘快捷键：支持方向键和空格键，提升用户体验

## Expected Output
- **主要交付物：** 
  - `WordApp/Views/WordCardView.swift` - 单词卡片视图组件（400+ 行）
  - 卡片翻转动画、导航功能
  - 卡片信息展示和样式定制功能
- **成功标准：** 
  - 卡片可以正常显示单词（正面）和完整信息（背面）
  - 卡片翻转动画流畅自然
  - 卡片导航功能正常（上一张、下一张、随机）
  - 键盘快捷键正常工作
  - 卡片信息展示完整（音标、词性、释义、例句）
  - 卡片样式可以定制（字体大小、颜色主题）
  - 样式设置可以持久化存储
  - 集成到主界面，可以通过导航菜单访问
- **文件位置：** `WordApp/Views/WordCardView.swift`

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_05_核心学习功能/Task_5_1_实现单词卡片视图.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

