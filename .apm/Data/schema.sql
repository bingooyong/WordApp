-- SQLite Database Schema for MBA 考研英语背单词 App
-- 基于 Task 1.1 JSON 数据格式规范设计
-- 版本: 1.0
-- 创建日期: 2024-01-15

-- ============================================================================
-- 1. 核心表：words（单词表）
-- ============================================================================
-- 存储所有单词及其基本信息，映射 JSON 格式中的单词对象
-- 设计理由：
-- - 使用 INTEGER PRIMARY KEY AUTOINCREMENT 作为主键，确保唯一性和性能
-- - word 字段设为 UNIQUE NOT NULL，确保单词唯一性，同时通过 UNIQUE 约束自动创建唯一索引
-- - 数组字段（pos, meanings, examples）存储为 JSON 字符串，便于序列化和反序列化
-- - is_mastered 使用 INTEGER 类型（0=false, 1=true），符合 SQLite 布尔值存储惯例
-- - 添加 created_at 和 updated_at 时间戳，支持数据追踪和审计

CREATE TABLE IF NOT EXISTS words (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    word TEXT UNIQUE NOT NULL,
    frequency INTEGER NOT NULL,
    pos TEXT,                    -- JSON 数组字符串，如 ["n.", "adj."]
    meanings TEXT,               -- JSON 数组字符串，如 ["能量", "活力"]
    phonetic TEXT,               -- 音标字符串
    examples TEXT,               -- JSON 数组字符串，如 ["The energy is important."]
    is_mastered INTEGER NOT NULL DEFAULT 0,  -- 0=false, 1=true
    created_at TEXT NOT NULL,    -- ISO 8601 格式，如 "2024-01-15T10:30:00Z"
    updated_at TEXT NOT NULL     -- ISO 8601 格式，如 "2024-01-15T10:30:00Z"
);

-- 为 is_mastered 字段创建索引，支持快速筛选已掌握/未掌握单词
-- 这是常用查询路径，建立索引可显著提升查询性能
CREATE INDEX IF NOT EXISTS idx_words_is_mastered ON words(is_mastered);

-- ============================================================================
-- 2. 标签表结构
-- ============================================================================

-- 2.1 tags 表：标签类型定义表
-- 存储所有标签类型的元数据，支持动态标签类型扩展
-- 设计理由：
-- - 通过 type 字段区分不同类型的标签（year, question_type, difficulty 等）
-- - name 字段存储标签类型的显示名称
-- - description 字段提供标签类型的描述信息
-- - 这种设计允许在不修改表结构的情况下添加新标签类型

CREATE TABLE IF NOT EXISTS tags (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,           -- 标签类型名称，如 "year", "question_type"
    type TEXT NOT NULL,           -- 标签类型标识，与 name 相同，用于查询优化
    description TEXT              -- 标签类型描述，如 "单词出现的年份"
);

-- 为 tags.type 创建唯一索引，确保标签类型唯一性
CREATE UNIQUE INDEX IF NOT EXISTS idx_tags_type ON tags(type);

-- 2.2 word_tags 关联表：单词-标签多对多关系表
-- 存储单词与标签之间的关联关系，支持一个单词有多个标签，一个标签关联多个单词
-- 设计理由：
-- - 使用复合主键 (word_id, tag_id, value) 支持一个单词的同一标签类型有多个值
-- - value 字段存储标签值（可以是整数、字符串或布尔值的字符串表示）
-- - 外键约束确保数据完整性（如果 SQLite 版本支持）
-- - 这种设计支持 JSON 格式中的数组标签值（如 year: [2018, 2019]）

CREATE TABLE IF NOT EXISTS word_tags (
    word_id INTEGER NOT NULL,
    tag_id INTEGER NOT NULL,
    value TEXT NOT NULL,          -- 标签值，存储为字符串（如 "2018", "reading", "true"）
    PRIMARY KEY (word_id, tag_id, value),
    FOREIGN KEY (word_id) REFERENCES words(id) ON DELETE CASCADE,
    FOREIGN KEY (tag_id) REFERENCES tags(id) ON DELETE CASCADE
);

-- ============================================================================
-- 3. 索引策略
-- ============================================================================

-- 3.1 word_tags 表的复合索引
-- 为常用查询路径创建索引，优化查询性能

-- 索引 1: (word_id, tag_id) 复合索引
-- 用途：快速查询某个单词的所有标签，或某个单词的特定标签类型
-- 查询示例：SELECT * FROM word_tags WHERE word_id = ? AND tag_id = ?
CREATE INDEX IF NOT EXISTS idx_word_tags_word_tag ON word_tags(word_id, tag_id);

-- 索引 2: (tag_id, value) 复合索引
-- 用途：按标签类型和值筛选单词（如查找所有 2018 年的单词）
-- 查询示例：SELECT word_id FROM word_tags WHERE tag_id = ? AND value = ?
CREATE INDEX IF NOT EXISTS idx_word_tags_tag_value ON word_tags(tag_id, value);

-- 索引 3: word_id 单列索引
-- 用途：快速查询某个单词的所有标签值
-- 查询示例：SELECT * FROM word_tags WHERE word_id = ?
CREATE INDEX IF NOT EXISTS idx_word_tags_word_id ON word_tags(word_id);

-- 索引 4: tag_id 单列索引
-- 用途：快速查询某个标签类型的所有关联单词
-- 查询示例：SELECT * FROM word_tags WHERE tag_id = ?
CREATE INDEX IF NOT EXISTS idx_word_tags_tag_id ON word_tags(tag_id);

-- ============================================================================
-- 4. 初始数据：标签类型定义
-- ============================================================================
-- 插入核心标签类型，对应 JSON 格式规范中的标签类型

-- 年份标签类型
INSERT OR IGNORE INTO tags (name, type, description) 
VALUES ('year', 'year', '单词出现的年份');

-- 题型标签类型
INSERT OR IGNORE INTO tags (name, type, description) 
VALUES ('question_type', 'question_type', '单词出现的题型');

-- 难度标签类型
INSERT OR IGNORE INTO tags (name, type, description) 
VALUES ('difficulty', 'difficulty', '单词难度等级');

-- 高频词标签类型
INSERT OR IGNORE INTO tags (name, type, description) 
VALUES ('is_high_frequency', 'is_high_frequency', '是否为高频词');

