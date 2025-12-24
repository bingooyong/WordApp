#!/usr/bin/env python3
"""
检查 Xcode 项目中缺失的文件引用

此脚本会扫描项目目录，找出存在于文件系统中但未添加到 Xcode 项目的文件。
"""

import os
import json
import re
from pathlib import Path
from typing import Set, List, Tuple

# 项目根目录
PROJECT_ROOT = Path(__file__).parent
PROJECT_FILE = PROJECT_ROOT / "WordApp.xcodeproj" / "project.pbxproj"

# 需要忽略的文件和目录
IGNORE_PATTERNS = {
    ".DS_Store",
    ".git",
    ".gitignore",
    "xcuserdata",
    "xcshareddata",
    ".xcworkspace",
    "__pycache__",
    ".pyc",
    ".md",
    "project.yml",
    "Info.plist",
    "HOW_TO_ADD_FILES.md",
    "check_missing_files.py",
    "README.md",
    "*.md",
}

# Swift 文件扩展名
SWIFT_EXT = ".swift"
JSON_EXT = ".json"

def read_project_file() -> str:
    """读取 project.pbxproj 文件内容"""
    if not PROJECT_FILE.exists():
        print(f"错误: 找不到项目文件 {PROJECT_FILE}")
        return ""
    
    with open(PROJECT_FILE, 'r', encoding='utf-8') as f:
        return f.read()

def extract_file_references(project_content: str) -> Set[str]:
    """从 project.pbxproj 中提取所有文件引用"""
    references = set()
    
    # 匹配 PBXFileReference 部分中的文件名
    # 格式: UUID /* filename */ = {isa = PBXFileReference; ... path = filename; ...};
    pattern = r'/\*\s*([^*]+)\s*\*/\s*=\s*\{[^}]*path\s*=\s*([^;]+);'
    matches = re.findall(pattern, project_content)
    
    for match in matches:
        # match[0] 是注释中的名称，match[1] 是 path 值
        filename = match[1].strip().strip('"')
        references.add(filename)
    
    # 也匹配直接的文件名引用
    # 格式: /* filename.swift */
    pattern2 = r'/\*\s*([^*]+\.(swift|json))\s*\*/'
    matches2 = re.findall(pattern2, project_content)
    for match in matches2:
        references.add(match[0])
    
    return references

def should_ignore_file(file_path: Path) -> bool:
    """判断文件是否应该被忽略"""
    name = file_path.name
    
    # 检查是否在忽略列表中
    if name in IGNORE_PATTERNS:
        return True
    
    # 检查扩展名
    if file_path.suffix in ['.md', '.py', '.sh']:
        return True
    
    # 检查是否在忽略的目录中
    for part in file_path.parts:
        if part.startswith('.') or part in IGNORE_PATTERNS:
            return True
    
    return False

def find_project_files() -> List[Path]:
    """查找项目中所有应该被添加的文件"""
    files = []
    
    # 需要检查的目录
    check_dirs = [
        PROJECT_ROOT / "Models",
        PROJECT_ROOT / "Views",
        PROJECT_ROOT / "Services",
        PROJECT_ROOT / "ViewModels",
        PROJECT_ROOT / "Data",
        PROJECT_ROOT / "Tests",
    ]
    
    # 也检查根目录下的 Swift 文件
    for item in PROJECT_ROOT.iterdir():
        if item.is_file() and item.suffix == SWIFT_EXT:
            if not should_ignore_file(item):
                files.append(item.relative_to(PROJECT_ROOT))
    
    # 检查各个目录
    for dir_path in check_dirs:
        if not dir_path.exists():
            continue
        
        for item in dir_path.rglob('*'):
            if item.is_file():
                if not should_ignore_file(item):
                    # 只关注 Swift 和 JSON 文件
                    if item.suffix in [SWIFT_EXT, JSON_EXT]:
                        files.append(item.relative_to(PROJECT_ROOT))
    
    return files

def find_missing_files() -> List[Tuple[Path, str]]:
    """找出未添加到项目的文件"""
    project_content = read_project_file()
    if not project_content:
        return []
    
    registered_files = extract_file_references(project_content)
    all_files = find_project_files()
    
    missing = []
    for file_path in all_files:
        file_name = file_path.name
        # 检查文件名是否在注册列表中
        if file_name not in registered_files:
            # 也检查相对路径
            file_str = str(file_path).replace('\\', '/')
            if file_str not in registered_files:
                missing.append((file_path, file_name))
    
    return missing

def main():
    """主函数"""
    print("=" * 60)
    print("检查 Xcode 项目中缺失的文件引用")
    print("=" * 60)
    print()
    
    missing_files = find_missing_files()
    
    if not missing_files:
        print("✅ 所有文件都已正确添加到 Xcode 项目中！")
        return
    
    print(f"⚠️  发现 {len(missing_files)} 个文件未添加到项目：")
    print()
    
    # 按目录分组显示
    by_dir = {}
    for file_path, file_name in missing_files:
        dir_name = str(file_path.parent) if file_path.parent != Path('.') else '根目录'
        if dir_name not in by_dir:
            by_dir[dir_name] = []
        by_dir[dir_name].append((file_path, file_name))
    
    for dir_name in sorted(by_dir.keys()):
        print(f"📁 {dir_name}:")
        for file_path, file_name in sorted(by_dir[dir_name]):
            print(f"   - {file_name} ({file_path})")
        print()
    
    print("=" * 60)
    print("如何添加这些文件：")
    print("=" * 60)
    print()
    print("1. 打开 Xcode 项目")
    print("2. 在项目导航器中，右键点击对应的文件夹")
    print("3. 选择 'Add Files to \"WordApp\"...'")
    print("4. 选择上述文件并确保勾选 'Add to targets: WordApp'")
    print("5. 点击 'Add'")
    print()
    print("详细说明请查看: HOW_TO_ADD_FILES.md")
    print()

if __name__ == "__main__":
    main()

