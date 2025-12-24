# 数据生成脚本架构设计文档

本文档定义了新的数据生成脚本架构，基于 Task 2.1 的脚本分析结果和 Phase 1 的数据格式规范，为后续模块实现提供清晰的架构蓝图。

**版本**: 1.0  
**创建日期**: 2024-01-15  
**基于**: Task 2.1 脚本分析、JSON 数据格式规范、标签体系设计规范

---

## 1. 架构概述

### 1.1 设计目标

- **模块化设计**：将功能拆分为独立模块，便于维护和扩展
- **代码复用**：最大化复用现有脚本中已验证的代码逻辑
- **格式规范**：严格遵循 JSON 数据格式规范和标签体系规范
- **性能优化**：考虑翻译缓存、批量处理等性能优化策略
- **可扩展性**：支持未来功能扩展和标签类型扩展

### 1.2 架构原则

1. **单一职责**：每个模块只负责一个明确的功能领域
2. **接口清晰**：模块之间通过明确的接口进行交互
3. **数据驱动**：数据流清晰，格式转换明确
4. **类型安全**：使用 Python 类型提示确保接口规范

---

## 2. 模块结构

### 2.1 模块划分

新架构分为以下四个核心模块：

```
data_generator/
├── tag_extractor.py      # 标签提取模块（新增）
├── word_processor.py     # 单词处理模块（重构）
├── json_generator.py     # JSON 生成模块（重构）
└── main.py              # 主程序模块（重构）
```

### 2.2 模块职责

| 模块 | 职责 | 主要功能 |
|------|------|---------|
| **tag_extractor.py** | 标签提取 | 从文件名提取年份、题型等标签信息 |
| **word_processor.py** | 单词处理 | 单词统计、排除词过滤、词性提取、翻译获取 |
| **json_generator.py** | JSON 生成 | 数据格式化、元数据生成、JSON 序列化 |
| **main.py** | 主程序 | 命令行参数解析、文件处理流程、模块协调 |

### 2.3 模块依赖关系

```
main.py
  ├── tag_extractor.py
  ├── word_processor.py
  └── json_generator.py

word_processor.py
  └── (复用现有代码：count_words_in_text, load_excluded_words, get_word_info, 翻译缓存)

json_generator.py
  └── (依赖 word_processor.py 的输出数据格式)
```

---

## 3. 数据流设计

### 3.1 完整数据流

```
输入: Markdown 文件（data/raw/exams/*.md）
  ↓
[1] 文件读取
  ↓
[2] 标签提取（tag_extractor.py）
  ├── 输入: 文件名、文件路径
  ├── 处理: 提取年份、推断题型
  └── 输出: 标签字典（符合 tag_system_design.md 规范）
  ↓
[3] 单词统计（word_processor.py）
  ├── 输入: 文件内容、排除词库
  ├── 处理: 单词提取、频率统计、排除词过滤
  └── 输出: Counter 对象
  ↓
[4] 词性提取（word_processor.py，可选）
  ├── 输入: 单词列表
  ├── 处理: NLTK 词性提取、WordNet 中文释义
  └── 输出: 词性和释义信息
  ↓
[5] 翻译获取（word_processor.py，可选）
  ├── 输入: 单词列表
  ├── 处理: 翻译缓存检查、在线翻译（如需要）
  └── 输出: 翻译信息
  ↓
[6] 数据模型转换（word_processor.py）
  ├── 输入: Counter 对象、标签字典、词性/翻译信息
  ├── 处理: 转换为符合 JSON 格式的单词对象列表
  └── 输出: 单词对象列表
  ↓
[7] 元数据生成（json_generator.py）
  ├── 输入: 单词对象列表、标签字典
  ├── 处理: 生成 generated_at、total_words、tag_schema
  └── 输出: metadata 对象
  ↓
[8] JSON 序列化（json_generator.py）
  ├── 输入: 单词对象列表、metadata 对象
  ├── 处理: JSON 序列化、格式化
  └── 输出: JSON 字符串
  ↓
[9] 文件输出（json_generator.py）
  ├── 输入: JSON 字符串、输出路径
  └── 输出: JSON 文件（符合 data_format_specification.md）
```

### 3.2 数据格式转换

#### 阶段 1: 原始数据
- **输入格式**: Markdown 文本文件
- **数据结构**: 纯文本字符串

#### 阶段 2: 标签提取后
- **数据结构**: 
  ```python
  tags = {
      "year": [2018],
      "question_type": ["reading"]
  }
  ```

#### 阶段 3: 单词统计后
- **数据结构**: 
  ```python
  counter = Counter({"energy": 18, "digital": 11, ...})
  ```

#### 阶段 4: 数据模型转换后
- **数据结构**: 
  ```python
  words = [
      {
          "word": "energy",
          "frequency": 18,
          "tags": {"year": [2018], "question_type": ["reading"]},
          "pos": ["n."],
          "meanings": ["能量"],
          "is_mastered": False
      },
      ...
  ]
  ```

#### 阶段 5: JSON 输出
- **输出格式**: JSON 文件
- **数据结构**: 符合 `data_format_specification.md` 的完整 JSON 结构

---

## 4. 模块接口规范

### 4.1 tag_extractor.py 接口

#### 4.1.1 核心函数

```python
from typing import Dict, List, Optional

def extract_tags_from_filename(filename: str) -> Dict[str, any]:
    """
    从文件名提取标签信息
    
    Args:
        filename: 文件名（如 "2018.md" 或 "2018_2019.md"）
    
    Returns:
        dict: 标签对象，格式如：
        {
            "year": [2018],
            "question_type": ["reading"]
        }
    
    Examples:
        >>> extract_tags_from_filename("2018.md")
        {"year": [2018], "question_type": ["reading"]}
        >>> extract_tags_from_filename("2018_2019.md")
        {"year": [2018, 2019], "question_type": ["reading"]}
    """
    pass

def extract_tags_from_content(content: str, filename: str) -> Dict[str, any]:
    """
    从文件内容推断标签信息（可选，用于题型推断）
    
    Args:
        content: 文件内容
        filename: 文件名
    
    Returns:
        dict: 标签对象，可能包含从内容推断的题型信息
    """
    pass

def validate_tags(tags: Dict[str, any], tag_schema: Optional[Dict] = None) -> bool:
    """
    验证标签是否符合规范
    
    Args:
        tags: 标签对象
        tag_schema: 标签模式定义（可选，用于验证）
    
    Returns:
        bool: 是否有效
    
    Raises:
        ValueError: 如果标签值不符合规范
    """
    pass

def get_default_tag_schema() -> Dict[str, Dict]:
    """
    获取默认标签模式定义
    
    Returns:
        dict: 默认 tag_schema 对象，符合 data_format_specification.md
    """
    pass
```

#### 4.1.2 数据结构

```python
from typing import TypedDict, List, Union

class TagsDict(TypedDict, total=False):
    """标签字典类型定义"""
    year: List[int]
    question_type: List[str]
    difficulty: List[str]
    is_high_frequency: bool
```

### 4.2 word_processor.py 接口

#### 4.2.1 核心函数

```python
from typing import Counter, Set, List, Dict, Optional, Tuple
from collections import Counter

def count_words_in_text(text: str, excluded_words: Optional[Set[str]] = None) -> Counter[str]:
    """
    统计文本中的单词频率（复用现有代码）
    
    Args:
        text: 文本内容
        excluded_words: 排除词集合（可选）
    
    Returns:
        Counter: 单词频率计数器
    
    Note:
        此函数直接复用 generate_word_stats.py 中的实现
    """
    pass

def load_excluded_words(excluded_words_file: Optional[str] = None) -> Set[str]:
    """
    加载排除词库（复用现有代码）
    
    Args:
        excluded_words_file: 排除词库文件路径（可选，默认使用 data/raw/exams/excluded_words.json）
    
    Returns:
        set: 排除词集合
    
    Note:
        此函数直接复用 generate_word_stats.py 中的实现
    """
    pass

def ensure_nltk_data() -> None:
    """
    确保 NLTK 数据已下载（复用现有代码）
    
    Note:
        此函数直接复用 generate_word_stats.py 中的实现
    """
    pass

def get_word_info(word: str) -> Tuple[Optional[str], Optional[str]]:
    """
    获取单词的词性和中文释义（复用现有代码）
    
    Args:
        word: 单词
    
    Returns:
        tuple: (词性字符串, 中文释义字符串)
        词性格式: "n., adj." (多个词性用 ", " 分隔)
        释义格式: "能量; 活力" (多个释义用 "; " 分隔)
    
    Note:
        此函数直接复用 generate_word_stats.py 中的实现
    """
    pass

def convert_counter_to_word_objects(
    counter: Counter[str],
    tags: Dict[str, any],
    get_word_info_func: Optional[callable] = None,
    enable_pos: bool = True,
    enable_meanings: bool = True
) -> List[Dict[str, any]]:
    """
    将 Counter 对象转换为符合 JSON 格式的单词对象列表
    
    Args:
        counter: Counter 对象，包含单词频率
        tags: 标签对象（从文件名提取）
        get_word_info_func: 可选的词性提取函数（默认使用 get_word_info）
        enable_pos: 是否提取词性（默认 True）
        enable_meanings: 是否提取释义（默认 True）
    
    Returns:
        list: 单词对象列表，每个对象包含：
        {
            "word": str,
            "frequency": int,
            "tags": dict,
            "pos": List[str] (可选),
            "meanings": List[str] (可选),
            "is_mastered": bool
        }
    """
    pass

def process_text_to_words(
    text: str,
    tags: Dict[str, any],
    excluded_words: Optional[Set[str]] = None,
    enable_pos: bool = True,
    enable_meanings: bool = True
) -> List[Dict[str, any]]:
    """
    处理文本，返回单词对象列表（完整流程）
    
    Args:
        text: 文本内容
        tags: 标签对象
        excluded_words: 排除词集合（可选）
        enable_pos: 是否提取词性（默认 True）
        enable_meanings: 是否提取释义（默认 True）
    
    Returns:
        list: 单词对象列表
    """
    pass
```

#### 4.2.2 翻译缓存接口

```python
from typing import Dict

class TranslationCache:
    """翻译缓存管理类（重构现有缓存机制）"""
    
    def __init__(self, cache_file: str = "translation_cache.json"):
        """
        初始化翻译缓存
        
        Args:
            cache_file: 缓存文件路径
        """
        pass
    
    def load(self) -> None:
        """加载缓存"""
        pass
    
    def save(self) -> None:
        """保存缓存"""
        pass
    
    def get(self, word: str) -> Optional[str]:
        """
        获取翻译（优先从缓存）
        
        Args:
            word: 单词
        
        Returns:
            str: 翻译结果，如果不存在返回 None
        """
        pass
    
    def fetch_online(self, word: str) -> Optional[str]:
        """
        在线获取翻译并缓存
        
        Args:
            word: 单词
        
        Returns:
            str: 翻译结果，如果失败返回 None
        """
        pass
```

#### 4.2.3 数据结构

```python
from typing import TypedDict, List, Optional

class WordObject(TypedDict, total=False):
    """单词对象类型定义"""
    word: str
    frequency: int
    tags: Dict[str, any]
    pos: List[str]
    meanings: List[str]
    phonetic: str
    examples: List[str]
    is_mastered: bool
```

### 4.3 json_generator.py 接口

#### 4.3.1 核心函数

```python
from typing import List, Dict, Any
from datetime import datetime

def generate_metadata(
    total_words: int,
    tags: Dict[str, any],
    tag_schema_config: Optional[Dict] = None
) -> Dict[str, Any]:
    """
    生成 metadata 对象
    
    Args:
        total_words: 单词总数（必须等于 words 数组长度）
        tags: 标签对象（用于生成 tag_schema）
        tag_schema_config: 标签模式配置（可选，默认使用 get_default_tag_schema）
    
    Returns:
        dict: metadata 对象，包含：
        {
            "generated_at": str (ISO 8601 格式),
            "total_words": int,
            "tag_schema": dict
        }
    """
    pass

def generate_json_output(
    words: List[Dict[str, Any]],
    metadata: Dict[str, Any],
    output_path: str,
    indent: int = 2
) -> None:
    """
    生成符合 JSON 格式规范的输出文件
    
    Args:
        words: 单词对象列表
        metadata: 元数据对象
        output_path: 输出文件路径
        indent: JSON 缩进（默认 2）
    
    Raises:
        ValueError: 如果 total_words 不等于 words 数组长度
        IOError: 如果文件写入失败
    """
    pass

def validate_json_structure(data: Dict[str, Any]) -> bool:
    """
    验证 JSON 结构是否符合规范
    
    Args:
        data: JSON 数据对象
    
    Returns:
        bool: 是否有效
    
    Raises:
        ValueError: 如果结构不符合规范
    """
    pass

def get_default_tag_schema() -> Dict[str, Dict]:
    """
    获取默认标签模式定义（与 tag_extractor.py 中的函数相同）
    
    Returns:
        dict: 默认 tag_schema 对象
    """
    pass
```

#### 4.3.2 数据结构

```python
from typing import TypedDict, List, Dict, Any

class MetadataObject(TypedDict):
    """Metadata 对象类型定义"""
    generated_at: str
    total_words: int
    tag_schema: Dict[str, Dict]

class JsonOutput(TypedDict):
    """JSON 输出根结构类型定义"""
    words: List[Dict[str, Any]]
    metadata: MetadataObject
```

### 4.4 main.py 接口

#### 4.4.1 核心函数

```python
from typing import List, Optional
import argparse

def parse_arguments() -> argparse.Namespace:
    """
    解析命令行参数
    
    Returns:
        argparse.Namespace: 解析后的参数对象
    
    Arguments:
        --input: 输入文件或目录路径（必需）
        --output: 输出目录路径（可选，默认与输入相同）
        --excluded-words: 排除词库文件路径（可选）
        --enable-pos: 是否提取词性（默认 True）
        --enable-meanings: 是否提取释义（默认 True）
        --batch: 批量处理模式（处理目录中的所有文件）
    """
    pass

def process_single_file(
    input_path: str,
    output_path: Optional[str] = None,
    excluded_words_file: Optional[str] = None,
    enable_pos: bool = True,
    enable_meanings: bool = True
) -> None:
    """
    处理单个文件
    
    Args:
        input_path: 输入文件路径
        output_path: 输出文件路径（可选，默认自动生成）
        excluded_words_file: 排除词库文件路径（可选）
        enable_pos: 是否提取词性（默认 True）
        enable_meanings: 是否提取释义（默认 True）
    
    Raises:
        FileNotFoundError: 如果输入文件不存在
        IOError: 如果文件读取或写入失败
    """
    pass

def process_directory(
    input_dir: str,
    output_dir: Optional[str] = None,
    excluded_words_file: Optional[str] = None,
    enable_pos: bool = True,
    enable_meanings: bool = True
) -> None:
    """
    批量处理目录中的所有 Markdown 文件
    
    Args:
        input_dir: 输入目录路径
        output_dir: 输出目录路径（可选，默认与输入相同）
        excluded_words_file: 排除词库文件路径（可选）
        enable_pos: 是否提取词性（默认 True）
        enable_meanings: 是否提取释义（默认 True）
    """
    pass

def main() -> None:
    """
    主程序入口
    """
    pass
```

---

## 5. 数据结构定义

### 5.1 标签对象（TagsDict）

```python
from typing import TypedDict, List

class TagsDict(TypedDict, total=False):
    """标签字典类型定义"""
    year: List[int]                    # 年份数组，如 [2018, 2019]
    question_type: List[str]            # 题型数组，如 ["reading", "translation"]
    difficulty: List[str]              # 难度数组，如 ["easy", "medium", "hard"]
    is_high_frequency: bool            # 高频词标记
```

### 5.2 单词对象（WordObject）

```python
from typing import TypedDict, List, Dict, Any

class WordObject(TypedDict, total=False):
    """单词对象类型定义"""
    word: str                           # 必需：单词（小写）
    frequency: int                      # 必需：频率
    tags: Dict[str, Any]                # 必需：标签对象
    pos: List[str]                      # 可选：词性数组
    meanings: List[str]                  # 可选：中文释义数组
    phonetic: str                       # 可选：音标
    examples: List[str]                 # 可选：例句数组
    is_mastered: bool                   # 必需：掌握标记（默认 False）
```

### 5.3 Metadata 对象（MetadataObject）

```python
from typing import TypedDict, Dict

class TagSchemaItem(TypedDict, total=False):
    """标签模式项类型定义"""
    type: str                           # 类型：array, boolean, string, integer
    value_type: str                     # 数组元素类型（当 type 为 array 时）
    description: str                    # 描述
    range: List[int]                    # 数值范围（适用于整数类型）
    enum: List[str]                     # 枚举值列表（适用于字符串类型）
    extensible: bool                    # 是否支持扩展

class MetadataObject(TypedDict):
    """Metadata 对象类型定义"""
    generated_at: str                   # ISO 8601 格式时间戳
    total_words: int                    # 单词总数
    tag_schema: Dict[str, TagSchemaItem] # 标签模式定义
```

### 5.4 JSON 输出根结构（JsonOutput）

```python
from typing import TypedDict, List, Dict, Any

class JsonOutput(TypedDict):
    """JSON 输出根结构类型定义"""
    words: List[Dict[str, Any]]         # 单词对象数组
    metadata: MetadataObject            # 元数据对象
```

---

## 6. 实现计划

### 6.1 模块实现顺序

#### Phase 1: 基础模块（Task 2.3）
1. **tag_extractor.py** - 标签提取模块
   - 实现年份提取逻辑
   - 实现题型推断逻辑
   - 实现标签验证逻辑
   - 依赖：无

#### Phase 2: 核心处理模块（Task 2.4）
2. **word_processor.py** - 单词处理模块
   - 复用现有单词统计逻辑
   - 复用现有排除词库加载
   - 复用现有词性提取逻辑
   - 复用现有翻译缓存机制
   - 实现数据模型转换逻辑
   - 依赖：tag_extractor.py（用于标签验证）

#### Phase 3: 输出模块（Task 2.5）
3. **json_generator.py** - JSON 生成模块
   - 实现元数据生成逻辑
   - 实现 JSON 序列化逻辑
   - 实现文件输出逻辑
   - 实现 JSON 结构验证
   - 依赖：tag_extractor.py（用于 tag_schema 生成）

#### Phase 4: 主程序（Task 2.6）
4. **main.py** - 主程序模块
   - 实现命令行参数解析
   - 实现单文件处理流程
   - 实现批量处理流程
   - 实现错误处理和日志记录
   - 依赖：tag_extractor.py, word_processor.py, json_generator.py

### 6.2 实现依赖关系

```
Task 2.3 (tag_extractor.py)
  ↓
Task 2.4 (word_processor.py) ──┐
  ↓                            │
Task 2.5 (json_generator.py) ──┼──→ Task 2.6 (main.py)
  ↑                            │
  └────────────────────────────┘
```

### 6.3 测试计划

每个模块实现后应进行单元测试：

1. **tag_extractor.py 测试**：
   - 测试年份提取（单个、多个）
   - 测试题型推断
   - 测试标签验证

2. **word_processor.py 测试**：
   - 测试单词统计（复用现有逻辑）
   - 测试排除词过滤
   - 测试数据模型转换

3. **json_generator.py 测试**：
   - 测试元数据生成
   - 测试 JSON 序列化
   - 测试结构验证

4. **main.py 测试**：
   - 测试单文件处理
   - 测试批量处理
   - 测试错误处理

---

## 7. 可复用代码映射

### 7.1 代码复用映射表

| 现有代码位置 | 新模块位置 | 复用方式 |
|------------|-----------|---------|
| `generate_word_stats.py:165-187` (`count_words_in_text`) | `word_processor.py` | 直接复用 |
| `generate_word_stats.py:135-163` (`load_excluded_words`) | `word_processor.py` | 直接复用 |
| `generate_word_stats.py:13-27` (`load_cache`, `save_cache`) | `word_processor.py` (TranslationCache 类) | 重构为类 |
| `generate_word_stats.py:29-42` (`fetch_online_translation`) | `word_processor.py` (TranslationCache 类) | 重构为类 |
| `generate_word_stats.py:51-62` (`ensure_nltk_data`) | `word_processor.py` | 直接复用 |
| `generate_word_stats.py:64-133` (`get_word_info`) | `word_processor.py` | 直接复用 |
| `generate_word_stats.py:189-220` (`generate_markdown_report`) | `json_generator.py` | 重构为 `generate_json_output` |

### 7.2 代码复用说明

#### 直接复用
以下函数可以直接复制到新模块中，无需修改：
- `count_words_in_text()` - 单词统计逻辑
- `load_excluded_words()` - 排除词库加载
- `ensure_nltk_data()` - NLTK 数据检查
- `get_word_info()` - 词性提取

#### 重构复用
以下代码需要重构后使用：
- **翻译缓存机制**：从全局变量改为 `TranslationCache` 类
  - `load_cache()` → `TranslationCache.load()`
  - `save_cache()` → `TranslationCache.save()`
  - `fetch_online_translation()` → `TranslationCache.fetch_online()`

#### 新增功能
以下功能需要全新实现：
- **标签提取**：`tag_extractor.py` 中的所有函数
- **数据模型转换**：`convert_counter_to_word_objects()` 函数
- **元数据生成**：`generate_metadata()` 函数
- **JSON 输出**：`generate_json_output()` 函数

---

## 8. 性能优化考虑

### 8.1 翻译缓存优化

**现状**：现有代码使用全局变量 `TRANS_CACHE` 存储缓存

**优化方案**：
- 重构为 `TranslationCache` 类，支持批量加载和保存
- 在程序启动时加载缓存，结束时保存缓存
- 支持缓存大小限制（避免内存溢出）

### 8.2 批量处理优化

**现状**：现有代码逐个处理文件

**优化方案**：
- 支持批量处理模式，减少重复的初始化操作（如 NLTK 数据检查）
- 对于多个文件，共享翻译缓存，提高缓存命中率
- 考虑并行处理（如果文件数量很大，使用多进程）

### 8.3 词性提取优化

**现状**：现有代码逐个单词提取词性

**优化方案**：
- 考虑批量提取词性（如果 NLTK 支持）
- 对于高频词，优先使用缓存
- 对于低频词，可以延迟提取（按需提取）

### 8.4 内存优化

**现状**：现有代码一次性加载所有数据到内存

**优化方案**：
- 对于大文件，考虑流式处理
- 对于批量处理，考虑分批处理，避免内存溢出
- JSON 输出时，考虑使用流式 JSON 写入（如果文件很大）

---

## 9. 错误处理策略

### 9.1 文件处理错误

- **文件不存在**：抛出 `FileNotFoundError`，提供清晰的错误信息
- **文件读取失败**：捕获 `IOError`，记录错误并跳过该文件
- **文件编码错误**：尝试多种编码（UTF-8, GBK），如果都失败则跳过

### 9.2 数据验证错误

- **标签验证失败**：记录警告，使用默认标签值
- **JSON 结构验证失败**：抛出 `ValueError`，提供详细的错误信息
- **单词数据不完整**：记录警告，跳过不完整的单词对象

### 9.3 外部依赖错误

- **NLTK 数据缺失**：自动下载，如果下载失败则禁用词性提取功能
- **翻译 API 失败**：记录警告，继续处理，不中断流程
- **网络错误**：捕获异常，使用缓存数据，不中断流程

### 9.4 日志记录

- **使用 Python logging 模块**：记录不同级别的日志（INFO, WARNING, ERROR）
- **日志输出**：同时输出到控制台和日志文件
- **错误汇总**：处理完成后，输出错误汇总报告

---

## 10. 扩展性设计

### 10.1 标签类型扩展

架构设计支持通过以下方式扩展标签类型：

1. **在 tag_extractor.py 中添加新的提取逻辑**
2. **在 get_default_tag_schema() 中注册新标签类型**
3. **在数据中使用新标签类型**

无需修改核心代码，只需扩展 `tag_extractor.py` 和 `json_generator.py` 中的相关函数。

### 10.2 数据格式扩展

如果未来需要扩展 JSON 数据格式：

1. **扩展 WordObject 类型定义**：添加新的可选字段
2. **扩展数据模型转换逻辑**：在 `convert_counter_to_word_objects()` 中处理新字段
3. **更新验证逻辑**：在 `validate_json_structure()` 中添加新字段验证

### 10.3 处理流程扩展

如果未来需要添加新的处理步骤：

1. **在 word_processor.py 中添加新函数**
2. **在 main.py 中集成新步骤**
3. **更新数据流文档**

---

## 11. 总结

### 11.1 架构特点

1. **模块化**：清晰的模块划分，职责明确
2. **可复用**：最大化复用现有代码，减少开发工作量
3. **规范性**：严格遵循 JSON 数据格式规范和标签体系规范
4. **可扩展**：支持未来功能扩展和标签类型扩展
5. **性能优化**：考虑了翻译缓存、批量处理等优化策略

### 11.2 实现要点

1. **代码复用**：直接复用单词统计、排除词库加载、词性提取等已验证逻辑
2. **重构优化**：将翻译缓存机制重构为类，提高代码质量
3. **新增功能**：实现标签提取、数据模型转换、JSON 输出等新功能
4. **接口规范**：使用 Python 类型提示，确保接口清晰和类型安全

### 11.3 后续任务

根据实现计划，后续任务将按以下顺序实现各个模块：

- **Task 2.3**：实现 `tag_extractor.py`
- **Task 2.4**：实现 `word_processor.py`
- **Task 2.5**：实现 `json_generator.py`
- **Task 2.6**：实现 `main.py` 并集成所有模块

---

**文档版本**: 1.0  
**创建日期**: 2024-01-15  
**维护者**: Agent_DataGenerator

