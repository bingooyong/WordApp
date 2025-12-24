# 单词详细翻译生成工具

## 概述

本工具可以从单词统计文件中提取单词，生成包含音标、词性、翻译、常用短语和例句等详细信息的文档。

## 使用方法

```bash
# 在项目根目录激活虚拟环境
source .venv/bin/activate
cd scripts
python3 generate_detailed_translations.py [输入文件] [输出文件] [限制数量(可选)]
```

### 示例

```bash
# 生成2018年单词的详细翻译（前10个单词，用于测试）
python3 generate_detailed_translations.py ../data/processed/stats/2018_word_stats.md ../data/processed/translations/2018_word_translations.md 10

# 生成所有单词的详细翻译
python3 generate_detailed_translations.py ../data/processed/stats/2018_word_stats.md ../data/processed/translations/2018_word_translations.md
```

## 使用的API和工具

### 1. Free Dictionary API（主要数据源）
- **网址**: https://dictionaryapi.dev/
- **特点**: 
  - 完全免费，无需API密钥
  - 提供音标（IPA格式）
  - 提供词性（part of speech）
  - 提供英文定义和例句
  - 支持批量查询
- **限制**: 
  - 无官方限制，但建议控制请求频率（脚本中已设置0.5秒延迟）
  - 部分非常用词可能没有数据

### 2. NLTK WordNet（备用数据源）
- **特点**:
  - 本地运行，无需网络
  - 提供词性和中文翻译（通过OMW扩展）
  - 适合作为API的备用方案
- **安装**: 
  ```bash
  pip install nltk
  python -c "import nltk; nltk.download('wordnet'); nltk.download('omw-1.4')"
  ```

### 3. Google 翻译（deep_translator）
- **特点**:
  - 免费使用
  - 提供中文翻译
  - 用于翻译英文定义和例句
- **安装**: `pip install deep-translator`

## 输出格式

生成的文档包含以下信息：

1. **核心翻译与基础信息**
   - 音标（UK/US）
   - 词性
   - 核心含义（中英文对照）

2. **实用拓展信息**
   - 常用短语/固定搭配
   - 例句（中英文对照）

3. **补充说明**
   - 词汇频率分类
   - 数据来源说明

## 其他可用的API选项

### 1. 天聚数行TianAPI（中文API）
- **网址**: https://www.tianapi.com/apiview/49
- **特点**: 
  - 提供英文单词的中文释义、词性、例句及同义词
  - 普通会员每天免费100次
  - 高级会员每天1万次
- **适用场景**: 需要中文释义的场景

### 2. 英语单词详解API（xxapi.cn）
- **网址**: https://xxapi.cn/doc/englishwords
- **特点**: 
  - 提供详细的英语单词信息
  - 包括短语、同根词、翻译、音标、近义词和例句
- **适用场景**: 需要更详细信息的场景

### 3. 易思词典（ISDict）
- **网址**: https://www.isdict.com/
- **特点**: 
  - 整合六大权威数据源
  - 提供批量查询
  - 返回变体、发音和释义
- **适用场景**: 需要权威词典数据的场景

### 4. Forvo（发音）
- **网址**: https://forvo.com/
- **特点**: 
  - 免费在线发音网站
  - 提供世界各地母语者的发音
- **适用场景**: 需要真人发音的场景

### 5. DeepL翻译
- **网址**: https://www.deepl.com/
- **特点**: 
  - 高质量的神经机器翻译
  - 有免费额度
- **适用场景**: 需要高质量翻译的场景

## 缓存机制

脚本使用 `word_detail_cache.json` 文件缓存API响应，避免重复请求：
- 字典API响应
- 翻译结果

## 注意事项

1. **API限流**: 脚本中已设置0.5秒延迟，避免触发API限流
2. **常用词处理**: 常用功能词（如 the, a, is）使用预设信息，确保准确性
3. **网络依赖**: 首次运行需要网络连接，后续可使用缓存
4. **数据质量**: Free Dictionary API 对非常用词的支持可能不完整，会回退到NLTK和Google翻译

## 改进建议

1. **添加更多API**: 可以集成多个API，提高数据完整性
2. **短语提取**: 可以从例句中自动提取常用短语
3. **不规则动词**: 可以添加不规则动词变形说明
4. **同义词/反义词**: 可以添加同义词和反义词信息
5. **词根词缀**: 可以添加词根词缀分析

