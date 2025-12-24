#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
重新生成2018年单词统计文件（使用排除词库）
"""

import re
import json
import os
from collections import Counter

def load_excluded_words(excluded_words_file=None):
    """
    加载排除词库
    返回一个包含所有排除单词的集合
    """
    excluded_words = set()
    
    if excluded_words_file is None:
        # 默认路径：scripts/ -> data/config/
        script_dir = os.path.dirname(os.path.abspath(__file__))
        project_root = os.path.dirname(script_dir)
        excluded_words_file = os.path.join(project_root, "data", "config", "excluded_words.json")
    
    if os.path.exists(excluded_words_file):
        try:
            with open(excluded_words_file, 'r', encoding='utf-8') as f:
                data = json.load(f)
            
            # 从所有类别中提取单词
            for category, info in data.get('categories', {}).items():
                words = [w.lower() for w in info.get('words', [])]
                excluded_words.update(words)
            
            print(f"已加载排除词库: {len(excluded_words)} 个单词")
        except Exception as e:
            print(f"警告: 无法加载排除词库 {excluded_words_file}: {e}")
    else:
        print(f"提示: 未找到排除词库文件 {excluded_words_file}，将不排除任何单词")
    
    return excluded_words

def count_words_in_text(text, excluded_words=None):
    """
    Counts English words in the given text.
    Returns a Counter object.
    
    Args:
        text: 要统计的文本
        excluded_words: 要排除的单词集合（可选）
    """
    # Normalize to lowercase
    text = text.lower()
    # Find words using regex: sequences of a-z letters
    # This excludes numbers and punctuation
    words = re.findall(r'\b[a-z]+\b', text)
    
    counter = Counter(words)
    
    # 如果提供了排除词库，则过滤掉排除的单词
    if excluded_words:
        counter = Counter({word: count for word, count in counter.items() 
                          if word not in excluded_words})
    
    return counter

def generate_markdown_report(counter, output_path, title):
    """
    Generates a markdown report for the given word counter.
    """
    total_words = sum(counter.values())
    unique_words = len(counter)
    
    with open(output_path, 'w', encoding='utf-8') as f:
        f.write(f"# {title}\n\n")
        f.write(f"**总单词数**: {total_words}\n")
        f.write(f"**唯一单词数**: {unique_words}\n\n")
        
        f.write("| 排名 | 单词 | 次数 |\n")
        f.write("| --- | --- | --- |\n")
        
        # Sort by count (desc), then word (asc)
        sorted_words = sorted(counter.items(), key=lambda x: (-x[1], x[0]))
        
        for rank, (word, count) in enumerate(sorted_words, 1):
            f.write(f"| {rank} | {word} | {count} |\n")

def regenerate_2018_stats():
    """
    重新生成2018年的单词统计文件
    """
    # 加载排除词库
    excluded_words = load_excluded_words()
    
    # 文件路径
    script_dir = os.path.dirname(os.path.abspath(__file__))
    project_root = os.path.dirname(script_dir)
    raw_dir = os.path.join(project_root, "data", "raw", "exams")
    stats_dir = os.path.join(project_root, "data", "processed", "stats")
    os.makedirs(stats_dir, exist_ok=True)
    text_file = os.path.join(raw_dir, "2018.md")
    output_file = os.path.join(stats_dir, "2018_word_stats.md")
    
    if not os.path.exists(text_file):
        print(f"错误: 找不到文件 {text_file}")
        return
    
    print(f"正在处理: {text_file}")
    
    # 读取文本内容
    with open(text_file, 'r', encoding='utf-8') as f:
        content = f.read()
    
    # 统计单词（排除基础单词）
    word_counter = count_words_in_text(content, excluded_words)
    
    # 生成报告
    generate_markdown_report(word_counter, output_file, "2018.md 单词频率统计")
    
    print(f"已生成: {output_file}")
    print(f"总单词数（排除后）: {sum(word_counter.values())}")
    print(f"唯一单词数（排除后）: {len(word_counter)}")

if __name__ == "__main__":
    regenerate_2018_stats()

