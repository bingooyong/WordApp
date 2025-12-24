# Data 目录

本目录包含所有项目数据文件，按类型组织。

## 目录结构

```
data/
├── raw/                          # 原始数据
│   ├── exams/                    # 历年试题原始文件
│   │   ├── 2010.md
│   │   ├── 2011.md
│   │   ├── ...
│   │   └── 2025.md
│   └── docx/                     # Word 文档（可选）
│       ├── 2019英语阅读.docx
│       └── ...
│
├── processed/                    # 处理后的数据
│   ├── stats/                    # 单词统计数据
│   │   ├── 2010_word_stats.md
│   │   ├── ...
│   │   └── total_word_stats.md
│   ├── translations/             # 翻译数据
│   │   ├── 2018_word_translations.md
│   │   ├── 2018_word_simple_translations.md
│   │   └── ...
│   └── json/                     # JSON 格式数据（供 App 导入）
│       ├── 2010_words.json
│       ├── 2018_words.json
│       ├── 2018_words_enhanced.json
│       └── ...
│
└── config/                       # 配置文件
    ├── excluded_words.json       # 排除词库配置
    ├── filtered_words.txt        # 过滤词列表
    └── ...
```

## 数据流程

1. **原始数据** (`raw/exams/`) → 历年试题的 Markdown 文件
2. **处理脚本** (`scripts/`) → 生成统计、翻译、JSON 数据
3. **处理后数据** (`processed/`) → 供应用和进一步分析使用

## 注意事项

- 原始数据文件请勿修改，如需修改请先备份
- 处理后的数据文件由脚本自动生成，可以删除后重新生成
- 配置文件（`config/`）可以手动编辑，但请遵循相应格式规范

## 相关文档

- 数据格式规范：`../docs/data_format_specification.md`
- 脚本使用说明：`../scripts/README.md`
- 数据生成工具：`../data_generator/USAGE_GUIDE.md`

