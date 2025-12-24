---
task_ref: "Task 2.7 - 创建数据生成脚本主程序"
agent_assignment: "Agent_DataGenerator"
memory_log_path: ".apm/Memory/Phase_02_数据生成脚本开发/Task_2_7_创建数据生成脚本主程序.md"
execution_type: "single-step"
dependency_context: true
ad_hoc_delegation: false
---

# APM Task Assignment: 创建数据生成脚本主程序

## Task Reference
Implementation Plan: **Task 2.7 - 创建数据生成脚本主程序** assigned to **Agent_DataGenerator**

## Context from Dependencies
基于 Phase 2 的所有前置任务输出，使用以下关键依赖：

**Task 2.2 输出参考：**
- 架构设计文档：`data_generator/architecture_design.md`（909 行）
- 架构设计包含 main.py 模块的接口规范（第 4.4 节）

**Task 2.3 输出参考：**
- 标签提取模块：`data_generator/tag_extractor.py`
- 提供 `extract_tags_from_filename()` 函数

**Task 2.4 输出参考：**
- 单词处理模块：`data_generator/word_processor.py`
- 提供 `process_text_to_words()` 函数

**Task 2.5 输出参考：**
- 更新的单词处理模块：`data_generator/word_processor.py`
- 包含熟练掌握标记功能

**Task 2.6 输出参考：**
- JSON 生成模块：`data_generator/json_generator.py`
- 提供 `generate_json_output()` 函数

**集成要点：**
- 必须整合所有模块（tag_extractor, word_processor, json_generator）
- 命令行参数：输入目录（--input）、输出文件（--output）、选项参数（--verbose 等）
- 错误处理必须友好，提供清晰的错误信息
- 进度提示应该显示处理进度（使用 tqdm 或类似工具）
- 必须遵循架构设计文档中定义的接口规范

## Objective
基于 Task 2.2-2.6 的所有模块输出，创建数据生成脚本的主程序（generate_word_data.py），整合所有模块，实现完整的数据生成流程，支持命令行参数和错误处理。

## Detailed Instructions
完成所有子任务，在一个响应中完成：

1. **阅读依赖文档：**
   - 阅读 `data_generator/architecture_design.md` 中关于 main.py 的接口规范（第 4.4 节）
   - 阅读所有模块的文档注释，了解函数接口和使用方法
   - 理解完整数据生成流程（从 Markdown 文件到 JSON 文件）

2. **导入所有数据生成模块：**
   - 导入 `tag_extractor` 模块（标签提取）
   - 导入 `word_processor` 模块（单词处理）
   - 导入 `json_generator` 模块（JSON 生成）
   - 添加必要的标准库导入（argparse, os, sys, logging, glob 等）

3. **实现命令行参数解析：**
   - 使用 argparse 实现命令行参数解析
   - 支持以下参数：
     - `--input` 或 `-i`：输入文件或目录路径（必需）
     - `--output` 或 `-o`：输出文件或目录路径（可选，默认自动生成）
     - `--excluded-words`：排除词库文件路径（可选，默认使用 docs/english/excluded_words.json）
     - `--enable-pos`：是否提取词性（默认 True，使用 --no-pos 禁用）
     - `--enable-meanings`：是否提取释义（默认 True，使用 --no-meanings 禁用）
     - `--batch`：批量处理模式（处理目录中的所有 Markdown 文件）
     - `--verbose` 或 `-v`：详细输出模式
   - 实现函数：`parse_arguments() -> argparse.Namespace`
   - 添加参数验证和错误提示

4. **实现主数据生成流程（单个文件）：**
   - 实现完整流程：
     1. 读取 Markdown 文件
     2. 从文件名提取标签（使用 tag_extractor.extract_tags_from_filename）
     3. 处理单词（使用 word_processor.process_text_to_words）
     4. 生成 JSON 输出（使用 json_generator.generate_json_output）
   - 实现函数：`process_single_file(input_path: str, output_path: Optional[str] = None, excluded_words_file: Optional[str] = None, enable_pos: bool = True, enable_meanings: bool = True) -> None`
   - 自动生成输出文件路径（如果未指定）
   - 添加错误处理（文件不存在、读取失败、处理错误等）

5. **实现批量处理流程（目录）：**
   - 扫描目录中的所有 Markdown 文件（使用 glob 或 os.walk）
   - 过滤掉非 Markdown 文件和非真题文件（如 *_word_stats.md）
   - 为每个文件调用 process_single_file
   - 显示处理进度（使用 tqdm 或简单的进度提示）
   - 实现函数：`process_directory(input_dir: str, output_dir: Optional[str] = None, excluded_words_file: Optional[str] = None, enable_pos: bool = True, enable_meanings: bool = True) -> None`
   - 支持输出到指定目录或与输入目录相同

6. **实现错误处理和日志输出：**
   - 使用 logging 模块记录日志
   - 支持不同日志级别（INFO, WARNING, ERROR）
   - 在 verbose 模式下显示详细日志
   - 处理文件读取错误、处理错误、JSON 生成错误
   - 提供友好的错误信息和建议

7. **实现主函数入口：**
   - 实现 `main()` 函数
   - 解析命令行参数
   - 根据参数选择单个文件处理或批量处理
   - 调用相应的处理函数
   - 处理异常和错误

8. **创建 generate_word_data.py 主程序文件：**
   - 文件位置：`data_generator/generate_word_data.py`
   - 添加 shebang：`#!/usr/bin/env python3`
   - 添加模块文档注释（说明用途、使用方法、示例）
   - 实现所有必需的函数
   - 添加 `if __name__ == "__main__": main()` 入口
   - 确保文件可执行（chmod +x）

9. **测试主程序：**
   - 测试命令行参数解析（有效参数、无效参数、缺失必需参数）
   - 测试单个文件处理流程
   - 测试批量处理流程
   - 测试错误处理（文件不存在、权限错误等）
   - 测试进度提示和日志输出

**重要约束：**
- 必须严格遵循架构设计文档中定义的接口规范
- 必须整合所有模块（tag_extractor, word_processor, json_generator）
- 命令行参数必须友好，提供清晰的帮助信息
- 错误处理必须友好，提供清晰的错误信息
- 进度提示应该显示处理进度（使用 tqdm 或类似工具）
- 所有函数必须使用 Python 类型提示
- 必须添加完整的文档注释

**注意事项：**
- 主程序应该作为命令行工具使用，支持直接执行
- 输出文件路径应该自动生成（基于输入文件名，如 2018.md → 2018_words.json）
- 批量处理时应该显示进度，避免用户等待时不知道进度
- 错误处理应该优雅，不会因单个文件处理失败而中断整个流程
- 日志输出应该清晰，便于调试和问题排查

## Expected Output
- **主要交付物：** 
  - `data_generator/generate_word_data.py` 主程序文件，包含：
    - `parse_arguments()` - 命令行参数解析
    - `process_single_file()` - 单个文件处理流程
    - `process_directory()` - 批量处理流程
    - `main()` - 主函数入口
    - 完整的错误处理和日志输出
    - 进度提示功能
    - 所有函数使用 Python 类型提示
    - 完整的文档注释
- **成功标准：** 
  - 主程序文件创建成功，可以正常执行
  - 命令行参数解析正常工作
  - 单个文件处理流程正常工作
  - 批量处理流程正常工作
  - 错误处理完善，提供友好的错误信息
  - 进度提示正常工作
  - 日志输出清晰，便于调试
  - 代码包含完整的类型提示和文档注释
  - 主程序可以作为命令行工具使用
- **文件位置：** 
  - `data_generator/generate_word_data.py`

## Memory Logging
Upon completion, you **MUST** log work in: `.apm/Memory/Phase_02_数据生成脚本开发/Task_2_7_创建数据生成脚本主程序.md`
Follow .apm/guides/Memory_Log_Guide.md instructions.

