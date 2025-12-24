#!/bin/bash
# 单词统计管理工具启动脚本
# 自动检测并使用虚拟环境

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PROJECT_ROOT="$( cd "$SCRIPT_DIR/.." && pwd )"
VENV_DIR="$PROJECT_ROOT/.venv"
PYTHON_SCRIPT="$SCRIPT_DIR/word_manager.py"

# 检查虚拟环境是否存在
if [ -d "$VENV_DIR" ]; then
    echo "检测到虚拟环境，正在激活..."
    source "$VENV_DIR/bin/activate"
    echo "虚拟环境已激活"
    echo ""
else
    echo "警告: 未找到虚拟环境，将使用系统Python"
    echo "建议创建虚拟环境: python3 -m venv .venv"
    echo ""
fi

# 运行主程序
python3 "$PYTHON_SCRIPT"

# 如果使用了虚拟环境，退出时取消激活
if [ -d "$VENV_DIR" ]; then
    deactivate 2>/dev/null
fi

