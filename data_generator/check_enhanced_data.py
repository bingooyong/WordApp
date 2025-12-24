#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""检查增强数据文件的字段完整性"""

import json
import os
import sys

def check_file(filepath):
    if not os.path.exists(filepath):
        print(f"文件不存在: {filepath}")
        return
    
    with open(filepath, 'r', encoding='utf-8') as f:
        data = json.load(f)
    
    words = data.get('words', [])
    if not words:
        print(f"文件为空: {filepath}")
        return
    
    print(f"\n文件: {filepath}")
    print(f"单词数: {len(words)}")
    
    # 统计字段完整性
    pos_count = sum(1 for w in words if 'pos' in w and w.get('pos'))
    meanings_count = sum(1 for w in words if 'meanings' in w and w.get('meanings'))
    phonetic_count = sum(1 for w in words if 'phonetic' in w and w.get('phonetic'))
    examples_count = sum(1 for w in words if 'examples' in w and w.get('examples'))
    
    print(f"字段完整性统计:")
    print(f"  pos: {pos_count}/{len(words)} ({pos_count*100//len(words) if words else 0}%)")
    print(f"  meanings: {meanings_count}/{len(words)} ({meanings_count*100//len(words) if words else 0}%)")
    print(f"  phonetic: {phonetic_count}/{len(words)} ({phonetic_count*100//len(words) if words else 0}%)")
    print(f"  examples: {examples_count}/{len(words)} ({examples_count*100//len(words) if words else 0}%)")
    
    # 显示第一个单词的详细信息
    if words:
        first = words[0]
        print(f"\n第一个单词示例: {first.get('word')}")
        print(f"  包含 pos: {'pos' in first}")
        print(f"  包含 meanings: {'meanings' in first}")
        print(f"  包含 phonetic: {'phonetic' in first}")
        print(f"  包含 examples: {'examples' in first}")

if __name__ == '__main__':
    files = [
        'data/processed/json/2018_words.json',
        'data/processed/json/2018_words_enhanced.json'
    ]
    
    for filepath in files:
        check_file(filepath)

