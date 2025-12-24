//
//  WordRepository.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_Data on 2024-01-15.
//  Repository 模式实现，提供数据访问抽象层
//  封装数据库操作，支持单词查询、标签查询和熟练掌握标记查询
//

import Foundation
import SQLite

/// WordRepository 协议
/// 定义数据访问接口，便于单元测试和依赖注入
@MainActor
public protocol WordRepository {
    /// 获取所有单词
    func getAllWords() throws -> [Word]
    
    /// 随机获取单词（跨词库全局随机）
    /// - Parameters:
    ///   - limit: 获取的单词数量（默认 20）
    ///   - excludeMastered: 是否排除已掌握的单词（默认 false，包含所有单词）
    /// - Returns: Word 对象数组
    /// - Throws: DatabaseError 如果查询失败
    func getRandomWords(limit: Int, excludeMastered: Bool) throws -> [Word]
    
    /// 获取单个单词（通过 ID）
    func getWord(id: Int64) throws -> Word?
    
    /// 搜索单词（按单词名称）
    func searchWords(query: String) throws -> [Word]
    
    /// 按频率范围查询单词
    func getWordsByFrequency(min: Int?, max: Int?) throws -> [Word]
    
    /// 按标签查询单词（多维度筛选）
    func getWordsByTags(tags: [String: [String]]) throws -> [Word]
    
    /// 按年份查询单词
    func getWordsByYear(_ year: Int) throws -> [Word]
    
    /// 按题型查询单词
    func getWordsByQuestionType(_ type: String) throws -> [Word]
    
    /// 获取已掌握的单词
    func getMasteredWords() throws -> [Word]
    
    /// 获取未掌握的单词
    func getUnmasteredWords() throws -> [Word]
    
    /// 分页查询单词
    func getWords(limit: Int, offset: Int) throws -> [Word]
    
    /// 插入单词
    func insertWord(_ word: Word) throws -> Int64
    
    /// 更新单词
    func updateWord(_ word: Word) throws
    
    /// 删除单词
    func deleteWord(id: Int64) throws
    
    /// 获取需要复习的单词（next_review_time <= beforeDate）
    /// - Note: 自动排除已标记为已掌握的单词（is_mastered = true）
    func getWordsForReview(beforeDate: Date) throws -> [Word]
    
    /// 更新单词的复习信息（熟悉度等级、间隔时间、难度因子、下次复习时间）
    func updateWordReviewInfo(_ word: Word) async throws
    
    /// 按盒子索引查询单词（Leitner 系统）
    func getWordsByBoxIndex(_ boxIndex: Int) throws -> [Word]
    
    /// 批量标记单词为已掌握
    func markWordsAsMastered(wordIds: [Int]) async throws
    
    /// 批量取消标记
    func unmarkWordsAsMastered(wordIds: [Int]) async throws
    
    /// 获取已标记单词数量
    func getMasteredWordCount() throws -> Int
    
    /// 获取未标记单词数量
    func getUnmasteredWordCount() throws -> Int
    
    /// 获取标记统计信息
    func getMasteredWordStatistics() throws -> MasteredWordStatistics
    
    /// 获取排除的单词数量（is_mastered = true 的数量）
    func getExcludedWordCount() throws -> Int
    
    /// 增强搜索：支持文本搜索、标签筛选和掌握程度筛选的组合查询
    /// - Parameters:
    ///   - query: 搜索关键词（可选）
    ///   - tags: 标签筛选字典（可选，格式：["year": ["2018", "2019"], "question_type": ["reading"]]）
    ///   - masteryStatus: 掌握程度筛选（可选，true=已掌握，false=未掌握，nil=全部）
    /// - Returns: Word 对象数组
    /// - Throws: DatabaseError 如果查询失败
    func searchWordsWithFilters(query: String?, tags: [String: [String]]?, masteryStatus: Bool?) throws -> [Word]
}

/// WordRepository 实现类
/// 封装 DatabaseService，提供高级查询接口
@MainActor
public class WordRepositoryImpl: WordRepository, ObservableObject {
    /// DatabaseService 依赖
    private let databaseService: DatabaseService
    
    /// 初始化方法
    /// - Parameter databaseService: DatabaseService 实例（默认使用单例）
    nonisolated public init(databaseService: DatabaseService = DatabaseService.shared) {
        self.databaseService = databaseService
    }
    
    // MARK: - 基础查询
    
    /// 获取所有单词
    /// - Returns: Word 对象数组
    /// - Throws: DatabaseError 如果查询失败
    public func getAllWords() throws -> [Word] {
        return try databaseService.getAllWords()
    }
    
    /// 随机获取单词（跨词库全局随机）
    /// - Parameters:
    ///   - limit: 获取的单词数量（默认 20）
    ///   - excludeMastered: 是否排除已掌握的单词（默认 false，包含所有单词）
    /// - Returns: Word 对象数组
    /// - Throws: DatabaseError 如果查询失败
    public func getRandomWords(limit: Int = 20, excludeMastered: Bool = false) throws -> [Word] {
        return try databaseService.getRandomWords(limit: limit, excludeMastered: excludeMastered)
    }
    
    /// 获取单个单词（通过 ID）
    /// - Parameter id: 单词 ID
    /// - Returns: Word 对象，如果不存在返回 nil
    /// - Throws: DatabaseError 如果查询失败
    public func getWord(id: Int64) throws -> Word? {
        return try databaseService.getWord(id: id)
    }
    
    // MARK: - 条件查询
    
    /// 搜索单词（按单词名称）
    /// - Parameter query: 搜索关键词（支持模糊匹配）
    /// - Returns: Word 对象数组
    /// - Throws: DatabaseError 如果查询失败
    public func searchWords(query: String) throws -> [Word] {
        let connection = try databaseService.getConnection()
        
        let words = Table("words")
        let idCol = Expression<Int64>("id")
        let wordCol = Expression<String>("word")
        
        var result: [Word] = []
        
        // 使用 LIKE 查询进行模糊匹配
        let searchPattern = "%\(query.lowercased())%"
        let query = words.filter(wordCol.like(searchPattern, escape: Character("\\")))
        
        do {
            for row in try connection.prepare(query) {
                let wordId = row[idCol]
                if let word = try databaseService.getWord(id: wordId) {
                    result.append(word)
                }
            }
        } catch {
            throw DatabaseError.queryFailed("搜索单词失败: \(error.localizedDescription)")
        }
        
        return result
    }
    
    /// 按频率范围查询单词
    /// - Parameters:
    ///   - min: 最小频率（可选）
    ///   - max: 最大频率（可选）
    /// - Returns: Word 对象数组
    /// - Throws: DatabaseError 如果查询失败
    public func getWordsByFrequency(min: Int?, max: Int?) throws -> [Word] {
        let connection = try databaseService.getConnection()
        
        let words = Table("words")
        let idCol = Expression<Int64>("id")
        let frequencyCol = Expression<Int>("frequency")
        
        var query = words.select(words[*])
        
        // 构建 WHERE 条件
        if let minFreq = min, let maxFreq = max {
            query = query.filter(frequencyCol >= minFreq && frequencyCol <= maxFreq)
        } else if let minFreq = min {
            query = query.filter(frequencyCol >= minFreq)
        } else if let maxFreq = max {
            query = query.filter(frequencyCol <= maxFreq)
        }
        
        var result: [Word] = []
        
        do {
            for row in try connection.prepare(query) {
                let wordId = row[idCol]
                if let word = try databaseService.getWord(id: wordId) {
                    result.append(word)
                }
            }
        } catch {
            throw DatabaseError.queryFailed("按频率查询失败: \(error.localizedDescription)")
        }
        
        return result
    }
    
    /// 分页查询单词
    /// - Parameters:
    ///   - limit: 每页数量
    ///   - offset: 偏移量
    /// - Returns: Word 对象数组
    /// - Throws: DatabaseError 如果查询失败
    public func getWords(limit: Int, offset: Int) throws -> [Word] {
        let connection = try databaseService.getConnection()
        
        let words = Table("words")
        let idCol = Expression<Int64>("id")
        
        var result: [Word] = []
        
        do {
            let query = words.limit(limit, offset: offset)
            for row in try connection.prepare(query) {
                let wordId = row[idCol]
                if let word = try databaseService.getWord(id: wordId) {
                    result.append(word)
                }
            }
        } catch {
            throw DatabaseError.queryFailed("分页查询失败: \(error.localizedDescription)")
        }
        
        return result
    }
    
    // MARK: - 标签查询
    
    /// 按标签查询单词（多维度筛选）
    /// - Parameter tags: 标签字典，键为标签类型，值为标签值数组
    /// - Returns: Word 对象数组
    /// - Throws: DatabaseError 如果查询失败
    public func getWordsByTags(tags: [String: [String]]) throws -> [Word] {
        return try databaseService.getWordsByTags(tags: tags)
    }
    
    /// 按年份查询单词
    /// - Parameter year: 年份
    /// - Returns: Word 对象数组
    /// - Throws: DatabaseError 如果查询失败
    public func getWordsByYear(_ year: Int) throws -> [Word] {
        return try databaseService.getWordsByYear(year)
    }
    
    /// 按题型查询单词
    /// - Parameter type: 题型（如 "reading"）
    /// - Returns: Word 对象数组
    /// - Throws: DatabaseError 如果查询失败
    public func getWordsByQuestionType(_ type: String) throws -> [Word] {
        return try databaseService.getWordsByQuestionType(type)
    }
    
    // MARK: - 熟练掌握标记查询
    
    /// 获取已掌握的单词
    /// - Returns: Word 对象数组
    /// - Throws: DatabaseError 如果查询失败
    public func getMasteredWords() throws -> [Word] {
        let connection = try databaseService.getConnection()
        
        let words = Table("words")
        let idCol = Expression<Int64>("id")
        let isMasteredCol = Expression<Int>("is_mastered")
        
        var result: [Word] = []
        
        do {
            let query = words.filter(isMasteredCol == 1)
            for row in try connection.prepare(query) {
                let wordId = row[idCol]
                if let word = try databaseService.getWord(id: wordId) {
                    result.append(word)
                }
            }
        } catch {
            throw DatabaseError.queryFailed("查询已掌握单词失败: \(error.localizedDescription)")
        }
        
        return result
    }
    
    /// 获取未掌握的单词
    /// - Returns: Word 对象数组
    /// - Throws: DatabaseError 如果查询失败
    public func getUnmasteredWords() throws -> [Word] {
        let connection = try databaseService.getConnection()
        
        let words = Table("words")
        let idCol = Expression<Int64>("id")
        let isMasteredCol = Expression<Int>("is_mastered")
        
        var result: [Word] = []
        
        do {
            let query = words.filter(isMasteredCol == 0)
            for row in try connection.prepare(query) {
                let wordId = row[idCol]
                if let word = try databaseService.getWord(id: wordId) {
                    result.append(word)
                }
            }
        } catch {
            throw DatabaseError.queryFailed("查询未掌握单词失败: \(error.localizedDescription)")
        }
        
        return result
    }
    
    // MARK: - CRUD 操作
    
    /// 插入单词
    /// - Parameter word: Word 对象
    /// - Returns: 插入的单词 ID
    /// - Throws: DatabaseError 如果插入失败
    public func insertWord(_ word: Word) throws -> Int64 {
        return try databaseService.insertWord(word)
    }
    
    /// 更新单词
    /// - Parameter word: Word 对象（必须包含 id）
    /// - Throws: DatabaseError 如果更新失败
    public func updateWord(_ word: Word) throws {
        try databaseService.updateWord(word)
    }
    
    /// 删除单词
    /// - Parameter id: 单词 ID
    /// - Throws: DatabaseError 如果删除失败
    public func deleteWord(id: Int64) throws {
        try databaseService.deleteWord(id: id)
    }
    
    // MARK: - 复习相关查询
    
    /// 获取需要复习的单词（next_review_time <= beforeDate）
    /// - Parameter beforeDate: 截止日期
    /// - Returns: 需要复习的单词数组
    /// - Throws: DatabaseError 或其他错误
    /// - Note: 自动排除已标记为已掌握的单词（is_mastered = true）
    public func getWordsForReview(beforeDate: Date) throws -> [Word] {
        // 默认排除已标记单词
        return try getWordsForReview(beforeDate: beforeDate, excludeMastered: true)
    }
    
    /// 获取需要复习的单词（内部方法，支持 excludeMastered 参数）
    /// - Parameters:
    ///   - beforeDate: 截止日期
    ///   - excludeMastered: 是否排除已标记单词
    /// - Returns: 需要复习的单词数组
    /// - Throws: DatabaseError 或其他错误
    private func getWordsForReview(beforeDate: Date, excludeMastered: Bool) throws -> [Word] {
        let connection = try databaseService.getConnection()
        
        let wordsTable = Table("words")
        let id = Expression<Int64>("id")
        let nextReviewTime = Expression<String?>("next_review_time")
        let isMastered = Expression<Int>("is_mastered")
        
        let beforeDateString = ISO8601DateFormatter().string(from: beforeDate)
        
        var result: [Word] = []
        
        do {
            // 查询 next_review_time <= beforeDate 的单词
            var query = wordsTable.filter(nextReviewTime <= beforeDateString)
            
            // 如果排除已标记单词，添加 is_mastered = false 条件
            if excludeMastered {
                query = query.filter(isMastered == 0)
            }
            
            for row in try connection.prepare(query) {
                if let word = try getWord(id: row[id]) {
                    result.append(word)
                }
            }
        } catch {
            throw DatabaseError.queryFailed("查询需要复习的单词失败: \(error.localizedDescription)")
        }
        
        return result
    }
    
    /// 更新单词的复习信息（熟悉度等级、间隔时间、难度因子、下次复习时间）
    public func updateWordReviewInfo(_ word: Word) async throws {
        guard let wordId = word.id else {
            throw DatabaseError.updateFailed("单词 ID 不能为空")
        }
        
        let connection = try databaseService.getConnection()
        
        // 确保 SM-2 相关字段存在（修复字段缺失问题）
        try ensureSM2FieldsExist(connection: connection)
        
        let wordsTable = Table("words")
        let id = Expression<Int64>("id")
        let familiarityLevel = Expression<Int>("familiarity_level")
        let interval = Expression<Int>("interval")
        let easeFactor = Expression<Double>("ease_factor")
        let nextReviewTime = Expression<String?>("next_review_time")
        let consecutiveFailures = Expression<Int>("consecutive_failures")
        let isMastered = Expression<Int>("is_mastered")
        let boxIndex = Expression<Int>("box_index")
        let updatedAt = Expression<String>("updated_at")
        
        do {
            let updateQuery = wordsTable.filter(id == Int64(wordId))
            
            try connection.run(updateQuery.update(
                familiarityLevel <- word.familiarityLevel,
                interval <- word.interval,
                easeFactor <- word.easeFactor,
                nextReviewTime <- word.nextReviewTime,
                consecutiveFailures <- word.consecutiveFailures,
                isMastered <- word.isMastered ? 1 : 0,
                boxIndex <- word.boxIndex,
                updatedAt <- word.updatedAt ?? ISO8601DateFormatter().string(from: Date())
            ))
            
            // 更新内存缓存（如果有）
            if let cachedWord = try? getWord(id: Int64(wordId)) {
                // 缓存已通过数据库更新，这里不需要额外操作
            }
        } catch {
            throw DatabaseError.updateFailed("更新单词复习信息失败: \(error.localizedDescription)")
        }
    }
    
    /// 确保 SM-2 相关字段存在（如果不存在则添加）
    /// - Parameter connection: 数据库连接
    private func ensureSM2FieldsExist(connection: Connection) throws {
        // 检查字段是否存在的辅助函数
        // 使用 PRAGMA table_info 查询表结构
        func columnExists(_ columnName: String, in tableName: String, connection: Connection) -> Bool {
            do {
                // PRAGMA table_info 返回的列：cid, name, type, notnull, dflt_value, pk
                let pragmaQuery = "PRAGMA table_info(\(tableName))"
                let result = try connection.prepare(pragmaQuery)
                
                for row in result {
                    // row[1] 是 name 列（字段名）
                    if let columnNameValue = row[1] as? String, columnNameValue == columnName {
                        return true
                    }
                }
                return false
            } catch {
                // 如果查询失败，假设字段不存在，让 ALTER TABLE 来处理
                #if DEBUG
                print("⚠️ 检查字段 \(columnName) 时出错: \(error.localizedDescription)")
                #endif
                return false
            }
        }
        
        // 检查并添加 SM-2 相关字段（如果不存在）
        let sm2Fields = [
            ("familiarity_level", "INTEGER DEFAULT 0"),
            ("interval", "INTEGER DEFAULT 1"),
            ("ease_factor", "REAL DEFAULT 2.5"),
            ("next_review_time", "TEXT"),
            ("consecutive_failures", "INTEGER DEFAULT 0")
        ]
        
        for (fieldName, fieldType) in sm2Fields {
            if !columnExists(fieldName, in: "words", connection: connection) {
                do {
                    try connection.execute("ALTER TABLE words ADD COLUMN \(fieldName) \(fieldType)")
                    #if DEBUG
                    print("✅ 已添加字段: \(fieldName)")
                    #endif
                } catch {
                    // 如果添加失败（可能字段已存在但检查失败），忽略错误
                    #if DEBUG
                    print("⚠️ 添加字段 \(fieldName) 时出错（可能已存在）: \(error.localizedDescription)")
                    #endif
                }
            }
        }
        
        // 检查并添加 Leitner 系统字段
        if !columnExists("box_index", in: "words", connection: connection) {
            do {
                try connection.execute("ALTER TABLE words ADD COLUMN box_index INTEGER DEFAULT 0")
                #if DEBUG
                print("✅ 已添加字段: box_index")
                #endif
            } catch {
                #if DEBUG
                print("⚠️ 添加字段 box_index 时出错（可能已存在）: \(error.localizedDescription)")
                #endif
            }
        }
    }
    
    /// 按盒子索引查询单词（Leitner 系统）
    /// - Parameter boxIndex: 盒子索引（0-4）
    /// - Returns: Word 对象数组
    /// - Throws: DatabaseError 如果查询失败
    public func getWordsByBoxIndex(_ boxIndex: Int) throws -> [Word] {
        let connection = try databaseService.getConnection()
        
        let words = Table("words")
        let idCol = Expression<Int64>("id")
        let boxIndexCol = Expression<Int>("box_index")
        
        var result: [Word] = []
        
        do {
            let query = words.filter(boxIndexCol == boxIndex)
            for row in try connection.prepare(query) {
                let wordId = row[idCol]
                if let word = try getWord(id: wordId) {
                    result.append(word)
                }
            }
        } catch {
            throw DatabaseError.queryFailed("按盒子索引查询失败: \(error.localizedDescription)")
        }
        
        return result
    }
    
    // MARK: - 熟练掌握标记操作
    
    /// 批量标记单词为已掌握
    /// - Parameter wordIds: 单词 ID 数组
    /// - Throws: DatabaseError 如果更新失败
    public func markWordsAsMastered(wordIds: [Int]) async throws {
        guard !wordIds.isEmpty else {
            return
        }
        
        let connection = try databaseService.getConnection()
        let wordsTable = Table("words")
        let id = Expression<Int64>("id")
        let isMastered = Expression<Int>("is_mastered")
        let updatedAt = Expression<String>("updated_at")
        
        do {
            // 使用事务确保数据一致性
            try connection.transaction {
                let now = ISO8601DateFormatter().string(from: Date())
                
                // 批量更新 is_mastered = true
                for wordId in wordIds {
                    let updateQuery = wordsTable.filter(id == Int64(wordId))
                    try connection.run(updateQuery.update(
                        isMastered <- 1,
                        updatedAt <- now
                    ))
                }
            }
        } catch {
            throw DatabaseError.updateFailed("批量标记单词失败: \(error.localizedDescription)")
        }
    }
    
    /// 批量取消标记
    /// - Parameter wordIds: 单词 ID 数组
    /// - Throws: DatabaseError 如果更新失败
    public func unmarkWordsAsMastered(wordIds: [Int]) async throws {
        guard !wordIds.isEmpty else {
            return
        }
        
        let connection = try databaseService.getConnection()
        let wordsTable = Table("words")
        let id = Expression<Int64>("id")
        let isMastered = Expression<Int>("is_mastered")
        let updatedAt = Expression<String>("updated_at")
        
        do {
            // 使用事务确保数据一致性
            try connection.transaction {
                let now = ISO8601DateFormatter().string(from: Date())
                
                // 批量更新 is_mastered = false
                for wordId in wordIds {
                    let updateQuery = wordsTable.filter(id == Int64(wordId))
                    try connection.run(updateQuery.update(
                        isMastered <- 0,
                        updatedAt <- now
                    ))
                }
            }
        } catch {
            throw DatabaseError.updateFailed("批量取消标记失败: \(error.localizedDescription)")
        }
    }
    
    /// 获取已标记单词数量
    /// - Returns: 已标记单词数量
    /// - Throws: DatabaseError 如果查询失败
    public func getMasteredWordCount() throws -> Int {
        let connection = try databaseService.getConnection()
        let words = Table("words")
        let isMastered = Expression<Int>("is_mastered")
        
        do {
            let query = words.filter(isMastered == 1)
            return try Int(connection.scalar(query.count))
        } catch {
            throw DatabaseError.queryFailed("查询已标记单词数量失败: \(error.localizedDescription)")
        }
    }
    
    /// 获取未标记单词数量
    /// - Returns: 未标记单词数量
    /// - Throws: DatabaseError 如果查询失败
    public func getUnmasteredWordCount() throws -> Int {
        let connection = try databaseService.getConnection()
        let words = Table("words")
        let isMastered = Expression<Int>("is_mastered")
        
        do {
            let query = words.filter(isMastered == 0)
            return try Int(connection.scalar(query.count))
        } catch {
            throw DatabaseError.queryFailed("查询未标记单词数量失败: \(error.localizedDescription)")
        }
    }
    
    /// 获取标记统计信息
    /// - Returns: MasteredWordStatistics 结构体
    /// - Throws: DatabaseError 如果查询失败
    public func getMasteredWordStatistics() throws -> MasteredWordStatistics {
        let masteredCount = try getMasteredWordCount()
        let unmasteredCount = try getUnmasteredWordCount()
        let totalCount = masteredCount + unmasteredCount
        
        // 计算已标记百分比
        let masteredPercentage = totalCount > 0 ? Double(masteredCount) / Double(totalCount) : 0.0
        
        return MasteredWordStatistics(
            masteredCount: masteredCount,
            unmasteredCount: unmasteredCount,
            totalCount: totalCount,
            masteredPercentage: masteredPercentage
        )
    }
    
    /// 获取排除的单词数量（is_mastered = true 的数量）
    /// - Returns: 排除的单词数量
    /// - Throws: DatabaseError 如果查询失败
    public func getExcludedWordCount() throws -> Int {
        // 排除的单词数量就是已标记单词数量
        return try getMasteredWordCount()
    }
    
    /// 增强搜索：支持文本搜索、标签筛选和掌握程度筛选的组合查询
    /// - Parameters:
    ///   - query: 搜索关键词（可选）
    ///   - tags: 标签筛选字典（可选，格式：["year": ["2018", "2019"], "question_type": ["reading"]]）
    ///   - masteryStatus: 掌握程度筛选（可选，true=已掌握，false=未掌握，nil=全部）
    /// - Returns: Word 对象数组
    /// - Throws: DatabaseError 如果查询失败
    public func searchWordsWithFilters(query: String?, tags: [String: [String]]?, masteryStatus: Bool?) throws -> [Word] {
        var result: [Word] = []
        
        // 1. 根据掌握程度筛选
        if let isMastered = masteryStatus {
            if isMastered {
                result = try getMasteredWords()
            } else {
                result = try getUnmasteredWords()
            }
        } else {
            // 如果没有掌握程度筛选，获取所有单词
            result = try getAllWords()
        }
        
        // 2. 应用标签筛选
        if let tags = tags, !tags.isEmpty {
            let taggedWords = try getWordsByTags(tags: tags)
            // 取交集（AND 逻辑）
            let taggedWordIds = Set(taggedWords.compactMap { $0.id })
            result = result.filter { word in
                if let id = word.id {
                    return taggedWordIds.contains(id)
                }
                return false
            }
        }
        
        // 3. 应用文本搜索
        if let query = query, !query.isEmpty {
            let searchedWords = try searchWords(query: query)
            let searchedWordIds = Set(searchedWords.compactMap { $0.id })
            // 取交集（AND 逻辑）
            result = result.filter { word in
                if let id = word.id {
                    return searchedWordIds.contains(id)
                }
                return false
            }
        }
        
        return result
    }
}

/// 熟练掌握标记统计结构体
public struct MasteredWordStatistics {
    /// 已标记数量
    public let masteredCount: Int
    
    /// 未标记数量
    public let unmasteredCount: Int
    
    /// 总数量
    public let totalCount: Int
    
    /// 已标记百分比（0-1）
    public let masteredPercentage: Double
    
    /// 初始化方法
    public init(
        masteredCount: Int = 0,
        unmasteredCount: Int = 0,
        totalCount: Int = 0,
        masteredPercentage: Double = 0.0
    ) {
        self.masteredCount = masteredCount
        self.unmasteredCount = unmasteredCount
        self.totalCount = totalCount
        self.masteredPercentage = masteredPercentage
    }
}


// MARK: - Mock Repository（用于单元测试）

/// Mock WordRepository 实现
/// 使用内存数据结构存储数据，用于单元测试
public class MockWordRepository: WordRepository {
    /// 内存存储（使用字典，key 为 word ID）
    private var words: [Int64: Word] = [:]
    private var nextId: Int64 = 1
    
    /// 初始化方法
    public init() {
        // 可以添加一些测试数据
    }
    
    // MARK: - 基础查询
    
    public func getAllWords() throws -> [Word] {
        return Array(words.values)
    }
    
    public func getRandomWords(limit: Int, excludeMastered: Bool) throws -> [Word] {
        var allWords = Array(words.values)
        
        if excludeMastered {
            allWords = allWords.filter { !$0.isMastered }
        }
        
        return Array(allWords.shuffled().prefix(limit))
    }
    
    public func getWord(id: Int64) throws -> Word? {
        return words[id]
    }
    
    // MARK: - 条件查询
    
    public func searchWords(query: String) throws -> [Word] {
        let lowerQuery = query.lowercased()
        return words.values.filter { $0.word.lowercased().contains(lowerQuery) }
    }
    
    public func getWordsByFrequency(min: Int?, max: Int?) throws -> [Word] {
        return words.values.filter { word in
            if let minFreq = min, word.frequency < minFreq {
                return false
            }
            if let maxFreq = max, word.frequency > maxFreq {
                return false
            }
            return true
        }
    }
    
    public func getWords(limit: Int, offset: Int) throws -> [Word] {
        let allWords = Array(words.values)
        let startIndex = min(offset, allWords.count)
        let endIndex = min(offset + limit, allWords.count)
        return Array(allWords[startIndex..<endIndex])
    }
    
    // MARK: - 标签查询
    
    public func getWordsByTags(tags: [String: [String]]) throws -> [Word] {
        return words.values.filter { word in
            for (tagType, tagValues) in tags {
                guard let wordTagValues = word.tags[tagType] else {
                    return false
                }
                
                // 将 AnyCodable 转换为字符串数组
                // 注意：标签值通常是基本类型（int, bool, string），但为了完整性也处理 array 和 dictionary
                let wordTagValueStrings = wordTagValues.compactMap { codable -> String? in
                    switch codable {
                    case .int(let v):
                        return String(v)
                    case .bool(let v):
                        return v ? "true" : "false"
                    case .string(let v):
                        return v
                    case .array(let array):
                        // 数组类型，递归处理每个元素（扁平化）
                        return array.compactMap { element -> String? in
                            switch element {
                            case .int(let v): return String(v)
                            case .bool(let v): return v ? "true" : "false"
                            case .string(let v): return v
                            case .array, .dictionary:
                                // 嵌套结构不转换为字符串（标签值应该是基本类型）
                                return nil
                            }
                        }.joined(separator: ",")
                    case .dictionary:
                        // 字典类型不转换为字符串（标签值应该是基本类型）
                        return nil
                    }
                }
                
                // 检查是否有任何匹配的标签值（标签值数组的交集）
                let hasMatch = tagValues.contains { tagValue in
                    wordTagValueStrings.contains(tagValue)
                }
                
                if !hasMatch {
                    return false
                }
            }
            return true
        }
    }
    
    public func getWordsByYear(_ year: Int) throws -> [Word] {
        return try getWordsByTags(tags: ["year": [String(year)]])
    }
    
    public func getWordsByQuestionType(_ type: String) throws -> [Word] {
        return try getWordsByTags(tags: ["question_type": [type]])
    }
    
    // MARK: - 熟练掌握标记查询
    
    public func getMasteredWords() throws -> [Word] {
        return words.values.filter { $0.isMastered }
    }
    
    public func getUnmasteredWords() throws -> [Word] {
        return words.values.filter { !$0.isMastered }
    }
    
    // MARK: - CRUD 操作
    
    public func insertWord(_ word: Word) throws -> Int64 {
        var newWord = word
        let id = nextId
        nextId += 1
        newWord.id = Int(id)
        words[id] = newWord
        return id
    }
    
    public func updateWord(_ word: Word) throws {
        guard let id = word.id else {
            throw DatabaseError.updateFailed("单词 ID 不能为空")
        }
        words[Int64(id)] = word
    }
    
    public func deleteWord(id: Int64) throws {
        words.removeValue(forKey: id)
    }
    
    // MARK: - 复习相关查询
    
    /// 获取需要复习的单词（next_review_time <= beforeDate）
    /// - Note: 自动排除已标记为已掌握的单词（is_mastered = true）
    public func getWordsForReview(beforeDate: Date) throws -> [Word] {
        let beforeDateString = ISO8601DateFormatter().string(from: beforeDate)
        
        return words.values.filter { word in
            // 排除已标记单词
            guard !word.isMastered else {
                return false
            }
            
            guard let nextReviewTime = word.nextReviewTime else {
                return false
            }
            return nextReviewTime <= beforeDateString
        }
    }
    
    /// 更新单词的复习信息（熟悉度等级、间隔时间、难度因子、下次复习时间）
    public func updateWordReviewInfo(_ word: Word) async throws {
        guard let wordId = word.id else {
            throw DatabaseError.updateFailed("单词 ID 不能为空")
        }
        words[Int64(wordId)] = word
    }
    
    /// 按盒子索引查询单词（Leitner 系统）
    public func getWordsByBoxIndex(_ boxIndex: Int) throws -> [Word] {
        return words.values.filter { $0.boxIndex == boxIndex }
    }
    
    // MARK: - 熟练掌握标记操作
    
    /// 批量标记单词为已掌握
    public func markWordsAsMastered(wordIds: [Int]) async throws {
        for wordId in wordIds {
            if var word = words[Int64(wordId)] {
                word.isMastered = true
                words[Int64(wordId)] = word
            }
        }
    }
    
    /// 批量取消标记
    public func unmarkWordsAsMastered(wordIds: [Int]) async throws {
        for wordId in wordIds {
            if var word = words[Int64(wordId)] {
                word.isMastered = false
                words[Int64(wordId)] = word
            }
        }
    }
    
    /// 获取已标记单词数量
    public func getMasteredWordCount() throws -> Int {
        return words.values.filter { $0.isMastered }.count
    }
    
    /// 获取未标记单词数量
    public func getUnmasteredWordCount() throws -> Int {
        return words.values.filter { !$0.isMastered }.count
    }
    
    /// 获取标记统计信息
    public func getMasteredWordStatistics() throws -> MasteredWordStatistics {
        let masteredCount = try getMasteredWordCount()
        let unmasteredCount = try getUnmasteredWordCount()
        let totalCount = masteredCount + unmasteredCount
        let masteredPercentage = totalCount > 0 ? Double(masteredCount) / Double(totalCount) : 0.0
        
        return MasteredWordStatistics(
            masteredCount: masteredCount,
            unmasteredCount: unmasteredCount,
            totalCount: totalCount,
            masteredPercentage: masteredPercentage
        )
    }
    
    /// 获取排除的单词数量（is_mastered = true 的数量）
    public func getExcludedWordCount() throws -> Int {
        return try getMasteredWordCount()
    }
    
    /// 增强搜索：支持文本搜索、标签筛选和掌握程度筛选的组合查询
    /// - Parameters:
    ///   - query: 搜索关键词（可选）
    ///   - tags: 标签筛选字典（可选，格式：["year": ["2018", "2019"], "question_type": ["reading"]]）
    ///   - masteryStatus: 掌握程度筛选（可选，true=已掌握，false=未掌握，nil=全部）
    /// - Returns: Word 对象数组
    /// - Throws: DatabaseError 如果查询失败
    public func searchWordsWithFilters(query: String?, tags: [String: [String]]?, masteryStatus: Bool?) throws -> [Word] {
        var result: [Word] = []
        
        // 1. 根据掌握程度筛选
        if let isMastered = masteryStatus {
            if isMastered {
                result = try getMasteredWords()
            } else {
                result = try getUnmasteredWords()
            }
        } else {
            // 如果没有掌握程度筛选，获取所有单词
            result = try getAllWords()
        }
        
        // 2. 应用标签筛选
        if let tags = tags, !tags.isEmpty {
            let taggedWords = try getWordsByTags(tags: tags)
            // 取交集（AND 逻辑）
            let taggedWordIds = Set(taggedWords.compactMap { $0.id })
            result = result.filter { word in
                if let id = word.id {
                    return taggedWordIds.contains(id)
                }
                return false
            }
        }
        
        // 3. 应用文本搜索
        if let query = query, !query.isEmpty {
            let searchedWords = try searchWords(query: query)
            let searchedWordIds = Set(searchedWords.compactMap { $0.id })
            // 取交集（AND 逻辑）
            result = result.filter { word in
                if let id = word.id {
                    return searchedWordIds.contains(id)
                }
                return false
            }
        }
        
        return result
    }
}

