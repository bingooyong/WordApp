# 环境设置指南

## 虚拟环境设置

### 为什么需要虚拟环境？

虽然 `scripts/word_manager.py` 本身只使用Python标准库，但项目中其他脚本（如 `scripts/generate_word_stats.py`、`scripts/generate_detailed_translations.py`）需要以下第三方包：

- `deep-translator` - 用于在线翻译
- `nltk` - 用于自然语言处理
- `beautifulsoup4` - 用于网页解析
- 其他依赖包

使用虚拟环境可以：
- 隔离项目依赖
- 避免与系统Python包冲突
- 便于管理和部署

### 创建虚拟环境

```bash
# 在项目根目录创建虚拟环境
python3 -m venv .venv
```

### 激活虚拟环境

**Linux/macOS:**
```bash
source .venv/bin/activate
```

**Windows:**
```cmd
.venv\Scripts\activate
```

### 安装依赖

激活虚拟环境后，安装所需包：

```bash
pip install deep-translator nltk beautifulsoup4
```

或者如果有 `requirements.txt`：

```bash
pip install -r requirements.txt
```

### 使用启动脚本（推荐）

项目提供了启动脚本，会自动处理虚拟环境：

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

启动脚本会：
1. 自动检测虚拟环境是否存在
2. 如果存在，自动激活
3. 运行主程序
4. 退出时自动取消激活

### 验证虚拟环境

运行程序后，选择菜单选项 `6` (查看环境信息)，可以检查：
- 虚拟环境是否激活
- Python版本
- 关键包是否已安装

### 常见问题

#### Q: 如何知道虚拟环境是否激活？

**A:** 激活后，命令行提示符前会显示 `(.venv)`，例如：
```bash
(.venv) user@computer:~/mba$
```

#### Q: 如何退出虚拟环境？

**A:** 输入 `deactivate` 命令

#### Q: 虚拟环境未激活会怎样？

**A:** 
- `scripts/word_manager.py` 的基本功能（统计、审计）仍然可以正常使用
- 但如果需要调用翻译功能，可能会报错
- 建议使用启动脚本或手动激活虚拟环境

#### Q: 如何重新创建虚拟环境？

**A:**
```bash
# 删除旧的虚拟环境
rm -rf .venv  # Linux/macOS
# 或
rmdir /s .venv  # Windows

# 重新创建
python3 -m venv .venv
source .venv/bin/activate  # Linux/macOS
pip install deep-translator nltk beautifulsoup4
```

### 依赖包说明

| 包名 | 用途 | 必需性 |
|------|------|--------|
| `deep-translator` | 在线翻译功能 | 可选（仅翻译功能需要） |
| `nltk` | 自然语言处理 | 可选（仅高级功能需要） |
| `beautifulsoup4` | 网页解析 | 可选（仅某些功能需要） |

> **注意**: `scripts/word_manager.py` 的核心功能（单词统计、审计）不需要这些包，只使用Python标准库。

