#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
生成简单版本的翻译表格
包含：排名 | 单词 | 次数 | 中文释义（多词性）| 例句
优化：优先从已有翻译文件提取信息，避免重复API调用
"""

import re
import json
import time
import os
import requests
from typing import Dict, List, Optional, Tuple
from deep_translator import GoogleTranslator
import warnings

warnings.filterwarnings("ignore")

# 缓存文件路径（在 docs 目录下）
import os
_script_dir = os.path.dirname(os.path.abspath(__file__))
_project_root = os.path.dirname(_script_dir)
CACHE_FILE = os.path.join(_project_root, "docs", "word_detail_cache.json")
WORD_CACHE = {}

# 从详细翻译文件解析的缓存
TRANSLATIONS_CACHE = {}

def load_cache():
    """加载缓存"""
    global WORD_CACHE
    if os.path.exists(CACHE_FILE):
        try:
            with open(CACHE_FILE, 'r', encoding='utf-8') as f:
                WORD_CACHE = json.load(f)
        except:
            WORD_CACHE = {}

def get_free_dictionary_info(word: str, max_retries: int = 2) -> Optional[Dict]:
    """从 Free Dictionary API 获取单词信息（简化版）"""
    if word.lower() in WORD_CACHE.get('dictionary', {}):
        cached = WORD_CACHE['dictionary'].get(word.lower())
        if cached is not None:  # None表示之前查询过但不存在
            return cached
        return None
    
    url = f"https://api.dictionaryapi.dev/api/v2/entries/en/{word.lower()}"
    
    for attempt in range(max_retries):
        try:
            response = requests.get(url, timeout=8, verify=True)
            if response.status_code == 200:
                data = response.json()
                if data and len(data) > 0:
                    result = data[0]
                    if 'dictionary' not in WORD_CACHE:
                        WORD_CACHE['dictionary'] = {}
                    WORD_CACHE['dictionary'][word.lower()] = result
                    return result
            elif response.status_code == 404:
                if 'dictionary' not in WORD_CACHE:
                    WORD_CACHE['dictionary'] = {}
                WORD_CACHE['dictionary'][word.lower()] = None
                return None
        except Exception as e:
            if attempt < max_retries - 1:
                time.sleep(1)
            else:
                return None
    
    return None

def get_translation(word: str) -> str:
    """获取中文翻译"""
    cache_key = f"trans_{word.lower()}"
    if cache_key in WORD_CACHE:
        return WORD_CACHE[cache_key]
    
    try:
        translator = GoogleTranslator(source='auto', target='zh-CN')
        translation = translator.translate(word)
        if translation:
            WORD_CACHE[cache_key] = translation
            return translation
    except:
        pass
    
    return ""

def parse_detailed_translations(file_path: str) -> Dict[str, Dict]:
    """
    从详细翻译文件中解析单词信息
    返回：{word: {'pos': '...', 'meanings': [...], 'examples': [...]}}
    """
    if not os.path.exists(file_path):
        return {}
    
    cache_key = f"parsed_{file_path}"
    if cache_key in TRANSLATIONS_CACHE:
        return TRANSLATIONS_CACHE[cache_key]
    
    result = {}
    
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()
        
        # 按单词分割
        word_sections = re.split(r'^# 单词：(.+)$', content, flags=re.MULTILINE)
        
        for i in range(1, len(word_sections), 2):
            if i + 1 >= len(word_sections):
                break
            
            word = word_sections[i].strip().lower()
            section = word_sections[i + 1]
            
            word_info = {'pos': '', 'meanings': [], 'examples': []}
            
            # 提取词性
            pos_match = re.search(r'- \*\*词性\*\*：(.+)', section)
            if pos_match:
                word_info['pos'] = pos_match.group(1).strip()
            
            # 提取核心含义
            meanings_match = re.search(r'## 核心翻译与基础信息\s+(.*?)(?:##|$)', section, re.DOTALL)
            if meanings_match:
                meanings_text = meanings_match.group(1)
                # 提取每个含义
                meaning_items = re.findall(r'\d+\.\s+(.+?)。（(.+?)）', meanings_text)
                for chinese, english in meaning_items:
                    # 提取词性标签
                    pos_in_meaning = re.search(r'（([a-z.]+)）', chinese)
                    pos_label = pos_in_meaning.group(1) if pos_in_meaning else ''
                    # 提取中文含义（去掉词性标签）
                    meaning_text = re.sub(r'（[a-z.]+）', '', chinese).strip()
                    if meaning_text:
                        word_info['meanings'].append({
                            'pos': pos_label,
                            'text': meaning_text
                        })
            
            # 提取例句
            examples_match = re.search(r'### 例句\s+(.*?)(?:###|$)', section, re.DOTALL)
            if examples_match:
                examples_text = examples_match.group(1)
                # 提取例句（格式：1. English. —— 中文。）
                example_items = re.findall(r'\d+\.\s+(.+?)(?:——|$)', examples_text)
                for ex in example_items:
                    ex = ex.strip()
                    if ex and ex != '-':
                        word_info['examples'].append(ex)
            
            if word_info['meanings'] or word_info['examples']:
                result[word] = word_info
    
    except Exception as e:
        print(f"解析详细翻译文件时出错: {e}")
    
    TRANSLATIONS_CACHE[cache_key] = result
    return result

def parse_simple_translations(file_path: str) -> Dict[str, Dict]:
    """
    从简单翻译表格中解析单词信息
    返回：{word: {'meaning': '...', 'example': '...'}}
    """
    if not os.path.exists(file_path):
        return {}
    
    cache_key = f"parsed_simple_{file_path}"
    if cache_key in TRANSLATIONS_CACHE:
        return TRANSLATIONS_CACHE[cache_key]
    
    result = {}
    
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            for line in f:
                # 解析表格行：| 排名 | 单词 | 次数 | 中文释义 | 例句 |
                match = re.match(r'\|\s*\d+\s*\|\s*([a-z]+)\s*\|\s*\d+\s*\|\s*(.+?)\s*\|\s*(.+?)\s*\|', line, re.IGNORECASE)
                if match:
                    word = match.group(1).lower()
                    meaning = match.group(2).strip()
                    example = match.group(3).strip()
                    
                    if meaning != '-' and meaning:
                        result[word] = {
                            'meaning': meaning,
                            'example': example if example != '-' else ''
                        }
    except Exception as e:
        print(f"解析简单翻译文件时出错: {e}")
    
    TRANSLATIONS_CACHE[cache_key] = result
    return result

def get_word_simple_info(word: str, count: int, 
                         detailed_translations: Optional[Dict] = None,
                         simple_translations: Optional[Dict] = None) -> Tuple[str, str]:
    """
    获取单词的简单信息：中文释义和例句
    优先从已有翻译文件提取，如果找不到才调用API
    返回：(中文释义, 例句)
    """
    word_lower = word.lower()
    meanings_list = []
    example = ""
    
    # 1. 优先从详细翻译文件提取
    if detailed_translations and word_lower in detailed_translations:
        word_info = detailed_translations[word_lower]
        
        # 提取词性和含义
        pos_meanings = {}
        for meaning_item in word_info.get('meanings', []):
            pos = meaning_item.get('pos', '').strip()
            text = meaning_item.get('text', '').strip()
            if text:
                # 简化释义
                simplified = text.split('。')[0].split('，')[0]
                if len(simplified) > 30:
                    simplified = simplified[:27] + "..."
                
                if pos:
                    pos_clean = pos.rstrip('.') + '.'
                    meanings_list.append(f"{pos_clean} {simplified}")
                else:
                    meanings_list.append(simplified)
        
        # 提取第一个例句
        examples = word_info.get('examples', [])
        if examples:
            example = examples[0]
            # 如果例句格式是 "English. —— 中文。"，转换为 "English.（中文。）"
            if '——' in example:
                parts = example.split('——', 1)
                if len(parts) == 2:
                    example = f"{parts[0].strip()}（{parts[1].strip()}）"
    
    # 2. 如果详细翻译没有，尝试从简单翻译表格提取
    elif simple_translations and word_lower in simple_translations:
        word_info = simple_translations[word_lower]
        meaning_str = word_info.get('meaning', '')
        if meaning_str and meaning_str != '-':
            meanings_list.append(meaning_str)
        
        example = word_info.get('example', '')
        if example == '-':
            example = ""
    
    # 3. 如果都没有，才调用API（作为后备方案）
    if not meanings_list:
        dict_info = get_free_dictionary_info(word)
        
        if dict_info:
            meanings = dict_info.get('meanings', [])
            pos_map = {
                'noun': 'n.',
                'verb': 'v.',
                'adjective': 'adj.',
                'adverb': 'adv.',
                'pronoun': 'pron.',
                'preposition': 'prep.',
                'conjunction': 'conj.',
                'interjection': 'interj.'
            }
            
            pos_meanings = {}
            
            for meaning in meanings:
                pos = meaning.get('partOfSpeech', '').lower()
                pos_label = pos_map.get(pos, pos)
                
                definitions = meaning.get('definitions', [])
                for def_item in definitions[:1]:
                    definition = def_item.get('definition', '')
                    if definition:
                        try:
                            translator = GoogleTranslator(source='auto', target='zh-CN')
                            chinese_def = translator.translate(definition)
                            if pos_label not in pos_meanings:
                                pos_meanings[pos_label] = []
                            pos_meanings[pos_label].append(chinese_def)
                        except:
                            pass
                    
                    if not example:
                        example = def_item.get('example', '')
            
            for pos, defs in pos_meanings.items():
                for d in defs[:1]:
                    simplified = d.split('。')[0].split('，')[0]
                    if len(simplified) > 30:
                        simplified = simplified[:27] + "..."
                    pos_clean = pos.rstrip('.') + '.'
                    meanings_list.append(f"{pos_clean} {simplified}")
        
        if not meanings_list:
            translation = get_translation(word)
            if translation:
                meanings_list.append(translation)
        
        if example:
            try:
                translator = GoogleTranslator(source='auto', target='zh-CN')
                example_trans = translator.translate(example)
                example = f"{example}（{example_trans}）"
            except:
                pass
    
    # 合并多个词性的释义（最多3个词性）
    meaning_str = "；".join(meanings_list[:3])
    if len(meanings_list) > 3:
        meaning_str += "（等）"
    
    return meaning_str, example

def extract_words_from_stats(file_path: str) -> List[Tuple[str, int]]:
    """从统计文件中提取单词和频率"""
    words = []
    
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()
        
        pattern = r'\|\s*(\d+)\s*\|\s*([a-z]+)\s*\|\s*(\d+)\s*\|'
        matches = re.findall(pattern, content, re.IGNORECASE)
        
        for rank, word, count in matches:
            words.append((int(rank), word.lower(), int(count)))
        
        # 按排名排序
        words.sort(key=lambda x: x[0])
        
    except Exception as e:
        print(f"Error reading file {file_path}: {e}")
    
    return words

def generate_simple_translations(input_file: str, output_file: str, 
                                 limit: Optional[int] = None,
                                 detailed_translations_file: Optional[str] = None,
                                 simple_translations_file: Optional[str] = None):
    """生成简单翻译表格"""
    
    print(f"正在读取文件: {input_file}")
    words = extract_words_from_stats(input_file)
    
    if limit:
        words = words[:limit]
    
    print(f"找到 {len(words)} 个单词，开始生成简单翻译表格...")
    
    # 加载缓存
    load_cache()
    
    # 解析已有翻译文件（如果提供）
    detailed_translations = None
    simple_translations = None
    
    if detailed_translations_file:
        print(f"正在解析详细翻译文件: {detailed_translations_file}")
        detailed_translations = parse_detailed_translations(detailed_translations_file)
        print(f"从详细翻译文件中解析了 {len(detailed_translations)} 个单词")
    
    if simple_translations_file:
        print(f"正在解析简单翻译文件: {simple_translations_file}")
        simple_translations = parse_simple_translations(simple_translations_file)
        print(f"从简单翻译文件中解析了 {len(simple_translations)} 个单词")
    
    # 统计从文件提取的数量
    from_file_count = 0
    from_api_count = 0
    
    with open(output_file, 'w', encoding='utf-8') as f:
        f.write(f"# {os.path.basename(input_file)} 简单翻译表格\n\n")
        f.write(f"**总单词数**: {len(words)}\n\n")
        f.write("| 排名 | 单词 | 次数 | 中文释义 | 例句 |\n")
        f.write("| --- | --- | --- | --- | --- |\n")
        
        for i, (rank, word, count) in enumerate(words, 1):
            # 检查是否从文件提取
            word_lower = word.lower()
            from_file = (detailed_translations and word_lower in detailed_translations) or \
                       (simple_translations and word_lower in simple_translations)
            
            if from_file:
                from_file_count += 1
                print(f"处理 [{i}/{len(words)}]: {word} (排名 {rank}, 出现 {count} 次) [从文件提取]")
            else:
                from_api_count += 1
                print(f"处理 [{i}/{len(words)}]: {word} (排名 {rank}, 出现 {count} 次) [调用API]")
            
            meaning, example = get_word_simple_info(word, count, 
                                                   detailed_translations, 
                                                   simple_translations)
            
            # 转义Markdown表格中的特殊字符
            meaning = meaning.replace('|', '\\|').replace('\n', ' ').strip()
            example = example.replace('|', '\\|').replace('\n', ' ').strip()
            
            # 如果例句太长，截断（保留中英文对照）
            if len(example) > 80:
                # 尝试在中文翻译前截断
                if '（' in example:
                    parts = example.split('（', 1)
                    if len(parts[0]) <= 80:
                        example = parts[0] + '（' + parts[1][:20] + '...）'
                    else:
                        example = example[:77] + "..."
                else:
                    example = example[:77] + "..."
            
            # 如果例句为空，显示占位符
            if not example:
                example = "-"
            
            f.write(f"| {rank} | {word} | {count} | {meaning} | {example} |\n")
            f.flush()
            
            # 保存缓存（仅对API调用）
            if not from_file and i % 20 == 0:
                with open(CACHE_FILE, 'w', encoding='utf-8') as cf:
                    json.dump(WORD_CACHE, cf, ensure_ascii=False, indent=2)
            
            # 延迟（仅对API调用）
            if not from_file:
                if word.lower() in WORD_CACHE.get('dictionary', {}):
                    time.sleep(0.1)
                else:
                    time.sleep(0.6)
    
    # 最终保存缓存
    if from_api_count > 0:
        with open(CACHE_FILE, 'w', encoding='utf-8') as cf:
            json.dump(WORD_CACHE, cf, ensure_ascii=False, indent=2)
    
    print(f"\n完成！简单翻译表格已保存到: {output_file}")
    print(f"统计：从文件提取 {from_file_count} 个单词，调用API {from_api_count} 个单词")

def main():
    import sys
    
    script_dir = os.path.dirname(os.path.abspath(__file__))
    project_root = os.path.dirname(script_dir)
    stats_dir = os.path.join(project_root, "data", "processed", "stats")
    translations_dir = os.path.join(project_root, "data", "processed", "translations")
    os.makedirs(translations_dir, exist_ok=True)
    default_input = os.path.join(stats_dir, "2018_word_stats.md")
    default_output = os.path.join(translations_dir, "2018_word_simple_translations.md")
    default_detailed = os.path.join(translations_dir, "2018_word_translations.md")
    default_simple = os.path.join(translations_dir, "2018_word_simple_translations copy.md")
    
    input_file = sys.argv[1] if len(sys.argv) > 1 else default_input
    output_file = sys.argv[2] if len(sys.argv) > 2 else default_output
    
    # 自动查找详细翻译文件（在同一目录下）
    input_dir = os.path.dirname(input_file)
    input_basename = os.path.basename(input_file)
    if 'word_stats' in input_basename:
        year = input_basename.split('_')[0]
        detailed_file = os.path.join(input_dir, f"{year}_word_translations.md")
        simple_file = os.path.join(input_dir, f"{year}_word_simple_translations copy.md")
    else:
        detailed_file = default_detailed
        simple_file = default_simple
    
    # 检查文件是否存在
    detailed_translations_file = detailed_file if os.path.exists(detailed_file) else None
    simple_translations_file = simple_file if os.path.exists(simple_file) else None
    
    if detailed_translations_file:
        print(f"找到详细翻译文件: {detailed_translations_file}")
    if simple_translations_file:
        print(f"找到简单翻译文件: {simple_translations_file}")
    
    limit = None
    if len(sys.argv) > 3:
        try:
            limit = int(sys.argv[3])
        except:
            pass
    
    if not os.path.exists(input_file):
        print(f"错误：输入文件不存在: {input_file}")
        return
    
    generate_simple_translations(input_file, output_file, limit=limit,
                                detailed_translations_file=detailed_translations_file,
                                simple_translations_file=simple_translations_file)

if __name__ == "__main__":
    main()

