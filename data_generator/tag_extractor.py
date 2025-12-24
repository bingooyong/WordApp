#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
标签提取模块

从文件名和文件内容中提取标签信息，包括年份标签和题型标签。
支持标签验证和默认标签模式定义。

基于架构设计文档和标签体系设计规范实现。
"""

import re
from typing import Dict, List, Optional, Tuple, Any

__all__ = [
    'extract_year_from_filename',
    'infer_question_type',
    'extract_tags_from_filename',
    'extract_tags_from_content',
    'validate_tags',
    'get_default_tag_schema',
]


# 年份范围定义
YEAR_MIN = 2010
YEAR_MAX = 2035

# 题型枚举值
QUESTION_TYPES = ['reading', 'translation', 'cloze']

# 题型关键词映射（用于从文件名或内容推断题型）
QUESTION_TYPE_KEYWORDS = {
    'reading': ['reading', 'read', 'comprehension'],
    'translation': ['translation', 'translate', 'trans'],
    'cloze': ['cloze', 'blank', 'fill'],
}


def extract_year_from_filename(filename: str) -> List[int]:
    """
    从文件名提取年份
    
    使用正则表达式匹配文件名中的年份（2010-2035）。
    支持单个年份（如 "2018.md"）和多个年份（如 "2018_2019.md"）。
    
    Args:
        filename: 文件名（如 "2018.md" 或 "2018_2019.md"）
    
    Returns:
        list: 年份整数列表，如 [2018] 或 [2018, 2019]
        如果无法提取年份，返回空列表 []
    
    Examples:
        >>> extract_year_from_filename("2018.md")
        [2018]
        >>> extract_year_from_filename("2018_2019.md")
        [2018, 2019]
        >>> extract_year_from_filename("test.md")
        []
    """
    if not filename:
        return []
    
    # 使用正则表达式匹配 4 位数字年份（2010-2035）
    # 匹配模式：年份可能出现在文件名的任何位置
    # 支持下划线分隔的年份（如 2018_2019）
    pattern = r'(?:^|[_\W])(20[1-2][0-9]|203[0-5])(?=[_\W]|$)'
    matches = re.findall(pattern, filename)
    
    if not matches:
        return []
    
    # 转换为整数并去重，保持顺序
    years = []
    seen = set()
    for match in matches:
        year = int(match)
        if YEAR_MIN <= year <= YEAR_MAX and year not in seen:
            years.append(year)
            seen.add(year)
    
    # 按升序排列（推荐做法）
    years.sort()
    
    return years


def infer_question_type(filename: str, content: Optional[str] = None) -> List[str]:
    """
    推断题型标签
    
    默认题型为 "reading"（阅读理解）。
    支持从文件名推断题型（如文件名包含 "translation" → ["translation"]）。
    支持从文件内容推断题型（可选，通过关键词匹配）。
    支持多种题型组合。
    
    Args:
        filename: 文件名
        content: 文件内容（可选，用于从内容推断题型）
    
    Returns:
        list: 题型字符串列表，如 ["reading"] 或 ["reading", "translation"]
        默认返回 ["reading"]
    
    Examples:
        >>> infer_question_type("2018.md")
        ['reading']
        >>> infer_question_type("2018_translation.md")
        ['translation']
        >>> infer_question_type("2018.md", "This is a reading comprehension passage.")
        ['reading']
    """
    question_types = set()
    
    # 从文件名推断题型
    filename_lower = filename.lower()
    for qtype, keywords in QUESTION_TYPE_KEYWORDS.items():
        for keyword in keywords:
            if keyword in filename_lower:
                question_types.add(qtype)
                break
    
    # 从文件内容推断题型（如果提供了内容）
    if content:
        content_lower = content.lower()
        for qtype, keywords in QUESTION_TYPE_KEYWORDS.items():
            for keyword in keywords:
                if keyword in content_lower:
                    question_types.add(qtype)
                    break
    
    # 如果没有推断出任何题型，使用默认值
    if not question_types:
        question_types.add('reading')
    
    # 转换为列表并排序（保持一致性）
    result = sorted(list(question_types))
    
    return result


def extract_tags_from_filename(filename: str) -> Dict[str, Any]:
    """
    从文件名提取标签信息
    
    提取年份标签和题型标签，组合成符合 JSON 格式的 tags 对象。
    
    Args:
        filename: 文件名（如 "2018.md" 或 "2018_2019.md"）
    
    Returns:
        dict: 标签对象，格式如：
        {
            "year": [2018],
            "question_type": ["reading"]
        }
        如果无法提取某个标签，对应值为空列表 []
    
    Examples:
        >>> extract_tags_from_filename("2018.md")
        {'year': [2018], 'question_type': ['reading']}
        >>> extract_tags_from_filename("2018_2019.md")
        {'year': [2018, 2019], 'question_type': ['reading']}
        >>> extract_tags_from_filename("test.md")
        {'year': [], 'question_type': ['reading']}
    """
    tags: Dict[str, Any] = {}
    
    # 提取年份标签
    years = extract_year_from_filename(filename)
    if years:
        tags['year'] = years
    else:
        tags['year'] = []
    
    # 推断题型标签
    question_types = infer_question_type(filename)
    if question_types:
        tags['question_type'] = question_types
    else:
        tags['question_type'] = []
    
    return tags


def extract_tags_from_content(content: str, filename: str) -> Dict[str, Any]:
    """
    从文件内容推断标签信息（可选）
    
    主要用于从文件内容推断题型信息，补充文件名提取的标签。
    
    Args:
        content: 文件内容
        filename: 文件名
    
    Returns:
        dict: 标签对象，可能包含从内容推断的题型信息
    
    Examples:
        >>> extract_tags_from_content("This is a translation passage.", "2018.md")
        {'year': [2018], 'question_type': ['translation']}
    """
    # 首先从文件名提取标签
    tags = extract_tags_from_filename(filename)
    
    # 从内容推断题型（可能会更新题型标签）
    question_types = infer_question_type(filename, content)
    if question_types:
        tags['question_type'] = question_types
    
    return tags


def validate_tags(tags: Dict[str, Any], tag_schema: Optional[Dict] = None) -> Tuple[bool, List[str]]:
    """
    验证标签是否符合规范
    
    验证年份标签的范围和类型，验证题型标签的枚举值和类型。
    不符合规范的标签会记录警告信息。
    
    Args:
        tags: 标签对象
        tag_schema: 标签模式定义（可选，用于验证）
    
    Returns:
        tuple: (is_valid: bool, warnings: List[str])
        is_valid: 是否有效（如果所有标签都符合规范则为 True）
        warnings: 警告信息列表
    
    Examples:
        >>> validate_tags({"year": [2018], "question_type": ["reading"]})
        (True, [])
        >>> validate_tags({"year": [1999], "question_type": ["invalid"]})
        (False, ['年份 1999 超出范围 [2010, 2035]', '题型 invalid 不在枚举列表中'])
    """
    is_valid = True
    warnings: List[str] = []
    
    if not isinstance(tags, dict):
        return False, ['标签对象必须是字典类型']
    
    # 验证年份标签
    if 'year' in tags:
        year_value = tags['year']
        
        # 类型验证：必须是列表
        if not isinstance(year_value, list):
            is_valid = False
            warnings.append('年份标签必须是数组类型')
        else:
            # 元素类型验证：必须是整数
            for year in year_value:
                if not isinstance(year, int):
                    is_valid = False
                    warnings.append(f'年份标签元素必须是整数类型，但得到 {type(year).__name__}')
                # 范围验证：2010-2035
                elif not (YEAR_MIN <= year <= YEAR_MAX):
                    is_valid = False
                    warnings.append(f'年份 {year} 超出范围 [{YEAR_MIN}, {YEAR_MAX}]')
                # 格式验证：4 位数字
                elif not (1000 <= year <= 9999):
                    is_valid = False
                    warnings.append(f'年份 {year} 格式不正确（必须是 4 位数字）')
    
    # 验证题型标签
    if 'question_type' in tags:
        question_type_value = tags['question_type']
        
        # 类型验证：必须是列表
        if not isinstance(question_type_value, list):
            is_valid = False
            warnings.append('题型标签必须是数组类型')
        else:
            # 元素类型验证：必须是字符串
            for qtype in question_type_value:
                if not isinstance(qtype, str):
                    is_valid = False
                    warnings.append(f'题型标签元素必须是字符串类型，但得到 {type(qtype).__name__}')
                # 枚举值验证（如果定义了枚举）
                elif qtype not in QUESTION_TYPES:
                    # 允许扩展的题型（小写、下划线分隔）
                    if not re.match(r'^[a-z_]+$', qtype):
                        is_valid = False
                        warnings.append(f'题型 {qtype} 格式不正确（必须小写，使用下划线分隔）')
                    # 记录警告但不标记为无效（因为支持扩展）
                    else:
                        warnings.append(f'题型 {qtype} 不在标准枚举列表中，但格式正确（支持扩展）')
    
    # 验证其他标签类型（如果存在）
    known_tags = {'year', 'question_type', 'difficulty', 'is_high_frequency'}
    for tag_key in tags.keys():
        if tag_key not in known_tags:
            # 未知标签类型，记录警告但不标记为无效（因为支持扩展）
            warnings.append(f'未知标签类型 {tag_key}（支持扩展）')
    
    return is_valid, warnings


def get_default_tag_schema() -> Dict[str, Dict]:
    """
    获取默认标签模式定义
    
    生成符合 tag_schema 格式的默认标签模式定义。
    包含 year 和 question_type 的标签模式定义。
    支持未来扩展新标签类型。
    
    Returns:
        dict: 默认 tag_schema 对象，符合 data_format_specification.md
    
    Examples:
        >>> schema = get_default_tag_schema()
        >>> schema['year']['type']
        'array'
        >>> schema['question_type']['enum']
        ['reading', 'translation', 'cloze']
    """
    tag_schema = {
        'year': {
            'type': 'array',
            'value_type': 'integer',
            'description': '单词出现的年份',
            'range': [YEAR_MIN, YEAR_MAX],
            'extensible': True,
        },
        'question_type': {
            'type': 'array',
            'value_type': 'string',
            'description': '单词出现的题型',
            'enum': QUESTION_TYPES,
            'extensible': True,
        },
        'difficulty': {
            'type': 'array',
            'value_type': 'string',
            'description': '单词难度等级',
            'enum': ['easy', 'medium', 'hard'],
            'extensible': False,
        },
        'is_high_frequency': {
            'type': 'boolean',
            'description': '是否为高频词',
            'extensible': False,
        },
    }
    
    return tag_schema


# 测试代码（用于开发调试）
if __name__ == '__main__':
    # 测试年份提取
    print("测试年份提取:")
    print(f"2018.md -> {extract_year_from_filename('2018.md')}")
    print(f"2018_2019.md -> {extract_year_from_filename('2018_2019.md')}")
    print(f"test.md -> {extract_year_from_filename('test.md')}")
    print()
    
    # 测试题型推断
    print("测试题型推断:")
    print(f"2018.md -> {infer_question_type('2018.md')}")
    print(f"2018_translation.md -> {infer_question_type('2018_translation.md')}")
    print(f"2018.md (with content) -> {infer_question_type('2018.md', 'This is a translation passage.')}")
    print()
    
    # 测试标签提取
    print("测试标签提取:")
    print(f"2018.md -> {extract_tags_from_filename('2018.md')}")
    print(f"2018_2019.md -> {extract_tags_from_filename('2018_2019.md')}")
    print()
    
    # 测试标签验证
    print("测试标签验证:")
    valid_tags = {'year': [2018], 'question_type': ['reading']}
    is_valid, warnings = validate_tags(valid_tags)
    print(f"有效标签: {is_valid}, 警告: {warnings}")
    
    invalid_tags = {'year': [1999], 'question_type': ['invalid']}
    is_valid, warnings = validate_tags(invalid_tags)
    print(f"无效标签: {is_valid}, 警告: {warnings}")
    print()
    
    # 测试默认标签模式
    print("测试默认标签模式:")
    schema = get_default_tag_schema()
    print(f"标签模式键: {list(schema.keys())}")

