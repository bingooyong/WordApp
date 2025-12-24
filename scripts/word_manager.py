#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
单词统计管理工具 - 统一入口
提供可视化的命令行菜单界面，整合所有单词统计相关功能
"""

import os
import sys
import re
import json
import glob
from collections import Counter, defaultdict

# 颜色输出支持
class Colors:
    """ANSI颜色代码"""
    HEADER = '\033[95m'
    OKBLUE = '\033[94m'
    OKCYAN = '\033[96m'
    OKGREEN = '\033[92m'
    WARNING = '\033[93m'
    FAIL = '\033[91m'
    ENDC = '\033[0m'
    BOLD = '\033[1m'
    UNDERLINE = '\033[4m'

def print_header(text):
    """打印标题"""
    print(f"\n{Colors.BOLD}{Colors.HEADER}{'='*80}{Colors.ENDC}")
    print(f"{Colors.BOLD}{Colors.HEADER}{text.center(80)}{Colors.ENDC}")
    print(f"{Colors.BOLD}{Colors.HEADER}{'='*80}{Colors.ENDC}\n")

def print_success(text):
    """打印成功信息"""
    print(f"{Colors.OKGREEN}✓ {text}{Colors.ENDC}")

def print_error(text):
    """打印错误信息"""
    print(f"{Colors.FAIL}✗ {text}{Colors.ENDC}")

def print_warning(text):
    """打印警告信息"""
    print(f"{Colors.WARNING}⚠ {text}{Colors.ENDC}")

def print_info(text):
    """打印信息"""
    print(f"{Colors.OKCYAN}ℹ {text}{Colors.ENDC}")

def clear_screen():
    """清屏"""
    os.system('clear' if os.name != 'nt' else 'cls')

def wait_for_enter():
    """等待用户按回车"""
    input(f"\n{Colors.OKCYAN}按回车键继续...{Colors.ENDC}")

# ==================== 核心功能模块 ====================

def load_excluded_words(excluded_words_file=None):
    """加载排除词库"""
    if excluded_words_file is None:
        script_dir = os.path.dirname(os.path.abspath(__file__))
        project_root = os.path.dirname(script_dir)
        excluded_words_file = os.path.join(project_root, "data", "config", "excluded_words.json")
    
    excluded_words = set()
    if os.path.exists(excluded_words_file):
        try:
            with open(excluded_words_file, 'r', encoding='utf-8') as f:
                data = json.load(f)
            for category, info in data.get('categories', {}).items():
                words = [w.lower() for w in info.get('words', [])]
                excluded_words.update(words)
            return excluded_words, data
        except Exception as e:
            print_error(f"无法加载排除词库: {e}")
            return set(), {}
    return set(), {}

def count_words_in_text(text, excluded_words=None):
    """统计文本中的单词"""
    text = text.lower()
    words = re.findall(r'\b[a-z]+\b', text)
    counter = Counter(words)
    if excluded_words:
        counter = Counter({word: count for word, count in counter.items() 
                          if word not in excluded_words})
    return counter

def generate_markdown_report(counter, output_path, title, enrich=False):
    """生成Markdown报告"""
    total_words = sum(counter.values())
    unique_words = len(counter)
    
    with open(output_path, 'w', encoding='utf-8') as f:
        f.write(f"# {title}\n\n")
        f.write(f"**总单词数**: {total_words}\n")
        f.write(f"**唯一单词数**: {unique_words}\n\n")
        
        if enrich:
            f.write("| 排名 | 单词 | 次数 | 词性 | 中文释义 |\n")
            f.write("| --- | --- | --- | --- | --- |\n")
        else:
            f.write("| 排名 | 单词 | 次数 |\n")
            f.write("| --- | --- | --- |\n")
        
        sorted_words = sorted(counter.items(), key=lambda x: (-x[1], x[0]))
        for rank, (word, count) in enumerate(sorted_words, 1):
            if enrich:
                # 简化版本，不包含词性和翻译
                f.write(f"| {rank} | {word} | {count} | | |\n")
            else:
                f.write(f"| {rank} | {word} | {count} |\n")

# ==================== 功能菜单 ====================

def show_excluded_words():
    """显示排除词库"""
    print_header("排除词库查看")
    
    excluded_words, data = load_excluded_words()
    
    if not excluded_words:
        print_warning("排除词库为空或未找到")
        wait_for_enter()
        return
    
    print_info(f"总排除单词数: {len(excluded_words)}")
    print(f"\n{Colors.BOLD}按类别列出:{Colors.ENDC}\n")
    
    for category, info in sorted(data.get('categories', {}).items()):
        words = sorted(set([w.lower() for w in info.get('words', [])]))
        print(f"{Colors.OKBLUE}【{category}】{info.get('description', '')}{Colors.ENDC}")
        print(f"  单词数: {len(words)}")
        print(f"  单词: {', '.join(words[:20])}")
        if len(words) > 20:
            print(f"  ... 还有 {len(words) - 20} 个单词")
        print()
    
    print(f"\n{Colors.BOLD}所有排除单词（按字母顺序，前50个）:{Colors.ENDC}")
    sorted_words = sorted(excluded_words)
    for i in range(0, min(50, len(sorted_words)), 10):
        line_words = sorted_words[i:i+10]
        print(f"  {', '.join(line_words)}")
    
    if len(sorted_words) > 50:
        print(f"  ... 还有 {len(sorted_words) - 50} 个单词")
    
    wait_for_enter()

def regenerate_single_file():
    """重新生成单个文件的统计"""
    print_header("重新生成单词统计")
    
    script_dir = os.path.dirname(os.path.abspath(__file__))
    project_root = os.path.dirname(script_dir)
    raw_dir = os.path.join(project_root, "data", "raw", "exams")
    stats_dir = os.path.join(project_root, "data", "processed", "stats")
    
    # 确保输出目录存在
    os.makedirs(stats_dir, exist_ok=True)
    
    # 查找所有.md文件（排除统计文件）
    md_files = glob.glob(os.path.join(raw_dir, "*.md"))
    input_files = [f for f in md_files if not f.endswith('_word_stats.md')]
    input_files.sort()
    
    if not input_files:
        print_error("未找到任何文本文件")
        wait_for_enter()
        return
    
    print(f"{Colors.BOLD}请选择要处理的文件:{Colors.ENDC}\n")
    for i, file_path in enumerate(input_files, 1):
        filename = os.path.basename(file_path)
        print(f"  {i}. {filename}")
    
    print(f"  0. 返回主菜单\n")
    
    try:
        choice = input(f"{Colors.OKCYAN}请输入选项 (0-{len(input_files)}): {Colors.ENDC}").strip()
        
        if choice == '0':
            return
        
        idx = int(choice) - 1
        if 0 <= idx < len(input_files):
            file_path = input_files[idx]
            filename = os.path.basename(file_path)
            file_root = os.path.splitext(filename)[0]
            output_file = os.path.join(stats_dir, f"{file_root}_word_stats.md")
            
            print_info(f"正在处理: {filename}")
            
            # 加载排除词库
            excluded_words, _ = load_excluded_words()
            if excluded_words:
                print_info(f"已加载排除词库: {len(excluded_words)} 个单词")
            
            # 读取文件
            with open(file_path, 'r', encoding='utf-8') as f:
                content = f.read()
            
            # 统计单词
            word_counter = count_words_in_text(content, excluded_words)
            
            # 生成报告
            generate_markdown_report(word_counter, output_file, f"{filename} 单词频率统计")
            
            print_success(f"已生成: {os.path.basename(output_file)}")
            print_info(f"总单词数（排除后）: {sum(word_counter.values())}")
            print_info(f"唯一单词数（排除后）: {len(word_counter)}")
            
        else:
            print_error("无效的选项")
    except ValueError:
        print_error("请输入有效的数字")
    except Exception as e:
        print_error(f"处理失败: {e}")
    
    wait_for_enter()

def regenerate_all_files():
    """重新生成所有文件的统计"""
    print_header("重新生成所有文件统计")
    
    script_dir = os.path.dirname(os.path.abspath(__file__))
    project_root = os.path.dirname(script_dir)
    raw_dir = os.path.join(project_root, "data", "raw", "exams")
    stats_dir = os.path.join(project_root, "data", "processed", "stats")
    
    # 确保输出目录存在
    os.makedirs(stats_dir, exist_ok=True)
    
    # 查找所有.md文件（排除统计文件）
    md_files = glob.glob(os.path.join(raw_dir, "*.md"))
    input_files = [f for f in md_files if not f.endswith('_word_stats.md')]
    input_files.sort()
    
    if not input_files:
        print_error("未找到任何文本文件")
        wait_for_enter()
        return
    
    print(f"{Colors.WARNING}将处理 {len(input_files)} 个文件，是否继续？(y/n): {Colors.ENDC}", end='')
    confirm = input().strip().lower()
    
    if confirm != 'y':
        print_info("已取消")
        wait_for_enter()
        return
    
    # 加载排除词库
    excluded_words, _ = load_excluded_words()
    if excluded_words:
        print_info(f"已加载排除词库: {len(excluded_words)} 个单词")
    
    success_count = 0
    for file_path in input_files:
        filename = os.path.basename(file_path)
        file_root = os.path.splitext(filename)[0]
        output_file = os.path.join(stats_dir, f"{file_root}_word_stats.md")
        
        try:
            print_info(f"正在处理: {filename}")
            
            with open(file_path, 'r', encoding='utf-8') as f:
                content = f.read()
            
            word_counter = count_words_in_text(content, excluded_words)
            generate_markdown_report(word_counter, output_file, f"{filename} 单词频率统计")
            
            print_success(f"  ✓ {filename}")
            success_count += 1
        except Exception as e:
            print_error(f"  ✗ {filename}: {e}")
    
    print(f"\n{Colors.BOLD}处理完成: {success_count}/{len(input_files)} 个文件成功{Colors.ENDC}")
    wait_for_enter()

def audit_word_stats():
    """审计单词统计"""
    print_header("审计单词统计")
    
    script_dir = os.path.dirname(os.path.abspath(__file__))
    project_root = os.path.dirname(script_dir)
    raw_dir = os.path.join(project_root, "data", "raw", "exams")
    stats_dir = os.path.join(project_root, "data", "processed", "stats")
    
    # 查找所有.md文件（排除统计文件）
    md_files = glob.glob(os.path.join(raw_dir, "*.md"))
    input_files = [f for f in md_files if not f.endswith('_word_stats.md')]
    input_files.sort()
    
    if not input_files:
        print_error("未找到任何文本文件")
        wait_for_enter()
        return
    
    print(f"{Colors.BOLD}请选择要审计的文件:{Colors.ENDC}\n")
    for i, file_path in enumerate(input_files, 1):
        filename = os.path.basename(file_path)
        print(f"  {i}. {filename}")
    
    print(f"  0. 返回主菜单\n")
    
    try:
        choice = input(f"{Colors.OKCYAN}请输入选项 (0-{len(input_files)}): {Colors.ENDC}").strip()
        
        if choice == '0':
            return
        
        idx = int(choice) - 1
        if 0 <= idx < len(input_files):
            file_path = input_files[idx]
            filename = os.path.basename(file_path)
            file_root = os.path.splitext(filename)[0]
            stats_file = os.path.join(stats_dir, f"{file_root}_word_stats.md")
            
            if not os.path.exists(stats_file):
                print_error(f"统计文件不存在: {os.path.basename(stats_file)}")
                wait_for_enter()
                return
            
            print_info(f"正在审计: {filename}")
            
            # 读取文本文件
            with open(file_path, 'r', encoding='utf-8') as f:
                text_content = f.read()
            
            # 读取统计文件
            with open(stats_file, 'r', encoding='utf-8') as f:
                stats_content = f.read()
            
            # 解析统计文件
            recorded_stats = {}
            for line in stats_content.split('\n'):
                match = re.match(r'\|\s*\d+\s*\|\s*([a-z]+)\s*\|\s*(\d+)\s*\|', line)
                if match:
                    word = match.group(1).lower()
                    count = int(match.group(2))
                    recorded_stats[word] = count
            
            # 统计实际单词（不排除）
            actual_counter = count_words_in_text(text_content, excluded_words=set())
            actual_total = sum(actual_counter.values())
            actual_unique = len(actual_counter)
            
            # 统计记录中的单词
            recorded_total = sum(recorded_stats.values())
            recorded_unique = len(recorded_stats)
            
            print(f"\n{Colors.BOLD}统计结果对比:{Colors.ENDC}")
            print(f"  总单词数: 实际={actual_total}, 记录={recorded_total}, 差异={actual_total - recorded_total}")
            print(f"  唯一单词数: 实际={actual_unique}, 记录={recorded_unique}, 差异={actual_unique - recorded_unique}")
            
            # 找出差异
            missing_words = set(actual_counter.keys()) - set(recorded_stats.keys())
            extra_words = set(recorded_stats.keys()) - set(actual_counter.keys())
            mismatched_words = {}
            common_words = set(actual_counter.keys()) & set(recorded_stats.keys())
            for word in common_words:
                if actual_counter[word] != recorded_stats[word]:
                    mismatched_words[word] = (actual_counter[word], recorded_stats[word])
            
            print(f"\n{Colors.BOLD}审计结果:{Colors.ENDC}")
            
            if missing_words:
                print_error(f"遗漏的单词 ({len(missing_words)}个):")
                missing_sorted = sorted(missing_words, key=lambda w: actual_counter[w], reverse=True)
                for word in missing_sorted[:20]:  # 只显示前20个
                    print(f"  - {word}: {actual_counter[word]}次")
                if len(missing_sorted) > 20:
                    print(f"  ... 还有 {len(missing_sorted) - 20} 个")
            else:
                print_success("没有遗漏的单词")
            
            if extra_words:
                print_warning(f"多余的单词 ({len(extra_words)}个):")
                for word in sorted(extra_words)[:20]:
                    print(f"  - {word}: {recorded_stats[word]}次")
                if len(extra_words) > 20:
                    print(f"  ... 还有 {len(extra_words) - 20} 个")
            else:
                print_success("没有多余的单词")
            
            if mismatched_words:
                print_error(f"频率不匹配的单词 ({len(mismatched_words)}个):")
                for word in sorted(mismatched_words.keys())[:20]:
                    actual, recorded = mismatched_words[word]
                    print(f"  - {word}: 实际={actual}次, 记录={recorded}次")
                if len(mismatched_words) > 20:
                    print(f"  ... 还有 {len(mismatched_words) - 20} 个")
            else:
                print_success("所有单词频率都匹配")
            
            if not missing_words and not extra_words and not mismatched_words:
                print(f"\n{Colors.OKGREEN}{Colors.BOLD}✓ 审计通过！所有单词统计都正确。{Colors.ENDC}")
            
        else:
            print_error("无效的选项")
    except ValueError:
        print_error("请输入有效的数字")
    except Exception as e:
        print_error(f"审计失败: {e}")
    
    wait_for_enter()

def view_statistics_summary():
    """查看统计摘要"""
    print_header("统计摘要")
    
    script_dir = os.path.dirname(os.path.abspath(__file__))
    project_root = os.path.dirname(script_dir)
    stats_dir = os.path.join(project_root, "data", "processed", "stats")
    
    # 查找所有统计文件
    stats_files = glob.glob(os.path.join(stats_dir, "*_word_stats.md"))
    stats_files.sort()
    
    if not stats_files:
        print_error("未找到任何统计文件")
        wait_for_enter()
        return
    
    print(f"{Colors.BOLD}文件统计摘要:{Colors.ENDC}\n")
    print(f"{'文件名':<30} {'总单词数':<12} {'唯一单词数':<12}")
    print("-" * 60)
    
    for stats_file in stats_files:
        filename = os.path.basename(stats_file)
        try:
            with open(stats_file, 'r', encoding='utf-8') as f:
                content = f.read()
            
            # 提取总单词数和唯一单词数
            total_match = re.search(r'\*\*总单词数\*\*:\s*(\d+)', content)
            unique_match = re.search(r'\*\*唯一单词数\*\*:\s*(\d+)', content)
            
            total = total_match.group(1) if total_match else "N/A"
            unique = unique_match.group(1) if unique_match else "N/A"
            
            print(f"{filename:<30} {total:<12} {unique:<12}")
        except Exception as e:
            print(f"{filename:<30} {'错误':<12} {str(e)[:12]}")
    
    wait_for_enter()

# ==================== 主菜单 ====================

def check_venv():
    """检查虚拟环境状态"""
    current_dir = os.path.dirname(os.path.abspath(__file__))
    project_root = os.path.dirname(current_dir)
    venv_dir = os.path.join(project_root, ".venv")
    
    # 检查是否在虚拟环境中
    in_venv = hasattr(sys, 'real_prefix') or (
        hasattr(sys, 'base_prefix') and sys.base_prefix != sys.prefix
    )
    
    venv_exists = os.path.exists(venv_dir)
    
    return {
        'in_venv': in_venv,
        'venv_exists': venv_exists,
        'venv_path': venv_dir if venv_exists else None,
        'python_path': sys.executable
    }

def show_environment_info():
    """显示环境信息"""
    print_header("环境信息")
    
    venv_info = check_venv()
    
    print(f"{Colors.BOLD}Python 信息:{Colors.ENDC}")
    print(f"  解释器路径: {venv_info['python_path']}")
    print(f"  Python 版本: {sys.version.split()[0]}")
    
    print(f"\n{Colors.BOLD}虚拟环境状态:{Colors.ENDC}")
    if venv_info['in_venv']:
        print_success("当前在虚拟环境中运行")
    else:
        print_warning("当前不在虚拟环境中运行")
    
    if venv_info['venv_exists']:
        print_success(f"虚拟环境目录存在: {venv_info['venv_path']}")
    else:
        print_warning("虚拟环境目录不存在")
    
    # 检查关键包
    print(f"\n{Colors.BOLD}关键包检查:{Colors.ENDC}")
    packages = {
        'deep_translator': '翻译功能',
        'nltk': '自然语言处理',
    }
    
    for package, desc in packages.items():
        try:
            __import__(package)
            print_success(f"{package}: 已安装 ({desc})")
        except ImportError:
            print_warning(f"{package}: 未安装 ({desc})")
    
    print(f"\n{Colors.BOLD}提示:{Colors.ENDC}")
    if not venv_info['in_venv'] and venv_info['venv_exists']:
        print_info("建议使用启动脚本运行: ./run_word_manager.sh (Linux/macOS) 或 run_word_manager.bat (Windows)")
    elif not venv_info['venv_exists']:
        print_info("可以创建虚拟环境: python3 -m venv venv")
    
    wait_for_enter()

def show_main_menu():
    """显示主菜单"""
    print_header("单词统计管理工具")
    
    # 显示环境状态（简短）
    venv_info = check_venv()
    if venv_info['in_venv']:
        print(f"{Colors.OKGREEN}✓ 虚拟环境已激活{Colors.ENDC}\n")
    elif venv_info['venv_exists']:
        print(f"{Colors.WARNING}⚠ 虚拟环境未激活（建议使用启动脚本）{Colors.ENDC}\n")
    
    print(f"{Colors.BOLD}请选择功能:{Colors.ENDC}\n")
    print(f"  {Colors.OKGREEN}1.{Colors.ENDC} 查看排除词库")
    print(f"  {Colors.OKGREEN}2.{Colors.ENDC} 重新生成单个文件统计")
    print(f"  {Colors.OKGREEN}3.{Colors.ENDC} 重新生成所有文件统计")
    print(f"  {Colors.OKGREEN}4.{Colors.ENDC} 审计单词统计")
    print(f"  {Colors.OKGREEN}5.{Colors.ENDC} 查看统计摘要")
    print(f"  {Colors.OKGREEN}6.{Colors.ENDC} 查看环境信息")
    print(f"  {Colors.OKGREEN}0.{Colors.ENDC} 退出\n")

def main():
    """主函数"""
    while True:
        try:
            clear_screen()
            show_main_menu()
            
            choice = input(f"{Colors.OKCYAN}请输入选项 (0-6): {Colors.ENDC}").strip()
            
            if choice == '0':
                print(f"\n{Colors.OKGREEN}感谢使用！再见！{Colors.ENDC}\n")
                break
            elif choice == '1':
                clear_screen()
                show_excluded_words()
            elif choice == '2':
                clear_screen()
                regenerate_single_file()
            elif choice == '3':
                clear_screen()
                regenerate_all_files()
            elif choice == '4':
                clear_screen()
                audit_word_stats()
            elif choice == '5':
                clear_screen()
                view_statistics_summary()
            elif choice == '6':
                clear_screen()
                show_environment_info()
            else:
                print_error("无效的选项，请重新选择")
                wait_for_enter()
        except KeyboardInterrupt:
            print(f"\n\n{Colors.WARNING}程序被用户中断{Colors.ENDC}")
            break
        except Exception as e:
            print_error(f"发生错误: {e}")
            wait_for_enter()

if __name__ == "__main__":
    main()

