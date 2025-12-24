import re
from collections import Counter
import os
import glob
import warnings
import json
import time
from deep_translator import GoogleTranslator

# Suppress warnings from nltk
warnings.filterwarnings("ignore")

# Cache file in docs directory
script_dir = os.path.dirname(os.path.abspath(__file__))
project_root = os.path.dirname(script_dir)
CACHE_FILE = os.path.join(project_root, "docs", "translation_cache.json")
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
        # Using Google Translator via deep_translator
        translator = GoogleTranslator(source='auto', target='zh-CN')
        res = translator.translate(word)
        if res:
            TRANS_CACHE[word] = res
            return res
        return ""
    except Exception as e:
        # Fail silently or log if needed
        return ""

try:
    import nltk
    from nltk.corpus import wordnet as wn
    NLTK_AVAILABLE = True
except ImportError:
    NLTK_AVAILABLE = False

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
    """
    Returns (pos_str, chinese_def_str) for a given word using WordNet + Online Fallback.
    """
    if not NLTK_AVAILABLE:
        return "", ""
    
    # Try original word first
    synsets = wn.synsets(word)
    
    # If no results, try lemmatizing
    if not synsets:
        lemmatizer = nltk.WordNetLemmatizer()
        # Try verb (common for "is", "are", "was")
        lemma_v = lemmatizer.lemmatize(word, 'v')
        if lemma_v != word:
            synsets = wn.synsets(lemma_v)
        
        # If still nothing, try adjective (less common diff)
        if not synsets:
            lemma_a = lemmatizer.lemmatize(word, 'a')
            if lemma_a != word:
                synsets = wn.synsets(lemma_a)

    pos_set = set()
    meanings = set()
    pos_map = {'n': 'n.', 'v': 'v.', 'a': 'adj.', 's': 'adj.', 'r': 'adv.'}

    if synsets:
        for syn in synsets:
            # Map POS
            p = syn.pos()
            if p in pos_map:
                pos_set.add(pos_map[p])
            
            # Get Chinese lemmas
            lemmas = syn.lemmas(lang='cmn')
            for l in lemmas:
                # Clean up lemma name (sometimes has underscores)
                name = l.name().replace('_', ' ')
                meanings.add(name)
    else:
        # Word not in WordNet, try basic POS tagging
        try:
            tags = nltk.pos_tag([word])
            if tags:
                tag = tags[0][1]
                # Map common Penn Treebank tags
                if tag.startswith('NN'): pos_set.add('n.')
                elif tag.startswith('VB'): pos_set.add('v.')
                elif tag.startswith('JJ'): pos_set.add('adj.')
                elif tag.startswith('RB'): pos_set.add('adv.')
        except:
            pass

    # Fallback to online translation if no meanings found
    if not meanings:
        online_trans = fetch_online_translation(word)
        if online_trans:
            meanings.add(online_trans)
            
    pos_str = ", ".join(sorted(pos_set))
    # Limit meanings to avoid clutter, e.g., top 5
    meaning_list = list(meanings)
    # Simple heuristic sort or just list
    meaning_str = "; ".join(meaning_list[:5]) 
    if len(meaning_list) > 5:
        meaning_str += "..."
        
    return pos_str, meaning_str

def load_excluded_words(excluded_words_file=None):
    """
    加载排除词库
    返回一个包含所有排除单词的集合
    """
    excluded_words = set()
    
    if excluded_words_file is None:
        # 默认路径：scripts/ -> data/config/
        script_dir = os.path.dirname(os.path.abspath(__file__))
        project_root = os.path.dirname(script_dir)
        excluded_words_file = os.path.join(project_root, "data", "config", "excluded_words.json")
    
    if os.path.exists(excluded_words_file):
        try:
            with open(excluded_words_file, 'r', encoding='utf-8') as f:
                data = json.load(f)
            
            # 从所有类别中提取单词
            for category, info in data.get('categories', {}).items():
                words = [w.lower() for w in info.get('words', [])]
                excluded_words.update(words)
            
            print(f"已加载排除词库: {len(excluded_words)} 个单词")
        except Exception as e:
            print(f"警告: 无法加载排除词库 {excluded_words_file}: {e}")
    else:
        print(f"提示: 未找到排除词库文件 {excluded_words_file}，将不排除任何单词")
    
    return excluded_words

def count_words_in_text(text, excluded_words=None):
    """
    Counts English words in the given text.
    Returns a Counter object.
    
    Args:
        text: 要统计的文本
        excluded_words: 要排除的单词集合（可选）
    """
    # Normalize to lowercase
    text = text.lower()
    # Find words using regex: sequences of a-z letters
    # This excludes numbers and punctuation
    words = re.findall(r'\b[a-z]+\b', text)
    
    counter = Counter(words)
    
    # 如果提供了排除词库，则过滤掉排除的单词
    if excluded_words:
        counter = Counter({word: count for word, count in counter.items() 
                          if word not in excluded_words})
    
    return counter

def generate_markdown_report(counter, output_path, title, enrich=False):
    """
    Generates a markdown report for the given word counter.
    """
    if enrich:
        ensure_nltk_data()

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
        
        # Sort by count (desc), then word (asc)
        sorted_words = sorted(counter.items(), key=lambda x: (-x[1], x[0]))
        
        for rank, (word, count) in enumerate(sorted_words, 1):
            if enrich:
                # Get info
                pos, meaning = get_word_info(word)
                f.write(f"| {rank} | {word} | {count} | {pos} | {meaning} |\n")
            else:
                f.write(f"| {rank} | {word} | {count} |\n")

def process_directory(target_dir, use_excluded_words=True, output_dir=None):
    """
    Process directory and generate word statistics.
    
    Args:
        target_dir: Input directory containing source .md files
        use_excluded_words: Whether to use excluded words filter
        output_dir: Output directory for stats files (defaults to target_dir)
    """
    # Load translation cache
    load_cache()
    
    # Load excluded words if enabled
    excluded_words = set()
    if use_excluded_words:
        excluded_words = load_excluded_words()

    # Use output_dir if provided, otherwise use target_dir
    if output_dir is None:
        output_dir = target_dir
    else:
        # Ensure output directory exists
        os.makedirs(output_dir, exist_ok=True)

    global_counter = Counter()
    processed_files = []
    
    print(f"Scanning directory: {target_dir}")
    
    # Find all .md files in the directory
    md_files = glob.glob(os.path.join(target_dir, "*.md"))
    
    # Filter out stats files to avoid double counting and self-referencing
    # We assume stats files end with '_word_stats.md'
    input_files = [f for f in md_files if not f.endswith('_word_stats.md')]
    
    if not input_files:
        print("No input markdown files found.")
        return

    # Sort files to ensure deterministic order (e.g. by year)
    input_files.sort()

    for input_path in input_files:
        filename = os.path.basename(input_path)
        file_root = os.path.splitext(filename)[0]
        output_filename = f"{file_root}_word_stats.md"
        output_path = os.path.join(output_dir, output_filename)
        
        print(f"Processing {filename}...")
        
        try:
            with open(input_path, 'r', encoding='utf-8') as f:
                content = f.read()
            
            # Count words for this file (with excluded words filtered)
            file_counter = count_words_in_text(content, excluded_words)
            
            # Generate individual report
            generate_markdown_report(file_counter, output_path, f"{filename} 单词频率统计")
            print(f"Generated {output_filename}")
            
            # Update global counter
            global_counter.update(file_counter)
            processed_files.append(filename)
            
        except Exception as e:
            print(f"Error processing {input_path}: {e}")

    # Generate total report
    if processed_files:
        total_output_path = os.path.join(output_dir, "total_word_stats.md")
        print(f"Generating total report at {total_output_path}...")
        
        # Create a title that lists the range if possible, or just "Total"
        title = "所有文件英语单词总频率统计"
        if len(processed_files) > 1:
             title = f"英语单词总频率统计 ({len(processed_files)} files)"
             
        generate_markdown_report(global_counter, total_output_path, title, enrich=True)
        print("Done.")

    # Save cache at the end
    save_cache()

def process_directory_with_output(input_dir, output_dir, use_excluded_words=True):
    """Wrapper function for backward compatibility."""
    process_directory(input_dir, use_excluded_words, output_dir)

def main():
    # Set the target directory to data/raw/exams/ for input files
    # Output will be saved to data/processed/stats/
    
    script_dir = os.path.dirname(os.path.abspath(__file__))
    project_root = os.path.dirname(script_dir)
    input_dir = os.path.join(project_root, "data", "raw", "exams")
    output_dir = os.path.join(project_root, "data", "processed", "stats")
    
    # Ensure output directory exists
    os.makedirs(output_dir, exist_ok=True)
    
    if not os.path.exists(input_dir):
        print(f"Directory not found: {input_dir}")
        # Fallback to current directory if input doesn't exist
        input_dir = script_dir
        output_dir = script_dir
    
    # Process input directory but save to output directory
    process_directory(input_dir, use_excluded_words=True, output_dir=output_dir)

if __name__ == "__main__":
    main()
