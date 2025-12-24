#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
检查翻译进度工具
"""

import re
import os
import sys

def extract_words_from_stats(file_path: str):
    """从统计文件中提取所有单词"""
    words = []
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()
        
        pattern = r'\|\s*\d+\s*\|\s*([a-z]+)\s*\|\s*(\d+)\s*\|'
        matches = re.findall(pattern, content, re.IGNORECASE)
        
        for word, count in matches:
            words.append(word.lower())
    except Exception as e:
        print(f"Error reading file {file_path}: {e}")
    
    return words

def extract_translated_words(file_path: str):
    """从翻译文件中提取已翻译的单词"""
    translated = set()
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()
        
        # 匹配 "# 单词：xxx" 格式
        pattern = r'# 单词：([a-z]+)'
        matches = re.findall(pattern, content, re.IGNORECASE)
        
        for word in matches:
            translated.add(word.lower())
    except FileNotFoundError:
        print(f"翻译文件不存在: {file_path}")
    except Exception as e:
        print(f"Error reading translation file: {e}")
    
    return translated

def main():
    script_dir = os.path.dirname(os.path.abspath(__file__))
    project_root = os.path.dirname(script_dir)
    stats_dir = os.path.join(project_root, "data", "processed", "stats")
    translations_dir = os.path.join(project_root, "data", "processed", "translations")
    stats_file = os.path.join(stats_dir, "2018_word_stats.md")
    translation_file = os.path.join(translations_dir, "2018_word_translations.md")
    
    if len(sys.argv) > 1:
        stats_file = sys.argv[1]
    if len(sys.argv) > 2:
        translation_file = sys.argv[2]
    
    print(f"统计文件: {stats_file}")
    print(f"翻译文件: {translation_file}")
    print("-" * 60)
    
    # 提取所有单词
    all_words = extract_words_from_stats(stats_file)
    print(f"总单词数: {len(all_words)}")
    
    # 提取已翻译的单词
    translated_words = extract_translated_words(translation_file)
    print(f"已翻译单词数: {len(translated_words)}")
    
    # 计算进度
    if all_words:
        progress = len(translated_words) / len(all_words) * 100
        print(f"完成进度: {progress:.1f}%")
    
    # 找出未翻译的单词
    untranslated = set(all_words) - translated_words
    print(f"未翻译单词数: {len(untranslated)}")
    
    if untranslated:
        print("\n前20个未翻译的单词:")
        for i, word in enumerate(sorted(untranslated)[:20], 1):
            print(f"  {i}. {word}")
        
        if len(untranslated) > 20:
            print(f"  ... 还有 {len(untranslated) - 20} 个单词未翻译")
    
    # 检查文件大小
    if os.path.exists(translation_file):
        size = os.path.getsize(translation_file)
        size_mb = size / 1024 / 1024
        print(f"\n翻译文件大小: {size_mb:.2f} MB")

if __name__ == "__main__":
    main()

