@echo off
REM 单词统计管理工具启动脚本 (Windows)
REM 自动检测并使用虚拟环境

set SCRIPT_DIR=%~dp0
set PROJECT_ROOT=%SCRIPT_DIR%..
set VENV_DIR=%PROJECT_ROOT%\.venv
set PYTHON_SCRIPT=%SCRIPT_DIR%word_manager.py

REM 检查虚拟环境是否存在
if exist "%VENV_DIR%\Scripts\activate.bat" (
    echo 检测到虚拟环境，正在激活...
    call "%VENV_DIR%\Scripts\activate.bat"
    echo 虚拟环境已激活
    echo.
) else (
    echo 警告: 未找到虚拟环境，将使用系统Python
    echo 建议创建虚拟环境: python -m venv .venv
    echo.
)

REM 运行主程序
python "%PYTHON_SCRIPT%"

REM 如果使用了虚拟环境，退出时取消激活
if exist "%VENV_DIR%\Scripts\activate.bat" (
    deactivate 2>nul
)

