#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
JSON 数据验证脚本

验证生成的 JSON 数据文件是否符合格式规范和内容要求。
"""

import json
import os
import sys
from datetime import datetime
from typing import Dict, Any, List, Tuple


def validate_json_format(file_path: str) -> Tuple[bool, str]:
    """
    验证 JSON 格式（语法）
    
    Returns:
        (is_valid, message)
    """
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            json.load(f)
        return True, "JSON 语法验证通过"
    except json.JSONDecodeError as e:
        return False, f"JSON 语法错误: {e}"
    except Exception as e:
        return False, f"文件读取错误: {e}"


def validate_json_structure(data: Dict[str, Any]) -> Tuple[bool, List[str]]:
    """
    验证 JSON 结构（符合规范）
    
    Returns:
        (is_valid, errors)
    """
    errors = []
    
    # 检查根结构
    if not isinstance(data, dict):
        errors.append("根结构必须是字典类型")
        return False, errors
    
    if "words" not in data:
        errors.append("缺少必需字段 'words'")
    elif not isinstance(data["words"], list):
        errors.append("'words' 必须是数组类型")
    
    if "metadata" not in data:
        errors.append("缺少必需字段 'metadata'")
    elif not isinstance(data["metadata"], dict):
        errors.append("'metadata' 必须是对象类型")
    
    # 检查 words 数组
    words = data.get("words", [])
    required_word_fields = ["word", "frequency", "tags", "is_mastered"]
    
    for i, word_obj in enumerate(words):
        if not isinstance(word_obj, dict):
            errors.append(f"words[{i}] 必须是对象类型")
            continue
        
        for field in required_word_fields:
            if field not in word_obj:
                errors.append(f"words[{i}] 缺少必需字段 '{field}'")
            else:
                # 类型检查
                if field == "word" and not isinstance(word_obj[field], str):
                    errors.append(f"words[{i}].word 必须是字符串类型")
                elif field == "frequency" and not isinstance(word_obj[field], int):
                    errors.append(f"words[{i}].frequency 必须是整数类型")
                elif field == "tags" and not isinstance(word_obj[field], dict):
                    errors.append(f"words[{i}].tags 必须是对象类型")
                elif field == "is_mastered" and not isinstance(word_obj[field], bool):
                    errors.append(f"words[{i}].is_mastered 必须是布尔类型")
    
    # 检查 metadata
    metadata = data.get("metadata", {})
    required_metadata_fields = ["generated_at", "total_words", "tag_schema"]
    
    for field in required_metadata_fields:
        if field not in metadata:
            errors.append(f"metadata 缺少必需字段 '{field}'")
        else:
            if field == "generated_at" and not isinstance(metadata[field], str):
                errors.append("metadata.generated_at 必须是字符串类型")
            elif field == "total_words" and not isinstance(metadata[field], int):
                errors.append("metadata.total_words 必须是整数类型")
            elif field == "tag_schema" and not isinstance(metadata[field], dict):
                errors.append("metadata.tag_schema 必须是对象类型")
    
    # 检查数据一致性
    if "total_words" in metadata and "words" in data:
        if metadata["total_words"] != len(data["words"]):
            errors.append(f"metadata.total_words ({metadata['total_words']}) 必须等于 words 数组长度 ({len(data['words'])})")
    
    return len(errors) == 0, errors


def validate_content(data: Dict[str, Any], expected_year: int = None) -> Tuple[bool, List[str]]:
    """
    验证数据内容
    
    Returns:
        (is_valid, warnings)
    """
    warnings = []
    
    words = data.get("words", [])
    metadata = data.get("metadata", {})
    
    # 验证单词数量
    if len(words) == 0:
        warnings.append("words 数组为空")
    
    # 验证标签
    if words:
        first_word = words[0]
        tags = first_word.get("tags", {})
        
        # 验证年份标签
        if expected_year:
            year_tags = tags.get("year", [])
            if expected_year not in year_tags:
                warnings.append(f"年份标签不正确: 期望 {expected_year}, 实际 {year_tags}")
        
        # 验证题型标签
        question_type = tags.get("question_type", [])
        if not question_type:
            warnings.append("题型标签为空")
        elif "reading" not in question_type:
            warnings.append(f"题型标签可能不正确: {question_type}")
    
    # 验证元数据
    generated_at = metadata.get("generated_at", "")
    if generated_at:
        try:
            datetime.fromisoformat(generated_at.replace('Z', '+00:00'))
        except:
            warnings.append(f"generated_at 格式可能不正确: {generated_at}")
    
    # 验证熟练掌握标记
    mastered_count = sum(1 for w in words if w.get("is_mastered", False))
    if mastered_count > 0:
        # 检查是否有排除词被标记为已掌握
        pass  # 这个验证需要排除词库，暂时跳过
    
    return len(warnings) == 0, warnings


def main():
    if len(sys.argv) < 2:
        print("用法: python validate_json.py <json_file> [expected_year]")
        sys.exit(1)
    
    file_path = sys.argv[1]
    expected_year = int(sys.argv[2]) if len(sys.argv) > 2 else None
    
    print(f"验证文件: {file_path}")
    print("=" * 60)
    
    # 格式验证
    is_valid, message = validate_json_format(file_path)
    print(f"\n[格式验证] {message}")
    if not is_valid:
        print(f"错误: {message}")
        sys.exit(1)
    
    # 读取数据
    with open(file_path, 'r', encoding='utf-8') as f:
        data = json.load(f)
    
    # 结构验证
    is_valid, errors = validate_json_structure(data)
    print(f"\n[结构验证] {'通过' if is_valid else '失败'}")
    if errors:
        for error in errors:
            print(f"  - {error}")
    
    # 内容验证
    is_valid, warnings = validate_content(data, expected_year)
    print(f"\n[内容验证] {'通过' if is_valid else '有警告'}")
    if warnings:
        for warning in warnings:
            print(f"  - {warning}")
    
    # 统计信息
    words = data.get("words", [])
    metadata = data.get("metadata", {})
    file_size = os.path.getsize(file_path)
    
    print(f"\n[统计信息]")
    print(f"  - 文件大小: {file_size / 1024:.2f} KB")
    print(f"  - 单词数量: {len(words)}")
    print(f"  - total_words: {metadata.get('total_words', 0)}")
    print(f"  - generated_at: {metadata.get('generated_at', 'N/A')}")
    
    if words:
        first_word = words[0]
        print(f"  - 第一个单词: {first_word.get('word', 'N/A')}")
        print(f"  - 标签: {first_word.get('tags', {})}")
        mastered_count = sum(1 for w in words if w.get("is_mastered", False))
        print(f"  - 已掌握单词: {mastered_count}")
        print(f"  - 未掌握单词: {len(words) - mastered_count}")
    
    print("\n" + "=" * 60)
    if errors:
        print("验证失败: 发现结构错误")
        sys.exit(1)
    elif warnings:
        print("验证通过: 有警告信息")
    else:
        print("验证通过: 所有检查都通过")


if __name__ == "__main__":
    main()

