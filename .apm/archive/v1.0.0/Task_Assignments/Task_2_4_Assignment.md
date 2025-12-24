---
task_ref: "Task 2.4 - 更新单词统计与处理逻辑"
agent_assignment: "Agent_DataGenerator"
memory_log_path: ".apm/Memory/Phase_02_数据生成脚本开发/Task_2_4_更新单词统计与处理逻辑.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 更新单词统计与处理逻辑

## Task Reference
Implementation Plan: **Task 2.4 - 更新单词统计与处理逻辑** assigned to **Agent_DataGenerator**

## Context from Dependencies
基于 Phase 2 的 Task 2.2 和 Task 2.3 的输出，使用以下关键依赖：

**Task 2.2 输出参考：**
- 架构设计文档：`data_generator/architecture_design.md`（909 行）
- 架构设计包含：
  - word_processor.py 模块的接口规范（第 4.2 节）
  - 数据流设计（单词统计、词性提取、翻译获取、数据模型转换）
  - 数据结构定义（WordObject 类型定义）
  - 可复用代码映射（单词统计逻辑、排除词库加载、NLTK 词性提取、翻译缓存机制）

**Task 2.3 输出参考：**
- 标签提取模块：`data_generator/tag_extractor.py`
- 提供标签提取功能，word_processor.py 需要使用标签信息

**Task 2.1 输出参考：**
- 脚本分析文档：`data_generator/script_analysis.md`
- 包含可复用代码片段：
  - `count_words_in_text()` - 单词统计逻辑（generate_word_stats.py 第 165-187 行）
  - `load_excluded_words()` - 排除词库加载（generate_word_stats.py 第 135-163 行）
  - `get_word_info()` - 词性提取逻辑（generate_word_stats.py 第 64-133 行）
  - 翻译缓存机制（generate_word_stats.py 第 13-42 行）

**Phase 1 依赖文件：**
- `docs/data_format_specification.md` - JSON 数据格式规范（单词对象结构）

**现有脚本位置：**
- `docs/generate_word_stats.py` - 包含需要复用的代码逻辑
- `docs/translation_cache.json` - 翻译缓存文件（需要复用）
- `docs/english/excluded_words.json` - 排除词库文件（需要复用）

**集成要点：**
- 必须保留现有 Counter 逻辑和 get_word_info 功能
- 翻译缓存机制必须保留，使用现有的 translation_cache.json
- 数据格式化必须符合 Task 1.1 的 JSON 格式规范
- 考虑性能优化，支持批量处理大量单词
- 必须遵循架构设计文档中定义的接口规范

## Objective
基于 Task 2.2 的架构设计和 Task 2.1 的脚本分析，更新现有单词统计和处理逻辑，保留核心功能，集成到新的数据模型格式，支持批量处理和性能优化，创建 word_processor.py 模块。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **阅读依赖文档：**
   - 阅读 `data_generator/architecture_design.md` 中关于 word_processor.py 的接口规范（第 4.2 节）
   - 阅读 `data_generator/script_analysis.md` 了解可复用代码片段的位置和实现
   - 阅读 `docs/data_format_specification.md` 了解单词对象的 JSON 格式规范
   - 阅读 `docs/generate_word_stats.py` 了解现有实现细节

2. **复用单词统计逻辑：**
   - 从 `docs/generate_word_stats.py` 第 165-187 行复用 `count_words_in_text()` 函数
   - 使用正则表达式 `r'\b[a-z]+\b'` 提取单词
   - 转换为小写
   - 使用 `Counter` 统计频率
   - 支持排除词过滤
   - 实现函数：`count_words_in_text(text: str, excluded_words: Optional[Set[str]] = None) -> Counter[str]`
   - 添加 Python 类型提示和文档注释

3. **复用排除词库加载逻辑：**
   - 从 `docs/generate_word_stats.py` 第 135-163 行复用 `load_excluded_words()` 函数
   - 从 `excluded_words.json` 加载排除词库
   - 解析 JSON 结构（categories）
   - 返回排除词集合
   - 实现函数：`load_excluded_words(excluded_words_file: Optional[str] = None) -> Set[str]`
   - 默认路径：`docs/english/excluded_words.json`
   - 添加错误处理和文档注释

4. **复用 NLTK 词性提取逻辑：**
   - 从 `docs/generate_word_stats.py` 第 51-62 行复用 `ensure_nltk_data()` 函数
   - 确保 NLTK 数据已下载（wordnet, omw-1.4, averaged_perceptron_tagger）
   - 从 `docs/generate_word_stats.py` 第 64-133 行复用 `get_word_info()` 函数
   - 使用 WordNet 提取词性和中文释义
   - 使用 POS tagging 作为后备
   - 使用在线翻译作为最后后备
   - 返回格式：`(词性字符串, 中文释义字符串)`
   - 词性格式：`"n., adj."`（多个词性用 ", " 分隔）
   - 释义格式：`"能量; 活力"`（多个释义用 "; " 分隔）
   - 实现函数：`ensure_nltk_data() -> None` 和 `get_word_info(word: str) -> Tuple[Optional[str], Optional[str]]`
   - 考虑性能优化（批量处理、缓存结果）

5. **重构翻译缓存机制：**
   - 从 `docs/generate_word_stats.py` 第 13-42 行复用翻译缓存逻辑
   - 重构为 `TranslationCache` 类（从全局变量重构为类）
   - 支持批量加载和保存
   - 使用 `translation_cache.json` 文件
   - 支持 GoogleTranslator 在线翻译
   - 实现类：`class TranslationCache`
   - 方法：`load()`, `save()`, `get(word: str) -> Optional[str]`, `fetch_online(word: str) -> Optional[str]`
   - 添加错误处理和文档注释

6. **实现数据模型转换：**
   - 将 Counter 对象转换为符合 JSON 格式的单词对象列表
   - 每个单词对象包含：word, frequency, tags, pos, meanings, phonetic, examples, is_mastered
   - pos 和 meanings 需要从字符串转换为数组格式
   - 实现函数：`convert_counter_to_word_objects(counter: Counter[str], tags: Dict[str, any], get_word_info_func: Optional[callable] = None, enable_pos: bool = True, enable_meanings: bool = True) -> List[Dict[str, any]]`
   - 支持可选参数控制是否提取词性和释义（性能优化）
   - 确保数据格式符合 `data_format_specification.md` 规范

7. **实现完整处理流程：**
   - 整合所有步骤：文本输入 → 单词统计 → 词性提取 → 翻译获取 → 数据模型转换
   - 实现函数：`process_text_to_words(text: str, tags: Dict[str, any], excluded_words: Optional[Set[str]] = None, enable_pos: bool = True, enable_meanings: bool = True) -> List[Dict[str, any]]`
   - 支持批量处理（共享缓存，减少重复初始化）
   - 添加错误处理和日志记录

8. **创建 word_processor.py 模块：**
   - 文件位置：`data_generator/word_processor.py`
   - 实现所有必需的函数和类（使用 Python 类型提示）
   - 添加完整的文档注释（docstrings）
   - 添加错误处理和边界情况处理
   - 导出所有公共函数和类（使用 `__all__`）
   - 添加必要的导入语句（typing, collections, re, nltk, json, os 等）

9. **性能优化考虑：**
   - 翻译缓存优化：使用类封装，支持批量加载和保存
   - 批量处理优化：共享缓存实例，减少重复初始化
   - 词性提取优化：考虑批量提取和缓存（可选）
   - 内存优化：考虑流式处理（如果单词数量很大）

**重要约束：**
- 必须严格遵循架构设计文档中定义的接口规范
- 必须保留现有 Counter 逻辑和 get_word_info 功能（直接复用代码）
- 翻译缓存机制必须保留，使用现有的 translation_cache.json
- 数据格式化必须符合 Task 1.1 的 JSON 格式规范
- 所有函数必须使用 Python 类型提示
- 必须添加完整的文档注释
- 考虑性能优化，支持批量处理大量单词

**注意事项：**
- 现有脚本中的代码可以直接复用，但需要适配新的数据格式
- 翻译缓存需要从全局变量重构为类，但逻辑保持不变
- 词性提取和翻译获取是可选功能，应该支持开关控制（性能优化）
- 数据模型转换需要将字符串格式转换为数组格式（pos 和 meanings）
- 错误处理应该优雅，避免因单个单词处理失败而中断整个流程

## Expected Output
- **主要交付物：** 
  - `data_generator/word_processor.py` 模块文件，包含：
    - `count_words_in_text()` - 单词统计函数（复用现有代码）
    - `load_excluded_words()` - 排除词库加载函数（复用现有代码）
    - `ensure_nltk_data()` - NLTK 数据检查函数（复用现有代码）
    - `get_word_info()` - 词性提取函数（复用现有代码）
    - `TranslationCache` 类 - 翻译缓存类（重构现有代码）
    - `convert_counter_to_word_objects()` - 数据模型转换函数（新增）
    - `process_text_to_words()` - 完整处理流程函数（新增）
    - 所有函数和类使用 Python 类型提示
    - 完整的文档注释
    - 错误处理和边界情况处理
- **成功标准：** 
  - 模块文件创建成功，可以正常导入
  - 所有函数实现完整，符合接口规范
  - 单词统计功能正常工作（复用现有逻辑）
  - 排除词库加载功能正常工作（复用现有逻辑）
  - NLTK 词性提取功能正常工作（复用现有逻辑）
  - 翻译缓存功能正常工作（重构为类）
  - 数据模型转换功能正确，符合 JSON 格式规范
  - 完整处理流程正常工作，支持批量处理
  - 代码包含完整的类型提示和文档注释
  - 错误处理完善，不会因异常情况而崩溃
  - 性能优化考虑到位（缓存、批量处理）
- **文件位置：** 
  - `data_generator/word_processor.py`

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_02_数据生成脚本开发/Task_2_4_更新单词统计与处理逻辑.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

