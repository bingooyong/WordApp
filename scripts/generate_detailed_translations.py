#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
生成详细的单词翻译文档
从单词统计文件中提取单词，生成包含音标、词性、翻译、短语、例句等详细信息的文档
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

# 常用词及其基本信息
COMMON_WORDS_INFO = {
    'the': {'pos': 'art.', 'meaning': '定冠词，用于特指'},
    'a': {'pos': 'art.', 'meaning': '不定冠词，用于泛指'},
    'an': {'pos': 'art.', 'meaning': '不定冠词（用于元音前）'},
    'is': {'pos': 'v.', 'meaning': '是（be的第三人称单数现在式）'},
    'are': {'pos': 'v.', 'meaning': '是（be的第二人称单复数现在式）'},
    'was': {'pos': 'v.', 'meaning': '是（be的第一、三人称单数过去式）'},
    'were': {'pos': 'v.', 'meaning': '是（be的过去式复数）'},
    'be': {'pos': 'v.', 'meaning': '是，存在'},
    'been': {'pos': 'v.', 'meaning': '是（be的过去分词）'},
    'being': {'pos': 'v.', 'meaning': '是（be的现在分词）'},
    'to': {'pos': 'prep.; inf.', 'meaning': '到，向；不定式符号'},
    'of': {'pos': 'prep.', 'meaning': '...的，属于'},
    'in': {'pos': 'prep.; adv.', 'meaning': '在...里；进入'},
    'on': {'pos': 'prep.; adv.', 'meaning': '在...上；继续'},
    'at': {'pos': 'prep.', 'meaning': '在，于'},
    'for': {'pos': 'prep.; conj.', 'meaning': '为了；因为'},
    'with': {'pos': 'prep.', 'meaning': '和，与，用'},
    'by': {'pos': 'prep.; adv.', 'meaning': '通过，被；在旁边'},
    'from': {'pos': 'prep.', 'meaning': '从，来自'},
    'as': {'pos': 'prep.; conj.; adv.', 'meaning': '作为；如同；同样'},
    'and': {'pos': 'conj.', 'meaning': '和，与'},
    'or': {'pos': 'conj.', 'meaning': '或者'},
    'but': {'pos': 'conj.; prep.', 'meaning': '但是；除了'},
    'if': {'pos': 'conj.', 'meaning': '如果'},
    'that': {'pos': 'pron.; conj.; adv.', 'meaning': '那个；引导从句；那样'},
    'this': {'pos': 'pron.; adj.', 'meaning': '这个'},
    'these': {'pos': 'pron.; adj.', 'meaning': '这些'},
    'those': {'pos': 'pron.; adj.', 'meaning': '那些'},
    'have': {'pos': 'v.', 'meaning': '有，拥有；助动词'},
    'has': {'pos': 'v.', 'meaning': '有（have的第三人称单数）'},
    'had': {'pos': 'v.', 'meaning': '有（have的过去式和过去分词）'},
    'do': {'pos': 'v.', 'meaning': '做；助动词'},
    'does': {'pos': 'v.', 'meaning': '做（do的第三人称单数）'},
    'did': {'pos': 'v.', 'meaning': '做（do的过去式）'},
    'will': {'pos': 'v.; n.', 'meaning': '将，会；意志'},
    'would': {'pos': 'v.', 'meaning': '将，会（will的过去式）'},
    'can': {'pos': 'v.; n.', 'meaning': '能，可以；罐子'},
    'could': {'pos': 'v.', 'meaning': '能，可以（can的过去式）'},
    'may': {'pos': 'v.; n.', 'meaning': '可能；五月'},
    'might': {'pos': 'v.; n.', 'meaning': '可能（may的过去式）；力量'},
    'must': {'pos': 'v.', 'meaning': '必须'},
    'should': {'pos': 'v.', 'meaning': '应该'},
    'shall': {'pos': 'v.', 'meaning': '将，会'},
}

COMMON_WORDS = set(COMMON_WORDS_INFO.keys())

def load_cache():
    """加载缓存"""
    global WORD_CACHE
    if os.path.exists(CACHE_FILE):
        try:
            with open(CACHE_FILE, 'r', encoding='utf-8') as f:
                WORD_CACHE = json.load(f)
        except:
            WORD_CACHE = {}

def save_cache():
    """保存缓存"""
    with open(CACHE_FILE, 'w', encoding='utf-8') as f:
        json.dump(WORD_CACHE, f, ensure_ascii=False, indent=2)

def get_free_dictionary_info(word: str, max_retries: int = 3) -> Optional[Dict]:
    """
    从 Free Dictionary API 获取单词信息
    API: https://dictionaryapi.dev/
    带重试机制
    """
    if word.lower() in WORD_CACHE.get('dictionary', {}):
        return WORD_CACHE['dictionary'].get(word.lower())
    
    url = f"https://api.dictionaryapi.dev/api/v2/entries/en/{word.lower()}"
    
    for attempt in range(max_retries):
        try:
            # 增加超时时间，使用更宽松的SSL设置
            response = requests.get(url, timeout=10, verify=True)
            if response.status_code == 200:
                data = response.json()
                if data and len(data) > 0:
                    result = data[0]
                    # 缓存结果
                    if 'dictionary' not in WORD_CACHE:
                        WORD_CACHE['dictionary'] = {}
                    WORD_CACHE['dictionary'][word.lower()] = result
                    return result
            elif response.status_code == 404:
                # 单词不存在，缓存空结果避免重复请求
                if 'dictionary' not in WORD_CACHE:
                    WORD_CACHE['dictionary'] = {}
                WORD_CACHE['dictionary'][word.lower()] = None
                return None
        except requests.exceptions.SSLError as e:
            if attempt < max_retries - 1:
                wait_time = (attempt + 1) * 2  # 递增等待时间：2秒、4秒、6秒
                print(f"  [SSL Error for '{word}']: 等待 {wait_time} 秒后重试...")
                time.sleep(wait_time)
            else:
                print(f"  [API Error for '{word}']: SSL错误，已重试{max_retries}次，跳过")
                return None
        except requests.exceptions.RequestException as e:
            if attempt < max_retries - 1:
                wait_time = (attempt + 1) * 1
                print(f"  [Network Error for '{word}']: 等待 {wait_time} 秒后重试...")
                time.sleep(wait_time)
            else:
                print(f"  [API Error for '{word}']: {e}")
                return None
        except Exception as e:
            print(f"  [API Error for '{word}']: {e}")
            return None
    
    return None

def get_nltk_info(word: str) -> Tuple[List[str], List[str]]:
    """使用 NLTK 获取词性和中文翻译"""
    try:
        import nltk
        from nltk.corpus import wordnet as wn
        from nltk import pos_tag
        
        pos_list = []
        meanings = []
        
        # 获取词性
        try:
            tags = pos_tag([word])
            if tags:
                tag = tags[0][1]
                pos_map = {
                    'NN': 'n.', 'NNS': 'n.', 'NNP': 'n.', 'NNPS': 'n.',
                    'VB': 'v.', 'VBD': 'v.', 'VBG': 'v.', 'VBN': 'v.', 'VBP': 'v.', 'VBZ': 'v.',
                    'JJ': 'adj.', 'JJR': 'adj.', 'JJS': 'adj.',
                    'RB': 'adv.', 'RBR': 'adv.', 'RBS': 'adv.'
                }
                for prefix, pos in pos_map.items():
                    if tag.startswith(prefix):
                        if pos not in pos_list:
                            pos_list.append(pos)
                        break
        except:
            pass
        
        # 获取中文翻译
        synsets = wn.synsets(word)
        if not synsets:
            lemmatizer = nltk.WordNetLemmatizer()
            lemma_v = lemmatizer.lemmatize(word, 'v')
            if lemma_v != word:
                synsets = wn.synsets(lemma_v)
        
        for syn in synsets[:3]:  # 限制前3个
            lemmas = syn.lemmas(lang='cmn')
            for l in lemmas:
                name = l.name().replace('_', ' ')
                if name not in meanings:
                    meanings.append(name)
        
        return pos_list, meanings[:5]
    except Exception as e:
        return [], []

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

def format_phonetic(phonetics: List[Dict], word: str) -> str:
    """格式化音标，提供更详细的说明"""
    if not phonetics:
        return "暂无"
    
    uk_phonetic = ""
    us_phonetic = ""
    
    for ph in phonetics:
        text = ph.get('text', '')
        if not text:
            continue
        
        # 尝试识别英式/美式
        if 'uk' in ph.get('sourceUrl', '').lower() or 'british' in ph.get('sourceUrl', '').lower():
            uk_phonetic = text
        elif 'us' in ph.get('sourceUrl', '').lower() or 'american' in ph.get('sourceUrl', '').lower():
            us_phonetic = text
        elif not uk_phonetic:
            uk_phonetic = text
        elif not us_phonetic:
            us_phonetic = text
    
    # 如果只有一个音标，假设是英式
    if uk_phonetic and not us_phonetic:
        us_phonetic = uk_phonetic
    elif us_phonetic and not uk_phonetic:
        uk_phonetic = us_phonetic
    
    if uk_phonetic and us_phonetic:
        if uk_phonetic == us_phonetic:
            return f"UK /{uk_phonetic.replace('/', '')}/；US /{us_phonetic.replace('/', '')}/（英式美式发音相同）"
        else:
            return f"UK /{uk_phonetic.replace('/', '')}/；US /{us_phonetic.replace('/', '')}/"
    elif uk_phonetic:
        return f"UK /{uk_phonetic.replace('/', '')}/"
    elif us_phonetic:
        return f"US /{us_phonetic.replace('/', '')}/"
    else:
        return phonetics[0].get('text', '暂无')

def extract_pos_from_meanings(meanings: List[Dict]) -> List[str]:
    """从 meanings 中提取词性"""
    pos_set = set()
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
    
    for meaning in meanings:
        pos = meaning.get('partOfSpeech', '').lower()
        if pos in pos_map:
            pos_set.add(pos_map[pos])
    
    return sorted(list(pos_set))

def translate_definition(definition: str) -> str:
    """翻译英文定义为中文"""
    try:
        translator = GoogleTranslator(source='auto', target='zh-CN')
        translation = translator.translate(definition)
        return translation
    except:
        return ""

def generate_word_detail(word: str, count: int = 0, is_common: bool = False) -> str:
    """生成单个单词的详细格式"""
    
    # 获取字典API信息
    dict_info = get_free_dictionary_info(word)
    
    # 基本信息
    phonetic = ""
    pos_list = []
    meanings_list = []
    phrases = []
    examples = []
    
    # 如果是常用词，优先使用预设信息
    is_common_word = word.lower() in COMMON_WORDS_INFO
    if is_common_word:
        common_info = COMMON_WORDS_INFO[word.lower()]
        pos_list = common_info['pos'].split('; ')
        meanings_list.append({
            'pos': '',
            'def_en': '',
            'def_cn': common_info['meaning']
        })
        
        # 仍然尝试从API获取音标和例句
        if dict_info:
            phonetics = dict_info.get('phonetics', [])
            phonetic = format_phonetic(phonetics, word)
            
            # 提取例句
            meanings = dict_info.get('meanings', [])
            for meaning in meanings:
                definitions = meaning.get('definitions', [])
                for def_item in definitions[:2]:
                    example = def_item.get('example', '')
                    if example:
                        examples.append(example)
    elif dict_info:
        # 非常用词，使用API信息
        # 音标
        phonetics = dict_info.get('phonetics', [])
        phonetic = format_phonetic(phonetics, word)
        
        # 词性和含义
        meanings = dict_info.get('meanings', [])
        pos_list = extract_pos_from_meanings(meanings)
        
        # 提取定义和例句
        for meaning in meanings:
            pos = meaning.get('partOfSpeech', '')
            definitions = meaning.get('definitions', [])
            for def_item in definitions[:2]:  # 每个词性取前2个定义
                definition = def_item.get('definition', '')
                example = def_item.get('example', '')
                
                if definition:
                    # 翻译定义
                    chinese_def = translate_definition(definition)
                    meanings_list.append({
                        'pos': pos,
                        'def_en': definition,
                        'def_cn': chinese_def
                    })
                
                if example:
                    examples.append(example)
    
    # 如果没有从API获取到信息，使用NLTK和翻译
    if not pos_list:
        nltk_pos, nltk_meanings = get_nltk_info(word)
        pos_list = nltk_pos
        if nltk_meanings:
            for m in nltk_meanings[:3]:
                meanings_list.append({
                    'pos': '',
                    'def_en': '',
                    'def_cn': m
                })
    
    if not meanings_list:
        translation = get_translation(word)
        if translation:
            meanings_list.append({
                'pos': '',
                'def_en': '',
                'def_cn': translation
            })
    
    # 生成Markdown格式
    output = f"# 单词：{word}\n\n"
    
    # 核心翻译与基础信息
    output += "## 核心翻译与基础信息\n\n"
    
    output += f"- **音标**：{phonetic}\n"
    
    if pos_list:
        pos_str = "；".join(pos_list)
        output += f"- **词性**：{pos_str}\n"
    else:
        output += f"- **词性**：暂无\n"
    
    output += "- **核心含义**：\n"
    if meanings_list:
        for i, meaning in enumerate(meanings_list[:3], 1):  # 限制前3个
            pos_label = meaning.get('pos', '')
            if pos_label:
                pos_map = {
                    'noun': 'n.',
                    'verb': 'v.',
                    'adjective': 'adj.',
                    'adverb': 'adv.'
                }
                pos_label = pos_map.get(pos_label.lower(), pos_label)
                pos_label = f"（{pos_label}）"
            else:
                pos_label = ""
            
            def_cn = meaning.get('def_cn', '')
            def_en = meaning.get('def_en', '')
            
            if def_cn:
                if def_en:
                    output += f"  {i}. {def_cn}{pos_label}（{def_en}）；\n"
                else:
                    output += f"  {i}. {def_cn}{pos_label}；\n"
            elif def_en:
                output += f"  {i}. {def_en}{pos_label}；\n"
    else:
        output += "  暂无\n"
    
    # 实用拓展信息
    output += "\n## 实用拓展信息\n\n"
    
    # 常用短语（基于词性和常见搭配生成）
    output += "### 常用短语 / 固定搭配\n\n"
    word_lower = word.lower()
    
    # 根据词性生成常见短语
    phrase_count = 0
    if 'v.' in pos_list or 'verb' in str(pos_list).lower():
        if word_lower in ['be', 'is', 'are', 'was', 'were', 'been', 'being']:
            output += f"1. be {word}（系动词结构，表示状态）\n"
            phrase_count += 1
        elif word_lower in ['have', 'has', 'had']:
            output += f"1. have {word}（完成时态，表示已经完成）\n"
            phrase_count += 1
        else:
            output += f"1. {word} + 名词/代词（常见动词搭配）\n"
            phrase_count += 1
        if phrase_count < 3:
            output += f"2. {word} to do（动词不定式结构）\n"
            phrase_count += 1
    elif 'n.' in pos_list or 'noun' in str(pos_list).lower():
        output += f"1. the {word}（定冠词搭配，特指）\n"
        output += f"2. a/an {word}（不定冠词搭配，泛指）\n"
        phrase_count = 2
    elif 'adj.' in pos_list or 'adjective' in str(pos_list).lower():
        output += f"1. be {word}（系表结构，表示状态）\n"
        output += f"2. {word} + 名词（形容词修饰名词）\n"
        phrase_count = 2
    elif 'prep.' in pos_list or 'preposition' in str(pos_list).lower():
        output += f"1. {word} + 名词（介词短语，表示位置、方向等）\n"
        phrase_count = 1
    elif 'art.' in pos_list or 'article' in str(pos_list).lower():
        if word_lower == 'the':
            output += f"1. the + 名词（定冠词，用于特指）\n"
        elif word_lower in ['a', 'an']:
            output += f"1. a/an + 名词（不定冠词，用于泛指）\n"
        phrase_count = 1
    
    if phrase_count == 0:
        output += "*（注：具体短语需根据上下文确定）*\n"
    
    # 例句
    output += "\n### 例句\n\n"
    if examples:
        for i, example in enumerate(examples[:3], 1):
            # 翻译例句
            try:
                translator = GoogleTranslator(source='auto', target='zh-CN')
                translation = translator.translate(example)
                output += f"{i}. {example} —— {translation}\n"
            except:
                output += f"{i}. {example}\n"
    else:
        # 生成简单例句
        if 'v.' in pos_list:
            output += f"1. I {word} every day.（我每天{get_translation(word)}。）\n"
        elif 'n.' in pos_list:
            output += f"1. The {word} is important.（这个{get_translation(word)}很重要。）\n"
        elif 'adj.' in pos_list:
            output += f"1. It is {word}.（它是{get_translation(word)}的。）\n"
        else:
            output += "*（注：例句需根据实际语境补充）*\n"
    
    # 补充说明
    output += "\n## 补充说明\n\n"
    if is_common:
        output += f"- 该词为**常用功能词**，在英语中频率极高，主要用于语法功能。\n"
    else:
        freq_label = '高频' if count >= 10 else '中频' if count >= 5 else '低频'
        output += f"- 该词在文本中出现 {count} 次，属于**{freq_label}词汇**。\n"
    
    # 如果是从API获取的，添加来源说明
    if dict_info:
        output += "- 词义和音标来源于 Free Dictionary API（https://dictionaryapi.dev/）。\n"
    else:
        output += "- 词义来源于 NLTK WordNet 和 Google 翻译。\n"
    
    output += "\n---\n\n"
    
    return output

def extract_words_from_stats(file_path: str) -> List[Tuple[str, int]]:
    """从统计文件中提取单词和频率"""
    words = []
    
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()
        
        # 匹配表格行：| 排名 | 单词 | 次数 |
        pattern = r'\|\s*\d+\s*\|\s*([a-z]+)\s*\|\s*(\d+)\s*\|'
        matches = re.findall(pattern, content, re.IGNORECASE)
        
        for word, count in matches:
            words.append((word.lower(), int(count)))
        
    except Exception as e:
        print(f"Error reading file {file_path}: {e}")
    
    return words

def get_translated_words(output_file: str) -> set:
    """从现有翻译文件中提取已翻译的单词"""
    translated = set()
    if not os.path.exists(output_file):
        return translated
    
    try:
        with open(output_file, 'r', encoding='utf-8') as f:
            content = f.read()
        
        # 匹配 "# 单词：xxx" 格式
        pattern = r'# 单词：([a-z]+)'
        matches = re.findall(pattern, content, re.IGNORECASE)
        
        for word in matches:
            translated.add(word.lower())
    except Exception as e:
        print(f"读取已翻译单词时出错: {e}")
    
    return translated

def generate_detailed_translations(input_file: str, output_file: str, 
                                   limit: Optional[int] = None,
                                   min_count: int = 1,
                                   resume: bool = True):
    """生成详细翻译文档
    
    Args:
        input_file: 输入统计文件
        output_file: 输出翻译文件
        limit: 限制处理的单词数量（用于测试）
        min_count: 最小出现次数过滤
        resume: 是否从断点继续（跳过已翻译的单词）
    """
    
    print(f"正在读取文件: {input_file}")
    all_words = extract_words_from_stats(input_file)
    
    if limit:
        all_words = all_words[:limit]
    
    # 过滤最小频率
    words = [(w, c) for w, c in all_words if c >= min_count]
    
    # 如果启用断点续传，跳过已翻译的单词
    if resume and os.path.exists(output_file):
        translated_words = get_translated_words(output_file)
        words = [(w, c) for w, c in words if w.lower() not in translated_words]
        print(f"已翻译: {len(translated_words)} 个单词")
        print(f"待翻译: {len(words)} 个单词")
    
    if not words:
        print("所有单词已翻译完成！")
        return
    
    print(f"找到 {len(words)} 个单词，开始生成详细文档...")
    
    # 加载缓存
    load_cache()
    
    # 如果文件不存在，创建新文件；如果存在且启用续传，追加内容
    mode = 'a' if (resume and os.path.exists(output_file)) else 'w'
    
    with open(output_file, mode, encoding='utf-8') as f:
        if mode == 'w':
            f.write(f"# {os.path.basename(input_file)} 详细翻译\n\n")
            f.write(f"**总单词数**: {len(all_words)}\n\n")
            f.write("本文档包含每个单词的详细翻译、音标、词性、常用短语和例句。\n\n")
            f.write("---\n\n")
        
        for i, (word, count) in enumerate(words, 1):
            print(f"处理 [{i}/{len(words)}]: {word} (出现 {count} 次)")
            
            is_common = word.lower() in COMMON_WORDS
            detail = generate_word_detail(word, count, is_common)
            f.write(detail)
            f.flush()  # 立即写入，避免数据丢失
            
            # 保存缓存
            if i % 10 == 0:
                save_cache()
            
            # 避免API限流，但根据错误情况动态调整
            # 如果最近有错误，增加延迟
            if i > 1 and (i % 50 == 0):
                print(f"  进度检查点：已处理 {i} 个单词，保存缓存中...")
                save_cache()
            
            # 动态延迟：如果单词在缓存中，延迟更短
            if word.lower() in WORD_CACHE.get('dictionary', {}):
                time.sleep(0.1)  # 缓存命中，快速处理
            else:
                time.sleep(0.8)  # 需要API调用，稍长延迟
    
    # 最终保存缓存
    save_cache()
    print(f"\n完成！详细翻译已保存到: {output_file}")

def main():
    import sys
    
    # 默认输入输出文件
    script_dir = os.path.dirname(os.path.abspath(__file__))
    project_root = os.path.dirname(script_dir)
    stats_dir = os.path.join(project_root, "data", "processed", "stats")
    translations_dir = os.path.join(project_root, "data", "processed", "translations")
    os.makedirs(translations_dir, exist_ok=True)
    default_input = os.path.join(stats_dir, "2018_word_stats.md")
    default_output = os.path.join(translations_dir, "2018_word_translations.md")
    
    input_file = sys.argv[1] if len(sys.argv) > 1 else default_input
    output_file = sys.argv[2] if len(sys.argv) > 2 else default_output
    
    # 可选参数：限制单词数量（用于测试）
    limit = None
    if len(sys.argv) > 3:
        try:
            limit = int(sys.argv[3])
        except:
            pass
    
    # 可选参数：是否从断点继续（默认True）
    resume = True
    if len(sys.argv) > 4:
        resume = sys.argv[4].lower() not in ['false', '0', 'no', 'n']
    
    if not os.path.exists(input_file):
        print(f"错误：输入文件不存在: {input_file}")
        return
    
    generate_detailed_translations(input_file, output_file, limit=limit, resume=resume)

if __name__ == "__main__":
    main()

