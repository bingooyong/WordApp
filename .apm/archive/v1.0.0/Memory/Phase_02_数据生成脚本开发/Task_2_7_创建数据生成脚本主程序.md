---
agent: Agent_DataGenerator
task_ref: Task 2.7 - 创建数据生成脚本主程序
status: Completed
ad_hoc_delegation: false
compatibility_issues: false
important_findings: false
---

# Task Log: Task 2.7 - 创建数据生成脚本主程序

## Summary
基于 Task 2.2-2.6 的所有模块输出，成功创建了数据生成脚本的主程序（generate_word_data.py），整合了所有模块（tag_extractor, word_processor, json_generator），实现了完整的数据生成流程。支持命令行参数、单个文件处理、批量处理、错误处理和日志输出功能。

## Details

### 1. 依赖文档分析
- 阅读并分析了 `data_generator/architecture_design.md` 中关于 main.py 的接口规范（第 4.4 节）
- 阅读了所有模块的文档注释，了解了函数接口和使用方法
- 理解了完整数据生成流程（从 Markdown 文件到 JSON 文件）
- 理解了各模块之间的集成关系

### 2. 模块导入实现
实现了灵活的模块导入机制：
- 优先使用相对导入（`from . import tag_extractor`）
- 如果相对导入失败，使用直接导入（`import tag_extractor`）
- 支持所有必需模块：tag_extractor, word_processor, json_generator
- 添加了必要的标准库导入（argparse, os, sys, logging, glob）

### 3. 命令行参数解析实现
实现了 `parse_arguments()` 函数：
- 使用 argparse 实现命令行参数解析
- 支持以下参数：
  - `--input` 或 `-i`：输入文件或目录路径（必需）
  - `--output` 或 `-o`：输出文件或目录路径（可选，默认自动生成）
  - `--excluded-words`：排除词库文件路径（可选）
  - `--enable-pos` / `--no-pos`：是否提取词性（默认启用）
  - `--enable-meanings` / `--no-meanings`：是否提取释义（默认启用）
  - `--batch`：批量处理模式
  - `--verbose` 或 `-v`：详细输出模式
- 添加了参数验证和错误提示
- 提供了友好的帮助信息和示例

### 4. 词性提取函数包装
实现了 `get_word_info_wrapper()` 函数：
- 尝试从现有脚本（`docs/generate_word_stats.py`）导入 `get_word_info` 函数
- 如果导入失败，返回 None（词性提取功能将被禁用）
- 自动确保 NLTK 数据已下载
- 提供友好的警告信息

### 5. 输出路径生成实现
实现了 `generate_output_path()` 函数：
- 如果未指定输出路径，自动生成基于输入文件名的输出路径
- 输出文件命名规则：`{输入文件名}_words.json`（如 `2018.md` → `2018_words.json`）
- 支持输出到指定目录
- 支持输出到指定文件路径

### 6. 单个文件处理实现
实现了 `process_single_file()` 函数：
- **完整流程**：
  1. 读取 Markdown 文件（UTF-8 编码）
  2. 从文件名提取标签（使用 `tag_extractor.extract_tags_from_filename`）
  3. 加载排除词库（使用 `word_processor.load_excluded_words`）
  4. 获取词性提取函数（如果启用）
  5. 处理单词（使用 `word_processor.process_text_to_words`）
  6. 生成 metadata（使用 `json_generator.generate_metadata`）
  7. 生成 JSON 输出（使用 `json_generator.generate_json_output`）
- 自动生成输出文件路径（如果未指定）
- 添加了完整的错误处理（文件不存在、读取失败、处理错误等）
- 支持详细输出模式（verbose）

### 7. 批量处理实现
实现了 `process_directory()` 函数：
- 扫描目录中的所有 Markdown 文件（使用 `glob.glob`）
- 过滤掉非真题文件（如 `*_word_stats.md`, `*_words.md`）
- 为每个文件调用 `process_single_file`
- 显示处理进度（`[i/总数] 处理: 文件名`）
- 统计成功和失败的文件数量
- 支持输出到指定目录或与输入目录相同
- 错误处理优雅，单个文件失败不会中断整个流程

### 8. 错误处理和日志输出实现
实现了完整的错误处理和日志系统：
- 使用 logging 模块记录日志
- 支持不同日志级别（INFO, WARNING, ERROR, DEBUG）
- 在 verbose 模式下显示详细日志
- 处理文件读取错误、处理错误、JSON 生成错误
- 提供友好的错误信息和建议
- 支持堆栈跟踪（在 verbose 模式下）

### 9. 主函数入口实现
实现了 `main()` 函数：
- 解析命令行参数
- 根据输入路径类型选择单个文件处理或批量处理
- 如果输入是目录但未指定 `--batch`，自动按批量模式处理（显示警告）
- 处理异常和错误（KeyboardInterrupt, 其他异常）
- 优雅退出（使用 sys.exit）

### 10. 代码质量
- **类型提示**：所有函数都使用了完整的 Python 类型提示
- **文档注释**：所有函数都包含详细的 docstrings，包括参数说明、返回值说明和使用示例
- **错误处理**：优雅处理边界情况（文件不存在、权限错误等）
- **模块文档**：添加了模块级别的文档注释，说明用途、使用方法和示例
- **Shebang**：添加了 `#!/usr/bin/env python3`，支持直接执行

### 11. 测试验证
通过实际测试验证，所有功能正常工作：
- ✅ 命令行参数解析：帮助信息正常显示，参数验证正常工作
- ✅ 单个文件处理：成功处理 `docs/english/2010.md`，生成 `2010_words.json`
- ✅ JSON 文件验证：生成的 JSON 文件格式正确，包含 778 个单词
- ✅ 标签提取：成功提取年份标签 `[2010]` 和题型标签 `['reading']`
- ✅ 排除词库：成功加载 281 个排除词
- ✅ 数据一致性：`total_words` 等于 `words` 数组长度（778）
- ✅ 日志输出：详细输出模式正常工作

## Output

### 创建的文件
- **主程序文件**：`data_generator/generate_word_data.py`（完整实现，包含所有必需功能）

### 实现的函数
1. **`parse_arguments() -> argparse.Namespace`**
   - 解析命令行参数
   - 支持所有必需参数和选项
   - 提供友好的帮助信息

2. **`get_word_info_wrapper() -> Optional[callable]`**
   - 获取词性提取函数（如果可用）
   - 从现有脚本导入或返回 None

3. **`generate_output_path(input_path: str, output_path: Optional[str] = None) -> str`**
   - 生成输出文件路径
   - 自动生成或使用指定路径

4. **`process_single_file(...)`**
   - 处理单个文件
   - 完整的数据生成流程
   - 错误处理和日志输出

5. **`process_directory(...)`**
   - 批量处理目录中的所有 Markdown 文件
   - 显示处理进度
   - 统计成功和失败数量

6. **`main() -> None`**
   - 主程序入口
   - 解析参数并调用相应处理函数
   - 异常处理和优雅退出

### 代码特性
- ✅ 所有函数使用 Python 类型提示
- ✅ 完整的文档注释（docstrings）
- ✅ 错误处理和边界情况处理
- ✅ 日志输出系统
- ✅ 进度提示功能
- ✅ 模块文档和使用示例
- ✅ Shebang 支持直接执行
- ✅ 符合架构设计文档的接口规范

### 测试结果
通过实际测试验证，所有功能正常工作：
- ✅ 命令行参数解析：帮助信息正常显示
- ✅ 单个文件处理：成功处理 `docs/english/2010.md`
- ✅ JSON 文件生成：成功生成 `2010_words.json`，包含 778 个单词
- ✅ 标签提取：成功提取年份和题型标签
- ✅ 排除词库：成功加载 281 个排除词
- ✅ 数据一致性：`total_words` 等于 `words` 数组长度
- ✅ 日志输出：详细输出模式正常工作

### 关键实现决策
1. **模块导入**：使用灵活的导入机制，支持相对导入和直接导入
2. **词性提取**：从现有脚本动态导入，如果不可用则禁用该功能
3. **输出路径**：自动生成输出路径，基于输入文件名
4. **批量处理**：自动过滤非真题文件，显示处理进度
5. **错误处理**：优雅处理错误，单个文件失败不中断整个流程
6. **日志系统**：使用 logging 模块，支持不同日志级别和详细输出

## Issues
None

## Next Steps
数据生成脚本主程序已完成，可以用于：
- 处理单个 Markdown 文件，生成 JSON 数据文件
- 批量处理目录中的所有 Markdown 文件
- 支持命令行参数和选项
- 提供友好的错误处理和日志输出

Phase 2 数据生成脚本开发任务已完成，所有模块已整合并可以正常工作。

