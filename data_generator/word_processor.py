#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
单词处理模块

提供单词统计、排除词过滤、词性提取、翻译获取和数据模型转换功能。
支持排除词库集成和熟练掌握标记。

基于架构设计文档和现有脚本实现。
"""

import re
import os
import json
from typing import Counter, Set, List, Dict, Optional, Tuple, Any, Callable
from collections import Counter

__all__ = [
    'count_words_in_text',
    'load_excluded_words',
    'mark_mastered_words',
    'validate_mastered_markers',
    'convert_counter_to_word_objects',
    'process_text_to_words',
]


def count_words_in_text(text: str, excluded_words: Optional[Set[str]] = None) -> Counter[str]:
    """
    统计文本中的单词频率（复用现有代码）
    
    使用正则表达式提取单词，转换为小写，使用 Counter 统计频率。
    如果提供了排除词集合，会过滤掉排除的单词。
    
    Args:
        text: 文本内容
        excluded_words: 排除词集合（可选）
    
    Returns:
        Counter: 单词频率计数器
    
    Examples:
        >>> counter = count_words_in_text("The energy is important.")
        >>> counter['energy']
        1
        >>> counter = count_words_in_text("The the is is", excluded_words={'the', 'is'})
        >>> len(counter)
        0
    """
    # 转换为小写
    text = text.lower()
    # 使用正则表达式提取单词（仅字母）
    words = re.findall(r'\b[a-z]+\b', text)
    
    # 统计频率
    counter = Counter(words)
    
    # 如果提供了排除词库，则过滤掉排除的单词
    if excluded_words:
        counter = Counter({word: count for word, count in counter.items() 
                          if word not in excluded_words})
    
    return counter


def load_excluded_words(excluded_words_file: Optional[str] = None) -> Set[str]:
    """
    加载排除词库（复用现有代码）
    
    从 JSON 文件加载排除词库，解析所有类别的单词，返回排除单词集合。
    
    Args:
        excluded_words_file: 排除词库文件路径（可选，默认使用 data/config/excluded_words.json）
    
    Returns:
        set: 排除词集合
    
    Examples:
        >>> excluded = load_excluded_words()
        >>> 'the' in excluded
        True
    """
    excluded_words = set()
    
    if excluded_words_file is None:
        # 默认路径：从 data_generator 目录查找 data/config/excluded_words.json
        current_dir = os.path.dirname(os.path.abspath(__file__))
        # data_generator 目录的父目录是项目根目录
        project_root = os.path.dirname(current_dir)
        excluded_words_file = os.path.join(project_root, "data", "config", "excluded_words.json")
    
    if os.path.exists(excluded_words_file):
        try:
            with open(excluded_words_file, 'r', encoding='utf-8') as f:
                data = json.load(f)
            
            # 从所有类别中提取单词
            for category, info in data.get('categories', {}).items():
                words = [w.lower() for w in info.get('words', [])]
                excluded_words.update(words)
        except Exception as e:
            print(f"警告: 无法加载排除词库 {excluded_words_file}: {e}")
    else:
        print(f"提示: 未找到排除词库文件 {excluded_words_file}，将不排除任何单词")
    
    return excluded_words


def mark_mastered_words(
    words: List[Dict[str, Any]], 
    excluded_words: Set[str]
) -> List[Dict[str, Any]]:
    """
    标记熟练掌握的单词
    
    从排除词库中识别单词，自动标记 is_mastered: true。
    如果单词不在排除词库中，保持 is_mastered: false（或添加默认值）。
    
    Args:
        words: 单词对象列表
        excluded_words: 排除词集合
    
    Returns:
        list: 更新后的单词对象列表，所有单词对象都包含 is_mastered 字段
    
    Examples:
        >>> words = [{"word": "the", "frequency": 10}, {"word": "energy", "frequency": 5}]
        >>> excluded = {"the"}
        >>> marked = mark_mastered_words(words, excluded)
        >>> marked[0]["is_mastered"]
        True
        >>> marked[1]["is_mastered"]
        False
    """
    result = []
    
    for word_obj in words:
        # 创建新的单词对象副本
        new_word_obj = word_obj.copy()
        
        # 获取单词（确保小写）
        word = new_word_obj.get('word', '').lower()
        
        # 如果单词在排除词库中，标记为已掌握
        if word in excluded_words:
            new_word_obj['is_mastered'] = True
        else:
            # 如果单词不在排除词库中，设置为 False（如果字段不存在则添加）
            if 'is_mastered' not in new_word_obj:
                new_word_obj['is_mastered'] = False
            # 如果字段已存在但为 True，保持原值（可能用户已手动标记）
            # 如果字段已存在但为 False，保持 False
        
        result.append(new_word_obj)
    
    return result


def validate_mastered_markers(
    words: List[Dict[str, Any]], 
    excluded_words: Set[str]
) -> Tuple[bool, List[str]]:
    """
    验证熟练掌握标记是否正确
    
    验证 is_mastered 字段是否存在、类型是否正确，以及排除词是否都被正确标记。
    
    Args:
        words: 单词对象列表
        excluded_words: 排除词集合
    
    Returns:
        tuple: (is_valid: bool, warnings: List[str])
        is_valid: 是否有效（如果所有标记都正确则为 True）
        warnings: 警告信息列表
    
    Examples:
        >>> words = [{"word": "the", "frequency": 10, "is_mastered": True}]
        >>> excluded = {"the"}
        >>> is_valid, warnings = validate_mastered_markers(words, excluded)
        >>> is_valid
        True
    """
    is_valid = True
    warnings: List[str] = []
    
    # 统计排除词
    excluded_in_words = set()
    mastered_words = set()
    
    for word_obj in words:
        word = word_obj.get('word', '').lower()
        
        # 检查 is_mastered 字段是否存在
        if 'is_mastered' not in word_obj:
            is_valid = False
            warnings.append(f'单词 "{word}" 缺少 is_mastered 字段')
            continue
        
        # 检查 is_mastered 字段类型
        is_mastered = word_obj.get('is_mastered')
        if not isinstance(is_mastered, bool):
            is_valid = False
            warnings.append(f'单词 "{word}" 的 is_mastered 字段类型错误（必须是布尔值），当前类型：{type(is_mastered).__name__}')
            continue
        
        # 如果单词在排除词库中，应该标记为已掌握
        if word in excluded_words:
            excluded_in_words.add(word)
            if is_mastered:
                mastered_words.add(word)
            else:
                is_valid = False
                warnings.append(f'排除词 "{word}" 应该标记为 is_mastered: true，但当前为 false')
    
    # 检查是否有排除词没有被标记为已掌握
    unmarked_excluded = excluded_in_words - mastered_words
    if unmarked_excluded:
        is_valid = False
        warnings.append(f'以下排除词未被标记为已掌握: {sorted(unmarked_excluded)}')
    
    return is_valid, warnings


def convert_counter_to_word_objects(
    counter: Counter[str],
    tags: Dict[str, Any],
    excluded_words: Optional[Set[str]] = None,
    get_word_info_func: Optional[Callable[[str], Tuple[Optional[str], Optional[str]]]] = None,
    get_word_info_extended_func: Optional[Callable[[str], Tuple[Optional[str], Optional[List[str]], Optional[str], Optional[List[str]], Optional[Dict[str, List[str]]]]]] = None,
    enable_pos: bool = True,
    enable_meanings: bool = True,
    enable_phonetic: bool = True,
    enable_examples: bool = True,
    show_progress: bool = True
) -> List[Dict[str, Any]]:
    """
    将 Counter 对象转换为符合 JSON 格式的单词对象列表
    
    转换过程中会应用熟练掌握标记逻辑：如果单词在排除词库中，自动标记 is_mastered: true。
    
    Args:
        counter: Counter 对象，包含单词频率
        tags: 标签对象（从文件名提取）
        excluded_words: 排除词集合（可选，用于标记熟练掌握）
        get_word_info_func: 可选的词性提取函数（默认 None，不提取词性）
        enable_pos: 是否提取词性（默认 True，需要提供 get_word_info_func）
        enable_meanings: 是否提取释义（默认 True，需要提供 get_word_info_func）
        enable_phonetic: 是否提取音标（默认 True）
        enable_examples: 是否提取例句（默认 True）
        show_progress: 是否显示进度（默认 True）
    
    Returns:
        list: 单词对象列表，每个对象包含：
        {
            "word": str,
            "frequency": int,
            "tags": dict,
            "pos": List[str] (可选),
            "meanings": List[str] (可选),
            "is_mastered": bool
        }
    
    Examples:
        >>> counter = Counter({"energy": 18, "the": 10})
        >>> tags = {"year": [2018], "question_type": ["reading"]}
        >>> excluded = {"the"}
        >>> words = convert_counter_to_word_objects(counter, tags, excluded)
        >>> words[0]["word"]
        'energy'
        >>> words[0]["is_mastered"]
        False
        >>> words[1]["is_mastered"]
        True
    """
    words = []
    excluded_words = excluded_words or set()
    
    total_words = len(counter)
    needs_info_extraction = (get_word_info_func or get_word_info_extended_func) and (enable_pos or enable_meanings or enable_phonetic or enable_examples)
    
    if show_progress and needs_info_extraction:
        print(f"找到 {total_words} 个单词，开始提取单词信息...")
    
    # 预加载缓存（如果使用扩展函数）
    if get_word_info_extended_func:
        try:
            import word_info_extractor
            word_info_extractor.load_cache()
        except:
            pass
    
    for i, (word, frequency) in enumerate(counter.items(), 1):
        word_obj: Dict[str, Any] = {
            "word": word,
            "frequency": frequency,
            "tags": tags.copy(),  # 复制标签对象
            "is_mastered": False  # 默认值
        }
        
        # 如果单词在排除词库中，标记为已掌握
        if word in excluded_words:
            word_obj["is_mastered"] = True
        
        # 如果提供了扩展的单词信息提取函数，优先使用（包含音标和例句）
        if get_word_info_extended_func and (enable_pos or enable_meanings or enable_phonetic or enable_examples):
            # 传递 show_progress 参数（如果函数支持）
            try:
                result = get_word_info_extended_func(word, show_progress=show_progress)
                # 处理新的返回值格式（包含 pos_meanings_dict）
                if len(result) == 5:
                    pos_str, meanings_list, phonetic, examples, pos_meanings_dict = result
                else:
                    # 向后兼容：如果返回4个值，说明是旧版本
                    pos_str, meanings_list, phonetic, examples = result
                    pos_meanings_dict = None
            except TypeError:
                # 如果函数不支持 show_progress 参数，使用默认调用
                result = get_word_info_extended_func(word)
                if len(result) == 5:
                    pos_str, meanings_list, phonetic, examples, pos_meanings_dict = result
                else:
                    pos_str, meanings_list, phonetic, examples = result
                    pos_meanings_dict = None
            
            # 优先使用按词性分组的含义（pos_meanings）
            if pos_meanings_dict:
                word_obj["pos_meanings"] = pos_meanings_dict
                # 同时保留 pos 数组（用于向后兼容）
                if enable_pos:
                    word_obj["pos"] = list(pos_meanings_dict.keys())
            elif enable_pos and pos_str:
                # 将词性字符串转换为数组（", " 分隔）
                word_obj["pos"] = [p.strip() for p in pos_str.split(",") if p.strip()]
            
            # 保留 meanings 数组（所有词性的含义合并，用于向后兼容）
            if enable_meanings and meanings_list:
                # 限制释义数量（避免过长）
                word_obj["meanings"] = meanings_list[:5]  # 最多 5 个释义
            
            if enable_phonetic and phonetic:
                word_obj["phonetic"] = phonetic
            
            if enable_examples and examples:
                # 限制例句数量（避免过长）
                word_obj["examples"] = examples[:3]  # 最多 3 个例句
            
            # 定期保存缓存（每处理 20 个单词保存一次，减少磁盘写入）
            if i % 20 == 0:
                try:
                    import word_info_extractor
                    word_info_extractor.save_cache()
                except:
                    pass
        
        # 否则使用旧的词性提取函数（向后兼容）
        elif get_word_info_func and (enable_pos or enable_meanings):
            pos_str, meanings_str = get_word_info_func(word)
            
            if enable_pos and pos_str:
                # 将词性字符串转换为数组（", " 分隔）
                word_obj["pos"] = [p.strip() for p in pos_str.split(",") if p.strip()]
            
            if enable_meanings and meanings_str:
                # 将释义字符串转换为数组（"; " 分隔）
                meanings_list = [m.strip() for m in meanings_str.split(";") if m.strip()]
                # 限制释义数量（避免过长）
                word_obj["meanings"] = meanings_list[:5]  # 最多 5 个释义
        
        words.append(word_obj)
        
        # 显示进度
        if show_progress and needs_info_extraction:
            print(f"处理 [{i}/{total_words}]: {word} (出现 {frequency} 次)")
        
        # 定期保存缓存（每处理 20 个单词保存一次，减少磁盘写入）
        if i % 20 == 0 and get_word_info_extended_func:
            try:
                import word_info_extractor
                word_info_extractor.save_cache()
            except:
                pass
    
    if show_progress and needs_info_extraction:
        print(f"单词信息提取完成，共处理 {total_words} 个单词\n")
    
    # 处理完成后，保存缓存（确保所有更改都已保存）
    if get_word_info_extended_func:
        try:
            import word_info_extractor
            word_info_extractor.save_cache(force=True)
        except:
            pass
    
    return words


def process_text_to_words(
    text: str,
    tags: Dict[str, Any],
    excluded_words: Optional[Set[str]] = None,
    get_word_info_func: Optional[Callable[[str], Tuple[Optional[str], Optional[str]]]] = None,
    get_word_info_extended_func: Optional[Callable[[str], Tuple[Optional[str], Optional[List[str]], Optional[str], Optional[List[str]], Optional[Dict[str, List[str]]]]]] = None,
    enable_pos: bool = True,
    enable_meanings: bool = True,
    enable_phonetic: bool = True,
    enable_examples: bool = True,
    show_progress: bool = True
) -> List[Dict[str, Any]]:
    """
    处理文本，返回单词对象列表（完整流程）
    
    完整的数据处理流程：
    1. 统计单词频率（应用排除词过滤）
    2. 转换为单词对象列表（应用熟练掌握标记）
    3. 提取词性和释义（可选）
    
    Args:
        text: 文本内容
        tags: 标签对象
        excluded_words: 排除词集合（可选，用于过滤和标记）
        get_word_info_func: 可选的词性提取函数（默认 None）
        enable_pos: 是否提取词性（默认 True，需要提供 get_word_info_func）
        enable_meanings: 是否提取释义（默认 True，需要提供 get_word_info_func）
    
    Returns:
        list: 单词对象列表，所有单词对象都包含 is_mastered 字段
    
    Examples:
        >>> text = "The energy is important."
        >>> tags = {"year": [2018], "question_type": ["reading"]}
        >>> excluded = {"the", "is"}
        >>> words = process_text_to_words(text, tags, excluded)
        >>> len(words)
        2  # energy, important
        >>> words[0]["word"]
        'energy'
        >>> words[0]["is_mastered"]
        False
    """
    # 步骤 1: 统计单词频率（排除词已在统计时过滤）
    counter = count_words_in_text(text, excluded_words)
    
    # 步骤 2: 转换为单词对象列表（标记逻辑在 convert_counter_to_word_objects 中）
    words = convert_counter_to_word_objects(
        counter,
        tags,
        excluded_words=excluded_words,
        get_word_info_func=get_word_info_func,
        get_word_info_extended_func=get_word_info_extended_func,
        enable_pos=enable_pos,
        enable_meanings=enable_meanings,
        enable_phonetic=enable_phonetic,
        enable_examples=enable_examples,
        show_progress=show_progress
    )
    
    return words


# 测试代码（用于开发调试）
if __name__ == '__main__':
    # 测试排除词库加载
    print("测试排除词库加载:")
    excluded = load_excluded_words()
    print(f"排除词数量: {len(excluded)}")
    print(f"'the' 在排除词库中: {'the' in excluded}")
    print(f"'energy' 在排除词库中: {'energy' in excluded}")
    print()
    
    # 测试单词统计
    print("测试单词统计:")
    text = "The energy is important. The energy is powerful."
    counter = count_words_in_text(text, excluded)
    print(f"统计结果: {dict(counter)}")
    print()
    
    # 测试熟练掌握标记
    print("测试熟练掌握标记:")
    words = [
        {"word": "the", "frequency": 10},
        {"word": "energy", "frequency": 5},
        {"word": "is", "frequency": 3}
    ]
    marked = mark_mastered_words(words, excluded)
    for word_obj in marked:
        print(f"{word_obj['word']}: is_mastered = {word_obj.get('is_mastered', False)}")
    print()
    
    # 测试数据验证
    print("测试数据验证:")
    is_valid, warnings = validate_mastered_markers(marked, excluded)
    print(f"验证结果: {is_valid}")
    if warnings:
        print(f"警告: {warnings}")
    print()
    
    # 测试完整流程
    print("测试完整流程:")
    tags = {"year": [2018], "question_type": ["reading"]}
    words = process_text_to_words(text, tags, excluded)
    print(f"处理结果: {len(words)} 个单词")
    for word_obj in words[:3]:  # 只显示前 3 个
        print(f"  {word_obj['word']}: frequency={word_obj['frequency']}, is_mastered={word_obj.get('is_mastered', False)}")

