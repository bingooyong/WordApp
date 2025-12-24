# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 项目概述

这是一个 MBA 考研英语背单词应用，包含 Python 数据处理工具和 macOS SwiftUI App。

**当前版本**: v1.0.0
**项目状态**: 所有主要功能已完成并归档
**数据库版本**: 9

## 重要：开发前必读文档

在开始任何新开发之前，**必须**阅读以下文档：

1. **[项目实现总结](docs/v1.0.0-reference/PROJECT_IMPLEMENTATION_SUMMARY.md)** ⭐⭐⭐ - 所有已实现的功能、数据模型、服务层、UI 组件
2. **[设计文档总结](docs/v1.0.0-reference/DESIGN_DOCUMENTATION_SUMMARY.md)** ⭐⭐⭐ - 关键设计决策和架构设计
3. **[下个版本开发设置指南](docs/v1.0.0-reference/NEXT_VERSION_SETUP_GUIDE.md)** ⭐⭐ - 新版本开发流程和指南
4. **[技术架构文档](docs/ARCHITECTURE.md)** - 完整的系统架构、API 文档、数据库设计

完整归档位置: `.apm/archive/v1.0.0/`（163 个文件）

## 技术栈

### Swift/macOS App
- **语言**: Swift 5.9+
- **UI 框架**: SwiftUI
- **数据库**: SQLite.swift (0.15.0+)
- **最低版本**: macOS 14.0（可使用所有 macOS 14.0+ 原生 API，如 `onKeyPress`）
- **架构**: MVVM + Repository Pattern

### Python 数据工具
- **语言**: Python 3.14+
- **主要依赖**: nltk, deep-translator, beautifulsoup4, requests
- **虚拟环境**: `.venv/`（项目根目录）

## 常用命令

### Swift/macOS App 开发

```bash
# 打开 Xcode 项目
cd WordApp
open WordApp.xcodeproj

# 构建项目
xcodebuild -scheme WordApp -configuration Debug build

# 运行测试
xcodebuild test -scheme WordApp

# 运行单个测试类
xcodebuild test -scheme WordApp -only-testing:WordAppTests/JSONImportServiceTests
```

### Python 数据处理

```bash
# 激活虚拟环境
source .venv/bin/activate

# 安装依赖
pip install -r data_generator/requirements.txt

# 生成单词数据（主数据生成脚本）
cd data_generator
python generate_word_data.py

# 单词管理工具（交互式）
cd scripts
python word_manager.py

# 或使用启动脚本
./scripts/run_word_manager.sh  # Linux/macOS
```

## 项目结构

```
mba/
├── WordApp/                   # macOS 背单词 App
│   ├── Models/               # 数据模型（18 个文件）
│   ├── Views/                # SwiftUI 视图（30+ 个文件）
│   ├── ViewModels/           # 视图模型
│   ├── Services/             # 服务层（26 个文件）
│   ├── Tests/                # 单元测试和集成测试
│   └── WordApp.xcodeproj     # Xcode 项目
├── data_generator/           # Python 数据生成工具
├── scripts/                  # Python 数据处理脚本
├── data/                     # 数据文件目录
│   ├── raw/                  # 原始历年真题数据
│   ├── processed/            # 处理后的数据
│   └── config/               # 配置文件
├── docs/                     # 文档目录
│   ├── v1.0.0-reference/     # v1.0.0 参考文档
│   └── english/              # 历年真题（2010-2025）
└── .apm/                     # APM 项目管理和归档
```

## 架构设计

### MVVM + Repository Pattern

```
Views (SwiftUI)
    ↓ @EnvironmentObject
ViewModels (业务逻辑)
    ↓
Services (服务层)
    ├── DatabaseService (数据库访问)
    ├── WordRepository (单词仓库)
    ├── LearningQueueService (学习队列)
    ├── SM2Algorithm / LeitnerAlgorithm (遗忘曲线)
    ├── DeckService (词书管理)
    └── DifficultWordDetector (易忘词识别)
    ↓
Models (数据模型) + SQLite 数据库
```

### 核心服务层

- **DatabaseService**: 数据库连接、Schema 管理、基础 CRUD（单例）
- **WordRepository**: 高级单词查询、标签筛选、熟练掌握标记
- **LearningQueueService**: 新词队列和复习队列生成
- **ReviewScheduler**: 复习调度、优先级排序
- **SM2Algorithm / LeitnerAlgorithm**: 遗忘曲线算法实现
- **DeckService**: 词书创建和管理
- **DifficultWordDetector**: 易忘词识别（基于失败率）
- **UserFeedbackService**: 用户反馈记录
- **JSONImportService**: JSON 数据解析和验证
- **DatabaseImportService**: 批量数据导入

## 数据库设计

**当前版本**: 9

### 核心表

- **words**: 单词表（包含 SM-2 和 Leitner 算法字段）
- **tags**: 标签类型表
- **word_tags**: 单词-标签关联表（多对多）
- **user_feedback**: 用户反馈记录
- **decks**: 词书表
- **word_decks**: 单词-词书关联表
- **learning_tasks**: 学习任务表
- **word_learning_records**: 单词学习记录
- **daily_learning_records**: 每日学习记录
- **check_ins**: 打卡记录

### 关键索引

- `idx_words_is_mastered`: 用于复习队列（排除已掌握单词）
- `idx_words_next_review_time`: 用于复习调度
- `idx_word_tags_word_tag`: 用于标签查询
- `idx_user_feedback_word_id`: 用于学习统计

完整 Schema 见 `WordApp/Services/DatabaseService.swift`（约 97KB）

## 关键设计决策

### 1. 熟练掌握标记逻辑
- 已标记单词（`is_mastered = true`）**自动排除**在复习队列之外
- 但仍可在新词学习中学习
- 所有涉及复习的查询必须过滤 `is_mastered = 1`

### 2. 遗忘曲线算法
- 支持两种算法：SM-2（默认）和 Leitner 系统
- SM-2 使用：`familiarity_level`, `interval`, `ease_factor`, `next_review_time`
- Leitner 使用：`box_index`（5 个盒子，间隔：1天、3天、7天、14天、30天）

### 3. 易忘词识别
- **连续失败次数** ≥ 2
- **失败率** ≥ 50%
- 自动生成"易忘词"词书，定期更新

### 4. 数据导入流程
```
JSON 文件 → JSONImportService (验证)
         → DatabaseImportService (去重、冲突处理)
         → DatabaseService (批量插入)
```

### 5. macOS 14.0+ 要求
- 所有代码必须兼容 macOS 14.0+
- 可以使用 macOS 14.0+ 原生 API（如 `onKeyPress`）
- **无需**维护 macOS 13.0 兼容性代码

## 开发规范

### Swift 编码规范
- 优先使用 `struct` 而非 `class`
- 所有模型实现 `Codable`, `Identifiable`, `Equatable`
- 服务层使用协议抽象（`*ServiceProtocol`）
- 核心服务使用单例模式（DatabaseService, Theme）
- 使用 `@MainActor` 标记 ViewModel
- 错误处理使用 `Result` 类型或 `async throws`

### Python 编码规范
- 模块化设计，使用类或函数封装
- 配置项集中在脚本顶部
- 使用翻译缓存（`docs/translation_cache.json`）
- 所有文件使用 UTF-8 编码

### JSON 数据格式规范
严格遵循 `docs/data_format_specification.md` 定义的格式：
- 必需字段：`word`, `frequency`, `tags`
- 可选字段：`pos`, `meanings`, `phonetic`, `examples`, `is_mastered`
- 标签格式：`{"year": [2018], "question_type": ["reading_a"], ...}`

## 测试策略

### 单元测试
```bash
# 运行所有测试
xcodebuild test -scheme WordApp

# 运行特定测试
xcodebuild test -scheme WordApp \
  -only-testing:WordAppTests/JSONImportServiceTests/testValidJSONImport
```

### 测试文件位置
- `WordApp/Tests/JSONImportServiceTests.swift` - JSON 导入测试
- `WordApp/Tests/ComprehensiveImportTests.swift` - 综合导入测试
- `WordApp/Tests/IntegrationTests.swift` - 集成测试
- `WordApp/Tests/DifficultWordDetectorTests.swift` - 易忘词检测测试

### 测试数据
- 测试 JSON 文件位于 `WordApp/Tests/TestData/`
- 使用真实的历年真题数据样本

## 性能优化

### 数据库优化
- 批量操作使用事务：`db.transaction { ... }`
- 为高频查询字段创建索引
- 使用 JOIN 减少查询次数

### UI 优化
- 使用 `LazyVStack` 延迟加载列表
- 耗时操作使用 `Task` 和 `async/await`
- 使用 `@StateObject` 避免重复创建

### 算法优化
- 易忘词检测结果缓存
- 复习队列排序使用稳定排序
- 批量更新单词复习信息

## 常见问题

### Xcode 项目配置
- 如果 Xcode 项目不存在，参考 `WordApp/PROJECT_SETUP.md`
- SQLite.swift 依赖：通过 Swift Package Manager 添加 `https://github.com/stephencelis/SQLite.swift`
- 如果遇到"Missing package product"，清理并重新解析包

### Python 环境
- 首次运行需下载 NLTK 数据：
  ```python
  import nltk
  nltk.download('wordnet')
  nltk.download('omw-1.4')
  nltk.download('averaged_perceptron_tagger')
  ```
- 翻译功能需要网络连接

### 数据库迁移
- 修改 Schema 时，更新 `DatabaseService.swift` 中的版本号
- 在 `performMigration()` 中添加迁移逻辑
- 测试时使用独立的测试数据库

## 扩展性设计

### 添加新标签类型
- 无需修改数据库 Schema
- 在 `TagTypes.swift` 中添加新的标签类型枚举
- 在 JSON 数据中包含新标签即可

### 添加新的遗忘曲线算法
- 创建新的算法类（实现 `ForgettingCurveAlgorithm` 协议）
- 在 `ReviewScheduler` 中集成
- 在设置中添加算法选择

### 添加新的词书类型
- 使用 `DeckService.createDeck()` 创建
- 设置 `is_auto_generated` 标志
- 实现自动更新逻辑（参考 `DifficultWordDeckService`）

## 相关文档

- `README.md` - 项目使用指南
- `docs/ARCHITECTURE.md` - 完整技术架构
- `docs/DEVELOPMENT.md` - 开发指南
- `docs/data_format_specification.md` - JSON 数据格式规范
- `WordApp/PROJECT_SETUP.md` - Xcode 项目设置
- `.cursor/rules/` - Cursor 规则（项目概述、架构设计、编码规范等）
