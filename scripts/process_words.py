#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
词汇处理脚本
功能：从词频统计文件中提取单词，用空格分割，每行最多指定数量的单词
可复用的配置化脚本
"""

import re
import os
from typing import List


class WordProcessor:
    """词汇处理器"""
    
    def __init__(self, input_file: str, output_file: str, words_per_line: int = 1000):
        """
        初始化处理器
        
        Args:
            input_file: 输入文件路径
            output_file: 输出文件路径
            words_per_line: 每行最多单词数，默认1000
        """
        self.input_file = input_file
        self.output_file = output_file
        self.words_per_line = words_per_line
        
    def extract_words_from_table(self, content: str) -> List[str]:
        """
        从Markdown表格中提取单词
        
        Args:
            content: 文件内容
            
        Returns:
            单词列表
        """
        words = []
        # 匹配表格行：| 排名 | 单词 | 次数 |
        # 跳过表头和分隔线
        pattern = r'^\|\s*\d+\s*\|\s*(\S+)\s*\|\s*\d+\s*\|'
        
        for line in content.split('\n'):
            match = re.match(pattern, line.strip())
            if match:
                word = match.group(1)
                words.append(word)
        
        return words
    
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
        
        # 提取单词
        print("正在提取单词...")
        words = self.extract_words_from_table(content)
        print(f"提取到 {len(words)} 个单词")
        
        # 格式化单词
        print(f"正在格式化（每行{self.words_per_line}个单词）...")
        formatted_content = self.format_words(words)
        
        # 写入输出文件
        print(f"正在写入文件: {self.output_file}")
        with open(self.output_file, 'w', encoding='utf-8') as f:
            f.write(formatted_content)
        
        # 统计输出信息
        line_count = formatted_content.count('\n') + 1
        print(f"处理完成！")
        print(f"- 总单词数: {len(words)}")
        print(f"- 输出行数: {line_count}")
        print(f"- 输出文件: {self.output_file}")


def main():
    """主函数"""
    # ========== 配置区域 ==========
    # 输入文件路径（相对于脚本所在目录）
    INPUT_FILE = "../data/processed/stats/total_word_stats.md"
    
    # 输出文件路径（相对于脚本所在目录）
    OUTPUT_FILE = "../data/config/total_words_formatted.txt"
    
    # 每行最多单词数
    WORDS_PER_LINE = 1000
    # ============================
    
    # 获取脚本所在目录
    script_dir = os.path.dirname(os.path.abspath(__file__))
    
    # 构建完整路径
    input_path = os.path.join(script_dir, INPUT_FILE)
    output_path = os.path.join(script_dir, OUTPUT_FILE)
    
    # 创建处理器并执行
    processor = WordProcessor(input_path, output_path, WORDS_PER_LINE)
    
    try:
        processor.process()
    except Exception as e:
        print(f"错误: {e}")
        return 1
    
    return 0


if __name__ == "__main__":
    exit(main())

