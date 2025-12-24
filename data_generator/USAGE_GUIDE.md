# 数据生成脚本使用指南

## 快速开始

### ⚠️ 重要：使用虚拟环境

项目已经配置了虚拟环境 `.venv`，**必须先激活虚拟环境**才能使用脚本：

```bash
# 进入项目根目录
cd /Users/bingooyong/00Documents/00Code/mba

# 激活虚拟环境
source .venv/bin/activate

# 现在可以使用脚本了
python3 data_generator/generate_word_data.py --input data/raw/exams/2018.md
```

### 基本用法

重新生成 2018 年的 JSON 数据：

```bash
# 1. 激活虚拟环境
source .venv/bin/activate

# 2. 生成数据（包含词性、释义、音标、例句）
python3 data_generator/generate_word_data.py --input data/raw/exams/2018.md
```

**输出文件**: `data/processed/json/2018_words.json`（自动生成）

---

## 完整功能版本（推荐）

虚拟环境已经安装了所有必需的依赖（requests, deep-translator, nltk），可以直接使用：

### 1. 激活虚拟环境

```bash
# 激活虚拟环境
source .venv/bin/activate
```

### 2. 生成完整数据

```bash
# 生成包含所有字段的数据（词性、释义、音标、例句）
python3 data_generator/generate_word_data.py --input data/raw/exams/2018.md --verbose
```

**注意**: 如果 NLTK 数据未下载，脚本会自动下载（首次运行可能需要一些时间）。

**输出文件**: `data/processed/json/2018_words.json`

**包含字段**:
- ✅ word（单词）
- ✅ frequency（频率）
- ✅ tags（标签：年份、题型）
- ✅ is_mastered（掌握标记）
- ✅ pos（词性，如果可用）
- ✅ meanings（释义，如果可用）
- ✅ phonetic（音标，如果可用）
- ✅ examples（例句，如果可用）

---

## 常用命令

**⚠️ 所有命令都需要先激活虚拟环境：**
```bash
source .venv/bin/activate
```

### 1. 重新生成单个文件

```bash
# 基本命令（自动生成输出路径）
python3 data_generator/generate_word_data.py --input data/raw/exams/2018.md

# 指定输出文件路径
python3 data_generator/generate_word_data.py --input data/raw/exams/2018.md --output data/processed/json/2018_words_new.json

# 详细输出模式（显示处理过程）
python3 data_generator/generate_word_data.py --input data/raw/exams/2018.md --verbose
```

### 2. 快速模式（不提取词性和释义）

```bash
# 快速生成，不包含 pos 和 meanings 字段
python3 data_generator/generate_word_data.py --input data/raw/exams/2018.md --no-pos --no-meanings
```

### 3. 批量处理多个文件

```bash
# 处理目录中的所有 Markdown 文件
python3 data_generator/generate_word_data.py --input data/raw/exams --batch

# 批量处理并指定输出目录
python3 data_generator/generate_word_data.py --input data/raw/exams --batch --output data/processed/json/
```

### 4. 使用自定义排除词库

```bash
# 使用自定义排除词库文件
python3 data_generator/generate_word_data.py --input data/raw/exams/2018.md --excluded-words data/config/excluded_words.json
```

---

## 参数说明

| 参数 | 说明 | 默认值 |
|------|------|--------|
| `--input`, `-i` | 输入文件或目录路径（必需） | - |
| `--output`, `-o` | 输出文件或目录路径 | 自动生成（输入文件名_words.json） |
| `--excluded-words` | 排除词库文件路径 | `data/config/excluded_words.json` |
| `--enable-pos` | 提取词性（默认启用） | 启用 |
| `--no-pos` | 禁用词性提取 | - |
| `--enable-meanings` | 提取释义（默认启用） | 启用 |
| `--no-meanings` | 禁用释义提取 | - |
| `--batch` | 批量处理模式 | - |
| `--verbose`, `-v` | 详细输出模式 | - |

---

## 输出文件说明

### 文件位置
- **默认位置**: `data/processed/json/2018_words.json`
- **命名规则**: `{输入文件名}_words.json`

### 文件内容
生成的 JSON 文件包含：
- **words 数组**: 单词对象列表
- **metadata 对象**: 元数据信息

### 单词对象字段
- **必需字段**:
  - `word`: 单词（小写）
  - `frequency`: 频率
  - `tags`: 标签对象（年份、题型等）
  - `is_mastered`: 掌握标记（布尔值）

- **可选字段**（如果启用）:
  - `pos`: 词性数组（如 `["n.", "v."]`）
  - `meanings`: 释义数组（如 `["能量", "活力"]`）
  - `phonetic`: 音标字符串（如 `"/ˈɛnəd͡ʒi/"`）
  - `examples`: 例句数组（如 `["The energy is important."]`）

---

## 验证生成的数据

使用验证脚本检查生成的数据：

```bash
# 验证 JSON 文件
python3 data_generator/validate_json.py data/processed/json/2018_words.json 2018

# 检查字段完整性
python3 data_generator/check_enhanced_data.py
```

---

## 常见问题

### 1. 忘记激活虚拟环境

**问题**: 看到 "ModuleNotFoundError" 或 "无法导入" 错误

**解决方案**:
```bash
# 激活虚拟环境
source .venv/bin/activate

# 然后再运行脚本
python3 data_generator/generate_word_data.py --input data/raw/exams/2018.md
```

### 2. 词性和释义提取失败

**问题**: 看到警告 "无法导入 get_word_info 函数"

**解决方案**:
```bash
# 确保已激活虚拟环境
source docs/venv/bin/activate

# 确保 NLTK 数据已下载（脚本会自动下载，但也可以手动下载）
python3 -c "import nltk; nltk.download('wordnet'); nltk.download('omw-1.4'); nltk.download('averaged_perceptron_tagger')"
```

### 3. 音标和例句提取失败

**问题**: 音标和例句字段为空

**解决方案**:
```bash
# 确保已激活虚拟环境（requests 模块已在 venv 中安装）
source docs/venv/bin/activate

# 如果仍然失败，检查网络连接和 API 可用性
```

### 4. 输出文件已存在

**问题**: 脚本会覆盖已存在的输出文件

**解决方案**: 使用 `--output` 参数指定新的输出路径

---

## 性能提示

1. **首次运行**: 需要从 API 获取数据，速度较慢（可能需要几分钟）
2. **后续运行**: 使用缓存，速度显著提升（几秒钟）
3. **批量处理**: 建议使用 `--batch` 模式，自动处理多个文件

---

## 示例

### 示例 1: 重新生成 2018 年数据（完整字段）

```bash
# 1. 激活虚拟环境（已包含所有依赖）
source docs/venv/bin/activate

# 2. 生成数据（NLTK 数据会在首次运行时自动下载）
python3 data_generator/generate_word_data.py --input data/raw/exams/2018.md --verbose
```

### 示例 2: 快速生成（仅基础字段）

```bash
# 快速生成，不提取词性和释义
python3 data_generator/generate_word_data.py --input data/raw/exams/2018.md --no-pos --no-meanings
```

### 示例 3: 批量生成所有年份

```bash
# 批量处理所有年份的真题文件
python3 data_generator/generate_word_data.py --input data/raw/exams --batch --verbose
```

---

## 更多帮助

查看完整帮助信息：

```bash
python3 data_generator/generate_word_data.py --help
```

---

**最后更新**: 2025-12-22

