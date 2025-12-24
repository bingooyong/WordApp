# Scripts 目录

本目录包含所有 Python、Shell 和 Batch 脚本文件。

## 目录结构

```
scripts/
├── word_manager.py                    # 单词统计管理工具（主入口）
├── generate_word_stats.py            # 生成单词统计
├── generate_detailed_translations.py  # 生成详细翻译
├── generate_simple_translations.py   # 生成简单翻译
├── check_translation_progress.py     # 检查翻译进度
├── audit_word_stats.py               # 审计单词统计
├── confirm_excluded_words.py         # 确认排除词库
├── regenerate_2018_stats.py          # 重新生成2018年统计
├── filter_words_by_count.py          # 按词频过滤单词
├── process_words.py                   # 提取并格式化单词列表
├── debug_word_lookup.py              # 调试单词查找
├── test_deep_translator.py           # 测试翻译器
├── test_nltk.py                      # 测试NLTK
├── run_word_manager.sh               # 启动脚本（Linux/macOS）
└── run_word_manager.bat              # 启动脚本（Windows）
```

## 路径说明

所有脚本已更新为使用相对路径，自动定位项目根目录和数据目录：

- 脚本位置：`scripts/`
- 原始数据：`data/raw/`
- 处理后数据：`data/processed/`（stats、translations、json）
- 配置文件：`data/config/`
- 缓存文件：`docs/`（如 `translation_cache.json`、`word_detail_cache.json`）
- 虚拟环境：`.venv/`（项目根目录）

## 使用方法

### 快速启动

**Linux/macOS:**
```bash
cd scripts
./run_word_manager.sh
```

**Windows:**
```cmd
cd scripts
run_word_manager.bat
```

### 直接运行 Python 脚本

```bash
cd scripts
python3 word_manager.py
```

脚本会自动定位 `../data/` 目录中的数据文件。

## 注意事项

1. 所有脚本使用相对路径，可以从项目根目录或 scripts 目录运行
2. 虚拟环境位于 `.venv/`（项目根目录），启动脚本会自动检测并激活
3. 数据文件位于 `data/` 目录（原始数据、处理后数据、配置文件）
4. 缓存文件保存在 `docs/` 目录下

## 详细文档

更多使用说明请参考：
- `../docs/README_word_manager.md` - 单词管理工具使用说明
- `../docs/README_word_translations.md` - 翻译工具使用说明
- `../docs/QUICK_START.md` - 快速开始指南
- `../docs/SETUP.md` - 环境设置指南

