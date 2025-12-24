---
agent: Agent_DataGenerator
task_ref: Task 2.2 - 设计数据生成脚本架构
status: Completed
ad_hoc_delegation: false
compatibility_issues: false
important_findings: false
---

# Task Log: Task 2.2 - 设计数据生成脚本架构

## Summary
基于 Task 2.1 的脚本分析结果和 Phase 1 的数据格式规范，完成了新的数据生成脚本架构设计，定义了模块结构、数据流、接口规范和实现计划，创建了完整的架构设计文档。

## Details

### 1. 依赖文档分析
- 阅读并分析了 `data_generator/script_analysis.md`（656 行），理解了现有脚本的功能模块、数据流、需要保留的功能和需要重构的部分
- 阅读并分析了 `docs/data_format_specification.md`（390 行），理解了 JSON 数据格式规范，包括单词对象结构、标签体系、metadata 对象等
- 阅读并分析了 `docs/tag_system_design.md`（855 行），理解了标签体系的详细规范，包括核心标签类型、验证规则、扩展机制等

### 2. 模块结构设计
设计了四个核心模块：
- **tag_extractor.py**：标签提取模块（新增），负责从文件名提取年份、题型等标签信息
- **word_processor.py**：单词处理模块（重构），负责单词统计、排除词过滤、词性提取、翻译获取和数据模型转换
- **json_generator.py**：JSON 生成模块（重构），负责数据格式化、元数据生成、JSON 序列化和文件输出
- **main.py**：主程序模块（重构），负责命令行参数解析、文件处理流程和模块协调

### 3. 数据流设计
设计了从 Markdown 文件到 JSON 文件的完整数据流，包括 9 个处理阶段：
1. 文件读取
2. 标签提取
3. 单词统计
4. 词性提取（可选）
5. 翻译获取（可选）
6. 数据模型转换
7. 元数据生成
8. JSON 序列化
9. 文件输出

每个阶段都定义了输入、处理和输出的数据格式。

### 4. 接口规范定义
为每个模块定义了完整的函数接口，使用 Python 类型提示：
- **tag_extractor.py**：定义了 `extract_tags_from_filename()`, `validate_tags()`, `get_default_tag_schema()` 等函数
- **word_processor.py**：定义了 `count_words_in_text()`, `load_excluded_words()`, `convert_counter_to_word_objects()` 等函数，以及 `TranslationCache` 类
- **json_generator.py**：定义了 `generate_metadata()`, `generate_json_output()`, `validate_json_structure()` 等函数
- **main.py**：定义了 `parse_arguments()`, `process_single_file()`, `process_directory()`, `main()` 等函数

### 5. 数据结构定义
使用 Python TypedDict 定义了所有数据结构：
- `TagsDict`：标签对象类型
- `WordObject`：单词对象类型
- `MetadataObject`：元数据对象类型
- `JsonOutput`：JSON 输出根结构类型

### 6. 可复用代码映射
创建了详细的代码复用映射表，明确了：
- **直接复用**：单词统计逻辑、排除词库加载、NLTK 数据检查、词性提取逻辑
- **重构复用**：翻译缓存机制（从全局变量重构为类）
- **新增功能**：标签提取、数据模型转换、元数据生成、JSON 输出

### 7. 实现计划
制定了模块实现顺序和依赖关系：
- Phase 1: tag_extractor.py（Task 2.3）
- Phase 2: word_processor.py（Task 2.4）
- Phase 3: json_generator.py（Task 2.5）
- Phase 4: main.py（Task 2.6）

### 8. 性能优化考虑
考虑了以下优化策略：
- 翻译缓存优化：重构为类，支持批量加载和保存
- 批量处理优化：共享缓存，减少重复初始化
- 词性提取优化：考虑批量提取和缓存
- 内存优化：考虑流式处理和分批处理

### 9. 错误处理策略
设计了完整的错误处理策略，包括：
- 文件处理错误（文件不存在、读取失败、编码错误）
- 数据验证错误（标签验证、JSON 结构验证、数据完整性）
- 外部依赖错误（NLTK 数据缺失、翻译 API 失败、网络错误）
- 日志记录机制

### 10. 扩展性设计
设计了扩展机制，支持：
- 标签类型扩展：通过扩展 tag_extractor.py 和 json_generator.py
- 数据格式扩展：通过扩展类型定义和数据模型转换逻辑
- 处理流程扩展：通过添加新函数和集成新步骤

## Output

### 创建的文件
- **架构设计文档**：`data_generator/architecture_design.md`（完整架构设计文档，包含所有必需内容）

### 文档内容结构
1. **架构概述**：设计目标和架构原则
2. **模块结构**：模块划分、职责和依赖关系
3. **数据流设计**：完整数据流和格式转换
4. **模块接口规范**：所有模块的详细函数接口定义（使用 Python 类型提示）
5. **数据结构定义**：所有数据结构的 TypedDict 定义
6. **实现计划**：模块实现顺序、依赖关系和测试计划
7. **可复用代码映射**：现有代码与新架构模块的映射关系
8. **性能优化考虑**：翻译缓存、批量处理、词性提取、内存优化
9. **错误处理策略**：文件处理、数据验证、外部依赖、日志记录
10. **扩展性设计**：标签类型扩展、数据格式扩展、处理流程扩展

### 关键设计决策
1. **模块化设计**：将功能拆分为四个独立模块，职责清晰
2. **代码复用**：最大化复用现有脚本中已验证的代码逻辑
3. **类型安全**：使用 Python 类型提示确保接口规范
4. **性能优化**：考虑翻译缓存、批量处理等优化策略
5. **扩展性**：支持未来功能扩展和标签类型扩展

## Issues
None

## Next Steps
根据实现计划，后续任务将按以下顺序实现各个模块：
- **Task 2.3**：实现 `tag_extractor.py` 标签提取模块
- **Task 2.4**：实现 `word_processor.py` 单词处理模块
- **Task 2.5**：实现 `json_generator.py` JSON 生成模块
- **Task 2.6**：实现 `main.py` 主程序模块并集成所有模块

