#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
按词频过滤单词脚本
功能：从词频统计文件中提取次数大于指定阈值的单词
可复用的配置化脚本
"""

import re
import os
from typing import List, Tuple


class WordFrequencyFilter:
    """词频过滤器"""
    
    def __init__(self, input_file: str, output_file: str, min_count: int = None, max_count: int = None, words_per_line: int = 1000):
        """
        初始化过滤器
        
        Args:
            input_file: 输入文件路径
            output_file: 输出文件路径
            min_count: 最小词频阈值（>=此值，None表示不限制）
            max_count: 最大词频阈值（<=此值，None表示不限制）
            words_per_line: 每行最多单词数，默认1000
        """
        self.input_file = input_file
        self.output_file = output_file
        self.min_count = min_count
        self.max_count = max_count
        self.words_per_line = words_per_line
        
    def extract_words_with_count(self, content: str) -> List[Tuple[str, int]]:
        """
        从Markdown表格中提取单词和次数
        
        Args:
            content: 文件内容
            
        Returns:
            单词和次数的元组列表 [(word, count), ...]
        """
        word_count_list = []
        # 匹配表格行：| 排名 | 单词 | 次数 |
        pattern = r'^\|\s*\d+\s*\|\s*(\S+)\s*\|\s*(\d+)\s*\|'
        
        for line in content.split('\n'):
            match = re.match(pattern, line.strip())
            if match:
                word = match.group(1)
                count = int(match.group(2))
                word_count_list.append((word, count))
        
        return word_count_list
    
    def filter_by_count(self, word_count_list: List[Tuple[str, int]]) -> List[str]:
        """
        按次数过滤单词
        
        Args:
            word_count_list: 单词和次数的元组列表
            
        Returns:
            过滤后的单词列表
        """
        filtered_words = []
        for word, count in word_count_list:
            # 检查最小值和最大值条件
            if self.min_count is not None and count < self.min_count:
                continue
            if self.max_count is not None and count > self.max_count:
                continue
            filtered_words.append(word)
        return filtered_words
    
    def format_words(self, words: List[str]) -> str:
        """
        格式化单词：用空格分割，每行最多指定数量单词
        
        Args:
            words: 单词列表
            
        Returns:
            格式化后的字符串
        """
        result_lines = []
        
        # 按每行最多words_per_line个单词分组
        for i in range(0, len(words), self.words_per_line):
            chunk = words[i:i + self.words_per_line]
            line = ' '.join(chunk)
            result_lines.append(line)
        
        return '\n'.join(result_lines)
    
    def process(self) -> None:
        """执行处理流程"""
        # 检查输入文件是否存在
        if not os.path.exists(self.input_file):
            raise FileNotFoundError(f"输入文件不存在: {self.input_file}")
        
        # 读取输入文件
        print(f"正在读取文件: {self.input_file}")
        with open(self.input_file, 'r', encoding='utf-8') as f:
            content = f.read()
        
        # 提取单词和次数
        print("正在提取单词和次数...")
        word_count_list = self.extract_words_with_count(content)
        print(f"提取到 {len(word_count_list)} 个单词")
        
        # 过滤单词
        filter_desc = []
        if self.min_count is not None:
            filter_desc.append(f"次数 >= {self.min_count}")
        if self.max_count is not None:
            filter_desc.append(f"次数 <= {self.max_count}")
        filter_msg = " 且 ".join(filter_desc) if filter_desc else "无过滤条件"
        print(f"正在过滤（{filter_msg}）...")
        filtered_words = self.filter_by_count(word_count_list)
        print(f"过滤后剩余 {len(filtered_words)} 个单词")
        
        # 格式化单词
        print(f"正在格式化（每行{self.words_per_line}个单词）...")
        formatted_content = self.format_words(filtered_words)
        
        # 写入输出文件
        print(f"正在写入文件: {self.output_file}")
        with open(self.output_file, 'w', encoding='utf-8') as f:
            f.write(formatted_content)
        
        # 统计输出信息
        line_count = formatted_content.count('\n') + 1 if formatted_content else 0
        print(f"处理完成！")
        print(f"- 原始单词数: {len(word_count_list)}")
        print(f"- 过滤后单词数: {len(filtered_words)}")
        print(f"- 输出行数: {line_count}")
        print(f"- 输出文件: {self.output_file}")


def main():
    """主函数"""
    # ========== 配置区域 ==========
    # 输入文件路径（相对于脚本所在目录）
    INPUT_FILE = "../data/processed/stats/total_word_stats.md"
    
    # 输出文件路径（相对于脚本所在目录）
    OUTPUT_FILE = "../data/config/filtered_words_5_10.txt"
    
    # 词频范围过滤（None表示不限制）
    MIN_COUNT = 5   # 最小词频（>=此值），设为None表示不限制下限
    MAX_COUNT = 10  # 最大词频（<=此值），设为None表示不限制上限
    # 示例配置：
    # - 统计次数>10: MIN_COUNT=11, MAX_COUNT=None
    # - 统计次数5-10之间: MIN_COUNT=5, MAX_COUNT=10
    # - 统计所有: MIN_COUNT=None, MAX_COUNT=None
    
    # 每行最多单词数
    WORDS_PER_LINE = 1000
    # ============================
    
    # 获取脚本所在目录
    script_dir = os.path.dirname(os.path.abspath(__file__))
    
    # 构建完整路径
    input_path = os.path.join(script_dir, INPUT_FILE)
    output_path = os.path.join(script_dir, OUTPUT_FILE)
    
    # 创建过滤器并执行
    filter_processor = WordFrequencyFilter(input_path, output_path, MIN_COUNT, MAX_COUNT, WORDS_PER_LINE)
    
    try:
        filter_processor.process()
    except Exception as e:
        print(f"错误: {e}")
        return 1
    
    return 0


if __name__ == "__main__":
    exit(main())

