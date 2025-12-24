#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
单词信息提取模块

扩展单词信息提取功能，支持音标、词性、释义和例句的提取。
使用 Free Dictionary API 和 NLTK 作为数据源。

优化功能：
- 批量处理支持
- 缓存机制优化（增量更新、内存缓存）
- API 限流处理（请求间隔、重试机制）
- 错误处理优化
"""

import os
import sys
import json
import time
from typing import Optional, Tuple, List, Dict, Any, Set
import warnings
import logging

warnings.filterwarnings("ignore")

# 配置日志
logger = logging.getLogger(__name__)

# 尝试导入 requests（可选依赖）
try:
    import requests
    REQUESTS_AVAILABLE = True
except ImportError:
    REQUESTS_AVAILABLE = False
    # 使用 print 而不是 logger，因为 logger 可能还没有配置
    import warnings
    warnings.warn("requests 模块未安装，Free Dictionary API 功能将被禁用")

# 配置日志
logger = logging.getLogger(__name__)

# 缓存文件
CACHE_FILE = "word_detail_cache.json"
WORD_CACHE = {}
CACHE_LOADED = False
CACHE_DIRTY = False  # 标记缓存是否有未保存的更改
CACHE_SAVE_INTERVAL = 20  # 每处理多少个单词后保存一次缓存（减少磁盘写入）

# 翻译相关全局变量（模块级别初始化，避免重复导入）
TRANSLATION_CACHE = {}
FETCH_ONLINE_TRANSLATION_FUNC = None
TRANSLATION_INITIALIZED = False

# API 限流配置
API_REQUEST_INTERVAL = 0.6  # 请求间隔（秒）
API_MAX_RETRIES = 3  # 最大重试次数
API_TIMEOUT = 10  # 请求超时（秒）
API_BATCH_SIZE = 10  # 批量处理大小

def load_cache():
    """加载缓存（支持增量更新）"""
    global WORD_CACHE, CACHE_LOADED
    if CACHE_LOADED:
        return
    
    cache_path = os.path.join(os.path.dirname(os.path.dirname(__file__)), "docs", CACHE_FILE)
    if os.path.exists(cache_path):
        try:
            with open(cache_path, 'r', encoding='utf-8') as f:
                data = json.load(f)
                if isinstance(data, dict):
                    WORD_CACHE = data
                else:
                    WORD_CACHE = {}
            CACHE_LOADED = True
            logger.debug(f"已加载缓存: {len(WORD_CACHE.get('dictionary', {}))} 个单词")
        except Exception as e:
            logger.warning(f"加载缓存失败: {e}")
            WORD_CACHE = {}
    else:
        WORD_CACHE = {'dictionary': {}}
        CACHE_LOADED = True

def init_translation():
    """初始化翻译函数和缓存（模块级别，只执行一次）"""
    global TRANSLATION_CACHE, FETCH_ONLINE_TRANSLATION_FUNC, TRANSLATION_INITIALIZED
    if TRANSLATION_INITIALIZED:
        return
    
    try:
        # 尝试从 scripts 目录导入翻译函数
        script_dir = os.path.dirname(os.path.dirname(__file__))
        scripts_dir = os.path.join(script_dir, 'scripts')
        if scripts_dir not in sys.path:
            sys.path.insert(0, scripts_dir)
        from generate_word_stats import TRANS_CACHE, fetch_online_translation
        TRANSLATION_CACHE = TRANS_CACHE
        FETCH_ONLINE_TRANSLATION_FUNC = fetch_online_translation
        logger.debug(f"已初始化翻译函数，缓存: {len(TRANSLATION_CACHE)} 条记录")
    except Exception as e:
        logger.debug(f"无法导入翻译函数，将直接使用 deep_translator: {e}")
        TRANSLATION_CACHE = {}
        FETCH_ONLINE_TRANSLATION_FUNC = None
    
    TRANSLATION_INITIALIZED = True

def save_cache(force: bool = False):
    """
    保存缓存（增量更新，只保存新数据）
    
    Args:
        force: 是否强制保存（即使缓存没有更改）
    """
    global CACHE_DIRTY
    if not force and not CACHE_DIRTY:
        return  # 缓存没有更改，不需要保存
    
    cache_path = os.path.join(os.path.dirname(os.path.dirname(__file__)), "docs", CACHE_FILE)
    try:
        # 确保目录存在
        os.makedirs(os.path.dirname(cache_path), exist_ok=True)
        
        # 增量更新：加载现有缓存，合并新数据
        existing_cache = {}
        if os.path.exists(cache_path):
            try:
                with open(cache_path, 'r', encoding='utf-8') as f:
                    existing_cache = json.load(f)
            except:
                pass
        
        # 合并缓存
        if 'dictionary' not in existing_cache:
            existing_cache['dictionary'] = {}
        if 'dictionary' in WORD_CACHE:
            existing_cache['dictionary'].update(WORD_CACHE['dictionary'])
        
        # 保存
        with open(cache_path, 'w', encoding='utf-8') as f:
            json.dump(existing_cache, f, ensure_ascii=False, indent=2)
        
        CACHE_DIRTY = False  # 标记为已保存
        logger.debug(f"已保存缓存: {len(existing_cache.get('dictionary', {}))} 个单词")
    except Exception as e:
        logger.warning(f"保存缓存失败: {e}")

def get_free_dictionary_info(word: str, max_retries: int = None) -> Optional[Dict]:
    """
    从 Free Dictionary API 获取单词信息
    API: https://dictionaryapi.dev/
    带重试机制、缓存和限流处理
    
    Args:
        word: 单词
        max_retries: 最大重试次数（默认使用全局配置）
    
    Returns:
        字典信息，如果失败返回 None
    """
    global CACHE_DIRTY  # 在函数开始处声明 global
    
    if not REQUESTS_AVAILABLE:
        return None
    
    if max_retries is None:
        max_retries = API_MAX_RETRIES
    
    load_cache()
    word_lower = word.lower()
    
    # 检查缓存（优先使用缓存）
    if 'dictionary' in WORD_CACHE and word_lower in WORD_CACHE['dictionary']:
        cached = WORD_CACHE['dictionary'][word_lower]
        if cached is not None:
            return cached
        # 如果缓存为 None，说明之前请求过但不存在，直接返回
        return None
    
    url = f"https://api.dictionaryapi.dev/api/v2/entries/en/{word_lower}"
    
    for attempt in range(max_retries):
        try:
            response = requests.get(url, timeout=API_TIMEOUT, verify=True)
            
            if response.status_code == 200:
                data = response.json()
                if data and len(data) > 0:
                    result = data[0]
                    # 缓存结果
                    if 'dictionary' not in WORD_CACHE:
                        WORD_CACHE['dictionary'] = {}
                    WORD_CACHE['dictionary'][word_lower] = result
                    CACHE_DIRTY = True  # 标记缓存已更改
                    return result
            
            elif response.status_code == 404:
                # 单词不存在，缓存空结果避免重复请求
                if 'dictionary' not in WORD_CACHE:
                    WORD_CACHE['dictionary'] = {}
                WORD_CACHE['dictionary'][word_lower] = None
                CACHE_DIRTY = True  # 标记缓存已更改
                return None
            
            elif response.status_code == 429:
                # API 限流，等待后重试
                wait_time = (attempt + 1) * 2  # 指数退避
                logger.warning(f"API 限流，等待 {wait_time} 秒后重试...")
                time.sleep(wait_time)
                continue
            
            else:
                # 其他错误状态码
                logger.warning(f"API 请求失败: 状态码 {response.status_code}")
                if attempt < max_retries - 1:
                    wait_time = (attempt + 1) * 1
                    time.sleep(wait_time)
                else:
                    return None
        
        except requests.exceptions.Timeout:
            logger.warning(f"API 请求超时: {word}")
            if attempt < max_retries - 1:
                wait_time = (attempt + 1) * 1
                time.sleep(wait_time)
            else:
                return None
        
        except requests.exceptions.ConnectionError:
            logger.warning(f"API 连接错误: {word}")
            if attempt < max_retries - 1:
                wait_time = (attempt + 1) * 1
                time.sleep(wait_time)
            else:
                return None
        
        except requests.exceptions.RequestException as e:
            logger.warning(f"API 请求异常: {word}, {e}")
            if attempt < max_retries - 1:
                wait_time = (attempt + 1) * 1
                time.sleep(wait_time)
            else:
                return None
        
        except Exception as e:
            logger.warning(f"未知错误: {word}, {e}")
            return None
        
        # 请求间隔控制（避免请求过快）
        if attempt < max_retries - 1:
            time.sleep(API_REQUEST_INTERVAL)
    
    return None

def extract_phonetic(dict_info: Optional[Dict]) -> Optional[str]:
    """
    从字典信息中提取音标
    
    Args:
        dict_info: 字典信息（从 Free Dictionary API 获取）
    
    Returns:
        音标字符串（IPA 格式），如果不可用返回 None
    """
    if not dict_info:
        return None
    
    phonetics = dict_info.get('phonetics', [])
    if not phonetics:
        return None
    
    # 优先获取有文本的音标
    for ph in phonetics:
        text = ph.get('text', '')
        if text:
            # 清理音标格式，保留 IPA 格式
            text = text.strip()
            # 如果包含斜杠，保留（这是 IPA 的标准格式）
            if text.startswith('/') and text.endswith('/'):
                return text
            # 否则添加斜杠
            elif not text.startswith('/'):
                return f"/{text}/"
            else:
                return text
    
    return None

def extract_examples(dict_info: Optional[Dict], max_examples: int = 3) -> List[str]:
    """
    从字典信息中提取例句
    
    Args:
        dict_info: 字典信息（从 Free Dictionary API 获取）
        max_examples: 最大例句数量（默认 3）
    
    Returns:
        例句列表，如果不可用返回空列表
    """
    if not dict_info:
        return []
    
    examples = []
    meanings = dict_info.get('meanings', [])
    
    for meaning in meanings:
        definitions = meaning.get('definitions', [])
        for def_item in definitions:
            example = def_item.get('example', '')
            if example and example.strip():
                example = example.strip()
                # 去重
                if example not in examples:
                    examples.append(example)
                    if len(examples) >= max_examples:
                        return examples
    
    return examples

def get_word_info_extended(word: str, show_progress: bool = False) -> Tuple[Optional[str], Optional[List[str]], Optional[str], Optional[List[str]], Optional[Dict[str, List[str]]]]:
    """
    获取完整的单词信息（词性、释义、音标、例句）
    
    优化功能：
    - 优先使用缓存
    - 支持批量处理
    - 优化 API 请求性能
    - 完善的错误处理
    - 支持按词性分组的含义
    
    Args:
        word: 单词
        show_progress: 是否显示进度（默认 False）
    
    Returns:
        Tuple[pos_str, meanings_list, phonetic, examples_list, pos_meanings_dict]
        - pos_str: 词性字符串（如 "n., v."），如果不可用返回 None
        - meanings_list: 释义列表（所有词性的含义合并），如果不可用返回 None
        - phonetic: 音标字符串（IPA 格式），如果不可用返回 None
        - examples_list: 例句列表，如果不可用返回 None
        - pos_meanings_dict: 按词性分组的含义字典，格式为 {"n.": ["含义1", "含义2"], "v.": ["含义3"]}，如果不可用返回 None
    """
    # 加载缓存
    load_cache()
    
    # 检查是否在缓存中（快速路径）
    word_lower = word.lower()
    cached_dict_info = None
    if 'dictionary' in WORD_CACHE and word_lower in WORD_CACHE['dictionary']:
        cached_dict_info = WORD_CACHE['dictionary'][word_lower]
        if cached_dict_info is None:
            # 缓存为 None 表示之前请求过但不存在，直接返回
            return None, None, None, None, None
    
    # 尝试从现有脚本获取词性和释义
    pos_str = None
    meanings_list = None
    pos_meanings_dict = {}  # 按词性分组的含义字典
    
    try:
        # 添加 docs 目录到路径
        docs_dir = os.path.join(os.path.dirname(os.path.dirname(__file__)), 'docs')
        if docs_dir not in sys.path:
            sys.path.insert(0, docs_dir)
        
        from generate_word_stats import get_word_info, ensure_nltk_data
        ensure_nltk_data()
        pos_str, meanings_str = get_word_info(word)
        
        if pos_str:
            # 转换为列表并清理
            pos_list = [p.strip() for p in pos_str.split(",") if p.strip()]
            if pos_list:
                pos_str = ", ".join(pos_list)
            else:
                pos_str = None
        
        if meanings_str:
            # 转换为列表并清理
            meanings_list = [m.strip() for m in meanings_str.split(";") if m.strip()]
            if not meanings_list:
                meanings_list = None
            # 注意：NLTK 返回的格式是 "含义1; 含义2"，没有按词性分组
            # 所以这里暂时将所有含义分配给所有词性（后续会被 API 数据覆盖）
            if pos_str and meanings_list:
                pos_list = [p.strip() for p in pos_str.split(",") if p.strip()]
                for pos in pos_list:
                    if pos not in pos_meanings_dict:
                        pos_meanings_dict[pos] = []
                    # 将含义平均分配给各个词性（简单策略）
                    meanings_per_pos = len(meanings_list) // len(pos_list) if pos_list else 0
                    start_idx = pos_list.index(pos) * meanings_per_pos
                    end_idx = start_idx + meanings_per_pos if pos != pos_list[-1] else len(meanings_list)
                    pos_meanings_dict[pos].extend(meanings_list[start_idx:end_idx])
    except Exception as e:
        logger.debug(f"获取 NLTK 词性失败: {word}, {e}")
    
    # 从 Free Dictionary API 获取音标和例句（如果不在缓存中）
    if cached_dict_info is not None:
        dict_info = cached_dict_info
    else:
        if show_progress:
            print(f"  正在获取 '{word}' 的详细信息...", end='\r', flush=True)
        dict_info = get_free_dictionary_info(word)
        if show_progress:
            print(f"  已获取 '{word}' 的详细信息" + " " * 20, flush=True)  # 清除行尾
    
    phonetic = extract_phonetic(dict_info)
    examples = extract_examples(dict_info, max_examples=3)
    
    # 如果 API 提供了词性，优先使用 API 的词性（更准确）
    meanings_api = []
    if dict_info:
        meanings_api = dict_info.get('meanings', [])
        if meanings_api:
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
            pos_set = set()
            # 重新构建 pos_meanings_dict（优先使用 API 数据）
            pos_meanings_dict = {}
            
            # 初始化翻译函数（只执行一次）
            init_translation()
            
            # 按词性分组提取含义
            for meaning in meanings_api:
                pos_api = meaning.get('partOfSpeech', '').lower()
                if pos_api in pos_map:
                    pos_short = pos_map[pos_api]
                    pos_set.add(pos_short)
                    
                    # 提取该词性的所有定义
                    definitions = meaning.get('definitions', [])
                    pos_meanings = []
                    
                    for def_item in definitions[:3]:  # 每个词性最多取3个定义
                        definition = def_item.get('definition', '')
                        if definition:
                            # 尝试翻译（优先使用缓存）
                            chinese_def = None
                            translation_success = False
                            
                            # 优先尝试使用导入的翻译函数（使用全局变量）
                            if FETCH_ONLINE_TRANSLATION_FUNC:
                                try:
                                    # 检查缓存
                                    cache_key = definition[:50]
                                    if cache_key in TRANSLATION_CACHE:
                                        chinese_def = TRANSLATION_CACHE[cache_key]
                                    else:
                                        chinese_def = FETCH_ONLINE_TRANSLATION_FUNC(cache_key)
                                        if chinese_def:
                                            TRANSLATION_CACHE[cache_key] = chinese_def
                                    
                                    if chinese_def and chinese_def.strip():
                                        translation_success = True
                                except Exception as e:
                                    logger.debug(f"使用导入的翻译函数失败: {word}, {e}")
                            
                            # 如果导入的翻译函数不可用或失败，直接使用 deep_translator
                            if not translation_success:
                                try:
                                    # 检查缓存
                                    cache_key = definition[:50]
                                    if cache_key in TRANSLATION_CACHE:
                                        chinese_def = TRANSLATION_CACHE[cache_key]
                                        translation_success = True
                                    else:
                                        from deep_translator import GoogleTranslator
                                        translator = GoogleTranslator(source='auto', target='zh-CN')
                                        # 减少延迟以提高速度（从 0.1 秒降到 0.02 秒，API 通常可以承受）
                                        time.sleep(0.02)
                                        chinese_def = translator.translate(cache_key)
                                        if chinese_def and chinese_def.strip():
                                            TRANSLATION_CACHE[cache_key] = chinese_def
                                            translation_success = True
                                except ImportError as e:
                                    logger.warning(f"deep_translator 模块未安装，无法翻译: {word}, {e}")
                                except Exception as e:
                                    logger.debug(f"翻译失败: {word}, {definition[:30]}..., {e}")
                            
                            # 只有翻译成功才添加中文翻译
                            if translation_success and chinese_def and chinese_def.strip() and chinese_def not in pos_meanings:
                                pos_meanings.append(chinese_def)
                            # 如果翻译失败，不添加任何内容（避免混入英文）
                    
                    if pos_meanings:
                        pos_meanings_dict[pos_short] = pos_meanings
            
            if pos_set:
                pos_str = ", ".join(sorted(pos_set))
            
            # 合并所有词性的含义到 meanings_list（用于向后兼容）
            if meanings_list is None:
                meanings_list = []
            for pos, meanings in pos_meanings_dict.items():
                for meaning in meanings:
                    if meaning not in meanings_list:
                        meanings_list.append(meaning)
                        if len(meanings_list) >= 5:
                            break
                if len(meanings_list) >= 5:
                    break
            
            if not meanings_list:
                meanings_list = None
    
    # 如果 pos_meanings_dict 为空，返回 None
    if not pos_meanings_dict:
        pos_meanings_dict = None
    
    return pos_str, meanings_list, phonetic, examples if examples else None, pos_meanings_dict


def get_word_info_batch(words: List[str], progress_callback=None) -> Dict[str, Tuple[Optional[str], Optional[List[str]], Optional[str], Optional[List[str]], Optional[Dict[str, List[str]]]]]:
    """
    批量获取单词信息（优化性能）
    
    Args:
        words: 单词列表
        progress_callback: 进度回调函数（可选）
    
    Returns:
        字典：{word: (pos_str, meanings_list, phonetic, examples_list, pos_meanings_dict)}
    """
    load_cache()
    results = {}
    total = len(words)
    
    for i, word in enumerate(words, 1):
        try:
            results[word] = get_word_info_extended(word)
            if progress_callback:
                progress_callback(i, total, word)
        except Exception as e:
            logger.warning(f"处理单词失败: {word}, {e}")
            results[word] = (None, None, None, None, None)
        
        # 批量保存缓存（每 CACHE_SAVE_INTERVAL 个单词保存一次，减少磁盘写入）
        if i % CACHE_SAVE_INTERVAL == 0:
            save_cache()
    
    # 最后保存缓存（确保所有更改都已保存）
    save_cache(force=True)
    
    return results

