# 现有 Python 脚本结构分析

本文档详细分析了现有 Python 脚本的功能、结构和数据流，识别需要保留的核心功能和需要重构的部分，为新的数据生成脚本架构设计提供基础。

**分析日期**: 2024-01-15  
**分析文件**: 
- `scripts/generate_word_stats.py` - 单词统计脚本
- `scripts/word_manager.py` - 单词管理工具

---

## 1. 现有脚本功能清单

### 1.1 generate_word_stats.py 功能模块

#### 核心功能模块

| 功能模块 | 代码位置 | 功能描述 | 实现方式 |
|---------|---------|---------|---------|
| **翻译缓存管理** | 第 13-27 行 | 加载和保存翻译缓存到 JSON 文件 | `load_cache()`, `save_cache()`, 使用全局变量 `TRANS_CACHE` |
| **在线翻译获取** | 第 29-42 行 | 使用 GoogleTranslator 获取中文翻译 | `fetch_online_translation()`, 使用 deep_translator 库 |
| **NLTK 数据检查** | 第 51-62 行 | 确保 NLTK 数据已下载 | `ensure_nltk_data()`, 检查并下载 wordnet, omw-1.4, averaged_perceptron_tagger |
| **词性提取** | 第 64-133 行 | 使用 WordNet 和 NLTK 提取词性和中文释义 | `get_word_info()`, 使用 WordNet synsets, lemmatizer, POS tagging |
| **排除词库加载** | 第 135-163 行 | 从 JSON 文件加载排除词库 | `load_excluded_words()`, 解析 excluded_words.json |
| **单词统计** | 第 165-187 行 | 统计文本中的单词频率 | `count_words_in_text()`, 使用 Counter, 正则表达式提取单词 |
| **Markdown 报告生成** | 第 189-220 行 | 生成 Markdown 格式的统计报告 | `generate_markdown_report()`, 生成表格格式的 Markdown |
| **目录处理** | 第 222-290 行 | 处理目录中的所有 Markdown 文件 | `process_directory()`, 遍历文件, 生成单个和总报告 |

#### 数据流

```
输入: Markdown 文件（data/raw/exams/*.md）
  ↓
1. 加载排除词库（excluded_words.json）
  ↓
2. 加载翻译缓存（translation_cache.json）
  ↓
3. 读取 Markdown 文件内容
  ↓
4. 统计单词频率（count_words_in_text）
  ↓
5. 提取词性和翻译（get_word_info，可选）
  ↓
6. 生成 Markdown 报告（generate_markdown_report）
  ↓
输出: *_word_stats.md 文件
```

### 1.2 word_manager.py 功能模块

#### 核心功能模块

| 功能模块 | 代码位置 | 功能描述 | 实现方式 |
|---------|---------|---------|---------|
| **颜色输出支持** | 第 16-56 行 | ANSI 颜色代码和打印函数 | `Colors` 类, `print_header()`, `print_success()` 等 |
| **排除词库加载** | 第 60-78 行 | 加载排除词库（与 generate_word_stats.py 相同逻辑） | `load_excluded_words()`, 返回 excluded_words 和 data |
| **单词统计** | 第 80-88 行 | 统计文本中的单词（与 generate_word_stats.py 相同逻辑） | `count_words_in_text()`, 使用 Counter |
| **Markdown 报告生成** | 第 90-113 行 | 生成简化的 Markdown 报告 | `generate_markdown_report()`, 简化版本，不包含词性和翻译 |
| **排除词库查看** | 第 117-149 行 | 显示排除词库内容 | `show_excluded_words()`, 按类别显示 |
| **单文件统计生成** | 第 151-216 行 | 重新生成单个文件的统计 | `regenerate_single_file()`, 交互式选择文件 |
| **批量文件统计生成** | 第 218-269 行 | 重新生成所有文件的统计 | `regenerate_all_files()`, 批量处理 |
| **统计审计** | 第 271-395 行 | 审计单词统计的准确性 | `audit_word_stats()`, 对比实际和记录的统计 |
| **统计摘要查看** | 第 397-434 行 | 查看所有统计文件的摘要 | `view_statistics_summary()`, 提取并显示摘要信息 |
| **环境信息显示** | 第 457-498 行 | 显示 Python 环境和包信息 | `show_environment_info()`, 检查虚拟环境和包 |
| **主菜单** | 第 500-561 行 | 交互式主菜单 | `show_main_menu()`, `main()`, 循环菜单 |

#### 数据流

```
用户交互（菜单选择）
  ↓
选择功能（1-6）
  ↓
执行对应功能模块
  ↓
输出结果（Markdown 文件或控制台输出）
```

---

## 2. 数据流分析

### 2.1 generate_word_stats.py 完整数据流

```
输入阶段:
├── Markdown 文件（data/raw/exams/*.md）
├── excluded_words.json（排除词库）
└── translation_cache.json（翻译缓存）

处理阶段:
├── 文件扫描（glob.glob）
├── 文件过滤（排除 *_word_stats.md）
├── 文本读取（UTF-8 编码）
├── 单词提取（正则表达式 r'\b[a-z]+\b'）
├── 单词统计（Counter）
├── 排除词过滤（如果启用）
├── 词性提取（NLTK WordNet，可选）
├── 翻译获取（WordNet 中文或在线翻译，可选）
└── 缓存更新（翻译缓存）

输出阶段:
├── 单个文件报告（*_word_stats.md）
└── 总报告（total_word_stats.md）
```

### 2.2 word_manager.py 数据流

```
用户输入（菜单选择）
  ↓
功能路由
  ↓
├── 排除词库查看 → 读取 excluded_words.json → 显示
├── 单文件统计 → 读取文件 → 统计 → 生成 Markdown
├── 批量统计 → 遍历文件 → 统计 → 生成 Markdown
├── 统计审计 → 读取文件和统计文件 → 对比 → 显示差异
├── 统计摘要 → 读取统计文件 → 提取信息 → 显示
└── 环境信息 → 检查系统 → 显示信息
```

### 2.3 数据格式转换需求

**当前输出格式（Markdown）**:
```markdown
# 2018.md 单词频率统计

**总单词数**: 1111
**唯一单词数**: 700

| 排名 | 单词 | 次数 | 词性 | 中文释义 |
| --- | --- | --- | --- | --- |
| 1 | energy | 18 | n. | 能量 |
```

**目标输出格式（JSON）**:
```json
{
  "words": [
    {
      "word": "energy",
      "frequency": 18,
      "tags": {
        "year": [2018],
        "question_type": ["reading"]
      },
      "pos": ["n."],
      "meanings": ["能量"],
      "is_mastered": false
    }
  ],
  "metadata": {
    "generated_at": "2024-01-15T10:30:00Z",
    "total_words": 700,
    "tag_schema": {...}
  }
}
```

---

## 3. 需要保留的功能列表

### 3.1 单词统计 Counter 逻辑

**代码位置**: 
- `generate_word_stats.py` 第 165-187 行（`count_words_in_text()`）
- `word_manager.py` 第 80-88 行（`count_words_in_text()`）

**功能描述**: 
- 使用正则表达式 `r'\b[a-z]+\b'` 提取单词
- 转换为小写
- 使用 `Counter` 统计频率
- 支持排除词过滤

**保留理由**: 
- 这是核心的单词统计逻辑
- 已经过验证，工作正常
- 需要在新架构中保留

**可复用代码**:
```python
def count_words_in_text(text, excluded_words=None):
    text = text.lower()
    words = re.findall(r'\b[a-z]+\b', text)
    counter = Counter(words)
    if excluded_words:
        counter = Counter({word: count for word, count in counter.items() 
                          if word not in excluded_words})
    return counter
```

### 3.2 排除词库 JSON 加载

**代码位置**: 
- `generate_word_stats.py` 第 135-163 行（`load_excluded_words()`）
- `word_manager.py` 第 60-78 行（`load_excluded_words()`）

**功能描述**: 
- 从 `excluded_words.json` 加载排除词库
- 解析 JSON 结构（categories）
- 提取所有类别的单词到集合
- 返回排除单词集合

**保留理由**: 
- 排除词库机制已经建立
- JSON 格式已经定义
- 需要在新架构中保留

**可复用代码**:
```python
def load_excluded_words(excluded_words_file=None):
    excluded_words = set()
    if excluded_words_file is None:
        current_dir = os.path.dirname(os.path.abspath(__file__))
        excluded_words_file = os.path.join(current_dir, "english", "excluded_words.json")
    
    if os.path.exists(excluded_words_file):
        with open(excluded_words_file, 'r', encoding='utf-8') as f:
            data = json.load(f)
        for category, info in data.get('categories', {}).items():
            words = [w.lower() for w in info.get('words', [])]
            excluded_words.update(words)
    return excluded_words
```

### 3.3 翻译缓存 JSON 机制

**代码位置**: 
- `generate_word_stats.py` 第 13-27 行（`load_cache()`, `save_cache()`）
- `generate_word_stats.py` 第 29-42 行（`fetch_online_translation()`）

**功能描述**: 
- 加载翻译缓存从 `translation_cache.json`
- 保存翻译缓存到 JSON 文件
- 在获取翻译前检查缓存
- 使用全局变量 `TRANS_CACHE` 存储缓存

**保留理由**: 
- 翻译缓存机制可以减少 API 调用
- 提高处理速度
- 需要在新架构中保留

**可复用代码**:
```python
CACHE_FILE = "translation_cache.json"
TRANS_CACHE = {}

def load_cache():
    global TRANS_CACHE
    if os.path.exists(CACHE_FILE):
        try:
            with open(CACHE_FILE, 'r', encoding='utf-8') as f:
                TRANS_CACHE = json.load(f)
        except:
            TRANS_CACHE = {}

def save_cache():
    with open(CACHE_FILE, 'w', encoding='utf-8') as f:
        json.dump(TRANS_CACHE, f, ensure_ascii=False, indent=2)

def fetch_online_translation(word):
    if word in TRANS_CACHE:
        return TRANS_CACHE[word]
    try:
        translator = GoogleTranslator(source='auto', target='zh-CN')
        res = translator.translate(word)
        if res:
            TRANS_CACHE[word] = res
            return res
        return ""
    except Exception as e:
        return ""
```

### 3.4 NLTK 词性提取功能

**代码位置**: 
- `generate_word_stats.py` 第 51-62 行（`ensure_nltk_data()`）
- `generate_word_stats.py` 第 64-133 行（`get_word_info()`）

**功能描述**: 
- 检查并下载 NLTK 数据
- 使用 WordNet 提取词性
- 使用 WordNet 获取中文释义
- 使用 POS tagging 作为后备
- 使用在线翻译作为最后后备

**保留理由**: 
- 词性提取是 JSON 格式规范中的必需字段
- 中文释义是 JSON 格式规范中的可选字段
- 需要在新架构中保留

**可复用代码**:
```python
def ensure_nltk_data():
    if not NLTK_AVAILABLE:
        return
    try:
        nltk.data.find('corpora/wordnet.zip')
        nltk.data.find('corpora/omw-1.4.zip')
        nltk.data.find('taggers/averaged_perceptron_tagger.zip')
    except LookupError:
        print("Downloading nltk data (this may take a moment)...")
        nltk.download('wordnet', quiet=True)
        nltk.download('omw-1.4', quiet=True)
        nltk.download('averaged_perceptron_tagger', quiet=True)

def get_word_info(word):
    # WordNet 词性提取和中文释义获取逻辑
    # （完整代码见 generate_word_stats.py 第 64-133 行）
```

---

## 4. 需要重构的部分清单

### 4.1 输出格式从 Markdown 改为 JSON

**需要重构的代码位置**:
- `generate_word_stats.py` 第 189-220 行（`generate_markdown_report()`）
- `word_manager.py` 第 90-113 行（`generate_markdown_report()`）

**当前实现**: 
- 生成 Markdown 格式的报告
- 包含标题、统计信息、表格

**重构建议**: 
- 创建新的 `generate_json_output()` 函数
- 按照 `docs/data_format_specification.md` 的格式生成 JSON
- 包含 `words` 数组和 `metadata` 对象
- 每个单词对象包含所有必需和可选字段

**重构后的函数签名**:
```python
def generate_json_output(words_data, metadata, output_path):
    """
    生成符合 JSON 格式规范的输出文件
    
    Args:
        words_data: 单词数据列表，每个元素是一个字典，包含 word, frequency, tags, pos, meanings 等
        metadata: 元数据字典，包含 generated_at, total_words, tag_schema
        output_path: 输出文件路径
    """
    output = {
        "words": words_data,
        "metadata": metadata
    }
    with open(output_path, 'w', encoding='utf-8') as f:
        json.dump(output, f, ensure_ascii=False, indent=2)
```

### 4.2 新增标签提取功能

**需要添加的代码位置**: 
- 在文件处理流程中添加标签提取步骤
- 创建新的 `tag_extractor.py` 模块

**功能需求**: 
- 从文件名提取年份（如 "2018.md" → year: [2018]）
- 从文件名或内容推断题型（默认 "reading"）
- 支持多年份文件（如 "2018_2019.md"）
- 支持通过配置扩展其他题型

**重构建议**: 
- 创建 `data_generator/tag_extractor.py` 模块
- 实现 `extract_tags_from_filename(filename)` 函数
- 实现 `validate_tags(tags)` 函数
- 返回符合 JSON 格式规范的 tags 对象

**新函数签名**:
```python
def extract_tags_from_filename(filename):
    """
    从文件名提取标签
    
    Args:
        filename: 文件名（如 "2018.md"）
    
    Returns:
        dict: 标签对象，如 {"year": [2018], "question_type": ["reading"]}
    """
    # 实现年份提取逻辑
    # 实现题型推断逻辑
    pass

def validate_tags(tags, tag_schema):
    """
    验证标签是否符合规范
    
    Args:
        tags: 标签对象
        tag_schema: 标签模式定义
    
    Returns:
        bool: 是否有效
    """
    # 实现验证逻辑
    pass
```

### 4.3 数据模型转换

**需要重构的代码位置**: 
- `generate_word_stats.py` 第 222-290 行（`process_directory()`）
- 单词数据处理流程

**当前实现**: 
- 使用 Counter 存储单词频率
- 在生成 Markdown 时直接使用 Counter 数据

**重构建议**: 
- 创建数据模型转换函数
- 将 Counter 数据转换为符合 JSON 格式规范的单词对象列表
- 每个单词对象包含：word, frequency, tags, pos, meanings, phonetic, examples, is_mastered

**新函数签名**:
```python
def convert_counter_to_word_objects(counter, tags, get_word_info_func=None):
    """
    将 Counter 对象转换为符合 JSON 格式规范的单词对象列表
    
    Args:
        counter: Counter 对象，包含单词频率
        tags: 标签对象（从文件名提取）
        get_word_info_func: 可选的词性提取函数
    
    Returns:
        list: 单词对象列表
    """
    words = []
    for word, frequency in counter.items():
        word_obj = {
            "word": word,
            "frequency": frequency,
            "tags": tags,
            "is_mastered": False
        }
        
        # 如果提供了词性提取函数，添加 pos 和 meanings
        if get_word_info_func:
            pos, meanings = get_word_info_func(word)
            if pos:
                word_obj["pos"] = pos.split(", ")  # 转换为数组
            if meanings:
                word_obj["meanings"] = meanings.split("; ")  # 转换为数组
        
        words.append(word_obj)
    
    return words
```

### 4.4 元数据生成

**需要添加的代码位置**: 
- 在生成 JSON 输出时添加 metadata 对象生成

**功能需求**: 
- 生成 `generated_at`（ISO 8601 格式）
- 计算 `total_words`（words 数组长度）
- 生成 `tag_schema`（标签模式定义）

**重构建议**: 
- 创建 `generate_metadata()` 函数
- 使用 `datetime` 生成 ISO 8601 格式时间戳
- 根据使用的标签类型生成 tag_schema

**新函数签名**:
```python
def generate_metadata(total_words, tag_schema_config=None):
    """
    生成 metadata 对象
    
    Args:
        total_words: 单词总数
        tag_schema_config: 标签模式配置（可选）
    
    Returns:
        dict: metadata 对象
    """
    from datetime import datetime
    
    metadata = {
        "generated_at": datetime.utcnow().strftime("%Y-%m-%dT%H:%M:%SZ"),
        "total_words": total_words,
        "tag_schema": tag_schema_config or get_default_tag_schema()
    }
    
    return metadata
```

---

## 5. 可复用代码片段

### 5.1 单词统计逻辑

**位置**: `generate_word_stats.py` 第 165-187 行

**代码**:
```python
def count_words_in_text(text, excluded_words=None):
    text = text.lower()
    words = re.findall(r'\b[a-z]+\b', text)
    counter = Counter(words)
    if excluded_words:
        counter = Counter({word: count for word, count in counter.items() 
                          if word not in excluded_words})
    return counter
```

**复用方式**: 直接在新架构中使用

### 5.2 排除词库加载

**位置**: `generate_word_stats.py` 第 135-163 行

**代码**:
```python
def load_excluded_words(excluded_words_file=None):
    excluded_words = set()
    if excluded_words_file is None:
        current_dir = os.path.dirname(os.path.abspath(__file__))
        excluded_words_file = os.path.join(current_dir, "english", "excluded_words.json")
    
    if os.path.exists(excluded_words_file):
        try:
            with open(excluded_words_file, 'r', encoding='utf-8') as f:
                data = json.load(f)
            for category, info in data.get('categories', {}).items():
                words = [w.lower() for w in info.get('words', [])]
                excluded_words.update(words)
        except Exception as e:
            print(f"警告: 无法加载排除词库 {excluded_words_file}: {e}")
    
    return excluded_words
```

**复用方式**: 直接在新架构中使用

### 5.3 翻译缓存机制

**位置**: `generate_word_stats.py` 第 13-42 行

**代码**:
```python
CACHE_FILE = "translation_cache.json"
TRANS_CACHE = {}

def load_cache():
    global TRANS_CACHE
    if os.path.exists(CACHE_FILE):
        try:
            with open(CACHE_FILE, 'r', encoding='utf-8') as f:
                TRANS_CACHE = json.load(f)
        except:
            TRANS_CACHE = {}

def save_cache():
    with open(CACHE_FILE, 'w', encoding='utf-8') as f:
        json.dump(TRANS_CACHE, f, ensure_ascii=False, indent=2)

def fetch_online_translation(word):
    if word in TRANS_CACHE:
        return TRANS_CACHE[word]
    try:
        translator = GoogleTranslator(source='auto', target='zh-CN')
        res = translator.translate(word)
        if res:
            TRANS_CACHE[word] = res
            return res
        return ""
    except Exception as e:
        return ""
```

**复用方式**: 可以重构为类或模块，但逻辑保持不变

### 5.4 NLTK 词性提取

**位置**: `generate_word_stats.py` 第 64-133 行

**代码**: 完整的 `get_word_info()` 函数

**复用方式**: 可以优化性能（批量处理），但核心逻辑保持不变

---

## 6. 架构设计建议

### 6.1 模块化设计

建议将新架构分为以下模块：

1. **word_processor.py**: 单词统计和处理（复用现有逻辑）
2. **tag_extractor.py**: 标签提取（新增）
3. **data_formatter.py**: 数据格式化（重构，从 Markdown 改为 JSON）
4. **translation_service.py**: 翻译服务（重构现有翻译逻辑）
5. **cache_manager.py**: 缓存管理（重构现有缓存逻辑）

### 6.2 数据流设计

```
输入: Markdown 文件
  ↓
1. 标签提取（tag_extractor.py）
  ↓
2. 单词统计（word_processor.py，复用现有逻辑）
  ↓
3. 词性提取（word_processor.py，复用现有逻辑）
  ↓
4. 翻译获取（translation_service.py，复用现有逻辑）
  ↓
5. 数据格式化（data_formatter.py，重构为 JSON）
  ↓
输出: JSON 文件（符合 data_format_specification.md）
```

### 6.3 性能优化建议

1. **批量处理**: 对词性提取和翻译获取进行批量处理，减少 API 调用
2. **缓存优化**: 改进翻译缓存机制，支持批量加载和保存
3. **并行处理**: 对于多个文件，可以考虑并行处理（如果文件数量很大）

---

## 7. 总结

### 7.1 需要保留的核心功能

1. ✅ 单词统计 Counter 逻辑（`count_words_in_text()`）
2. ✅ 排除词库 JSON 加载（`load_excluded_words()`）
3. ✅ 翻译缓存 JSON 机制（`load_cache()`, `save_cache()`, `fetch_online_translation()`）
4. ✅ NLTK 词性提取功能（`get_word_info()`, `ensure_nltk_data()`）

### 7.2 需要重构的部分

1. 🔄 输出格式从 Markdown 改为 JSON（`generate_markdown_report()` → `generate_json_output()`）
2. ➕ 新增标签提取功能（创建 `tag_extractor.py` 模块）
3. 🔄 数据模型转换（Counter → JSON 单词对象列表）
4. ➕ 元数据生成（创建 `generate_metadata()` 函数）

### 7.3 可复用代码

- `count_words_in_text()` - 单词统计逻辑
- `load_excluded_words()` - 排除词库加载
- 翻译缓存机制 - 可以重构为类，但逻辑保持不变
- `get_word_info()` - 词性提取逻辑

---

**文档版本**: 1.0  
**创建日期**: 2024-01-15  
**维护者**: Agent_DataGenerator

