#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
审计单词频率统计脚本
用于检查单词统计是否有遗漏或错误
"""

import re
from collections import Counter
import os

def count_words_in_text(text):
    """
    从文本中提取并统计单词
    """
    # 转换为小写
    text = text.lower()
    # 使用正则表达式提取单词（只包含字母）
    words = re.findall(r'\b[a-z]+\b', text)
    return Counter(words)

def parse_word_stats_file(stats_file):
    """
    从word_stats.md文件中解析已统计的单词和频率
    返回一个字典 {word: count}
    """
    word_stats = {}
    total_words = 0
    unique_words = 0
    
    with open(stats_file, 'r', encoding='utf-8') as f:
        lines = f.readlines()
        
        # 解析总单词数和唯一单词数
        for line in lines:
            if '**总单词数**' in line:
                match = re.search(r'\*\*总单词数\*\*:\s*(\d+)', line)
                if match:
                    total_words = int(match.group(1))
            elif '**唯一单词数**' in line:
                match = re.search(r'\*\*唯一单词数\*\*:\s*(\d+)', line)
                if match:
                    unique_words = int(match.group(1))
        
        # 解析表格中的单词和频率
        for line in lines:
            # 匹配表格行: | 排名 | 单词 | 次数 |
            match = re.match(r'\|\s*\d+\s*\|\s*([a-z]+)\s*\|\s*(\d+)\s*\|', line)
            if match:
                word = match.group(1).lower()
                count = int(match.group(2))
                word_stats[word] = count
    
    return word_stats, total_words, unique_words

def audit_word_stats(text_file, stats_file):
    """
    审计单词统计
    """
    print(f"正在读取文本文件: {text_file}")
    with open(text_file, 'r', encoding='utf-8') as f:
        text_content = f.read()
    
    print(f"正在读取统计文件: {stats_file}")
    recorded_stats, recorded_total, recorded_unique = parse_word_stats_file(stats_file)
    
    print("\n正在统计文本中的单词...")
    actual_counter = count_words_in_text(text_content)
    actual_total = sum(actual_counter.values())
    actual_unique = len(actual_counter)
    
    print(f"\n{'='*60}")
    print("统计结果对比:")
    print(f"{'='*60}")
    print(f"总单词数: 实际={actual_total}, 记录={recorded_total}, 差异={actual_total - recorded_total}")
    print(f"唯一单词数: 实际={actual_unique}, 记录={recorded_unique}, 差异={actual_unique - recorded_unique}")
    
    # 找出遗漏的单词
    missing_words = set(actual_counter.keys()) - set(recorded_stats.keys())
    
    # 找出多余的单词（在统计文件中但不在文本中）
    extra_words = set(recorded_stats.keys()) - set(actual_counter.keys())
    
    # 找出频率不匹配的单词
    mismatched_words = {}
    common_words = set(actual_counter.keys()) & set(recorded_stats.keys())
    for word in common_words:
        if actual_counter[word] != recorded_stats[word]:
            mismatched_words[word] = (actual_counter[word], recorded_stats[word])
    
    print(f"\n{'='*60}")
    print("审计结果:")
    print(f"{'='*60}")
    
    if missing_words:
        print(f"\n❌ 遗漏的单词 ({len(missing_words)}个):")
        missing_sorted = sorted(missing_words, key=lambda w: actual_counter[w], reverse=True)
        for word in missing_sorted:
            print(f"  - {word}: {actual_counter[word]}次")
    else:
        print("\n✅ 没有遗漏的单词")
    
    if extra_words:
        print(f"\n⚠️  多余的单词（在统计文件中但不在文本中）({len(extra_words)}个):")
        for word in sorted(extra_words):
            print(f"  - {word}: {recorded_stats[word]}次")
    else:
        print("\n✅ 没有多余的单词")
    
    if mismatched_words:
        print(f"\n❌ 频率不匹配的单词 ({len(mismatched_words)}个):")
        for word in sorted(mismatched_words.keys()):
            actual, recorded = mismatched_words[word]
            print(f"  - {word}: 实际={actual}次, 记录={recorded}次, 差异={actual - recorded}")
    else:
        print("\n✅ 所有单词频率都匹配")
    
    # 生成详细报告
    print(f"\n{'='*60}")
    print("详细统计:")
    print(f"{'='*60}")
    
    if missing_words or mismatched_words or extra_words:
        print("\n建议重新生成统计文件以确保准确性。")
    else:
        print("\n✅ 审计通过！所有单词统计都正确。")
    
    return {
        'missing': missing_words,
        'extra': extra_words,
        'mismatched': mismatched_words,
        'actual_total': actual_total,
        'recorded_total': recorded_total,
        'actual_unique': actual_unique,
        'recorded_unique': recorded_unique
    }

def main():
    # 设置文件路径
    script_dir = os.path.dirname(os.path.abspath(__file__))
    project_root = os.path.dirname(script_dir)
    raw_dir = os.path.join(project_root, "data", "raw", "exams")
    stats_dir = os.path.join(project_root, "data", "processed", "stats")
    text_file = os.path.join(raw_dir, "2018.md")
    stats_file = os.path.join(stats_dir, "2018_word_stats.md")
    
    if not os.path.exists(text_file):
        print(f"错误: 找不到文本文件: {text_file}")
        return
    
    if not os.path.exists(stats_file):
        print(f"错误: 找不到统计文件: {stats_file}")
        return
    
    audit_word_stats(text_file, stats_file)

if __name__ == "__main__":
    main()

