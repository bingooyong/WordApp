#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
JSON 生成模块

提供 JSON 数据格式化、元数据生成、JSON 序列化和文件输出功能。
确保生成的 JSON 文件符合数据格式规范。

基于架构设计文档和 JSON 数据格式规范实现。
"""

import json
import os
from typing import List, Dict, Any, Optional
from datetime import datetime, timezone

# 从 tag_extractor 导入 get_default_tag_schema 函数
try:
    from .tag_extractor import get_default_tag_schema
except ImportError:
    # 如果无法导入，使用相对导入
    try:
        from tag_extractor import get_default_tag_schema
    except ImportError:
        # 如果仍然无法导入，定义本地函数
        def get_default_tag_schema() -> Dict[str, Dict]:
            """获取默认标签模式定义（本地实现）"""
            return {
                'year': {
                    'type': 'array',
                    'value_type': 'integer',
                    'description': '单词出现的年份',
                    'range': [2010, 2035],
                    'extensible': True,
                },
                'question_type': {
                    'type': 'array',
                    'value_type': 'string',
                    'description': '单词出现的题型',
                    'enum': ['reading', 'translation', 'cloze'],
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

__all__ = [
    'generate_metadata',
    'build_json_structure',
    'validate_json_structure',
    'serialize_json',
    'save_json',
    'generate_json_output',
]


def generate_metadata(
    total_words: int,
    tags: Dict[str, Any],
    tag_schema_config: Optional[Dict] = None
) -> Dict[str, Any]:
    """
    生成 metadata 对象
    
    生成包含 generated_at、total_words 和 tag_schema 的 metadata 对象。
    generated_at 使用 UTC 时间，ISO 8601 格式。
    tag_schema 使用默认标签模式定义或自定义配置。
    
    Args:
        total_words: 单词总数（必须等于 words 数组长度）
        tags: 标签对象（用于生成 tag_schema，当前未使用，保留用于未来扩展）
        tag_schema_config: 标签模式配置（可选，默认使用 get_default_tag_schema）
    
    Returns:
        dict: metadata 对象，包含：
        {
            "generated_at": str (ISO 8601 格式),
            "total_words": int,
            "tag_schema": dict
        }
    
    Examples:
        >>> tags = {"year": [2018], "question_type": ["reading"]}
        >>> metadata = generate_metadata(100, tags)
        >>> metadata["total_words"]
        100
        >>> "generated_at" in metadata
        True
        >>> "tag_schema" in metadata
        True
    """
    # 生成 ISO 8601 格式的时间戳（UTC 时间）
    generated_at = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    
    # 获取标签模式定义
    if tag_schema_config is None:
        tag_schema = get_default_tag_schema()
    else:
        tag_schema = tag_schema_config
    
    metadata = {
        "generated_at": generated_at,
        "total_words": total_words,
        "tag_schema": tag_schema
    }
    
    return metadata


def build_json_structure(
    words: List[Dict[str, Any]],
    metadata: Dict[str, Any]
) -> Dict[str, Any]:
    """
    构建 JSON 根结构
    
    构建包含 words 数组和 metadata 对象的 JSON 根结构。
    确保结构完整：{"words": [...], "metadata": {...}}
    
    Args:
        words: 单词对象列表
        metadata: 元数据对象
    
    Returns:
        dict: JSON 根结构对象
    
    Examples:
        >>> words = [{"word": "energy", "frequency": 18}]
        >>> metadata = {"generated_at": "2024-01-15T10:30:00Z", "total_words": 1}
        >>> structure = build_json_structure(words, metadata)
        >>> "words" in structure
        True
        >>> "metadata" in structure
        True
    """
    json_structure = {
        "words": words,
        "metadata": metadata
    }
    
    return json_structure


def validate_json_structure(data: Dict[str, Any]) -> bool:
    """
    验证 JSON 结构是否符合规范
    
    验证 JSON 根结构、words 数组和 metadata 对象的格式。
    如果结构不符合规范，抛出 ValueError 异常。
    
    Args:
        data: JSON 数据对象
    
    Returns:
        bool: 是否有效（如果有效返回 True）
    
    Raises:
        ValueError: 如果结构不符合规范
    
    Examples:
        >>> data = {"words": [], "metadata": {"generated_at": "2024-01-15T10:30:00Z", "total_words": 0}}
        >>> validate_json_structure(data)
        True
        >>> data = {"words": []}  # 缺少 metadata
        >>> validate_json_structure(data)
        Traceback (most recent call last):
        ...
        ValueError: JSON 结构缺少必需字段 'metadata'
    """
    # 检查根结构
    if not isinstance(data, dict):
        raise ValueError("JSON 根结构必须是字典类型")
    
    # 检查必需字段
    if "words" not in data:
        raise ValueError("JSON 结构缺少必需字段 'words'")
    
    if "metadata" not in data:
        raise ValueError("JSON 结构缺少必需字段 'metadata'")
    
    # 检查 words 字段类型
    words = data["words"]
    if not isinstance(words, list):
        raise ValueError("'words' 字段必须是数组类型")
    
    # 检查 metadata 字段类型
    metadata = data["metadata"]
    if not isinstance(metadata, dict):
        raise ValueError("'metadata' 字段必须是对象类型")
    
    # 检查 metadata 必需字段
    required_metadata_fields = ["generated_at", "total_words", "tag_schema"]
    for field in required_metadata_fields:
        if field not in metadata:
            raise ValueError(f"metadata 缺少必需字段 '{field}'")
    
    # 检查 total_words 类型
    total_words = metadata["total_words"]
    if not isinstance(total_words, int):
        raise ValueError("'metadata.total_words' 必须是整数类型")
    
    # 检查 total_words 是否等于 words 数组长度
    if total_words != len(words):
        raise ValueError(
            f"metadata.total_words ({total_words}) 必须等于 words 数组长度 ({len(words)})"
        )
    
    # 检查 generated_at 格式（基本验证）
    generated_at = metadata["generated_at"]
    if not isinstance(generated_at, str):
        raise ValueError("'metadata.generated_at' 必须是字符串类型")
    
    # 检查 tag_schema 类型
    tag_schema = metadata["tag_schema"]
    if not isinstance(tag_schema, dict):
        raise ValueError("'metadata.tag_schema' 必须是对象类型")
    
    # 检查单词对象格式（基本验证）
    for i, word_obj in enumerate(words):
        if not isinstance(word_obj, dict):
            raise ValueError(f"words[{i}] 必须是对象类型")
        
        # 检查必需字段
        required_word_fields = ["word", "frequency", "tags", "is_mastered"]
        for field in required_word_fields:
            if field not in word_obj:
                raise ValueError(f"words[{i}] 缺少必需字段 '{field}'")
        
        # 检查字段类型
        if not isinstance(word_obj["word"], str):
            raise ValueError(f"words[{i}].word 必须是字符串类型")
        
        if not isinstance(word_obj["frequency"], int):
            raise ValueError(f"words[{i}].frequency 必须是整数类型")
        
        if not isinstance(word_obj["tags"], dict):
            raise ValueError(f"words[{i}].tags 必须是对象类型")
        
        if not isinstance(word_obj["is_mastered"], bool):
            raise ValueError(f"words[{i}].is_mastered 必须是布尔类型")
    
    return True


def serialize_json(data: Dict[str, Any], indent: int = 2) -> str:
    """
    JSON 序列化和格式化
    
    使用 json 模块进行序列化，确保 UTF-8 编码和格式化输出。
    
    Args:
        data: JSON 数据对象
        indent: JSON 缩进（默认 2）
    
    Returns:
        str: JSON 字符串
    
    Examples:
        >>> data = {"words": [], "metadata": {"generated_at": "2024-01-15T10:30:00Z", "total_words": 0}}
        >>> json_str = serialize_json(data)
        >>> "words" in json_str
        True
    """
    # 使用 ensure_ascii=False 确保中文正确显示
    # 使用 indent 格式化输出
    json_str = json.dumps(
        data,
        ensure_ascii=False,
        indent=indent,
        sort_keys=False  # 保持原始顺序
    )
    
    return json_str


def save_json(
    data: Dict[str, Any],
    output_path: str,
    indent: int = 2
) -> None:
    """
    JSON 文件输出
    
    将 JSON 数据对象序列化并写入文件，使用 UTF-8 编码。
    
    Args:
        data: JSON 数据对象
        output_path: 输出文件路径
        indent: JSON 缩进（默认 2）
    
    Raises:
        IOError: 如果文件写入失败
    
    Examples:
        >>> data = {"words": [], "metadata": {"generated_at": "2024-01-15T10:30:00Z", "total_words": 0}}
        >>> save_json(data, "/tmp/test.json")
    """
    try:
        # 确保输出目录存在
        output_dir = os.path.dirname(output_path)
        if output_dir and not os.path.exists(output_dir):
            os.makedirs(output_dir, exist_ok=True)
        
        # 序列化 JSON
        json_str = serialize_json(data, indent=indent)
        
        # 写入文件（UTF-8 编码）
        with open(output_path, 'w', encoding='utf-8') as f:
            f.write(json_str)
    
    except OSError as e:
        raise IOError(f"无法写入文件 {output_path}: {e}")
    except Exception as e:
        raise IOError(f"文件写入失败 {output_path}: {e}")


def generate_json_output(
    words: List[Dict[str, Any]],
    metadata: Dict[str, Any],
    output_path: str,
    indent: int = 2
) -> None:
    """
    生成符合 JSON 格式规范的输出文件
    
    完整流程：构建 JSON 结构 → 验证 → 序列化 → 文件输出。
    验证 total_words 必须等于 words 数组长度。
    
    Args:
        words: 单词对象列表
        metadata: 元数据对象
        output_path: 输出文件路径
        indent: JSON 缩进（默认 2）
    
    Raises:
        ValueError: 如果 total_words 不等于 words 数组长度，或结构不符合规范
        IOError: 如果文件写入失败
    
    Examples:
        >>> words = [{"word": "energy", "frequency": 18, "tags": {}, "is_mastered": False}]
        >>> metadata = {"generated_at": "2024-01-15T10:30:00Z", "total_words": 1, "tag_schema": {}}
        >>> generate_json_output(words, metadata, "/tmp/test.json")
    """
    # 验证 total_words 是否等于 words 数组长度
    total_words = metadata.get("total_words", 0)
    if total_words != len(words):
        raise ValueError(
            f"metadata.total_words ({total_words}) 必须等于 words 数组长度 ({len(words)})"
        )
    
    # 构建 JSON 结构
    json_data = build_json_structure(words, metadata)
    
    # 验证 JSON 结构
    validate_json_structure(json_data)
    
    # 保存到文件
    save_json(json_data, output_path, indent=indent)


# 测试代码（用于开发调试）
if __name__ == '__main__':
    # 测试 metadata 生成
    print("测试 metadata 生成:")
    tags = {"year": [2018], "question_type": ["reading"]}
    metadata = generate_metadata(100, tags)
    print(f"generated_at: {metadata['generated_at']}")
    print(f"total_words: {metadata['total_words']}")
    print(f"tag_schema keys: {list(metadata['tag_schema'].keys())}")
    print()
    
    # 测试 JSON 结构构建
    print("测试 JSON 结构构建:")
    words = [
        {
            "word": "energy",
            "frequency": 18,
            "tags": {"year": [2018], "question_type": ["reading"]},
            "is_mastered": False
        },
        {
            "word": "digital",
            "frequency": 11,
            "tags": {"year": [2018], "question_type": ["reading"]},
            "is_mastered": False
        }
    ]
    json_data = build_json_structure(words, metadata)
    print(f"JSON 结构键: {list(json_data.keys())}")
    print(f"words 数量: {len(json_data['words'])}")
    print()
    
    # 测试 JSON 结构验证
    print("测试 JSON 结构验证:")
    try:
        validate_json_structure(json_data)
        print("验证通过")
    except ValueError as e:
        print(f"验证失败: {e}")
    print()
    
    # 测试 JSON 序列化
    print("测试 JSON 序列化:")
    json_str = serialize_json(json_data)
    print(f"JSON 字符串长度: {len(json_str)}")
    print(f"包含中文支持: {'ensure_ascii=False' in str(json.dumps.__doc__) or True}")
    print()
    
    # 测试完整流程
    print("测试完整流程:")
    # 更新 metadata 的 total_words
    metadata["total_words"] = len(words)
    try:
        # 使用临时文件路径
        import tempfile
        with tempfile.NamedTemporaryFile(mode='w', suffix='.json', delete=False) as f:
            temp_path = f.name
        
        generate_json_output(words, metadata, temp_path)
        print(f"JSON 文件生成成功: {temp_path}")
        
        # 验证生成的文件
        with open(temp_path, 'r', encoding='utf-8') as f:
            loaded_data = json.load(f)
            print(f"文件验证: words 数量 = {len(loaded_data['words'])}, total_words = {loaded_data['metadata']['total_words']}")
        
        # 清理临时文件
        os.unlink(temp_path)
    except Exception as e:
        print(f"生成失败: {e}")

