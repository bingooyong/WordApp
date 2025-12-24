#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
确认排除词库脚本
列出所有需要排除的单词，供用户确认是否都认识
"""

import json
import os
from collections import defaultdict

def load_excluded_words(json_file):
    """
    从JSON文件加载排除词库
    返回所有单词的集合
    """
    with open(json_file, 'r', encoding='utf-8') as f:
        data = json.load(f)
    
    all_words = set()
    words_by_category = defaultdict(list)
    
    for category, info in data['categories'].items():
        words = [w.lower() for w in info['words']]
        all_words.update(words)
        words_by_category[category] = {
            'description': info['description'],
            'words': sorted(set(words))
        }
    
    return all_words, words_by_category, data

def display_excluded_words(json_file):
    """
    显示所有排除的单词，按类别分组
    """
    all_words, words_by_category, data = load_excluded_words(json_file)
    
    print("=" * 80)
    print("排除词库确认")
    print("=" * 80)
    print(f"\n词库描述: {data.get('description', '')}")
    print(f"版本: {data.get('version', '')}")
    print(f"\n总排除单词数: {len(all_words)}")
    print("\n" + "=" * 80)
    print("按类别列出:")
    print("=" * 80)
    
    for category, info in sorted(words_by_category.items()):
        print(f"\n【{category}】{info['description']}")
        print(f"  单词数: {len(info['words'])}")
        print(f"  单词列表: {', '.join(info['words'])}")
    
    print("\n" + "=" * 80)
    print("所有排除单词（按字母顺序）:")
    print("=" * 80)
    sorted_words = sorted(all_words)
    # 每行显示10个单词
    for i in range(0, len(sorted_words), 10):
        line_words = sorted_words[i:i+10]
        print(f"  {', '.join(line_words)}")
    
    print("\n" + "=" * 80)
    print("请确认以上单词是否都是您已经认识的基础单词。")
    print("如果需要添加或删除单词，请编辑 excluded_words.json 文件。")
    print("=" * 80)
    
    return all_words

def main():
    script_dir = os.path.dirname(os.path.abspath(__file__))
    project_root = os.path.dirname(script_dir)
    json_file = os.path.join(project_root, "data", "config", "excluded_words.json")
    
    if not os.path.exists(json_file):
        print(f"错误: 找不到排除词库文件: {json_file}")
        return
    
    display_excluded_words(json_file)

if __name__ == "__main__":
    main()

