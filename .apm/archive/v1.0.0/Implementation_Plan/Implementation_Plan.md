# MBA 考研英语背单词 App – Implementation Plan

**Memory Strategy:** Dynamic-MD (directory structure with Markdown logs)
**Last Modification:** Manager Agent 1 - Skipped Phase 2 (data generation scripts) to prioritize App development; Phase 2 will be completed later when needed
**Project Overview:** 开发一款 macOS 本地背单词 App，支持历年真题词汇导入、遗忘曲线复习、熟练掌握标记和易忘词自动沉淀。项目包括数据生成脚本（Python）和 Swift App（SwiftUI + SQLite）两部分，采用标签体系支持多维度词汇管理。**注意：** Phase 2（数据生成脚本）已跳过，将使用测试数据先开发 App，脚本开发将在后续完成。

## Phase 1: 数据架构与模型设计 - Agent_DataArchitect

### Task 1.1 – 设计 JSON 数据格式规范 │ Agent_DataArchitect

**Objective:** 设计标准化的 JSON 数据格式规范，支持单词数据、标签体系和元数据的完整表达，为数据生成脚本和 App 导入功能提供统一的数据交换格式。

**Output:** 
- JSON 格式规范文档（`docs/data_format_specification.md`），包含：
  - 完整的 JSON 结构定义
  - 所有字段的类型和约束说明
  - 完整的示例 JSON（至少包含 3-5 个单词示例）
  - 字段验证规则

**Guidance:**
- 格式必须支持灵活的标签体系（tags 对象），允许未来扩展新标签类型
- 必须包含 is_mastered 字段以支持熟练掌握标记功能
- metadata 对象必须包含 tag_schema 以描述标签类型定义
- 参考现有 Python 脚本的数据结构，确保兼容性
- 使用 UTF-8 编码，确保中文支持
- Depends on: 无前置依赖

- 定义 JSON 根结构（words 数组 + metadata 对象）
- 定义单词对象字段（word, frequency, tags, pos, meanings, phonetic, examples, is_mastered）
- 定义标签体系基础结构（tags 对象的基本格式，支持多维度标签）
- 定义 metadata 对象（generated_at, total_words, tag_schema）
- 创建 JSON 格式规范文档（Markdown 格式，包含完整示例和字段说明）

### Task 1.2 – 设计 SQLite 数据库 Schema │ Agent_DataArchitect

**Objective:** 设计支持标签体系、熟练掌握标记和多维度查询的 SQLite 数据库 Schema，确保数据完整性、查询性能和未来扩展性。

**Output:**
- Schema SQL 文件（`.apm/Data/schema.sql`），包含所有 CREATE TABLE 和 CREATE INDEX 语句
- Schema 设计文档（`.apm/Data/schema_design.md`），说明：
  - 表结构设计理由
  - 索引选择依据和性能考虑
  - 数据关系图
  - 未来扩展建议

**Guidance:**
- 必须支持多对多关系（单词-标签），使用关联表 word_tags
- is_mastered 字段必须建立索引以支持快速筛选
- 标签表设计必须支持动态标签类型扩展
- 考虑查询性能，为常用查询路径建立复合索引
- 使用 SQLite 标准数据类型，确保跨平台兼容性
- Depends on: Task 1.1 Output（JSON 格式规范）

1. **设计核心表结构:** 设计 words 表，包含 id (PRIMARY KEY), word (UNIQUE, INDEXED), frequency, pos, meanings (TEXT), phonetic, examples (TEXT), is_mastered (BOOLEAN, INDEXED), created_at, updated_at
2. **设计标签表结构:** 设计 tags 表（id, name, type, description）和 word_tags 关联表（word_id, tag_id, value, PRIMARY KEY(word_id, tag_id)）
3. **设计年份标签数据模型:** 在 word_tags 表中支持 year 标签类型，value 字段存储年份整数，支持一个单词关联多个年份
4. **设计题型标签数据模型:** 在 word_tags 表中支持 question_type 标签类型，value 字段存储字符串（reading, translation, cloze 等）
5. **设计索引策略:** 为 words.word 创建唯一索引，为 word_tags(word_id, tag_id) 创建复合索引，为 is_mastered 创建索引，为常用查询组合创建复合索引
6. **生成完整 Schema SQL 文件:** 编写包含所有 CREATE TABLE、CREATE INDEX 语句的 SQL 文件，确保语句可重复执行（使用 IF NOT EXISTS）
7. **创建 Schema 设计文档:** 编写设计文档，说明每个表的设计理由、索引选择依据、性能优化考虑和未来扩展方向

### Task 1.3 – 定义 Swift 数据模型（Codable） │ Agent_DataArchitect

**Objective:** 定义与 JSON 格式和数据库 Schema 对应的 Swift Codable 数据模型，支持 JSON 解析、数据库操作和类型安全的数据访问。

**Output:**
- Swift 模型文件（`WordApp/Models/Word.swift`, `WordApp/Models/Tag.swift`, `WordApp/Models/TagTypes.swift`）
- 所有模型必须实现 Codable 协议，支持 JSON 序列化/反序列化
- 模型文件包含完整的文档注释和类型定义

**Guidance:**
- 模型必须与 Task 1.1 的 JSON 格式完全兼容
- 模型设计必须考虑数据库操作需求（如可选字段处理）
- 使用 Swift 标准类型（String, Int, Bool, Array, Dictionary）
- 标签枚举必须支持 Codable，便于 JSON 转换
- 考虑未来扩展性，使用协议或泛型设计
- 模型文件应创建在 Task 1.5 创建的 Xcode 项目中，确保可以编译测试
- Depends on: Task 1.1 Output（JSON 格式规范）、Task 1.2 Output（数据库 Schema）和 Task 1.5 Output（Xcode 项目基础架构）

1. **定义 Word 结构体:** 创建 Word.swift，定义包含 word, frequency, tags (Dictionary<String, [Any]>), pos (Array<String>), meanings (Array<String>), phonetic (String?), examples (Array<String>?), is_mastered (Bool) 的结构体，实现 Codable
2. **定义 Tag 结构体:** 创建 Tag.swift，定义包含 name, type, value 的结构体，支持多种值类型（String, Int, Bool）
3. **定义标签体系枚举:** 创建 TagTypes.swift，定义 QuestionType 枚举（reading, translation, cloze 等）和其他标签类型枚举，所有枚举实现 Codable
4. **实现 JSON 到 Swift 模型的 Codable 映射:** 为复杂字段（如 tags 字典）实现自定义 CodingKeys 和 init(from decoder:) 方法，确保 JSON 解析正确
5. **创建 Models 目录结构并组织模型文件:** 在 WordApp 项目下创建 Models/ 目录，将模型文件按功能组织，添加必要的导入语句和文档注释

### Task 1.4 – 设计标签体系详细规范 │ Agent_DataArchitect

**Objective:** 设计灵活的标签体系详细规范，支持多维度词汇分类和查询，提供扩展机制以支持未来新标签类型的添加。

**Output:**
- 标签体系设计文档（`docs/tag_system_design.md`），包含：
  - 核心标签类型详细规范
  - 标签值规范和验证规则
  - 标签扩展机制说明
  - JSON 示例、查询示例和扩展指南

**Guidance:**
- 标签体系必须支持用户提出的灵活扩展需求（tag 年份、tag 题型等）
- 核心标签类型：year (Integer[]), question_type (String[]), difficulty (String[]), is_high_frequency (Boolean)
- 必须提供清晰的标签值规范（year 范围：2010-2025+，question_type 枚举值等）
- 扩展机制必须支持在不修改核心代码的情况下添加新标签类型
- 文档必须包含实际使用示例，便于 Implementation Agent 理解
- Depends on: Task 1.1 Output（JSON 格式规范中的标签基础结构）

- 定义核心标签类型详细规范（year: Integer[]，支持多个年份；question_type: String[]，支持多种题型；difficulty: String[]，支持难度等级；is_high_frequency: Boolean，标记高频词）
- 定义标签值规范（year 范围：2010-2025 及未来年份；question_type 枚举值：reading, translation, cloze, new_question_type；difficulty 等级：easy, medium, hard）
- 设计标签扩展机制（定义标签注册机制、标签值验证规则、如何在不修改核心代码的情况下添加新标签类型）
- 创建标签使用示例（提供完整的 JSON 示例展示多标签组合、提供 SQL 查询示例展示多维度筛选、提供扩展指南说明如何添加新标签）
- 创建标签体系设计文档（补充 Task 1.1 的格式规范，提供标签体系的详细设计说明、使用场景和最佳实践）

### Task 1.5 – 创建 Xcode 项目基础架构 │ Agent_SwiftDeveloper_UI

**Objective:** 创建新的 Xcode 项目，配置项目设置和目录结构，添加必要的依赖，建立可编译运行的基础框架，确保后续任务可以在实际项目中测试和验证。

**Output:**
- Xcode 项目文件（`WordApp.xcodeproj`）
- 项目目录结构（Models/, Views/, ViewModels/, Services/, Data/）
- Swift Package Manager 依赖配置（SQLite.swift）
- 可编译运行的 Hello World 基础 App

**Guidance:**
- 项目类型：macOS App，使用 SwiftUI 框架
- 最低版本：macOS 13.0
- Bundle Identifier：com.mba.wordapp（或用户指定）
- 必须配置 Swift Package Manager，添加 SQLite.swift 依赖
- 目录结构必须清晰，便于后续开发
- 必须确保项目可以成功编译运行，显示基础界面
- Depends on: 无前置依赖

1. **创建新的 Xcode 项目:** 创建新的 Xcode 项目（macOS App，SwiftUI，最低版本 macOS 13），项目名称 WordApp
2. **配置项目设置:** 配置项目设置（Bundle Identifier：com.mba.wordapp，版本号：1.0.0，构建配置：Debug/Release）
3. **创建目录结构:** 创建目录结构（Models/、Views/、ViewModels/、Services/、Data/），在 Xcode 中创建对应的 Group
4. **配置 Swift Package Manager 依赖:** 配置 Swift Package Manager 依赖（添加 SQLite.swift：https://github.com/stephencelis/SQLite.swift，版本选择最新稳定版）
5. **创建基础 App 入口:** 创建基础的 App 入口文件（WordApp.swift），显示简单的 Hello World 界面，确保项目可以编译运行
6. **验证项目可编译运行:** 验证项目可以成功编译并在模拟器/真机上运行，显示基础界面

## Phase 2: 数据生成脚本开发 - Agent_DataGenerator

### Task 2.1 – 分析现有 Python 脚本结构 │ Agent_DataGenerator

**Objective:** 分析现有 Python 脚本的功能、结构和数据流，识别需要保留的核心功能和需要重构的部分，为新的数据生成脚本架构设计提供基础。

**Output:**
- 脚本分析文档（`data_generator/script_analysis.md`），包含：
  - 现有脚本功能清单
  - 数据流分析
  - 需要保留的功能列表
  - 需要重构的部分清单

**Guidance:**
- 仔细分析 `docs/generate_word_stats.py` 和 `docs/word_manager.py` 的代码结构
- 必须保留的功能：单词统计逻辑、排除词库处理、翻译缓存机制
- 需要重构的部分：输出格式（从 Markdown 改为 JSON）、标签提取逻辑、数据模型
- 分析时注意识别可复用的代码片段
- Depends on: 无前置依赖

- 分析 `generate_word_stats.py` 的核心功能（单词统计逻辑、NLTK 词性提取、翻译获取、Markdown 生成）
- 分析 `word_manager.py` 的功能模块（排除词库加载机制、文件处理流程、统计报告生成）
- 识别需要保留的功能（单词统计 Counter 逻辑、排除词库 JSON 加载、翻译缓存 JSON 机制）
- 识别需要重构的部分（输出格式从 Markdown 改为 JSON、新增标签提取功能、数据模型转换）

### Task 2.2 – 设计数据生成脚本架构 │ Agent_DataGenerator

**Objective:** 设计模块化的数据生成脚本架构，定义清晰的模块职责、数据流和接口规范，为后续模块实现提供架构基础。

**Output:**
- 架构设计文档（`data_generator/architecture_design.md`），包含模块职责说明、数据流图、接口规范
- 目录结构规划（`data_generator/` 目录及子目录结构）

**Guidance:**
- 模块化架构：word_extractor, tag_extractor, word_processor, excluded_words_handler, json_generator
- 数据流：Markdown 文件 → 单词提取 → 标签提取 → 数据处理 → 排除词处理 → JSON 输出
- 模块接口必须明确定义函数签名、输入输出格式、错误处理约定
- 文件组织必须清晰，便于维护和扩展
- Depends on: Task 2.1 Output（现有脚本分析结果）

- 设计模块化架构（word_extractor 负责单词提取，tag_extractor 负责标签提取，word_processor 负责单词处理，excluded_words_handler 负责排除词和熟练掌握标记，json_generator 负责 JSON 输出）
- 定义数据流（Markdown 文件 → 单词提取 → 标签提取 → 数据处理 → 排除词处理 → JSON 输出，明确每个步骤的输入输出）
- 定义模块接口（为每个模块定义函数签名、输入输出格式、错误处理约定，确保模块间解耦）
- 设计文件组织结构（data_generator/ 目录结构、模块文件划分、配置文件位置、测试文件位置）
- 创建架构设计文档（模块职责说明、数据流图、接口规范、使用示例）

### Task 2.3 – 实现标签提取逻辑 │ Agent_DataGenerator

**Objective:** 实现从文件名和内容中提取标签的逻辑，支持年份标签和题型标签的自动提取，为数据生成流程提供标签信息。

**Output:**
- `data_generator/tag_extractor.py` 模块文件，包含标签提取函数
- 支持年份标签提取（从文件名如 "2018.md" 提取 year: [2018]）
- 支持题型标签推断（默认 reading，支持扩展）
- 标签验证功能

**Guidance:**
- 年份提取使用正则表达式匹配文件名中的年份（2010-2025+）
- 题型推断：默认 reading，可通过文件名或内容推断其他题型
- 标签组合必须符合 Task 1.1 的 JSON 格式规范
- 标签验证必须参考 Task 1.4 的标签值规范
- Depends on: Task 2.2 Output（架构设计）

1. **实现年份标签提取:** 使用正则表达式从文件名提取年份（如 "2018.md" → year: [2018]），支持多年份文件，返回整数列表
2. **实现题型标签推断:** 从文件名或内容推断题型，默认 reading，支持通过配置扩展其他题型（translation, cloze 等），返回字符串列表
3. **实现标签组合逻辑:** 将年份、题型等标签组合成符合 JSON 格式的 tags 对象（Dictionary 格式）
4. **实现标签验证:** 验证标签值是否符合规范（年份范围、题型枚举值等），不符合规范的标签应记录警告
5. **创建 tag_extractor.py 模块并导出提取函数:** 创建模块文件，实现 extract_tags_from_filename(filename) 和 validate_tags(tags) 等函数，添加文档注释

### Task 2.4 – 更新单词统计与处理逻辑 │ Agent_DataGenerator

**Objective:** 更新现有单词统计和处理逻辑，保留核心功能，集成到新的数据模型格式，支持批量处理和性能优化。

**Output:**
- `data_generator/word_processor.py` 模块文件，包含单词统计和处理函数
- 支持单词统计、词性提取、翻译获取和数据格式化
- 优化的批量处理能力

**Guidance:**
- 必须保留现有 Counter 逻辑和 get_word_info 功能
- 翻译缓存机制必须保留，使用现有的 translation_cache.json
- 数据格式化必须符合 Task 1.1 的 JSON 格式规范
- 考虑性能优化，支持批量处理大量单词
- Depends on: Task 2.2 Output（架构设计）

1. **更新单词统计逻辑:** 保留现有 Counter 逻辑，添加频率计算（总出现次数），支持从 Markdown 文本中提取单词并统计
2. **集成 NLTK 词性提取:** 保留现有 get_word_info 功能，优化性能（批量处理、缓存结果），提取词性（pos）和中文释义（meanings）
3. **集成翻译获取:** 保留现有翻译缓存逻辑（使用 translation_cache.json），支持批量处理，减少重复请求
4. **实现数据格式化:** 将统计结果格式化为新数据模型格式（包含 word, frequency, pos, meanings, phonetic, examples 等字段）
5. **创建 word_processor.py 模块并导出处理函数:** 创建模块文件，实现 process_words(text, excluded_words) 等函数，添加文档注释和错误处理

### Task 2.5 – 实现排除词库集成与熟练掌握标记 │ Agent_DataGenerator

**Objective:** 实现排除词库的加载和应用，支持从排除词库自动标记熟练掌握的单词，确保这些单词在数据生成时被正确标记。

**Output:**
- `data_generator/excluded_words_handler.py` 模块文件，包含排除词库处理函数
- 支持排除词库加载、排除逻辑应用和熟练掌握自动标记
- 数据验证功能

**Guidance:**
- 排除词库文件路径：`docs/english/excluded_words.json`
- 排除词必须自动标记 is_mastered: true
- 熟练掌握标记必须符合 Task 1.1 的 JSON 格式规范
- 必须支持数据验证，确保标记数据正确
- Depends on: Task 2.2 Output（架构设计）

1. **实现排除词库加载:** 从 excluded_words.json 加载排除词列表，支持 JSON 格式解析，处理文件不存在的情况
2. **实现排除逻辑应用:** 在单词统计时过滤排除词，确保排除词不进入统计结果，但保留用于标记
3. **实现熟练掌握自动标记逻辑:** 排除词自动标记 is_mastered: true，集成到数据处理流程，确保标记数据写入 JSON
4. **实现熟练掌握标记数据验证:** 验证标记数据是否符合格式规范（is_mastered 必须是布尔值），记录验证错误
5. **创建 excluded_words_handler.py 模块并导出处理函数:** 创建模块文件，实现 load_excluded_words(file_path) 和 mark_mastered_words(words, excluded_words) 等函数

### Task 2.6 – 实现 JSON 输出生成 │ Agent_DataGenerator

**Objective:** 实现将处理后的单词数据转换为标准 JSON 格式并输出，确保数据格式符合规范，包含完整的 metadata 信息。

**Output:**
- `data_generator/json_generator.py` 模块文件，包含 JSON 生成函数
- 标准 JSON 格式输出文件（符合 Task 1.1 的格式规范）
- 包含完整的 metadata 信息

**Guidance:**
- JSON 格式必须完全符合 Task 1.1 的格式规范
- 必须使用 UTF-8 编码，确保中文正确显示
- metadata 必须包含 generated_at, total_words, tag_schema
- JSON 输出应该格式化（indent=2），便于阅读和调试
- Depends on: Task 2.2 Output（架构设计）、Task 2.4 Output（单词处理）、Task 2.5 Output（熟练掌握标记）

1. **实现数据模型转换:** 将处理后的单词数据转换为 JSON 格式的数据模型，确保所有字段符合规范（word, frequency, tags, pos, meanings, phonetic, examples, is_mastered）
2. **构建 JSON 根结构:** 构建包含 words 数组和 metadata 对象的 JSON 根结构，确保结构完整
3. **生成 metadata 信息:** 生成 metadata 对象，包含 generated_at（ISO 格式时间戳）、total_words（单词总数）、tag_schema（标签类型定义）
4. **实现 JSON 序列化和格式化:** 使用 json 模块进行序列化，确保 UTF-8 编码（ensure_ascii=False），格式化输出（indent=2）
5. **创建 json_generator.py 模块并导出生成函数:** 创建模块文件，实现 generate_json(words_data, metadata) 和 save_json(data, output_path) 等函数

### Task 2.7 – 创建数据生成脚本主程序 │ Agent_DataGenerator

**Objective:** 创建数据生成脚本的主程序，整合所有模块，实现完整的数据生成流程，支持命令行参数和错误处理。

**Output:**
- `data_generator/generate_word_data.py` 主程序文件
- 可执行的命令行工具，支持从 Markdown 文件生成 JSON 数据
- 完整的错误处理和日志输出

**Guidance:**
- 必须整合所有模块（tag_extractor, word_processor, excluded_words_handler, json_generator）
- 命令行参数：输入目录（--input）、输出文件（--output）、选项参数（--verbose 等）
- 错误处理必须友好，提供清晰的错误信息
- 进度提示应该显示处理进度（使用 tqdm 或类似工具）
- Depends on: Task 2.3, 2.4, 2.5, 2.6 Output（所有模块）

1. **导入所有数据生成模块:** 导入 tag_extractor, word_processor, excluded_words_handler, json_generator 模块
2. **实现主数据生成流程:** 实现完整流程：扫描 Markdown 文件 → 提取标签 → 处理单词 → 应用排除词 → 生成 JSON，确保流程正确
3. **实现命令行参数解析:** 使用 argparse 实现命令行参数解析，支持 --input（输入目录）、--output（输出文件）、--verbose（详细输出）等参数
4. **实现错误处理和日志输出:** 实现文件读取错误、处理错误、进度提示，使用 logging 模块记录日志
5. **实现主函数入口:** 实现 if __name__ == "__main__" 入口，调用主流程函数
6. **创建 generate_word_data.py 主程序文件:** 创建主程序文件，添加 shebang（#!/usr/bin/env python3）和文档注释

### Task 2.8 – 测试数据生成脚本并生成示例数据 │ Agent_DataGenerator

**Objective:** 测试数据生成脚本的完整功能，生成示例 JSON 数据文件，验证数据格式和内容的正确性，生成测试报告。

**Output:**
- 示例 JSON 数据文件（至少一个完整年份的数据，如 `docs/english/2018_words.json`）
- 测试报告（`data_generator/test_report.md`），包含测试结果、数据统计、问题清单
- 验证结果确认数据格式和内容正确性

**Guidance:**
- 使用现有真题文件（如 `docs/english/2018.md`）进行测试
- JSON 格式验证必须使用 json 模块验证语法，使用 Task 1.1 规范验证结构
- 数据内容验证必须检查单词数量、标签正确性、元数据完整性
- 测试报告应该详细记录测试过程和结果
- Depends on: Task 2.7 Output（主程序）

1. **执行数据生成脚本测试:** 使用现有真题文件（如 2018.md）运行脚本，确保脚本能够正常执行，记录执行时间和错误
2. **生成示例 JSON 数据文件:** 生成至少一个完整年份的数据（如 2018 年），确保文件格式正确，包含完整的单词数据和 metadata
3. **验证 JSON 格式正确性:** 使用 json 模块验证 JSON 语法，使用 Task 1.1 规范验证结构（words 数组、metadata 对象、字段完整性）
4. **验证数据内容完整性:** 验证单词数量是否合理、标签是否正确（年份、题型）、元数据是否完整（generated_at, total_words, tag_schema）
5. **生成测试报告:** 生成测试报告，包含测试结果（通过/失败）、数据统计（单词数、标签数）、问题清单（如有问题）

### Task 2.9 – 完善单词信息提取功能 │ Agent_DataGenerator

**Objective:** 完善和测试单词信息提取功能（词性、释义、音标、例句），确保生成的 JSON 数据包含完整的单词信息字段，提升数据质量。

**Output:**
- 完善的 `word_info_extractor.py` 模块
- 包含完整字段的 JSON 数据文件（pos, meanings, phonetic, examples）
- 测试报告和验证结果

**Guidance:**
- 必须确保词性、释义、音标、例句提取功能正常工作
- 必须处理 API 限流、错误处理和缓存机制
- 必须优化性能，支持批量处理大量单词
- 必须验证生成的数据包含所有可选字段
- Depends on: Task 2.8 Output（测试数据生成脚本）

1. **完善词性提取功能:** 确保 NLTK 词性提取正常工作，处理提取失败的情况，优化提取性能（批量处理、缓存结果）
2. **完善释义提取功能:** 确保中文释义提取正常工作，使用翻译 API 或本地缓存，处理翻译失败的情况，优化翻译性能（批量处理、缓存结果）
3. **完善音标提取功能:** 确保 Free Dictionary API 音标提取正常工作，处理 API 限流和错误，优化提取性能（缓存机制、重试逻辑）
4. **完善例句提取功能:** 确保 Free Dictionary API 例句提取正常工作，处理 API 限流和错误，优化提取性能（缓存机制、重试逻辑）
5. **优化缓存机制:** 优化 word_detail_cache.json 缓存机制，支持增量更新，处理缓存失效情况，提升缓存命中率
6. **处理 API 限流和错误:** 实现 API 限流处理（请求间隔、重试机制），处理网络错误和 API 错误，提供友好的错误提示
7. **重新生成完整数据:** 使用完善的功能重新生成 JSON 数据文件，确保包含 pos, meanings, phonetic, examples 字段，验证数据完整性
8. **生成测试报告:** 生成测试报告，包含功能测试结果、数据质量评估、性能统计、问题清单（如有问题）

## Phase 3: Swift App 基础框架 - Agent_SwiftDeveloper_UI, Agent_SwiftDeveloper_Data

### Task 3.1 – 扩展 Xcode 项目结构 │ Agent_SwiftDeveloper_UI

**Objective:** 扩展 Phase 1 创建的 Xcode 项目，添加完整的 MVVM 架构目录结构，为后续功能开发建立完整的项目框架。

**Output:**
- 扩展的项目目录结构（完整的 Views/, ViewModels/, Services/, Data/ 目录）
- 项目架构文档说明
- 确保项目结构清晰，便于后续开发

**Guidance:**
- 项目已在 Phase 1 的 Task 1.5 中创建，本任务负责扩展和完善项目结构
- 必须确保所有目录结构清晰，符合 MVVM 架构模式
- 为后续功能开发预留完整的目录结构
- 可以添加项目架构说明文档
- Depends on: Task 1.5 Output by Agent_SwiftDeveloper_UI（Xcode 项目基础架构）

1. **检查现有项目结构:** 检查 Task 1.5 创建的项目结构，确认基础目录和配置已就绪
2. **扩展目录结构:** 在现有项目基础上，完善目录结构（确保 Views/, ViewModels/, Services/, Data/ 目录完整），在 Xcode 中创建对应的 Group
3. **添加架构文档:** 创建项目架构说明文档（可选），说明目录结构和 MVVM 架构设计
4. **验证项目结构:** 验证项目结构清晰，所有目录已创建，项目可以正常编译运行

### Task 3.2 – 实现数据模型层 │ Agent_SwiftDeveloper_Data

**Objective:** 基于 Phase 1 设计的数据模型，在 Swift App 中实现完整的数据模型层，支持 Codable 协议和数据库操作。

**Output:**
- Swift 模型文件（`WordApp/Models/Word.swift`, `WordApp/Models/Tag.swift`, `WordApp/Models/TagTypes.swift`）
- 所有模型实现 Codable 协议
- 模型验证逻辑

**Guidance:**
- 模型必须基于 Task 1.3 的设计（Agent_DataArchitect 的输出）
- 必须实现 Codable 协议，支持 JSON 序列化/反序列化
- 模型设计必须考虑数据库操作需求
- 模型验证逻辑必须检查数据完整性
- Depends on: Task 1.3 Output by Agent_DataArchitect（Swift 数据模型设计）

1. **创建 Word.swift 模型文件:** 基于 Phase 1 设计的 Codable 模型，创建 Word 结构体，包含所有必需字段（word, frequency, tags, pos, meanings, phonetic, examples, is_mastered），实现 Codable
2. **创建 Tag.swift 模型文件:** 创建 Tag 结构体，包含 name, type, value 字段，支持多种值类型（String, Int, Bool），实现 Codable
3. **创建 TagTypes.swift 枚举文件:** 创建 QuestionType 枚举（reading, translation, cloze 等）和其他标签类型枚举，所有枚举实现 Codable 和 CaseIterable
4. **实现模型间的关联关系:** 实现 Word 与 Tag 的关联关系，使用标识符（ID）建立关联，支持多对多关系
5. **添加模型验证逻辑:** 实现数据完整性检查（必填字段验证、类型验证、范围验证），添加验证方法 validate()

### Task 3.3 – 实现数据库服务层 │ Agent_SwiftDeveloper_Data

**Objective:** 实现 SQLite 数据库服务层，提供数据库连接管理、表结构初始化、基础 CRUD 操作和标签查询功能。

**Output:**
- `WordApp/Services/DatabaseService.swift` 文件
- 数据库连接管理、初始化、CRUD 操作和查询功能
- 数据库迁移逻辑

**Guidance:**
- 使用 SQLite.swift 库进行数据库操作
- 数据库文件位置：应用沙盒的 Documents 目录
- Schema 必须基于 Task 1.2 的设计（Agent_DataArchitect 的输出）
- 必须支持事务处理，确保数据一致性
- 数据库迁移逻辑必须支持未来 Schema 变更
- Depends on: Task 1.2 Output by Agent_DataArchitect（数据库 Schema）和 Task 3.2 Output（数据模型）

1. **创建 DatabaseService.swift:** 创建 DatabaseService 类，使用 SQLite.swift 管理数据库连接，实现单例模式，提供数据库连接属性
2. **实现数据库初始化:** 实现数据库初始化方法，执行 Task 1.2 的 Schema SQL，创建所有表结构，处理初始化错误
3. **实现基础 CRUD 操作:** 实现 Word 的增删改查操作（create, read, update, delete），使用 SQLite.swift 的 API，支持事务处理
4. **实现标签查询功能:** 实现按标签筛选单词的功能，支持多维度标签查询（年份、题型等），使用 JOIN 查询关联表
5. **实现数据库迁移逻辑:** 实现数据库迁移逻辑，支持版本管理，在 Schema 变更时自动迁移数据，保留现有数据

### Task 3.4 – 实现 Repository 模式 │ Agent_SwiftDeveloper_Data

**Objective:** 实现 Repository 模式，提供数据访问抽象层，封装数据库操作，支持单词查询、标签查询和熟练掌握标记查询。

**Output:**
- `WordApp/Services/WordRepository.swift` 文件
- Repository 接口和实现，提供数据访问抽象
- 支持单元测试的接口设计

**Guidance:**
- Repository 模式必须封装 DatabaseService，提供高级查询接口
- 必须支持按条件查询、分页查询、多维度标签筛选
- 熟练掌握标记查询必须支持 is_mastered 筛选
- Repository 接口设计必须便于单元测试（可注入依赖）
- Depends on: Task 3.3 Output（数据库服务层）

1. **创建 WordRepository.swift:** 创建 WordRepository 协议和实现类，定义数据访问接口，注入 DatabaseService 依赖
2. **实现单词查询接口:** 实现按条件查询（按单词、频率范围等）、分页查询（支持 limit 和 offset），返回 Word 数组
3. **实现标签查询接口:** 实现多维度标签筛选（按年份、题型、难度等），支持组合查询，使用 Repository 模式封装复杂查询逻辑
4. **实现熟练掌握标记查询:** 实现 is_mastered 筛选功能，支持查询已标记/未标记单词，返回符合条件的 Word 数组
5. **实现 Repository 测试接口:** 设计 Repository 接口便于单元测试，支持依赖注入，提供 Mock 实现用于测试

### Task 3.5 – 搭建 MVVM 基础架构 │ Agent_SwiftDeveloper_UI

**Objective:** 搭建 MVVM 架构基础，创建 ViewModel 基类、导航管理、基础 UI 组件、主题样式管理和 App 主入口。

**Output:**
- MVVM 架构基础文件（ViewModel 协议、导航管理、基础组件、主题样式、App 入口）
- 可复用的 UI 组件库
- 统一的主题和样式系统

**Guidance:**
- ViewModel 必须遵循 ObservableObject 协议
- 导航管理使用 NavigationStack（iOS 16+）或 NavigationView（兼容旧版本）
- 基础组件必须可复用，遵循 SwiftUI 最佳实践
- 主题样式必须支持深色模式
- Depends on: Task 3.4 Output by Agent_SwiftDeveloper_Data（Repository 层）

1. **创建基础 ViewModel 协议:** 创建 BaseViewModel 协议，遵循 ObservableObject，提供通用属性和方法（如 loading, error），作为所有 ViewModel 的基类
2. **实现导航管理:** 实现导航管理（使用 NavigationStack），创建 NavigationCoordinator 管理导航状态，支持路由和参数传递
3. **创建基础 View 组件:** 创建可复用的 UI 组件（如 CardView, ButtonView, ListView），遵循 SwiftUI 组件设计模式，支持自定义样式
4. **实现主题和样式管理:** 创建 Theme 和 Style 管理器，定义颜色、字体、布局常量，支持深色模式适配，使用 SwiftUI 的 ColorScheme
5. **创建 App 主入口:** 创建 @main App 结构（WordApp.swift），初始化依赖（Repository、DatabaseService），设置根视图和导航

### Task 3.6 – 实现基础 UI 框架 │ Agent_SwiftDeveloper_UI

**Objective:** 实现 App 的基础 UI 框架，包括主界面布局、导航菜单、列表视图和详情视图，建立完整的用户界面基础。

**Output:**
- 主界面布局（`WordApp/Views/MainView.swift`）
- 导航菜单组件
- 基础列表视图和详情视图
- 完整的 UI 框架

**Guidance:**
- 主界面使用 macOS 的侧边栏布局（NavigationSplitView）
- 导航菜单必须清晰，支持主要功能入口（学习、词书、统计、设置）
- 列表视图必须支持大量数据展示（使用 LazyVStack 或 List）
- 详情视图必须展示完整的单词信息
- 深色模式支持必须完整，所有视图适配 ColorScheme
- Depends on: Task 3.5 Output by Agent_SwiftDeveloper_UI（MVVM 基础架构）

1. **创建主界面布局:** 使用 NavigationSplitView 创建主界面布局，包含侧边栏（导航菜单）、内容区（主视图）、工具栏（操作按钮）
2. **实现导航菜单:** 创建导航菜单组件，包含学习、词书、统计、设置等主要功能入口，使用 List 和 NavigationLink，支持选中状态
3. **创建基础列表视图:** 创建单词列表视图和词书列表视图，使用 LazyVStack 或 List 展示数据，支持搜索和筛选，使用 Task 3.4 的 Repository 获取数据
4. **实现基础详情视图:** 创建单词详情视图，展示单词的完整信息（单词、音标、词性、释义、例句、标签），使用 Card 组件展示
5. **添加深色模式支持:** 确保所有视图适配深色模式，使用 ColorScheme 环境变量，测试深色模式下的显示效果

### Task 3.7 – 增强单词列表搜索功能 │ Agent_SwiftDeveloper_UI

**Objective:** 增强单词列表的搜索和筛选功能，支持按年份、题型等标签进行搜索和筛选，提升单词查找效率。

**Output:**
- 增强的单词列表视图（更新 `WordApp/Views/Components/WordListView.swift`）
- 标签搜索和筛选功能
- 多维度标签筛选界面

**Guidance:**
- 必须支持按年份搜索（如搜索2018年、2019年的单词）
- 必须支持按题型搜索（如搜索reading、translation的单词）
- 必须支持组合搜索（年份+题型+难度等）
- 搜索界面必须清晰易用，支持实时搜索
- Depends on: Task 3.6 Output（基础 UI 框架）和 Task 3.4 Output by Agent_SwiftDeveloper_Data（Repository 层）

1. **增强单词列表搜索功能:** 在 WordListView 中添加标签搜索功能，支持按年份搜索（使用 getWordsByYear），支持按题型搜索（使用 getWordsByQuestionType），支持组合搜索（使用 getWordsByTags）
2. **实现标签筛选界面:** 创建标签筛选界面，显示可用标签（年份列表、题型列表等），支持多选，使用 Picker 或 List 展示
3. **实现实时搜索:** 实现实时搜索功能，输入搜索词或选择标签时立即更新列表，使用 @State 和 onChange 监听变化
4. **实现搜索历史:** 实现搜索历史功能（可选），记录最近搜索的关键词和标签组合，方便快速重复搜索
5. **优化搜索性能:** 优化搜索性能，使用防抖（debounce）减少频繁查询，缓存搜索结果，提升响应速度

## Phase 4: 数据导入功能 - Agent_IntegrationEngineer

### Task 4.1 – 实现 JSON 解析服务 │ Agent_IntegrationEngineer

**Objective:** 实现 JSON 文件解析服务，支持从 Phase 2 生成的 JSON 文件中读取和解析单词数据，转换为 Swift 模型。

**Output:**
- `WordApp/Services/JSONImportService.swift` 文件
- JSON 解析功能，支持 Codable 解码
- 数据验证和错误处理
- 进度回调支持

**Guidance:**
- JSON 格式必须符合 Task 1.1 的规范（Agent_DataArchitect 设计）
- 必须使用 Codable 协议进行解码
- 数据验证必须检查必填字段和格式
- 错误处理必须友好，提供清晰的错误信息
- 大文件导入必须支持进度回调
- Depends on: Task 2.8 Output by Agent_DataGenerator（示例 JSON 数据）和 Task 3.2 Output by Agent_SwiftDeveloper_Data（Swift 数据模型）

1. **创建 JSONImportService.swift:** 创建 JSONImportService 类，实现 JSON 文件读取和解析功能，使用 FileManager 读取文件
2. **实现 JSON 到 Swift 模型转换:** 使用 Codable 解码 JSON 数据，转换为 Task 3.2 定义的 Swift 模型（Word 数组），处理解码错误
3. **实现数据验证:** 实现格式验证（检查 JSON 结构）、必填字段检查（word, frequency 等），验证失败时返回错误
4. **实现错误处理:** 实现解析错误处理（JSON 语法错误、格式错误），提供友好的错误提示，使用 Result 类型返回结果
5. **添加进度回调:** 实现进度回调机制，支持大文件导入时显示进度（使用闭包或 Combine），计算文件读取和解析进度

### Task 4.2 – 实现数据库导入逻辑 │ Agent_IntegrationEngineer

**Objective:** 实现将解析后的 JSON 数据导入到 SQLite 数据库的逻辑，支持批量插入、去重、标签关联和冲突处理。

**Output:**
- 数据库导入功能（集成到 JSONImportService 或独立的 ImportService）
- 批量插入、去重、标签关联和冲突处理逻辑
- 导入结果统计功能

**Guidance:**
- 必须使用事务处理，确保数据一致性
- 批量插入必须优化性能（批量大小：100-500 条）
- 数据去重必须合并相同单词，合并标签
- 标签关联必须正确插入 word_tags 关联表
- 导入冲突处理策略：更新已存在数据或跳过
- Depends on: Task 4.1 Output（JSON 解析服务）和 Task 3.3 Output by Agent_SwiftDeveloper_Data（数据库服务层）

1. **实现批量插入逻辑:** 实现批量插入逻辑，使用事务处理（BEGIN TRANSACTION），批量大小 100-500 条，优化性能，处理插入错误
2. **实现数据去重逻辑:** 实现相同单词合并逻辑（按 word 字段去重），合并标签（合并 tags 数组），保留最高频率数据
3. **实现标签关联导入:** 实现 word_tags 关联表数据插入，为每个单词的每个标签创建关联记录，使用事务确保一致性
4. **实现导入冲突处理:** 实现已存在数据的更新策略（更新频率、标签等），或提供跳过选项，记录冲突信息
5. **实现导入结果统计:** 实现导入结果统计（成功数量、失败数量、警告信息），返回 ImportResult 结构体，包含详细统计信息

### Task 4.3 – 实现导入用户界面 │ Agent_IntegrationEngineer

**Objective:** 实现数据导入的用户界面，提供文件选择、导入选项、进度显示和结果展示功能，提升用户体验。

**Output:**
- 导入视图（`WordApp/Views/ImportView.swift`）
- 文件选择、进度显示、结果展示功能
- 导入历史记录功能

**Guidance:**
- 文件选择使用 NSOpenPanel（macOS 文件选择器）
- 导入进度必须实时显示，使用 ProgressView
- 导入结果必须清晰展示（成功/失败统计、错误列表）
- 导入历史记录必须持久化存储
- Depends on: Task 4.2 Output（数据库导入逻辑）和 Task 3.6 Output by Agent_SwiftDeveloper_UI（基础 UI 框架）

1. **创建导入视图:** 创建 ImportView，包含文件选择区域、导入选项（更新/跳过冲突）、导入按钮，使用 SwiftUI 布局
2. **实现文件选择功能:** 使用 NSOpenPanel 实现文件选择功能，支持 JSON 文件过滤，显示选中的文件路径
3. **实现导入进度显示:** 使用 ProgressView 显示导入进度，显示当前状态（解析中、导入中、完成），使用 Task 4.1 的进度回调
4. **实现导入结果展示:** 显示导入结果（成功数量、失败数量、警告信息），展示错误列表（如有错误），使用 Alert 或 Sheet 展示详细信息
5. **添加导入历史记录:** 实现导入历史记录功能，记录导入时间、文件路径、导入结果，存储到 UserDefaults 或数据库，在界面中展示历史记录

### Task 4.4 – 测试数据导入功能 │ Agent_IntegrationEngineer

**Objective:** 全面测试数据导入功能，验证 JSON 解析、数据库导入、标签关联和错误处理的正确性，生成测试报告。

**Output:**
- 测试报告（`WordApp/Tests/ImportTestReport.md`）
- 测试结果确认功能正确性
- 问题清单（如有问题）

**Guidance:**
- 使用 Phase 2 生成的示例 JSON 数据进行测试
- 必须验证数据完整性（单词数量、字段完整性）
- 必须验证标签关联正确性（多标签正确关联）
- 必须测试错误处理（无效 JSON、缺失字段、格式错误）
- 测试报告必须详细记录测试过程和结果
- Depends on: Task 4.3 Output（导入用户界面）

1. **测试 JSON 解析:** 使用 Phase 2 生成的示例数据测试 JSON 解析，验证解析正确性（单词数量、字段完整性），测试各种 JSON 格式
2. **测试数据库导入:** 测试数据库导入功能，验证数据完整性（导入的单词数量、字段正确性），检查数据库中的数据
3. **测试标签关联:** 验证多标签正确关联（一个单词关联多个标签），检查 word_tags 关联表的数据，验证标签查询功能
4. **测试错误处理:** 测试错误处理（无效 JSON、缺失字段、格式错误），验证错误提示是否友好，测试边界情况
5. **生成导入功能测试报告:** 生成测试报告，包含测试结果（通过/失败）、数据统计、问题清单（如有问题），记录测试时间和环境

### Task 4.5 – 实现数据管理功能 │ Agent_IntegrationEngineer

**Objective:** 实现数据管理功能，支持删除所有单词、重置数据库和清空数据，提供数据重置和清理功能。

**Output:**
- 数据管理界面（`WordApp/Views/DataManagementView.swift`）
- 删除所有单词功能
- 重置数据库功能
- 清空数据功能

**Guidance:**
- 删除功能必须提供确认提示，防止误操作
- 重置功能必须清空所有数据（单词、标签、学习记录等）
- 清空功能必须支持选择性清空（只清空单词、只清空学习记录等）
- 数据管理界面必须在设置中提供入口
- Depends on: Task 4.4 Output（测试数据导入功能）和 Task 3.3 Output by Agent_SwiftDeveloper_Data（数据库服务层）

1. **创建数据管理界面:** 创建 DataManagementView，包含删除所有单词按钮、重置数据库按钮、清空数据选项，使用 SwiftUI 布局
2. **实现删除所有单词功能:** 实现删除所有单词功能，使用 DatabaseService 删除所有 words 记录，同时删除关联的 word_tags 记录，提供确认提示（Alert）
3. **实现重置数据库功能:** 实现重置数据库功能，清空所有表（words, tags, word_tags, user_feedback, learning_progress等），重新初始化数据库 Schema，提供确认提示
4. **实现清空数据功能:** 实现选择性清空数据功能，支持清空单词、清空学习记录、清空自评历史等选项，使用事务确保数据一致性
5. **集成到设置界面:** 在设置界面中添加数据管理入口，提供数据管理按钮，显示数据统计信息（单词数量、学习记录数量等）

## Phase 5: 核心学习功能 - Agent_SwiftDeveloper_UI, Agent_AlgorithmEngineer_Core

### Task 5.1 – 实现单词卡片视图 │ Agent_SwiftDeveloper_UI

**Objective:** 实现单词卡片视图组件，支持卡片翻转、导航和信息展示，提供流畅的学习体验。

**Output:**
- 单词卡片组件（`WordApp/Views/WordCardView.swift`）
- 卡片翻转动画、导航功能
- 卡片信息展示和样式定制

**Guidance:**
- 卡片正面显示单词，背面显示释义、词性、例句、音标
- 翻转动画使用 SwiftUI 的 rotation3DEffect 或 transition
- 卡片导航支持上一张、下一张、随机切换
- 卡片样式必须可定制（字体大小、颜色主题）
- Depends on: Task 3.6 Output（基础 UI 框架）

1. **创建单词卡片组件:** 创建 WordCardView 组件，正面显示单词（大字体），背面显示释义、词性、例句、音标，使用 ZStack 布局
2. **实现卡片翻转动画:** 使用 SwiftUI 的 rotation3DEffect 或 transition 实现卡片翻转动画，支持点击或手势触发翻转，动画流畅自然
3. **实现卡片导航:** 实现卡片导航功能（上一张、下一张、随机），使用按钮或手势，支持键盘快捷键（方向键），更新当前单词索引
4. **实现卡片信息展示:** 展示单词的完整信息（词性、例句、音标），使用 Task 3.2 的 Word 模型数据，格式化显示（音标、例句换行）
5. **添加卡片样式定制:** 实现卡片样式定制功能（字体大小、颜色主题），使用 UserDefaults 存储用户偏好，实时应用样式更改

### Task 5.2 – 实现自评机制 │ Agent_SwiftDeveloper_UI

**Objective:** 实现用户自评机制，支持认识、模糊、不认识三种反馈，记录用户反馈并提供统计功能。

**Output:**
- 自评按钮组件和自评功能
- 自评数据记录和存储
- 自评统计和历史记录

**Guidance:**
- 自评按钮：认识（👍）、模糊（😐）、不认识（❌）
- 自评数据必须存储到数据库，用于后续算法计算
- 自评结果反馈必须清晰（视觉反馈、动画效果）
- 自评统计必须实时更新（当日自评次数、正确率）
- Depends on: Task 5.1 Output（单词卡片视图）

1. **创建自评按钮组件:** 创建自评按钮组件（认识、模糊、不认识），使用 Button 和图标，支持点击反馈，按钮样式清晰易用
2. **实现自评数据记录:** 实现用户反馈存储功能，将自评结果（单词ID、反馈类型、时间戳）存储到数据库，使用 Task 3.3 的数据库服务
3. **实现自评结果反馈:** 实现视觉反馈（按钮高亮、颜色变化）和动画效果（点击动画、成功提示），提供即时的用户反馈
4. **实现自评统计:** 实现自评统计功能（当日自评次数、正确率），使用数据库查询统计，实时更新统计显示，使用 Task 3.4 的 Repository
5. **添加自评历史记录:** 实现自评历史记录功能，查看历史自评记录（按日期、按单词），在界面中展示历史记录列表

### Task 5.3 – 实现学习队列管理 │ Agent_AlgorithmEngineer_Core

**Objective:** 实现学习队列管理系统，支持新词队列和复习队列的生成、更新和持久化，确保学习进度的连续性。

**Output:**
- 学习队列管理服务（`WordApp/Services/LearningQueueService.swift`）
- 队列生成、更新、持久化和恢复逻辑
- 学习队列数据结构

**Guidance:**
- 学习队列必须包含新词队列和复习队列
- 队列生成必须根据每日目标（新词数量、复习数量）
- 队列更新必须在自评后立即更新
- 队列持久化必须保存到数据库或本地文件
- Depends on: Task 3.4 Output by Agent_SwiftDeveloper_Data（Repository 层）

1. **设计学习队列数据结构:** 设计学习队列数据结构（LearningQueue），包含新词队列（newWords: [Word]）和复习队列（reviewWords: [Word]），支持队列操作（添加、移除、获取下一个）
2. **实现队列生成逻辑:** 实现根据每日目标生成学习队列的逻辑，从 Repository 获取新词（未学习过的）和复习词（需要复习的），按优先级排序
3. **实现队列更新逻辑:** 实现自评后更新队列状态的逻辑，从队列中移除已学习的单词，更新学习进度，触发下一张卡片显示
4. **实现队列持久化:** 实现队列持久化功能，将队列状态保存到数据库或 UserDefaults，保存当前单词索引、队列状态、学习进度
5. **实现队列恢复逻辑:** 实现应用重启后恢复学习状态的逻辑，从持久化存储加载队列，恢复当前单词索引，继续学习进度

### Task 5.4 – 实现学习主界面 │ Agent_SwiftDeveloper_UI

**Objective:** 实现学习主界面，整合单词卡片、自评机制和学习队列，提供完整的学习流程和进度展示。

**Output:**
- 学习主视图（`WordApp/Views/LearningView.swift`）
- 学习流程导航、进度显示、统计展示
- 学习完成提示功能

**Guidance:**
- 学习主界面必须整合 Task 5.1、5.2、5.3 的功能
- 学习流程必须清晰（新词学习 → 复习 → 完成）
- 学习进度必须实时显示（进度条、完成数量）
- 学习统计必须展示当日学习时长、掌握单词数
- Depends on: Task 5.1, 5.2 Output（单词卡片和自评机制）和 Task 5.3 Output by Agent_AlgorithmEngineer_Core（学习队列管理）

1. **创建学习主视图:** 创建 LearningView，整合单词卡片（Task 5.1）、自评按钮（Task 5.2）和学习队列（Task 5.3），显示今日新词、今日复习、易忘词入口
2. **实现学习流程导航:** 实现学习流程导航（新词学习 → 复习 → 完成），使用 TabView 或分段控件切换学习模式，自动切换到下一阶段
3. **实现学习进度显示:** 使用 ProgressView 显示学习进度（进度条、完成数量），实时更新进度（已完成/总数），显示百分比
4. **实现学习统计展示:** 展示当日学习统计（学习时长、掌握单词数、自评次数），使用数据库查询统计，实时更新显示
5. **添加学习完成提示:** 实现学习完成提示功能，当日目标完成时显示完成提示（Alert 或 Sheet），提供继续学习或结束选项

### Task 5.5 – 实现词书管理功能 │ Agent_SwiftDeveloper_UI

**Objective:** 实现词书管理功能，支持创建词书、选择词书、按年份创建词书，让用户可以组织和管理学习内容。

**Output:**
- 词书管理界面（`WordApp/Views/DeckManagementView.swift`）
- 词书数据模型和管理功能
- 创建词书、选择词书、编辑词书功能

**Guidance:**
- 词书必须支持按年份创建（如2018年真题、2019年真题）
- 词书必须支持自定义创建（用户选择单词添加到词书）
- 词书必须支持选择功能（在学习计划中选择要学习的词书）
- 词书管理界面必须清晰易用，支持查看、编辑、删除
- Depends on: Task 5.4 Output（学习主界面）和 Task 3.4 Output by Agent_SwiftDeveloper_Data（Repository 层）

1. **创建词书数据模型:** 创建 Deck 数据模型（id, name, description, is_auto_generated, created_at），存储在数据库中，使用 word_deck 关联表关联单词
2. **实现按年份创建词书:** 实现按年份自动创建词书功能，扫描数据库中的单词，按年份标签（year）自动创建词书（如"2018年真题"、"2019年真题"），将对应年份的单词添加到词书
3. **实现自定义创建词书:** 实现用户自定义创建词书功能，支持输入词书名称和描述，支持选择单词添加到词书，使用多选列表界面
4. **实现词书选择功能:** 实现词书选择功能，在学习计划配置界面中显示可用词书列表，支持多选，显示词书信息（单词数量、创建时间等）
5. **实现词书管理界面:** 创建词书管理界面，显示所有词书列表，支持查看词书内容、编辑词书名称、删除词书，使用 List 和 NavigationLink

### Task 5.6 – 实现学习计划配置功能 │ Agent_SwiftDeveloper_UI

**Objective:** 实现学习计划配置功能，支持每日目标设置、词书选择和学习计划管理，让用户可以自定义学习计划。

**Output:**
- 学习计划配置界面（`WordApp/Views/LearningPlanView.swift`）
- 每日目标设置功能
- 词书选择功能
- 学习计划保存和加载

**Guidance:**
- 每日目标必须可配置（新词数量、复习数量）
- 词书选择必须支持多选（可以选择多个词书，如2018年真题+2019年真题）
- 学习计划必须持久化存储（UserDefaults 或数据库）
- 学习计划配置界面必须清晰易用
- Depends on: Task 5.5 Output（词书管理功能）

1. **创建学习计划配置界面:** 创建 LearningPlanView，包含每日目标设置区域、词书选择区域、保存按钮，使用 SwiftUI 布局
2. **实现每日目标设置:** 实现每日目标设置功能（新词数量、复习数量），使用 Stepper 或 TextField 输入，支持范围验证（1-100）
3. **实现词书选择功能:** 实现词书选择功能，显示可用词书列表（按年份、自定义词书等），支持多选（Checkbox 或 Toggle），显示词书信息（单词数量、年份等）
4. **实现学习计划保存和加载:** 实现学习计划持久化存储（UserDefaults 或数据库），保存每日目标和选中的词书，应用启动时自动加载
5. **集成到学习主界面:** 在学习主界面添加学习计划配置入口，在设置中或学习界面中提供配置按钮，支持实时更新学习计划

## Phase 6: 遗忘曲线算法实现 - Agent_AlgorithmEngineer_Core, Agent_AlgorithmEngineer_Advanced

### Task 6.1 – 实现 SM-2 算法核心逻辑 │ Agent_AlgorithmEngineer_Core ✅

**Objective:** 实现 SM-2 遗忘曲线算法的核心逻辑，包括熟悉度等级计算、间隔时间计算、难度因子调整和复习时间更新。

**Output:**
- SM-2 算法实现（`WordApp/Services/SM2Algorithm.swift`）
- 熟悉度等级计算、间隔时间计算、难度因子调整功能
- 算法参数配置支持

**Guidance:**
- SM-2 算法必须准确实现标准公式
- 熟悉度等级：0-5 等级，基于自评反馈（认识=+1，模糊=0，不认识=-1）
- 间隔时间计算必须基于 SM-2 公式：interval = previous_interval * ease_factor
- 难度因子（ease_factor）初始值 2.5，根据连续失败次数调整
- 算法参数必须可配置（ease_factor 初始值、间隔倍数等）
- Depends on: Task 5.3 Output（学习队列管理，提供自评数据）和 Task 5.6 Output by Agent_SwiftDeveloper_UI（学习计划配置，提供每日目标）

1. **实现熟悉度等级计算:** 实现熟悉度等级计算逻辑（0-5 等级），基于自评反馈更新熟悉度（认识+1，模糊+0，不认识-1），限制在 0-5 范围内
2. **实现间隔时间计算:** 实现基于 SM-2 公式的间隔时间计算，使用公式 interval = previous_interval * ease_factor，处理首次学习的情况（interval = 1）
3. **实现难度因子调整:** 实现难度因子（ease_factor）调整逻辑，根据连续失败次数调整（失败-0.2，成功+0.1），限制在 1.3-2.5 范围内
4. **实现复习时间更新:** 实现复习时间更新功能，计算 next_review_time = current_time + interval，更新数据库中的单词记录，使用 Task 3.3 的数据库服务
5. **添加算法参数配置:** 实现算法参数配置功能，支持调整 ease_factor 初始值、间隔倍数等参数，使用 UserDefaults 存储配置，提供默认值

### Task 6.2 – 实现复习调度系统 │ Agent_AlgorithmEngineer_Core ✅

**Objective:** 实现复习调度系统，根据 SM-2 算法计算的复习时间生成复习队列，支持优先级排序和复习统计。

**Output:**
- 复习调度服务（`WordApp/Services/ReviewScheduler.swift`）
- 复习队列生成、优先级排序、复习统计功能
- 复习完成更新逻辑

**Guidance:**
- 复习队列生成必须根据 next_review_time 筛选（next_review_time <= current_time）
- 复习优先级排序：按紧急程度（时间越近越紧急）、熟悉度（越低越优先）
- 每日复习数量计算必须考虑用户目标和可用时间
- 复习完成更新必须调用 Task 6.1 的 SM-2 算法
- Depends on: Task 6.1 Output（SM-2 算法核心逻辑）

1. **实现复习队列生成:** 实现根据 next_review_time 筛选需要复习的单词，查询 next_review_time <= current_time 的单词，使用 Task 3.4 的 Repository 查询
2. **实现复习优先级排序:** 实现复习优先级排序逻辑，按紧急程度（next_review_time 越早越紧急）、熟悉度（熟悉度越低越优先）排序，返回排序后的单词数组
3. **实现复习时间计算:** 实现每日复习数量计算逻辑，根据用户目标（每日复习数量）和可用时间计算，考虑复习时间估算（每个单词约 30 秒）
4. **实现复习完成更新:** 实现复习完成更新功能，调用 Task 6.1 的 SM-2 算法更新熟悉度和 next_review_time，保存到数据库，更新学习记录
5. **实现复习统计:** 实现复习统计功能（复习完成率、平均熟悉度），使用数据库查询统计，实时计算并显示统计结果

### Task 6.3 – 实现 Leitner 系统备选方案 │ Agent_AlgorithmEngineer_Advanced ✅

**Objective:** 实现 Leitner 盒子系统作为 SM-2 算法的备选方案，支持算法切换，为用户提供更多选择。

**Output:**
- Leitner 算法实现（`WordApp/Services/LeitnerAlgorithm.swift`）
- 盒子系统、升级降级逻辑、调度逻辑
- 算法切换功能

**Guidance:**
- Leitner 盒子系统：5 个盒子，间隔分别为 1 天、3 天、7 天、14 天、30 天
- 盒子升级：正确回答后升级到下一盒子（box_index + 1）
- 盒子降级：错误回答后降级到前一盒子（box_index - 1，最低为 0）
- 盒子调度：按盒子优先级生成复习队列（box_index 越小越优先）
- 算法切换：用户可以在设置中选择 SM-2 或 Leitner
- Depends on: Task 6.1 Output（SM-2 算法，参考实现模式）

1. **实现 Leitner 盒子系统:** 实现多个复习盒子系统（5 个盒子），每个盒子有不同的复习间隔（1 天、3 天、7 天、14 天、30 天），在数据库中存储单词的 box_index
2. **实现盒子升级逻辑:** 实现正确回答后升级到下一盒子的逻辑，box_index + 1（最高为 4），更新 next_review_time = current_time + box_interval
3. **实现盒子降级逻辑:** 实现错误回答后降级到前一盒子的逻辑，box_index - 1（最低为 0），更新 next_review_time = current_time + box_interval
4. **实现盒子调度逻辑:** 实现按盒子优先级生成复习队列的逻辑，按 box_index 排序（越小越优先），筛选需要复习的单词（next_review_time <= current_time）
5. **添加算法切换功能:** 实现算法切换功能，在设置中提供 SM-2 和 Leitner 选项，使用 UserDefaults 存储选择，根据选择调用相应算法

### Task 6.4 – 测试遗忘曲线算法 │ Agent_AlgorithmEngineer_Core ✅

**Objective:** 全面测试遗忘曲线算法（SM-2 和 Leitner），验证算法准确性、性能和边界情况处理，生成测试报告。

**Output:**
- 算法测试报告（`WordApp/Tests/AlgorithmTestReport.md`）
- 单元测试代码
- 测试结果确认算法正确性

**Guidance:**
- 必须测试间隔时间计算的准确性（与标准 SM-2 公式对比）
- 必须使用模拟学习数据测试算法（生成 100+ 单词的学习记录）
- 必须测试边界情况（熟悉度 0/5、长时间未复习、连续失败等）
- 性能测试必须测试大量单词（1000+）的调度性能
- Depends on: Task 6.2 Output（复习调度系统）

1. **创建算法单元测试:** 创建算法单元测试（使用 XCTest），测试间隔时间计算准确性，验证 SM-2 公式计算结果，测试各种熟悉度等级
2. **模拟学习数据测试:** 生成模拟学习记录（100+ 单词，不同熟悉度、不同复习时间），测试算法在不同数据下的表现，验证算法逻辑正确性
3. **测试边界情况:** 测试边界情况（熟悉度 0/5、长时间未复习（>30 天）、连续失败 10+ 次），验证算法在极端情况下的处理
4. **性能测试:** 测试大量单词（1000+）的调度性能，测量复习队列生成时间、排序时间，确保性能满足要求（<100ms）
5. **生成算法测试报告:** 生成测试报告，包含测试结果（通过/失败）、性能数据、边界情况测试结果、问题清单（如有问题）

## Phase 7: 熟练掌握标记功能 - Agent_SwiftDeveloper_Data, Agent_SwiftDeveloper_UI

### Task 7.1 – 实现熟练掌握标记数据模型 │ Agent_SwiftDeveloper_Data ✅

**Objective:** 实现熟练掌握标记的数据模型和查询接口，支持标记状态查询、批量标记、标记撤销和统计功能。

**Output:**
- 熟练掌握标记功能（集成到 WordRepository 或独立的 MasteredWordService）
- 标记状态查询、批量标记、标记撤销接口
- 标记统计功能

**Guidance:**
- Word 模型必须支持 is_mastered 字段（Task 3.2 已包含）
- 标记状态查询必须支持查询已标记/未标记单词
- 批量标记必须支持一次性标记多个单词
- 标记撤销必须支持取消熟练掌握标记
- Depends on: Task 3.2 Output（数据模型层，Word 模型已包含 is_mastered 字段）

1. **更新 Word 模型:** 确保 Word 模型支持 is_mastered 字段（Task 3.2 已实现），验证字段在数据库中的存储和查询
2. **实现标记状态查询:** 实现查询已标记/未标记单词的功能，在 Repository 中添加查询方法（getMasteredWords(), getUnmasteredWords()），支持筛选条件
3. **实现批量标记接口:** 实现批量设置 is_mastered 的接口，支持一次性标记多个单词（传入单词ID数组），使用事务确保数据一致性
4. **实现标记撤销接口:** 实现取消熟练掌握标记的接口，支持单个和批量撤销，更新 is_mastered = false，保存到数据库
5. **实现标记统计:** 实现已标记单词数量统计功能，查询 is_mastered = true 的单词数量，返回统计结果，支持实时更新

### Task 7.2 – 实现熟练掌握标记用户界面 │ Agent_SwiftDeveloper_UI ✅

**Objective:** 实现熟练掌握标记的用户界面，在单词卡片和词书列表中提供标记功能，支持单个和批量标记操作。

**Output:**
- 标记按钮组件和标记界面
- 批量标记界面
- 标记筛选功能

**Guidance:**
- 标记按钮必须清晰易用（"已掌握"按钮或图标）
- 标记操作必须提供即时反馈（视觉反馈、动画效果）
- 批量标记界面必须支持选择多个单词
- 标记筛选必须在词书列表中可用
- 标记确认提示必须防止误操作（可选确认对话框）
- Depends on: Task 7.1 Output（熟练掌握标记数据模型）和 Task 5.1 Output（单词卡片视图）

1. **在单词卡片添加标记按钮:** 在 WordCardView 中添加"已掌握"按钮，显示在卡片底部或工具栏，按钮状态反映当前标记状态（已标记/未标记）
2. **实现标记操作:** 实现点击标记/取消标记的功能，调用 Task 7.1 的标记接口，更新按钮状态，提供视觉反馈（按钮高亮、图标变化）
3. **实现批量标记界面:** 创建批量标记界面，支持选择多个单词（使用 List 和选择模式），提供"全部标记"和"取消标记"按钮，调用批量标记接口
4. **实现标记筛选:** 在词书列表视图中实现标记筛选功能，提供筛选选项（全部/已标记/未标记），使用 Task 7.1 的查询接口，实时更新列表
5. **添加标记确认提示:** 实现标记确认提示功能（可选），在标记操作时显示确认对话框（Alert），防止误操作，提供"确认"和"取消"选项

### Task 7.3 – 实现复习排除逻辑 │ Agent_SwiftDeveloper_Data ✅

**Objective:** 实现熟练掌握标记后的复习排除逻辑，确保标记为熟练掌握的单词不进入复习队列，但保留在新词学习中。

**Output:**
- 复习排除逻辑（集成到复习调度系统）
- 排除统计和排除恢复功能
- 测试验证排除逻辑正确性

**Guidance:**
- 复习队列生成必须排除 is_mastered=true 的单词
- 新词学习不排除（用户仍可学习新词）
- 复习队列必须排除（已掌握的单词不需要复习）
- 排除统计必须显示排除的单词数量
- 排除恢复必须支持误标记后恢复学习
- Depends on: Task 7.1 Output（熟练掌握标记数据模型）和 Task 6.2 Output by Agent_AlgorithmEngineer_Core（复习调度系统）

1. **更新复习队列生成:** 更新 Task 6.2 的复习队列生成逻辑，在筛选需要复习的单词时排除 is_mastered=true 的单词，修改查询条件（next_review_time <= current_time AND is_mastered = false）
2. **更新学习队列生成:** 更新 Task 5.3 的学习队列生成逻辑，新词学习不排除（用户仍可学习新词），但复习队列排除已标记单词，确保逻辑正确
3. **实现排除统计:** 实现排除统计功能，显示排除的单词数量（is_mastered=true 的数量），在界面中展示统计信息，实时更新
4. **实现排除恢复:** 实现排除恢复功能，支持误标记后恢复学习（取消 is_mastered 标记），单词重新进入复习队列，更新 next_review_time
5. **测试排除逻辑:** 测试排除逻辑的正确性，验证标记后不进入复习队列，验证取消标记后重新进入复习队列，生成测试报告

## Phase 8: 易忘词自动沉淀 - Agent_AlgorithmEngineer_Advanced

### Task 8.1 – 实现易忘词识别算法 │ Agent_AlgorithmEngineer_Advanced ✅

**Objective:** 实现易忘词识别算法，根据学习记录自动识别易忘单词，计算易忘程度评分，为易忘词词书生成提供数据。

**Output:**
- 易忘词识别服务（`WordApp/Services/DifficultWordDetector.swift`）
- 易忘词检测、评分、排序功能
- 易忘词缓存机制

**Guidance:**
- 易忘词规则：连续失败 2+ 次或失败率 > 50%
- 易忘词检测必须扫描学习记录（自评历史）
- 易忘词评分必须综合考虑连续失败次数、失败率、最近失败时间
- 易忘词排序必须按易忘程度降序排列
- 易忘词缓存必须提高性能，避免重复计算
- Depends on: Task 6.2 Output（复习调度系统，提供学习记录数据）

1. **定义易忘词规则:** 定义易忘词识别规则（连续失败次数 >= 2，失败率阈值 > 50%），规则可配置，使用 UserDefaults 存储配置
2. **实现易忘词检测:** 实现扫描学习记录识别易忘词的逻辑，查询自评历史（Task 5.2），统计连续失败次数和失败率，识别符合条件的单词
3. **实现易忘词评分:** 实现计算易忘程度评分的逻辑，综合考虑连续失败次数（权重 0.4）、失败率（权重 0.4）、最近失败时间（权重 0.2），计算总分（0-100）
4. **实现易忘词排序:** 实现按易忘程度排序的逻辑，按评分降序排列，返回排序后的易忘词列表
5. **实现易忘词缓存:** 实现易忘词缓存机制，缓存易忘词列表和评分，设置缓存过期时间（如 1 小时），提高性能

### Task 8.2 – 实现易忘词词书自动生成 │ Agent_AlgorithmEngineer_Advanced ✅

**Objective:** 实现易忘词词书的自动生成和管理功能，将识别出的易忘词自动添加到易忘词词书，支持定期更新和管理。

**Output:**
- 易忘词词书数据模型和管理功能
- 词书自动生成和更新逻辑
- 词书管理和统计功能

**Guidance:**
- 易忘词词书是自动生成的词书类型（is_auto_generated = true）
- 词书自动生成必须将易忘词添加到词书（使用 word_deck 关联表）
- 词书自动更新必须定期更新（每日或每次学习后）
- 词书管理必须支持查看、编辑、删除
- Depends on: Task 8.1 Output（易忘词识别算法）和 Task 3.4 Output by Agent_SwiftDeveloper_Data（Repository 层）

1. **创建易忘词词书数据模型:** 创建易忘词词书数据模型（Deck 模型），包含 is_auto_generated 字段，标识为自动生成的词书类型，存储在数据库中
2. **实现词书自动生成:** 实现将易忘词添加到易忘词词书的逻辑，调用 Task 8.1 的易忘词识别算法，将识别出的易忘词添加到词书（使用 word_deck 关联表）
3. **实现词书自动更新:** 实现定期更新易忘词词书的逻辑，在每次学习后或每日定时更新，重新识别易忘词，更新词书内容，保留已掌握的单词
4. **实现词书管理:** 实现词书管理功能（查看、编辑、删除易忘词词书），在界面中展示易忘词词书，支持查看词书内容、编辑词书名称、删除词书
5. **实现词书统计:** 实现词书统计功能（易忘词数量、更新频率），显示词书中的单词数量，记录最后更新时间，在界面中展示统计信息

### Task 8.3 – 实现易忘词强化学习 │ Agent_AlgorithmEngineer_Advanced ✅

**Objective:** 实现易忘词强化学习功能，在学习界面提供易忘词学习入口，优先学习易忘词，提供学习进度统计。

**Output:**
- 易忘词强化学习界面和功能
- 易忘词学习队列和统计功能
- 学习完成提示功能

**Guidance:**
- 易忘词强化入口必须清晰易用（在学习界面添加入口按钮）
- 易忘词学习队列必须优先学习易忘词（从易忘词词书获取）
- 强化学习统计必须显示易忘词学习进度
- 学习完成提示必须鼓励用户（掌握易忘词提示）
- Depends on: Task 8.2 Output（易忘词词书自动生成）和 Task 5.4 Output by Agent_SwiftDeveloper_UI（学习主界面）

1. **在学习界面添加易忘词强化入口:** 在 LearningView 中添加易忘词强化入口按钮，显示易忘词数量，点击进入易忘词学习模式
2. **实现易忘词学习队列:** 实现易忘词学习队列功能，从易忘词词书获取单词，优先学习易忘词，使用 Task 5.3 的学习队列管理，集成易忘词词书
3. **实现强化学习统计:** 实现易忘词学习统计功能（易忘词学习进度、已掌握数量），使用数据库查询统计，实时更新显示
4. **实现易忘词学习完成提示:** 实现易忘词学习完成提示功能，掌握易忘词时显示完成提示（Alert），鼓励用户，更新易忘词词书（移除已掌握的单词）
5. **测试易忘词功能:** 测试易忘词功能的完整性，验证自动识别和词书生成的正确性，测试强化学习流程，生成测试报告

## Phase 9: 测试与优化 - All Agents

### Task 9.1 – 实现核心功能单元测试 │ Agent_AlgorithmEngineer_Advanced, Agent_SwiftDeveloper_Data ✅

**Objective:** 实现核心功能的单元测试，验证遗忘曲线算法、数据导入、标签查询、熟练掌握标记和易忘词识别等功能的正确性。

**Output:**
- 单元测试代码（`WordApp/Tests/` 目录下的测试文件）
- 测试覆盖核心功能模块
- 测试报告确认功能正确性

**Guidance:**
- 使用 XCTest 框架编写单元测试
- 必须测试遗忘曲线算法的准确性（SM-2 和 Leitner）
- 必须测试数据导入功能（JSON 解析、数据库导入）
- 必须测试标签查询功能（多维度标签筛选）
- 必须测试熟练掌握标记（标记和排除逻辑）
- 必须测试易忘词识别（识别算法准确性）
- Depends on: 所有功能阶段完成

1. **测试遗忘曲线算法:** 测试 SM-2 和 Leitner 算法的准确性，验证间隔时间计算、熟悉度更新、难度因子调整的正确性，使用 Task 6.4 的测试方法
2. **测试数据导入功能:** 测试 JSON 解析和数据库导入功能，验证数据完整性、标签关联、冲突处理的正确性，使用 Task 4.4 的测试方法
3. **测试标签查询功能:** 测试多维度标签筛选功能，验证按年份、题型、难度等标签筛选的正确性，测试组合查询
4. **测试熟练掌握标记:** 测试标记和排除逻辑的正确性，验证标记后不进入复习队列，验证取消标记后重新进入复习队列
5. **测试易忘词识别:** 测试易忘词识别算法的准确性，验证识别规则、评分计算、排序逻辑的正确性，使用模拟数据测试

### Task 9.2 – 实现集成测试 │ Agent_IntegrationEngineer ✅

**Objective:** 实现集成测试，验证完整学习流程、数据一致性、性能和错误恢复功能，确保系统整体正确性。

**Output:**
- 集成测试代码和测试报告
- 完整学习流程测试结果
- 性能和错误恢复测试结果

**Guidance:**
- 必须测试完整学习流程（导入 → 学习 → 复习 → 标记）
- 必须测试数据一致性（数据库与 UI 数据一致性）
- 必须测试性能（大量数据下的响应速度，目标 <100ms）
- 必须测试错误恢复（异常情况下的数据恢复）
- Depends on: 所有功能阶段完成

1. **测试完整学习流程:** 测试完整学习流程（导入 JSON → 学习新词 → 复习 → 标记熟练掌握），验证流程的完整性和正确性，确保各阶段正确衔接
2. **测试数据一致性:** 测试数据库与 UI 数据一致性，验证 UI 显示的数据与数据库中的数据一致，测试数据更新后的 UI 同步
3. **测试性能:** 测试大量数据下的响应速度（1000+ 单词），测量查询时间、列表渲染时间、算法计算时间，确保性能满足要求（<100ms）
4. **测试错误恢复:** 测试错误恢复功能（异常情况下的数据恢复），模拟异常情况（数据库损坏、文件损坏），验证数据恢复机制
5. **生成集成测试报告:** 生成集成测试报告，包含测试结果（通过/失败）、性能数据、错误恢复测试结果、问题清单（如有问题）

### Task 9.3 – 性能优化 │ Agent_SwiftDeveloper_Data, Agent_AlgorithmEngineer_Core ✅

**Objective:** 优化系统性能，包括数据库查询、UI 渲染、算法性能和内存使用，确保系统在大量数据下仍能流畅运行。

**Output:**
- 性能优化后的代码
- 性能测试报告和基准测试结果
- 优化建议文档

**Guidance:**
- 数据库查询优化必须添加必要索引，优化 SQL 语句
- UI 渲染优化必须使用 LazyVStack、List 等性能优化组件
- 算法性能优化必须优化复习调度算法，减少计算时间
- 内存使用优化必须减少内存占用，避免内存泄漏
- Depends on: 所有功能阶段完成，基于 Task 9.2 的性能测试结果

1. **优化数据库查询:** 优化数据库查询性能，添加必要索引（如 words.word, word_tags 复合索引），优化 SQL 语句（使用 JOIN 替代子查询），使用 EXPLAIN 分析查询计划
2. **优化 UI 渲染:** 优化 UI 渲染性能，使用 LazyVStack 或 List 替代 VStack，优化动画性能（减少不必要的动画），使用 Instruments 分析渲染性能
3. **优化算法性能:** 优化复习调度算法性能，优化排序算法（使用快速排序），缓存计算结果，减少重复计算，优化易忘词识别算法
4. **优化内存使用:** 优化内存使用，减少内存占用（使用弱引用、及时释放），避免内存泄漏（检查循环引用），使用 Instruments 分析内存使用
5. **性能测试和基准测试:** 进行性能测试和基准测试，测量优化前后的性能差异，生成性能测试报告，确认优化效果

### Task 9.4 – 用户体验优化 │ Agent_SwiftDeveloper_UI ✅

**Objective:** 优化用户体验，包括 UI 交互、错误提示、使用帮助和界面布局，提升应用的易用性和用户满意度。

**Output:**
- 优化后的 UI 和交互体验
- 使用帮助文档
- 用户测试反馈报告

**Guidance:**
- UI 交互必须流畅（按钮响应及时、动画效果自然）
- 错误提示必须友好（清晰的中文错误信息）
- 使用帮助必须内嵌（在 App 中提供帮助文档）
- 界面布局必须响应式（适配不同屏幕尺寸）
- Depends on: 所有功能阶段完成

1. **优化 UI 交互:** 优化 UI 交互体验，确保按钮响应及时（<100ms），优化动画效果（流畅自然），添加触觉反馈（如适用）
2. **优化错误提示:** 优化错误提示功能，提供友好的中文错误信息，使用 Alert 或 Toast 显示错误，提供错误解决建议
3. **添加使用帮助:** 添加内嵌使用帮助文档，在设置中提供帮助入口，包含功能介绍、使用指南、常见问题，使用 Markdown 格式
4. **优化界面布局:** 优化界面布局，实现响应式布局（适配不同屏幕尺寸），使用 GeometryReader 或 Layout 协议，测试不同屏幕尺寸下的显示效果
5. **用户测试和反馈收集:** 进行用户测试，收集用户反馈，记录用户问题和建议，生成用户测试反馈报告，根据反馈优化功能

### Task 9.5 – 文档编写 │ Agent_DataArchitect ⚠️

**Objective:** 编写完整的项目文档，包括用户使用文档、技术文档、数据格式文档和开发指南，为项目提供完整的文档支持。

**Status:** 部分完成 - 已创建 Help.md 和 HelpView.swift，但 Memory Log 未完整记录

**Output:**
- 用户使用文档（`README.md`，功能说明）
- 技术文档（架构说明，API 文档）
- 数据格式文档（JSON 格式规范）
- 开发指南（环境设置，构建说明）

**Guidance:**
- 用户使用文档必须清晰易懂，包含功能介绍和使用指南
- 技术文档必须详细，包含架构说明和 API 文档
- 数据格式文档必须完整，参考 Task 1.1 的格式规范
- 开发指南必须包含环境设置和构建说明
- Depends on: 所有功能阶段完成

1. **编写用户使用文档:** 编写用户使用文档（README.md），包含项目介绍、功能特性、使用指南、常见问题，使用 Markdown 格式，添加截图和示例
2. **编写技术文档:** 编写技术文档（架构说明、API 文档），包含系统架构图、模块说明、API 接口文档、数据库设计说明，使用 Markdown 格式
3. **编写数据格式文档:** 编写数据格式文档（JSON 格式规范），参考 Task 1.1 的格式规范，包含完整的字段说明、示例 JSON、验证规则
4. **编写开发指南:** 编写开发指南（环境设置、构建说明），包含 Xcode 版本要求、依赖安装、构建步骤、运行说明，使用 Markdown 格式
5. **文档审查和更新:** 审查所有文档的完整性和准确性，根据项目实际情况更新文档，确保文档与代码一致，生成文档索引

## Phase 10: 学习界面优化与智能复习计划 - Agent_SwiftDeveloper_UI, Agent_AlgorithmEngineer_Core

### Task 10.1 – 实现基于单词本的学习任务管理 │ Agent_SwiftDeveloper_UI

**Objective:** 实现基于单词本的学习任务管理系统，支持创建学习任务、换书、查看词表和学习进度追踪。

**Output:**
- 学习任务数据模型（`WordApp/Models/LearningTask.swift`）
- 学习任务服务（`WordApp/Services/LearningTaskService.swift`）
- 学习任务管理界面（`WordApp/Views/LearningTaskView.swift`）
- 换书和查看词表功能

**Guidance:**
- 学习任务必须关联到词书（Deck），支持一个用户有多个学习任务
- 学习任务包含：单词本ID、每日新词目标、每日复习目标、开始日期、当前进度
- 换书功能允许用户切换当前激活的学习任务
- 查看词表功能显示词书中的所有单词，支持搜索和筛选
- 学习进度计算：已背单词数量/总单词数量
- Depends on: Task 5.5 Output（词书管理功能）和 Task 5.6 Output（学习计划配置功能）

1. **创建学习任务数据模型:** 创建 `LearningTask` 结构体（Codable），包含 id, deckId, dailyNewWordGoal, dailyReviewGoal, startDate, currentProgress, totalWords, isActive, createdAt, updatedAt 字段
2. **扩展数据库 Schema:** 在 `DatabaseService` 中创建 `learning_tasks` 表，包含所有必要字段，更新数据库版本到版本 6
3. **实现学习任务服务:** 创建 `LearningTaskService`，实现创建、更新、删除、查询学习任务的方法，支持激活/停用学习任务
4. **实现换书功能:** 在学习任务管理界面中实现换书功能，允许用户选择其他单词本创建新的学习任务或切换现有任务
5. **实现查看词表功能:** 创建词表查看界面，显示单词本中的所有单词，支持搜索、筛选和排序，使用 `WordListView` 组件
6. **实现学习进度追踪:** 在 `LearningTaskService` 中实现进度计算逻辑，记录每个单词在特定单词本中的学习状态，更新 currentProgress

### Task 10.2 – 实现学习进度追踪系统 │ Agent_SwiftDeveloper_Data

**Objective:** 实现单词学习记录系统，追踪每个单词在特定单词本中的学习状态、记忆度和复习历史。

**Output:**
- 单词学习记录数据模型（`WordApp/Models/WordLearningRecord.swift`）
- 单词学习记录服务（`WordApp/Services/WordLearningRecordService.swift`）
- 学习进度统计功能

**Guidance:**
- 单词学习记录必须关联到词书（Deck），支持一个单词在多个词书中有不同的学习记录
- 学习记录包含：wordId, deckId, familiarityLevel, memoryLevel, lastReviewedAt, reviewCount, isMastered
- 记忆度（memoryLevel）范围 0-100，基于 familiarityLevel（0-5）计算：memoryLevel = (familiarityLevel / 5) * 100
- 学习进度统计：已背单词数（有学习记录的单词）、已掌握单词数（isMastered = true）、总单词数
- **术语说明：** "记忆度"（memoryLevel, 0-100）基于"熟悉度"（familiarityLevel, 0-5）计算：memoryLevel = (familiarityLevel / 5) * 100
- Depends on: Task 10.1 Output（学习任务管理）和 Task 6.1 Output（SM-2 算法）

1. **创建单词学习记录数据模型:** 创建 `WordLearningRecord` 结构体（Codable），包含所有必要字段
2. **扩展数据库 Schema:** 在 `DatabaseService` 中创建 `word_learning_records` 表，包含 word_id, deck_id, familiarity_level, memory_level 等字段，创建复合索引优化查询，更新数据库版本到版本 7
3. **实现单词学习记录服务:** 创建 `WordLearningRecordService`，实现创建、更新、查询学习记录的方法
4. **实现记忆度计算:** 在服务中实现记忆度计算逻辑，基于 familiarityLevel 转换为 0-100 的记忆度
5. **实现学习进度统计:** 实现统计功能，计算已背单词数、已掌握单词数、总单词数，支持按词书统计
6. **集成到学习流程:** 在学习新词和复习时，自动创建或更新学习记录，调用 SM-2 算法更新 familiarityLevel

### Task 10.3 – 实现智能复习计划可视化 │ Agent_AlgorithmEngineer_Core

**Objective:** 实现智能复习计划可视化系统，显示未来几天的复习计划，按记忆度分类显示，提供复习建议。

**Output:**
- 复习计划视图（`WordApp/Views/ReviewPlanView.swift`）
- 复习计划服务（`WordApp/Services/ReviewPlanService.swift`）
- 复习计划数据模型（`WordApp/Models/ReviewPlan.swift`）

**Guidance:**
- 复习计划必须基于 SM-2 算法计算，显示未来 5 天的复习计划
- 按记忆度分类显示：记忆度≥80（绿色，基本认识）、60≤记忆度<80（黄色，即将遗忘）、记忆度<60（红色，经常出错/复习逾期）
- 显示今日待复习总数和分轮复习建议（如"马上复习第一轮50个词"）
- 复习数量计算：根据 next_review_time 查询需要复习的单词，按记忆度分类统计
- 支持柱状图可视化，显示每天需要复习的单词数量
- Depends on: Task 10.2 Output（学习进度追踪系统）和 Task 6.2 Output（复习调度系统）

1. **创建复习计划数据模型:** 创建 `ReviewPlan` 和 `DailyReviewPlan` 结构体，包含日期、复习数量、按记忆度分类的数量
2. **实现复习计划服务:** 创建 `ReviewPlanService`，实现 `generateReviewPlan(taskId:days:)` 方法，生成未来 N 天的复习计划
3. **实现复习数量计算:** 根据 next_review_time 和记忆度，计算每天需要复习的单词数量，按记忆度分类统计
4. **实现记忆度分类:** 实现 `categorizeWordsByMemoryLevel(wordIds:)` 方法，将单词按记忆度分为三类
5. **创建复习计划视图:** 创建 `ReviewPlanView`，使用柱状图显示未来 5 天的复习计划，按颜色分类显示
6. **实现复习建议:** 显示今日待复习总数，提供"马上复习第一轮50个词"按钮，点击进入复习界面

### Task 10.4 – 实现分轮复习功能 │ Agent_AlgorithmEngineer_Core

**Objective:** 实现分轮复习功能，将复习任务分成多轮，支持"马上复习第一轮"功能，管理复习轮次。

**Output:**
- 复习轮次数据模型（`WordApp/Models/ReviewRound.swift`）
- 复习轮次服务（`WordApp/Services/ReviewRoundService.swift`）
- 复习轮次视图（`WordApp/Views/ReviewRoundView.swift`）

**Guidance:**
- 复习轮次必须关联到学习任务，支持将复习任务分成多轮（如第一轮50个，第二轮50个等）
- 复习轮次包含：taskId, roundNumber, wordIds, completedCount, targetCount, startedAt, completedAt
- 支持"马上复习第一轮"功能，自动创建第一轮复习任务
- 完成当前轮次后，自动提示下一轮或完成所有复习
- 复习轮次按优先级排序：记忆度低的优先，next_review_time 早的优先
- Depends on: Task 10.3 Output（智能复习计划可视化）和 Task 6.2 Output（复习调度系统）

1. **创建复习轮次数据模型:** 创建 `ReviewRound` 结构体（Codable），包含所有必要字段
2. **扩展数据库 Schema:** 在 `DatabaseService` 中创建 `review_rounds` 表，包含所有必要字段，wordIds字段使用JSON格式存储，更新数据库版本到版本 7
3. **实现复习轮次服务:** 创建 `ReviewRoundService`，实现创建、更新、查询复习轮次的方法
4. **实现分轮逻辑:** 实现 `generateReviewRounds(taskId:targetCount:)` 方法，将复习任务分成多轮，每轮默认50个词
5. **实现优先级排序:** 在分轮时，按记忆度（低优先）和 next_review_time（早优先）排序单词
6. **创建复习轮次视图:** 创建 `ReviewRoundView`，显示当前轮次信息、进度、单词卡片和自评按钮
7. **实现轮次管理:** 完成当前轮次后，自动提示下一轮或完成所有复习，更新学习记录

### Task 10.5 – 优化学习主界面 │ Agent_SwiftDeveloper_UI

**Objective:** 优化学习主界面，整合学习任务管理、复习计划、学习进度和统计信息，提供完整的学习体验。

**Output:**
- 优化的学习主界面（`WordApp/Views/EnhancedLearningView.swift` 或更新 `LearningView.swift`）
- 学习任务卡片组件
- 学习统计显示组件

**Guidance:**
- 学习主界面必须整合所有新功能：学习任务、复习计划、学习进度、统计信息
- 参考用户提供的界面设计，优化布局和交互
- 显示学习任务卡片：当前学习任务、进度条、换书按钮、查看词表按钮
- 显示学习统计：见过、学过、记住的单词数量
- 显示复习计划入口：今日待复习数量，点击进入复习计划视图
- 优化学习卡片显示：支持视频背景（可选）、更清晰的自评按钮
- Depends on: Task 10.1, 10.2, 10.3, 10.4 Output（所有新功能）

1. **重新设计学习主界面:** 更新 `LearningView.swift` 或创建 `EnhancedLearningView.swift`，参考用户提供的界面设计
2. **添加学习任务卡片:** 显示当前学习任务信息、进度条（已背/总数）、换书按钮、查看词表按钮
3. **添加学习统计显示:** 显示见过、学过、记住的单词数量，使用卡片样式组织
4. **添加复习计划入口:** 显示今日待复习数量，使用醒目的按钮或卡片，点击进入复习计划视图
5. **优化学习卡片显示:** 优化 `WordCardView`，支持视频背景（可选）、更清晰的自评按钮和说明文字
6. **整合所有功能:** 确保学习任务、复习计划、学习进度、统计信息正确整合和同步
7. **优化交互体验:** 确保按钮响应及时、动画流畅、反馈清晰

### Task 10.6 – 实现复习数量智能计算 │ Agent_AlgorithmEngineer_Core

**Objective:** 优化复习调度系统，实现复习数量的智能计算和预测，支持每日复习上限设置。

**Output:**
- 优化的复习调度服务（更新 `WordApp/Services/ReviewScheduler.swift`）
- 复习数量预测功能
- 每日复习上限配置

**Guidance:**
- 复习数量必须根据 SM-2 算法动态计算，不是固定值
- 复习数量计算：查询所有 next_review_time <= today 的单词，这些单词都需要在今天复习
- 支持复习数量预测：预测未来几天的复习数量，用于复习计划可视化
- 支持每日复习上限：用户可以设置每日最多复习数量（如100个），避免复习任务过重
- 复习数量可能每天不同，取决于之前的学习情况和算法计算
- Depends on: Task 10.2 Output（学习进度追踪系统）和 Task 6.2 Output（复习调度系统）

1. **优化复习数量计算:** 在 `ReviewScheduler` 中优化 `getTodayReviewCount()` 方法，根据 next_review_time 动态计算今日待复习数量
2. **实现复习数量预测:** 实现 `predictReviewCount(taskId:date:)` 方法，预测指定日期需要复习的单词数量
3. **实现每日复习上限:** 在 `LearningTask` 中添加 `dailyReviewLimit` 字段，支持用户设置每日复习上限
4. **实现复习任务分配:** 如果今日待复习数量超过上限，按优先级分配，剩余的推迟到明天
5. **优化复习队列生成:** 在生成复习队列时，考虑每日复习上限，确保不超过限制
6. **更新复习计划服务:** 在 `ReviewPlanService` 中使用预测功能，生成未来几天的复习计划

### Task 10.7 – 实现记忆度分类和可视化 │ Agent_SwiftDeveloper_UI

**Objective:** 实现记忆度分类和可视化功能，按记忆度将单词分为三类，在UI中按颜色显示。

**Output:**
- 记忆度分类服务（扩展 `WordApp/Services/WordLearningRecordService.swift`）
- 记忆度可视化组件
- 记忆度分类显示功能

**Guidance:**
- 记忆度分类：记忆度≥80（绿色，基本认识）、60≤记忆度<80（黄色，即将遗忘）、记忆度<60（红色，经常出错/复习逾期）
- 记忆度计算：基于 familiarityLevel（0-5）转换为 0-100 的记忆度
- 在复习计划视图中按颜色分类显示
- 在复习轮次视图中按颜色分类显示单词
- 支持按记忆度筛选单词
- Depends on: Task 10.2 Output（学习进度追踪系统）和 Task 10.3 Output（智能复习计划可视化）

1. **实现记忆度分类逻辑:** 在 `WordLearningRecordService` 中实现 `categorizeByMemoryLevel(wordIds:)` 方法，将单词按记忆度分为三类
2. **实现记忆度颜色映射:** 创建颜色映射函数，将记忆度范围映射到颜色（绿色、黄色、红色）
3. **在复习计划视图中应用:** 在 `ReviewPlanView` 中按颜色分类显示单词，使用不同颜色的柱状图或标签
4. **在复习轮次视图中应用:** 在 `ReviewRoundView` 中按颜色显示单词，使用不同颜色的卡片或标签
5. **实现记忆度筛选:** 在词表查看界面中，支持按记忆度筛选单词
6. **优化可视化效果:** 确保颜色对比度足够，在深色模式下也能清晰显示

### Task 10.8 – 集成和测试 │ Agent_IntegrationEngineer

**Objective:** 集成所有新功能到学习主界面，进行全面测试，确保功能正确性和用户体验。

**Output:**
- 集成后的学习主界面
- 测试报告
- 问题清单和修复方案

**Guidance:**
- 必须集成所有新功能：学习任务管理、学习进度追踪、智能复习计划、分轮复习、记忆度分类
- 必须测试完整的学习流程：创建学习任务 → 学习新词 → 复习 → 查看进度 → 换书
- 必须测试复习计划生成和可视化的正确性
- 必须测试分轮复习功能的正确性
- 必须测试记忆度分类和可视化的正确性
- 必须验证性能：大量单词下的响应速度
- Depends on: Task 10.1, 10.2, 10.3, 10.4, 10.5, 10.6, 10.7 Output（所有新功能）

1. **集成所有功能:** 确保学习任务管理、学习进度追踪、智能复习计划、分轮复习、记忆度分类正确集成到学习主界面
2. **测试学习任务管理:** 测试创建、更新、删除、切换学习任务的功能，验证换书和查看词表功能
3. **测试学习进度追踪:** 测试学习记录的创建和更新，验证记忆度计算和统计功能
4. **测试智能复习计划:** 测试复习计划生成和可视化，验证复习数量计算和预测功能
5. **测试分轮复习:** 测试分轮复习功能的正确性，验证优先级排序和轮次管理
6. **测试记忆度分类:** 测试记忆度分类和可视化功能，验证颜色映射和筛选功能
7. **性能测试:** 测试大量单词（1000+）下的响应速度，确保性能满足要求（<100ms）
8. **生成测试报告:** 生成详细的测试报告，包含测试结果、问题清单和修复方案

### Task 10.9 – 实现每日学习记录系统 │ Agent_SwiftDeveloper_Data

**Objective:** 实现每日学习记录系统，自动记录每天的学习数据，包括新学单词数量、复习单词数量和学习时长。

**Output:**
- 每日学习记录数据模型（`WordApp/Models/DailyLearningRecord.swift`）
- 每日学习记录服务（`WordApp/Services/DailyLearningRecordService.swift`）
- 自动记录功能集成

**Guidance:**
- 每日学习记录必须关联到学习任务（LearningTask），支持一个任务有多个日期的记录
- 学习记录包含：date, taskId, newWordCount, reviewWordCount, studyDuration, isCheckedIn, achievements
- 自动记录：在学习新词和复习时，自动创建或更新当天的学习记录
- 支持查询：获取指定日期的学习记录、获取日期范围内的记录、获取某一天新学的单词列表
- 学习时长计算：记录用户的学习时长（分钟），可以基于学习开始和结束时间计算
- Depends on: Task 10.1 Output（学习任务管理）和 Task 5.2 Output（自评机制）

1. **创建每日学习记录数据模型:** 创建 `DailyLearningRecord` 结构体（Codable），包含所有必要字段
2. **扩展数据库 Schema:** 在 `DatabaseService` 中创建 `daily_learning_records` 表，包含所有必要字段，achievements字段使用JSON格式存储，创建索引优化查询（date, task_id），更新数据库版本到版本 8
3. **实现每日学习记录服务:** 创建 `DailyLearningRecordService`，实现创建、更新、查询学习记录的方法
4. **实现自动记录功能:** 在学习新词时，自动增加当天的 newWordCount；在复习时，自动增加当天的 reviewWordCount
5. **实现学习时长记录:** 记录学习开始和结束时间，计算学习时长（分钟），更新到学习记录
6. **实现单词列表查询:** 实现 `getNewWords(date:taskId:)` 和 `getReviewWords(date:taskId:)` 方法，获取某一天新学和复习的单词列表
7. **集成到学习流程:** 在 `LearningView` 和 `ReviewRoundView` 中集成自动记录功能

### Task 10.10 – 实现打卡系统 │ Agent_SwiftDeveloper_Data

**Objective:** 实现打卡系统，支持每日打卡、补卡功能，计算连续打卡天数和总坚持天数。

**Output:**
- 打卡记录数据模型（`WordApp/Models/CheckInRecord.swift`）
- 打卡服务（`WordApp/Services/CheckInService.swift`）
- 打卡功能界面

**Guidance:**
- 打卡记录必须关联到学习任务，支持一个任务有多个日期的打卡记录
- 打卡记录包含：date, taskId, isMakeup, createdAt（注意：consecutiveDays不存储，实时计算）
- 打卡功能：用户完成学习后可以打卡，标记当天已完成学习
- 补卡功能：允许用户补打卡（标记为 isMakeup = true），但可能有限制（如只能补最近7天）
- 连续打卡计算：实时计算连续打卡天数，如果中间有断档则重新计算（不存储consecutiveDays字段）
- 总坚持天数：统计总共有多少天打卡
- Depends on: Task 10.9 Output（每日学习记录系统）

1. **创建打卡记录数据模型:** 创建 `CheckInRecord` 结构体（Codable），包含 date, taskId, isMakeup, createdAt 字段（注意：不包含consecutiveDays，实时计算）
2. **扩展数据库 Schema:** 在 `DatabaseService` 中创建 `check_in_records` 表，包含所有必要字段，创建索引优化查询，更新数据库版本到版本 8
3. **实现打卡服务:** 创建 `CheckInService`，实现打卡、补卡、查询打卡记录的方法
4. **实现打卡功能:** 实现 `checkIn(date:taskId:)` 方法，创建打卡记录，更新每日学习记录的 isCheckedIn 字段
5. **实现补卡功能:** 实现 `makeUpCheckIn(date:taskId:)` 方法，支持补打卡，设置 isMakeup = true，可能限制补卡时间范围
6. **实现连续打卡计算:** 实现 `getConsecutiveDays(taskId:)` 方法，实时计算连续打卡天数，查询打卡记录，处理断档情况（不存储，每次调用时计算）
7. **实现总坚持天数计算:** 实现 `getTotalDays(taskId:)` 方法，统计总打卡天数
8. **创建打卡界面:** 创建打卡按钮或界面，显示连续打卡天数（调用getConsecutiveDays方法），提供打卡和补卡功能

### Task 10.11 – 实现学习日历视图 │ Agent_SwiftDeveloper_UI

**Objective:** 实现学习日历视图，显示月份日历，标记已打卡日期，显示统计信息，支持月份切换和日期点击。

**Output:**
- 学习日历视图（`WordApp/Views/LearningCalendarView.swift`）
- 学习日历服务（`WordApp/Services/LearningCalendarService.swift`）
- 每日学习详情模态框（`WordApp/Views/DailyLearningDetailView.swift`）

**Guidance:**
- 学习日历必须显示月份日历，支持月份切换（左右箭头）
- 标记已打卡日期：使用绿色圆圈标记已打卡的日期
- 显示"今"（今天）标记：在当前日期显示"今"文字
- 显示统计信息：连续打卡天数、坚持天数、学过词数
- 支持日期点击：点击日期显示学习详情模态框
- 支持补卡功能：在日历界面提供补卡入口（右上角"补卡"按钮）
- 日历数据生成：根据打卡记录和学习记录生成日历数据
- Depends on: Task 10.9 Output（每日学习记录系统）和 Task 10.10 Output（打卡系统）

1. **创建学习日历服务:** 创建 `LearningCalendarService`，实现生成日历数据、获取打卡状态、获取学习数据的方法
2. **实现日历数据生成:** 实现 `generateCalendar(month:year:taskId:)` 方法，生成指定月份的日历数据，包含日期、打卡状态、学习数据
3. **创建学习日历视图:** 创建 `LearningCalendarView`，使用 SwiftUI 的日历组件或自定义实现，显示月份日历
4. **实现打卡状态标记:** 在日历中标记已打卡日期（绿色圆圈），未打卡日期不标记
5. **实现统计信息显示:** 在日历顶部显示统计信息卡片：连续打卡、坚持天数、学过词数
6. **实现月份切换:** 支持左右箭头切换月份，更新日历显示
7. **实现日期点击:** 点击日期时，显示学习详情模态框（DailyLearningDetailView）
8. **创建每日学习详情视图:** 创建 `DailyLearningDetailView`，显示日期、打卡状态、学习统计（新学词数、时长）、成就信息，提供"查看详情"和"分享"按钮
9. **实现补卡功能入口:** 在日历界面右上角添加"补卡"按钮，点击显示补卡界面

### Task 10.12 – 实现学习回顾功能 │ Agent_SwiftDeveloper_UI

**Objective:** 实现学习回顾功能，显示某一天的学习详情，包括新学的词列表和复习的词列表。

**Output:**
- 学习回顾视图（`WordApp/Views/LearningReviewView.swift`）
- 学习回顾服务（扩展 `DailyLearningRecordService`）

**Guidance:**
- 学习回顾必须显示指定日期的学习详情
- 显示新学的词列表：单词、词性、中文释义，提供发音按钮和详情按钮
- 显示复习的词列表：同样格式显示复习的单词
- 支持查看单词详情：点击"详情"按钮查看单词的完整信息
- 支持发音：点击发音按钮播放单词发音
- 日期格式：显示为"12.23日学习回顾"格式
- Depends on: Task 10.9 Output（每日学习记录系统）

1. **实现学习回顾服务:** 在 `DailyLearningRecordService` 中实现 `getLearningReview(date:taskId:)` 方法，获取某一天的学习回顾数据
2. **创建学习回顾视图:** 创建 `LearningReviewView`，显示日期标题（如"12.23日学习回顾"）
3. **实现新学的词列表:** 显示"新学的词"部分，使用列表显示单词，每个词显示：单词、词性、中文释义、发音按钮、详情按钮
4. **实现复习的词列表:** 显示"复习的词"部分，使用相同格式显示复习的单词
5. **实现单词详情跳转:** 点击"详情"按钮时，导航到单词详情页面，显示完整信息
6. **实现发音功能:** 点击发音按钮时，播放单词发音（如果支持）
7. **优化列表显示:** 使用 LazyVStack 优化长列表性能，支持滚动查看
8. **集成到日历视图:** 在日历视图中，点击日期时可以选择查看学习回顾

### Task 10.13 – 集成日历功能到主界面 │ Agent_SwiftDeveloper_UI

**Objective:** 集成所有日历功能到主界面，包括学习日历入口、打卡功能、学习回顾功能，进行全面测试。

**Output:**
- 集成后的主界面
- 测试报告
- 问题清单和修复方案

**Guidance:**
- 必须集成所有日历功能：学习日历、打卡、学习回顾
- 在主界面添加学习日历入口：可以在"我的"页面或学习主界面添加入口
- 集成打卡功能：在学习完成后提供打卡按钮或自动打卡
- 集成学习回顾功能：可以从日历视图或学习主界面进入
- 必须测试所有功能：打卡、补卡、日历显示、学习回顾
- 必须验证数据准确性：统计信息、连续打卡天数、学习记录
- Depends on: Task 10.9, 10.10, 10.11, 10.12 Output（所有日历功能）

1. **在主界面添加日历入口:** 在 `MainView` 或 `LearningView` 中添加学习日历入口按钮或菜单项
2. **集成打卡功能:** 在学习完成后，提供打卡按钮或自动打卡，显示打卡成功提示
3. **集成学习回顾功能:** 在日历视图或学习主界面中，提供查看学习回顾的入口
4. **测试打卡功能:** 测试打卡、补卡、连续打卡天数计算、总坚持天数计算
5. **测试日历显示:** 测试月份切换、日期标记、统计信息显示、日期点击
6. **测试学习回顾:** 测试新学的词列表、复习的词列表、单词详情跳转
7. **测试数据准确性:** 验证统计信息、连续打卡天数、学习记录的准确性
8. **性能测试:** 测试大量学习记录下的日历渲染性能
9. **生成测试报告:** 生成详细的测试报告，包含测试结果、问题清单和修复方案

### Task 10.14 – 实现增强的单词搜索功能 │ Agent_SwiftDeveloper_UI

**Objective:** 实现增强的单词搜索功能，支持按标签筛选（掌握程度、考试年份、来源），支持组合筛选和实时搜索。

**Output:**
- 增强的单词搜索服务（`WordApp/Services/EnhancedWordSearchService.swift`）
- 标签筛选面板组件（`WordApp/Views/Components/TagFilterPanel.swift`）
- 更新的词书创建界面（更新 `WordApp/Views/CreateDeckView.swift`）

**Guidance:**
- 搜索功能必须支持按标签筛选：掌握程度（已掌握/未掌握）、考试年份（2010-2025等）、来源（阅读、翻译、完型填空等）
- 支持组合筛选：可以同时应用多个标签条件
- 支持实时搜索：输入关键词时实时筛选结果
- 标签筛选必须使用现有的标签系统（tags字段），支持year和question_type标签
- 掌握程度筛选使用is_mastered字段
- 筛选结果必须实时更新，支持多选单词添加到词书
- Depends on: Task 5.5 Output（词书管理功能）和 Task 3.7 Output（增强单词列表搜索功能）

1. **扩展WordRepository:** 在 `WordRepository` 中添加 `searchWordsWithFilters(query:tags:masteryStatus:)` 方法，支持多标签组合查询
2. **创建增强的单词搜索服务:** 创建 `EnhancedWordSearchService`，实现标签筛选、组合筛选、实时搜索功能
3. **实现标签筛选逻辑:** 实现 `filterByTags(words:tags:)` 方法，按标签筛选单词（year、question_type）
4. **实现掌握程度筛选:** 实现 `filterByMasteryStatus(words:isMastered:)` 方法，按掌握程度筛选单词
5. **创建标签筛选面板组件:** 创建 `TagFilterPanel`，提供掌握程度单选、年份多选、来源多选选项
6. **集成到词书创建界面:** 在 `CreateDeckView` 中添加标签筛选面板，集成搜索功能
7. **实现实时搜索:** 在搜索框中输入关键词时，实时应用标签筛选，更新单词列表
8. **实现组合筛选:** 支持同时应用多个标签条件，使用 AND 逻辑组合筛选结果

### Task 10.15 – 实现直接导入单词功能 │ Agent_SwiftDeveloper_Data

**Objective:** 实现直接导入单词功能，支持按空格、换行、逗号等分隔符导入单词列表，验证单词存在性并批量添加到词书。

**Output:**
- 单词导入服务（`WordApp/Services/WordImportService.swift`）
- 单词导入界面组件（更新 `WordApp/Views/CreateDeckView.swift`）
- 导入结果显示组件

**Guidance:**
- 直接导入必须支持多种分隔符：空格、换行、逗号、分号等
- 单词验证：检查单词是否存在于数据库中，显示不存在的单词列表
- 单词规范化：去除前后空格、转换为小写、处理特殊字符
- 去重处理：同一个单词只添加一次，即使出现多次
- 批量添加：将验证通过的单词批量添加到词书
- 导入结果显示：显示成功数量、失败数量、不存在的单词列表
- 支持预览：在导入前显示将要添加的单词列表，允许用户确认
- Depends on: Task 5.5 Output（词书管理功能）和 Task 3.4 Output（Repository 模式）

1. **创建单词导入服务:** 创建 `WordImportService`，实现单词列表解析、验证、规范化功能
2. **实现单词列表解析:** 实现 `parseWordList(text:)` 方法，支持空格、换行、逗号、分号等分隔符，返回单词数组
3. **实现单词规范化:** 实现 `normalizeWord(word:)` 方法，去除前后空格、转换为小写、处理特殊字符
4. **实现单词验证:** 实现 `validateWords(wordList:)` 方法，检查单词是否存在于数据库中，返回验证结果（存在的单词、不存在的单词）
5. **实现去重处理:** 实现 `deduplicateWords(words:)` 方法，去除重复的单词
6. **实现批量添加:** 在 `DeckService` 中实现 `addWordsToDeckFromList(deckId:wordList:)` 方法，批量添加单词到词书
7. **创建导入界面组件:** 在 `CreateDeckView` 中添加直接导入模式，提供文本输入框、导入按钮、预览列表
8. **实现导入结果显示:** 显示导入结果：成功数量、失败数量、不存在的单词列表，使用 Toast 或 Alert 显示
9. **优化用户体验:** 提供导入进度提示、错误处理、确认对话框（可选）

### Task 10.16 – 优化词书创建界面 │ Agent_SwiftDeveloper_UI

**Objective:** 优化词书创建界面，整合搜索和导入功能，提供更好的用户体验。

**Output:**
- 优化的词书创建界面（更新 `WordApp/Views/CreateDeckView.swift`）
- 模式切换功能
- 统一的用户界面

**Guidance:**
- 词书创建界面必须支持两种模式：搜索添加模式和直接导入模式
- 模式切换：使用 SegmentedControl 或 TabView 切换模式
- 搜索模式：显示搜索框、标签筛选面板、单词列表、多选功能
- 直接导入模式：显示文本输入框、导入按钮、预览列表、导入结果
- 统一的词书信息输入：词书名称和描述输入在两种模式下都显示
- 优化布局：确保界面清晰、易用，支持深色模式
- Depends on: Task 10.14 Output（增强的单词搜索功能）和 Task 10.15 Output（直接导入单词功能）

1. **重新设计词书创建界面:** 更新 `CreateDeckView`，添加模式切换功能（搜索添加/直接导入）
2. **实现模式切换:** 使用 SegmentedControl 或 TabView 实现模式切换，切换时保持词书名称和描述输入
3. **集成搜索功能:** 在搜索模式下，显示搜索框、标签筛选面板、单词列表，支持多选和添加
4. **集成导入功能:** 在直接导入模式下，显示文本输入框、导入按钮、预览列表、导入结果
5. **优化布局:** 使用 CardView 组织界面元素，确保布局清晰、响应式
6. **实现统一的添加逻辑:** 无论是搜索添加还是直接导入，最终都调用相同的添加方法
7. **优化用户体验:** 添加加载状态、错误提示、成功反馈，确保操作流畅
8. **支持深色模式:** 确保所有界面元素在深色模式下正确显示

### Task 10.17 – 测试和优化词书创建功能 │ Agent_IntegrationEngineer

**Objective:** 全面测试词书创建功能，包括标签筛选、直接导入、组合功能，进行性能优化。

**Output:**
- 测试报告
- 性能优化结果
- 问题清单和修复方案

**Guidance:**
- 必须测试标签筛选功能：掌握程度筛选、年份筛选、来源筛选、组合筛选
- 必须测试直接导入功能：多种分隔符、单词验证、去重、批量添加
- 必须测试组合功能：搜索+筛选、导入+验证、模式切换
- 必须测试边界情况：空输入、无效单词、大量单词、特殊字符
- 必须测试性能：大量单词下的搜索和导入性能
- 必须验证数据准确性：添加的单词是否正确、标签筛选是否正确
- Depends on: Task 10.14, 10.15, 10.16 Output（所有词书创建增强功能）

1. **测试标签筛选功能:** 测试掌握程度筛选、年份筛选、来源筛选、组合筛选的正确性，验证筛选结果准确性
2. **测试直接导入功能:** 测试多种分隔符（空格、换行、逗号、分号）、单词验证、去重、批量添加功能
3. **测试组合功能:** 测试搜索+筛选、导入+验证、模式切换的组合使用
4. **测试边界情况:** 测试空输入、无效单词、大量单词（1000+）、特殊字符的处理
5. **性能测试:** 测试大量单词下的搜索性能（1000+单词的实时搜索）、导入性能（100+单词的批量导入）
6. **数据准确性验证:** 验证添加的单词是否正确、标签筛选是否正确、去重是否正确
7. **用户体验测试:** 测试界面响应速度、错误提示、成功反馈、操作流畅性
8. **性能优化:** 根据测试结果优化搜索算法、导入逻辑、界面渲染性能
9. **生成测试报告:** 生成详细的测试报告，包含测试结果、性能数据、问题清单和修复方案

### Task 10.18 – 实现用户信息管理 │ Agent_SwiftDeveloper_UI

**Objective:** 实现用户信息管理功能，支持用户头像、用户名等基础信息管理，为后续登录和多用户功能预留扩展空间。

**Output:**
- 用户信息数据模型（`WordApp/Models/UserProfile.swift`）
- 用户信息服务（`WordApp/Services/UserProfileService.swift`）
- 用户信息编辑界面（`WordApp/Views/UserProfileEditView.swift`）

**Guidance:**
- 用户信息必须包含：id, username, avatar, email（可选），createdAt, updatedAt
- 支持更新用户信息：头像、用户名等
- **重要：** UserProfile.id就是用户标识，不需要额外的userId字段。其他表（LearningTask, DailyLearningRecord等）关联到UserProfile.id
- 用户信息存储：使用数据库存储（便于后续扩展）
- 头像支持：支持选择本地图片作为头像，存储路径或URL
- 当前版本实现单用户模式，但设计时考虑多用户扩展（通过UserProfile.id关联）
- Depends on: Task 3.3 Output（数据库服务层）

1. **创建用户信息数据模型:** 创建 `UserProfile` 结构体（Codable），包含 id, username, avatar, email（可选），createdAt, updatedAt 字段（注意：id就是用户标识，不需要额外的userId字段）
2. **扩展数据库 Schema:** 在 `DatabaseService` 中创建 `user_profiles` 表，包含所有必要字段，更新数据库版本到版本 8
3. **实现用户信息服务:** 创建 `UserProfileService`，实现获取、更新用户信息的方法，支持单用户模式（userId为nil）
4. **实现头像管理:** 实现头像选择、存储、加载功能，支持本地图片选择
5. **创建用户信息编辑界面:** 创建 `UserProfileEditView`，提供头像选择、用户名输入、保存功能
6. **实现默认用户创建:** 应用首次启动时，自动创建默认用户（如果不存在）
7. **预留多用户扩展:** 其他表（LearningTask, DailyLearningRecord等）通过关联到UserProfile.id实现多用户支持，当前版本使用默认UserProfile（id=1），为后续扩展做好准备

### Task 10.19 – 实现学习统计服务 │ Agent_SwiftDeveloper_Data

**Objective:** 实现学习统计服务，统计见过、学过、记住了的单词数量和坚持天数，为"我的"界面提供数据支持。

**Output:**
- 学习统计服务（`WordApp/Services/LearningStatisticsService.swift`）
- 学习统计数据模型（`WordApp/Models/LearningStatistics.swift`）
- 统计功能集成

**Guidance:**
- 见过(词)：统计所有有学习记录的单词数量（在WordLearningRecord或UserFeedback中有记录的单词）
- 学过(词)：统计所有有自评记录的单词数量（在UserFeedback中有记录的单词）
- 记住了(词)：统计已掌握的单词数量（is_mastered = true 或 familiarityLevel >= 5）
- 坚持天数：从CheckInService获取连续打卡天数
- 统计必须实时计算，基于现有数据查询
- 支持按学习任务统计（如果关联到任务）
- 为多用户扩展预留：统计时可以按userId筛选（当前使用默认UserProfile.id）
- Depends on: Task 10.2 Output（学习进度追踪系统）、Task 10.10 Output（打卡系统）和 Task 5.2 Output（自评机制）

1. **创建学习统计数据模型:** 创建 `LearningStatistics` 结构体，包含 wordsSeenCount, wordsLearnedCount, wordsRememberedCount, consecutiveDays 字段
2. **实现学习统计服务:** 创建 `LearningStatisticsService`，实现各种统计方法
3. **实现见过词数统计:** 实现 `getWordsSeenCount(taskId:)` 方法，查询有学习记录的单词数量（从WordLearningRecord或UserFeedback查询）
4. **实现学过词数统计:** 实现 `getWordsLearnedCount(taskId:)` 方法，查询有自评记录的单词数量（从UserFeedback查询）
5. **实现记住词数统计:** 实现 `getWordsRememberedCount(taskId:)` 方法，查询已掌握的单词数量（is_mastered = true 或 familiarityLevel >= 5）
6. **实现坚持天数统计:** 实现 `getConsecutiveDays(taskId:)` 方法，从CheckInService获取连续打卡天数
7. **实现综合统计:** 实现 `getLearningStatistics(taskId:)` 方法，返回所有统计信息
8. **优化查询性能:** 使用索引优化统计查询，考虑缓存统计结果（可选）

### Task 10.20 – 实现提醒设置功能 │ Agent_SwiftDeveloper_UI

**Objective:** 实现学习提醒设置功能，支持设置提醒时间、提醒日期，使用本地通知实现提醒。

**Output:**
- 提醒设置数据模型（`WordApp/Models/ReminderSettings.swift`）
- 提醒服务（`WordApp/Services/ReminderService.swift`）
- 提醒设置界面（`WordApp/Views/ReminderSettingsView.swift`）

**Guidance:**
- 提醒设置必须包含：enabled, reminderTime, reminderDays, userId（可选，为多用户预留）
- 提醒时间：使用时间选择器选择（HH:mm格式，如"09:00"）
- 提醒日期：支持选择周一到周日（多选）
- 本地通知：使用UserNotifications框架实现本地通知
- 提醒内容：可以显示"该学习了"等提示信息
- 支持启用/禁用提醒
- 为多用户扩展预留：提醒设置关联到userId（关联到UserProfile.id，当前使用默认UserProfile.id）
- Depends on: Task 10.18 Output（用户信息管理）

1. **创建提醒设置数据模型:** 创建 `ReminderSettings` 结构体（Codable），包含所有必要字段，userId字段可选
2. **扩展数据库 Schema:** 在 `DatabaseService` 中创建 `reminder_settings` 表，包含所有必要字段，reminderDays字段使用JSON格式存储，更新数据库版本到版本 8
3. **实现提醒服务:** 创建 `ReminderService`，实现获取、更新提醒设置的方法
4. **实现本地通知:** 使用UserNotifications框架，实现 `scheduleReminder()` 方法，安排本地通知
5. **实现通知取消:** 实现 `cancelReminder()` 方法，取消已安排的提醒
6. **创建提醒设置界面:** 创建 `ReminderSettingsView`，提供提醒开关、时间选择器、日期选择器
7. **实现通知权限请求:** 在首次使用提醒功能时，请求通知权限
8. **实现通知更新:** 当提醒设置更改时，更新已安排的提醒
9. **预留多用户扩展:** 在数据模型和服务方法中预留userId参数，关联到UserProfile.id，当前使用默认UserProfile.id

### Task 10.21 – 实现"我的"界面 │ Agent_SwiftDeveloper_UI

**Objective:** 实现"我的"界面，整合用户信息、学习统计、功能入口，提供完整的个人中心功能。

**Output:**
- "我的"界面视图（`WordApp/Views/MyView.swift`）
- 功能入口组件
- 统计显示组件

**Guidance:**
- "我的"界面必须包含：用户信息区域、统计数据区域、功能入口区域
- 用户信息区域：显示头像、用户名、"修改信息"链接
- 统计数据区域：显示见过、学过、记住了、坚持天数（4个统计指标）
- 功能入口区域：显示功能入口网格
  - 我的记录（学习记录历史）
  - 单词本（词书管理）
  - 学习日历（学习日历视图）
  - 学习设置（学习设置界面）
  - 提醒学习（提醒设置）
  - 其他功能（可选）
- 支持导航到各个功能页面
- 统计数据实时更新
- 界面布局参考用户提供的设计，使用卡片样式组织
- Depends on: Task 10.18, 10.19, 10.20 Output（用户信息、学习统计、提醒设置）和 Task 5.5 Output（词书管理）

1. **创建"我的"界面视图:** 创建 `MyView`，使用NavigationStack或NavigationView组织布局
2. **实现用户信息区域:** 显示用户头像、用户名、"修改信息"链接，点击可编辑用户信息
3. **实现统计数据区域:** 使用卡片样式显示4个统计指标：见过、学过、记住了、坚持天数，实时更新数据
4. **实现功能入口网格:** 创建功能入口网格，显示各个功能入口（我的记录、单词本、学习日历、学习设置、提醒学习等）
5. **实现导航功能:** 为每个功能入口添加导航链接，跳转到对应的功能页面
6. **集成学习统计服务:** 使用 `LearningStatisticsService` 获取统计数据，实时更新显示
7. **集成用户信息服务:** 使用 `UserProfileService` 获取用户信息，显示头像和用户名
8. **优化界面布局:** 使用CardView组织界面元素，确保布局清晰、响应式，支持深色模式
9. **添加刷新功能:** 支持下拉刷新统计数据，确保数据最新

### Task 10.22 – 预留多用户扩展设计 │ Agent_DataArchitect

**Objective:** 在设计数据模型和数据库Schema时考虑多用户扩展，为后续登录和多用户功能预留接口，但不实现具体功能。

**Output:**
- 更新的数据模型（添加可选的userId字段）
- 更新的数据库Schema（添加可选的user_id字段）
- 扩展设计文档

**Guidance:**
- **重要：** UserProfile.id就是用户标识，不需要额外的userId字段
- 数据模型扩展：在关键数据模型中添加可选的userId字段（LearningTask, DailyLearningRecord, CheckInRecord, WordLearningRecord, ReminderSettings等），关联到UserProfile.id
- 数据库Schema扩展：在关键表中添加可选的user_id字段（INTEGER），关联到user_profiles.id，创建索引优化查询
- 服务层扩展：在服务方法中支持可选的userId参数，当前使用默认UserProfile.id（单用户模式）
- 不实现登录功能：当前版本不实现用户登录、注册、认证等功能
- 不实现多用户数据隔离：当前版本所有数据共享，不按用户隔离
- 设计文档：记录扩展设计，说明如何添加登录和多用户功能
- 为后续扩展做好准备，确保添加登录功能时不需要大规模重构
- Depends on: Task 10.18, 10.19, 10.20, 10.21 Output（所有用户相关功能）

1. **分析需要扩展的数据模型:** 识别需要支持多用户的数据模型：LearningTask, DailyLearningRecord, CheckInRecord, WordLearningRecord, ReminderSettings等（注意：UserProfile不需要userId字段，UserProfile.id就是用户标识）
2. **更新数据模型:** 在数据模型中添加可选的userId字段（Int?），关联到UserProfile.id，当前使用默认UserProfile.id（单用户模式）
3. **更新数据库Schema:** 在相关表中添加可选的user_id字段（INTEGER），关联到user_profiles.id，创建索引优化查询，更新数据库版本到版本 9
4. **更新服务层方法:** 在服务方法中添加可选的userId参数，当前使用nil，为后续扩展预留接口
5. **创建扩展设计文档:** 创建文档说明如何添加登录和多用户功能，包括数据迁移、服务层扩展、UI扩展等
6. **验证单用户模式:** 确保所有功能在单用户模式下正常工作（userId为nil）
7. **测试数据兼容性:** 确保现有数据可以兼容新的Schema（user_id为NULL表示单用户数据）

