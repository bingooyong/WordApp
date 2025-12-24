#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
数据生成脚本主程序

从 Markdown 真题文件生成 JSON 格式的单词数据文件。
整合标签提取、单词处理、JSON 生成等模块，实现完整的数据生成流程。

使用方法:
    python generate_word_data.py --input <输入文件或目录> [选项]

示例:
    # 处理单个文件
    python generate_word_data.py --input data/raw/exams/2018.md

    # 批量处理目录
    python generate_word_data.py --input data/raw/exams --batch

    # 指定输出目录
    python generate_word_data.py --input data/raw/exams --batch --output data/processed/json/

基于架构设计文档实现。
"""

import argparse
import os
import sys
import logging
import glob
from typing import Optional, List
from pathlib import Path

# 导入数据生成模块
# 优先尝试直接导入（当直接运行脚本时）
try:
    import tag_extractor
    import word_processor
    import json_generator
    import word_info_extractor
except ImportError:
    # 如果直接导入失败，尝试相对导入（当作为模块导入时）
    try:
        from . import tag_extractor
        from . import word_processor
        from . import json_generator
        from . import word_info_extractor
    except ImportError:
        # 如果都失败，尝试从父目录导入
        import sys
        import os
        parent_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
        if parent_dir not in sys.path:
            sys.path.insert(0, parent_dir)
        from data_generator import tag_extractor
        from data_generator import word_processor
        from data_generator import json_generator
        from data_generator import word_info_extractor

# 配置日志
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    datefmt='%Y-%m-%d %H:%M:%S'
)
logger = logging.getLogger(__name__)


def parse_arguments() -> argparse.Namespace:
    """
    解析命令行参数
    
    Returns:
        argparse.Namespace: 解析后的参数对象
    
    Raises:
        SystemExit: 如果参数无效或显示帮助信息
    """
    parser = argparse.ArgumentParser(
        description='从 Markdown 真题文件生成 JSON 格式的单词数据文件',
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
示例:
  # 处理单个文件
  %(prog)s --input data/raw/exams/2018.md

  # 批量处理目录
  %(prog)s --input data/raw/exams --batch

  # 指定输出目录和排除词库
  %(prog)s --input data/raw/exams --batch --output data/processed/json/ --excluded-words data/config/excluded_words.json
        """
    )
    
    parser.add_argument(
        '--input', '-i',
        type=str,
        required=True,
        help='输入文件或目录路径（必需）'
    )
    
    parser.add_argument(
        '--output', '-o',
        type=str,
        default=None,
        help='输出文件或目录路径（可选，默认自动生成）'
    )
    
    parser.add_argument(
        '--excluded-words',
        type=str,
        default=None,
        help='排除词库文件路径（可选，默认使用 data/config/excluded_words.json）'
    )
    
    parser.add_argument(
        '--enable-pos',
        action='store_true',
        default=True,
        help='提取词性（默认启用）'
    )
    
    parser.add_argument(
        '--no-pos',
        dest='enable_pos',
        action='store_false',
        help='禁用词性提取'
    )
    
    parser.add_argument(
        '--enable-meanings',
        action='store_true',
        default=True,
        help='提取释义（默认启用）'
    )
    
    parser.add_argument(
        '--no-meanings',
        dest='enable_meanings',
        action='store_false',
        help='禁用释义提取'
    )
    
    parser.add_argument(
        '--batch',
        action='store_true',
        help='批量处理模式（处理目录中的所有 Markdown 文件）'
    )
    
    parser.add_argument(
        '--verbose', '-v',
        action='store_true',
        help='详细输出模式'
    )
    
    args = parser.parse_args()
    
    # 参数验证
    if not os.path.exists(args.input):
        parser.error(f"输入路径不存在: {args.input}")
    
    # 设置日志级别
    if args.verbose:
        logging.getLogger().setLevel(logging.DEBUG)
    
    return args


def get_word_info_wrapper():
    """
    获取词性提取函数（如果可用）
    
    尝试从现有脚本导入 get_word_info 函数，如果不可用则返回 None。
    
    Returns:
        callable: 词性提取函数，或 None（如果不可用）
    """
    try:
        # 尝试导入现有脚本的 get_word_info 函数
        import sys
        import os
        
        # 添加 docs 目录到路径
        docs_dir = os.path.join(os.path.dirname(os.path.dirname(__file__)), 'docs')
        if docs_dir not in sys.path:
            sys.path.insert(0, docs_dir)
        
        # 尝试导入
        try:
            from generate_word_stats import get_word_info, ensure_nltk_data
            # 确保 NLTK 数据已下载
            ensure_nltk_data()
            return get_word_info
        except ImportError:
            logger.warning("无法导入 get_word_info 函数，词性提取功能将被禁用")
            return None
    except Exception as e:
        logger.warning(f"初始化词性提取功能失败: {e}")
        return None

def get_word_info_extended_wrapper():
    """
    获取扩展的单词信息提取函数（包含音标和例句）
    
    Returns:
        callable: 扩展的单词信息提取函数，格式为 (word) -> (pos_str, meanings_list, phonetic, examples_list)
    """
    try:
        return word_info_extractor.get_word_info_extended
    except Exception as e:
        logger.warning(f"初始化扩展单词信息提取功能失败: {e}")
        return None


def generate_output_path(input_path: str, output_path: Optional[str] = None) -> str:
    """
    生成输出文件路径
    
    如果未指定输出路径，自动生成基于输入文件名的输出路径。
    默认输出到 data/processed/json/ 目录。
    例如：data/raw/exams/2018.md -> data/processed/json/2018_words.json
    
    Args:
        input_path: 输入文件路径
        output_path: 输出文件路径（可选）
    
    Returns:
        str: 输出文件路径
    """
    if output_path:
        # 如果输出路径是目录，生成文件名
        if os.path.isdir(output_path):
            input_basename = os.path.basename(input_path)
            name_without_ext = os.path.splitext(input_basename)[0]
            return os.path.join(output_path, f"{name_without_ext}_words.json")
        return output_path
    
    # 自动生成输出路径：默认输出到 data/processed/json/
    script_dir = os.path.dirname(os.path.abspath(__file__))
    project_root = os.path.dirname(script_dir)
    default_output_dir = os.path.join(project_root, "data", "processed", "json")
    
    # 确保输出目录存在
    os.makedirs(default_output_dir, exist_ok=True)
    
    input_basename = os.path.basename(input_path)
    name_without_ext = os.path.splitext(input_basename)[0]
    output_filename = f"{name_without_ext}_words.json"
    return os.path.join(default_output_dir, output_filename)


def process_single_file(
    input_path: str,
    output_path: Optional[str] = None,
    excluded_words_file: Optional[str] = None,
    enable_pos: bool = True,
    enable_meanings: bool = True,
    verbose: bool = False
) -> None:
    """
    处理单个文件
    
    完整流程：
    1. 读取 Markdown 文件
    2. 从文件名提取标签
    3. 处理单词（统计、过滤、标记）
    4. 生成 JSON 输出
    
    Args:
        input_path: 输入文件路径
        output_path: 输出文件路径（可选，默认自动生成）
        excluded_words_file: 排除词库文件路径（可选）
        enable_pos: 是否提取词性（默认 True）
        enable_meanings: 是否提取释义（默认 True）
        verbose: 是否显示详细输出（默认 False）
    
    Raises:
        FileNotFoundError: 如果输入文件不存在
        IOError: 如果文件读取或写入失败
        ValueError: 如果数据处理失败
    """
    if not os.path.exists(input_path):
        raise FileNotFoundError(f"输入文件不存在: {input_path}")
    
    if verbose:
        logger.info(f"处理文件: {input_path}")
    
    # 生成输出路径
    if output_path is None:
        output_path = generate_output_path(input_path)
    
    if verbose:
        logger.info(f"输出文件: {output_path}")
    
    # 步骤 1: 读取 Markdown 文件
    try:
        with open(input_path, 'r', encoding='utf-8') as f:
            content = f.read()
    except Exception as e:
        raise IOError(f"无法读取文件 {input_path}: {e}")
    
    if verbose:
        logger.info(f"文件大小: {len(content)} 字符")
    
    # 步骤 2: 从文件名提取标签
    filename = os.path.basename(input_path)
    tags = tag_extractor.extract_tags_from_filename(filename)
    
    if verbose:
        logger.info(f"提取的标签: {tags}")
    
    # 步骤 3: 加载排除词库
    excluded_words = word_processor.load_excluded_words(excluded_words_file)
    
    if verbose:
        logger.info(f"排除词数量: {len(excluded_words)}")
    
    # 步骤 4: 获取单词信息提取函数（如果启用）
    word_info_func = None
    word_info_extended_func = None
    
    # 优先使用扩展函数（包含音标和例句）
    if enable_pos or enable_meanings or True:  # 总是尝试获取音标和例句
        word_info_extended_func = get_word_info_extended_wrapper()
        if word_info_extended_func is None:
            logger.warning("扩展单词信息提取功能不可用，将尝试使用基础函数")
            # 如果扩展函数不可用，回退到基础函数
    if enable_pos or enable_meanings:
        word_info_func = get_word_info_wrapper()
        if word_info_func is None:
            logger.warning("词性提取功能不可用，将跳过词性和释义提取")
            enable_pos = False
            enable_meanings = False
    
    # 步骤 5: 处理单词
    print(f"正在读取文件: {input_path}")
    print(f"文件大小: {len(content)} 字符")
    print(f"提取的标签: {tags}")
    print(f"排除词数量: {len(excluded_words)}")
    
    try:
        words = word_processor.process_text_to_words(
            content,
            tags,
            excluded_words=excluded_words,
            get_word_info_func=word_info_func,
            get_word_info_extended_func=word_info_extended_func,
            enable_pos=enable_pos,
            enable_meanings=enable_meanings,
            enable_phonetic=True,  # 总是启用音标提取
            enable_examples=True,   # 总是启用例句提取
            show_progress=True     # 显示进度
        )
    except Exception as e:
        raise ValueError(f"处理单词失败: {e}")
    
    if verbose:
        logger.info(f"处理结果: {len(words)} 个单词")
    
    # 步骤 6: 生成 metadata
    metadata = json_generator.generate_metadata(
        total_words=len(words),
        tags=tags
    )
    
    # 步骤 7: 生成 JSON 输出
    print(f"\n处理完成，共 {len(words)} 个单词")
    print(f"正在生成 JSON 文件: {output_path}")
    try:
        json_generator.generate_json_output(
            words,
            metadata,
            output_path
        )
    except Exception as e:
        raise IOError(f"生成 JSON 文件失败: {e}")
    
    print(f"成功生成 JSON 文件: {output_path}")
    if verbose:
        logger.info(f"成功生成 JSON 文件: {output_path}")
    else:
        logger.info(f"处理完成: {input_path} -> {output_path} ({len(words)} 个单词)")
    
    # 单个文件处理结束时，保存缓存（确保更改已保存）
    try:
        import word_info_extractor
        word_info_extractor.save_cache(force=True)
    except Exception as e:
        logger.debug(f"保存缓存时出错: {e}")


def process_directory(
    input_dir: str,
    output_dir: Optional[str] = None,
    excluded_words_file: Optional[str] = None,
    enable_pos: bool = True,
    enable_meanings: bool = True,
    verbose: bool = False
) -> None:
    """
    批量处理目录中的所有 Markdown 文件
    
    扫描目录中的所有 Markdown 文件，过滤掉非真题文件（如 *_word_stats.md），
    为每个文件调用 process_single_file。
    
    Args:
        input_dir: 输入目录路径
        output_dir: 输出目录路径（可选，默认与输入相同）
        excluded_words_file: 排除词库文件路径（可选）
        enable_pos: 是否提取词性（默认 True）
        enable_meanings: 是否提取释义（默认 True）
        verbose: 是否显示详细输出（默认 False）
    """
    if not os.path.isdir(input_dir):
        raise ValueError(f"输入路径不是目录: {input_dir}")
    
    # 确定输出目录
    if output_dir is None:
        output_dir = input_dir
    elif not os.path.exists(output_dir):
        os.makedirs(output_dir, exist_ok=True)
    
    # 扫描 Markdown 文件
    pattern = os.path.join(input_dir, "*.md")
    md_files = glob.glob(pattern)
    
    # 过滤掉非真题文件（如 *_word_stats.md）
    md_files = [f for f in md_files if not os.path.basename(f).endswith('_word_stats.md')]
    md_files = [f for f in md_files if not os.path.basename(f).endswith('_words.md')]
    
    if not md_files:
        logger.warning(f"在目录 {input_dir} 中未找到 Markdown 文件")
        return
    
    logger.info(f"找到 {len(md_files)} 个 Markdown 文件")
    
    # 处理每个文件
    success_count = 0
    error_count = 0
    
    for i, md_file in enumerate(md_files, 1):
        try:
            logger.info(f"[{i}/{len(md_files)}] 处理: {os.path.basename(md_file)}")
            process_single_file(
                md_file,
                output_path=None,  # 自动生成输出路径
                excluded_words_file=excluded_words_file,
                enable_pos=enable_pos,
                enable_meanings=enable_meanings,
                verbose=verbose
            )
            success_count += 1
        except Exception as e:
            error_count += 1
            logger.error(f"处理文件失败 {md_file}: {e}")
            if verbose:
                import traceback
                traceback.print_exc()
    
    # 输出统计信息
    logger.info(f"批量处理完成: 成功 {success_count} 个，失败 {error_count} 个")
    
    # 批量处理结束时，保存所有缓存
    try:
        import word_info_extractor
        word_info_extractor.save_cache(force=True)
        logger.info("已保存单词信息缓存")
    except Exception as e:
        logger.debug(f"保存缓存时出错: {e}")
    
    # 保存翻译缓存
    try:
        import sys
        import os
        docs_dir = os.path.join(os.path.dirname(os.path.dirname(__file__)), 'docs')
        if docs_dir not in sys.path:
            sys.path.insert(0, docs_dir)
        from generate_word_stats import save_cache as save_translation_cache
        save_translation_cache()
        logger.info("已保存翻译缓存")
    except Exception as e:
        logger.debug(f"保存翻译缓存时出错: {e}")


def main() -> None:
    """
    主程序入口
    
    解析命令行参数，根据参数选择单个文件处理或批量处理。
    """
    args = None
    try:
        # 解析命令行参数
        args = parse_arguments()
        
        # 判断是单个文件还是目录
        if os.path.isfile(args.input):
            # 单个文件处理
            process_single_file(
                args.input,
                output_path=args.output,
                excluded_words_file=args.excluded_words,
                enable_pos=args.enable_pos,
                enable_meanings=args.enable_meanings,
                verbose=args.verbose
            )
        elif os.path.isdir(args.input):
            # 目录处理（批量模式）
            if not args.batch:
                logger.warning("输入路径是目录，但未指定 --batch 参数，将按批量模式处理")
            
            process_directory(
                args.input,
                output_dir=args.output,
                excluded_words_file=args.excluded_words,
                enable_pos=args.enable_pos,
                enable_meanings=args.enable_meanings,
                verbose=args.verbose
            )
        else:
            logger.error(f"输入路径既不是文件也不是目录: {args.input}")
            sys.exit(1)
    
    except KeyboardInterrupt:
        logger.info("\n用户中断操作")
        sys.exit(1)
    except Exception as e:
        logger.error(f"程序执行失败: {e}")
        # 如果已解析参数且启用了详细输出，显示堆栈跟踪
        if args and args.verbose:
            import traceback
            traceback.print_exc()
        sys.exit(1)


if __name__ == "__main__":
    main()

