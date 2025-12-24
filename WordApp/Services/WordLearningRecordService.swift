//
//  WordLearningRecordService.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_Data on 2024-01-15.
//  单词学习记录服务，管理单词在特定词书中的学习状态和记忆度
//

import Foundation
import SQLite
import SwiftUI

/// 学习进度结构体（用于单词学习记录统计）
public struct WordLearningProgress {
    /// 已背单词数（有学习记录的单词数量）
    public let wordsLearnedCount: Int
    
    /// 已掌握单词数（isMastered = true 的数量）
    public let wordsMasteredCount: Int
    
    /// 总单词数
    public let totalWordsCount: Int
    
    /// 学习进度百分比（0-100）
    public var progressPercentage: Double {
        guard totalWordsCount > 0 else { return 0.0 }
        return Double(wordsLearnedCount) / Double(totalWordsCount) * 100.0
    }
    
    public init(
        wordsLearnedCount: Int = 0,
        wordsMasteredCount: Int = 0,
        totalWordsCount: Int = 0
    ) {
        self.wordsLearnedCount = wordsLearnedCount
        self.wordsMasteredCount = wordsMasteredCount
        self.totalWordsCount = totalWordsCount
    }
}

/// 单词学习记录服务协议
@MainActor
public protocol WordLearningRecordServiceProtocol {
    /// 创建学习记录
    /// - Parameters:
    ///   - wordId: 单词 ID
    ///   - deckId: 词书 ID
    /// - Returns: 创建的学习记录
    /// - Throws: DatabaseError 或其他错误
    func createLearningRecord(wordId: Int, deckId: Int) async throws -> WordLearningRecord
    
    /// 更新学习记录
    /// - Parameter record: 学习记录对象
    /// - Throws: DatabaseError 或其他错误
    func updateLearningRecord(_ record: WordLearningRecord) async throws
    
    /// 获取指定单词在指定词书中的学习记录
    /// - Parameters:
    ///   - wordId: 单词 ID
    ///   - deckId: 词书 ID
    /// - Returns: 学习记录，如果不存在返回 nil
    /// - Throws: DatabaseError 或其他错误
    func getLearningRecord(wordId: Int, deckId: Int) async throws -> WordLearningRecord?
    
    /// 获取词书中所有单词的学习记录
    /// - Parameter deckId: 词书 ID
    /// - Returns: 学习记录数组
    /// - Throws: DatabaseError 或其他错误
    func getLearningRecords(deckId: Int) async throws -> [WordLearningRecord]
    
    /// 获取单词在所有词书中的学习记录
    /// - Parameter wordId: 单词 ID
    /// - Returns: 学习记录数组
    /// - Throws: DatabaseError 或其他错误
    func getLearningRecords(wordId: Int) async throws -> [WordLearningRecord]
    
    /// 删除学习记录
    /// - Parameter id: 记录 ID
    /// - Throws: DatabaseError 或其他错误
    func deleteLearningRecord(id: Int) async throws
    
    /// 计算记忆度
    /// - Parameter familiarityLevel: 熟悉度等级（0-5）
    /// - Returns: 记忆度（0-100）
    func calculateMemoryLevel(familiarityLevel: Int) -> Int
    
    /// 获取已背单词数
    /// - Parameter deckId: 词书 ID
    /// - Returns: 已背单词数
    /// - Throws: DatabaseError 或其他错误
    func getWordsLearnedCount(deckId: Int) async throws -> Int
    
    /// 获取已掌握单词数
    /// - Parameter deckId: 词书 ID
    /// - Returns: 已掌握单词数
    /// - Throws: DatabaseError 或其他错误
    func getWordsMasteredCount(deckId: Int) async throws -> Int
    
    /// 获取总单词数
    /// - Parameter deckId: 词书 ID
    /// - Returns: 总单词数
    /// - Throws: DatabaseError 或其他错误
    func getTotalWordsCount(deckId: Int) async throws -> Int
    
    /// 获取学习进度
    /// - Parameter deckId: 词书 ID
    /// - Returns: 学习进度结构体
    /// - Throws: DatabaseError 或其他错误
    func getLearningProgress(deckId: Int) async throws -> WordLearningProgress
}

/// 单词学习记录服务实现
@MainActor
public class WordLearningRecordService: WordLearningRecordServiceProtocol, ObservableObject {
    /// DatabaseService 依赖
    private let databaseService: DatabaseService
    
    /// DeckService 依赖
    private let deckService: DeckService
    
    /// SM2Algorithm 依赖
    private let sm2Algorithm: SM2Algorithm
    
    /// WordRepository 依赖
    private let wordRepository: WordRepository
    
    /// 初始化方法
    /// - Parameters:
    ///   - databaseService: DatabaseService 实例（默认使用单例）
    ///   - deckService: DeckService 实例（默认创建新实例）
    ///   - sm2Algorithm: SM2Algorithm 实例（默认使用单例）
    ///   - wordRepository: WordRepository 实例（默认创建新实例）
    public init(
        databaseService: DatabaseService = DatabaseService.shared,
        deckService: DeckService? = nil,
        sm2Algorithm: SM2Algorithm? = nil,
        wordRepository: WordRepository? = nil
    ) {
        self.databaseService = databaseService
        self.deckService = deckService ?? DeckService(databaseService: databaseService)
        self.sm2Algorithm = sm2Algorithm ?? SM2Algorithm.shared
        self.wordRepository = wordRepository ?? WordRepositoryImpl(databaseService: databaseService)
    }
    
    // MARK: - 学习记录 CRUD 操作
    
    /// 创建学习记录
    /// - Parameters:
    ///   - wordId: 单词 ID
    ///   - deckId: 词书 ID
    /// - Returns: 创建的学习记录
    /// - Throws: DatabaseError 或其他错误
    public func createLearningRecord(wordId: Int, deckId: Int) async throws -> WordLearningRecord {
        // 检查是否已存在记录
        if let existing = try await getLearningRecord(wordId: wordId, deckId: deckId) {
            return existing
        }
        
        // 创建新记录
        let record = WordLearningRecord(
            wordId: wordId,
            deckId: deckId,
            familiarityLevel: 0,
            memoryLevel: 0
        )
        
        // 保存到数据库
        let connection = try databaseService.getConnection()
        let wordLearningRecords = Table("word_learning_records")
        let recordWordId = Expression<Int64>("word_id")
        let recordDeckId = Expression<Int64>("deck_id")
        let recordFamiliarityLevel = Expression<Int>("familiarity_level")
        let recordMemoryLevel = Expression<Int>("memory_level")
        let recordLastReviewedAt = Expression<String?>("last_reviewed_at")
        let recordReviewCount = Expression<Int>("review_count")
        let recordIsMastered = Expression<Int>("is_mastered")
        let recordCreatedAt = Expression<String>("created_at")
        let recordUpdatedAt = Expression<String>("updated_at")
        
        let insert = wordLearningRecords.insert(
            recordWordId <- Int64(wordId),
            recordDeckId <- Int64(deckId),
            recordFamiliarityLevel <- 0,
            recordMemoryLevel <- 0,
            recordLastReviewedAt <- nil,
            recordReviewCount <- 0,
            recordIsMastered <- 0,
            recordCreatedAt <- record.createdAt,
            recordUpdatedAt <- record.updatedAt
        )
        
        let recordId = try connection.run(insert)
        
        var createdRecord = record
        createdRecord.id = Int(recordId)
        return createdRecord
    }
    
    /// 更新学习记录
    /// - Parameter record: 学习记录对象
    /// - Throws: DatabaseError 或其他错误
    public func updateLearningRecord(_ record: WordLearningRecord) async throws {
        guard let id = record.id else {
            throw DatabaseError.updateFailed("学习记录 ID 不能为空")
        }
        
        let connection = try databaseService.getConnection()
        let wordLearningRecords = Table("word_learning_records")
        let recordId = Expression<Int64>("id")
        let recordFamiliarityLevel = Expression<Int>("familiarity_level")
        let recordMemoryLevel = Expression<Int>("memory_level")
        let recordLastReviewedAt = Expression<String?>("last_reviewed_at")
        let recordReviewCount = Expression<Int>("review_count")
        let recordIsMastered = Expression<Int>("is_mastered")
        let recordUpdatedAt = Expression<String>("updated_at")
        
        let now = ISO8601DateFormatter().string(from: Date())
        
        do {
            try connection.run(wordLearningRecords.filter(recordId == Int64(id)).update(
                recordFamiliarityLevel <- record.familiarityLevel,
                recordMemoryLevel <- record.memoryLevel,
                recordLastReviewedAt <- record.lastReviewedAt,
                recordReviewCount <- record.reviewCount,
                recordIsMastered <- record.isMastered ? 1 : 0,
                recordUpdatedAt <- now
            ))
        } catch {
            throw DatabaseError.updateFailed("更新学习记录失败: \(error.localizedDescription)")
        }
    }
    
    /// 获取指定单词在指定词书中的学习记录
    /// - Parameters:
    ///   - wordId: 单词 ID
    ///   - deckId: 词书 ID
    /// - Returns: 学习记录，如果不存在返回 nil
    /// - Throws: DatabaseError 或其他错误
    public func getLearningRecord(wordId: Int, deckId: Int) async throws -> WordLearningRecord? {
        let connection = try databaseService.getConnection()
        let wordLearningRecords = Table("word_learning_records")
        let recordId = Expression<Int64>("id")
        let recordWordId = Expression<Int64>("word_id")
        let recordDeckId = Expression<Int64>("deck_id")
        let recordFamiliarityLevel = Expression<Int>("familiarity_level")
        let recordMemoryLevel = Expression<Int>("memory_level")
        let recordLastReviewedAt = Expression<String?>("last_reviewed_at")
        let recordReviewCount = Expression<Int>("review_count")
        let recordIsMastered = Expression<Int>("is_mastered")
        let recordCreatedAt = Expression<String>("created_at")
        let recordUpdatedAt = Expression<String>("updated_at")
        
        guard let row = try connection.pluck(
            wordLearningRecords.filter(recordWordId == Int64(wordId) && recordDeckId == Int64(deckId))
        ) else {
            return nil
        }
        
        var rowDict: [String: Any] = [:]
        rowDict["id"] = Int(row[recordId])
        rowDict["word_id"] = Int(row[recordWordId])
        rowDict["deck_id"] = Int(row[recordDeckId])
        rowDict["familiarity_level"] = row[recordFamiliarityLevel]
        rowDict["memory_level"] = row[recordMemoryLevel]
        rowDict["last_reviewed_at"] = row[recordLastReviewedAt]
        rowDict["review_count"] = row[recordReviewCount]
        rowDict["is_mastered"] = row[recordIsMastered]
        rowDict["created_at"] = row[recordCreatedAt]
        rowDict["updated_at"] = row[recordUpdatedAt]
        
        return WordLearningRecord(fromDatabaseRow: rowDict)
    }
    
    /// 获取词书中所有单词的学习记录
    /// - Parameter deckId: 词书 ID
    /// - Returns: 学习记录数组
    /// - Throws: DatabaseError 或其他错误
    public func getLearningRecords(deckId: Int) async throws -> [WordLearningRecord] {
        let connection = try databaseService.getConnection()
        let wordLearningRecords = Table("word_learning_records")
        let recordId = Expression<Int64>("id")
        let recordWordId = Expression<Int64>("word_id")
        let recordDeckId = Expression<Int64>("deck_id")
        let recordFamiliarityLevel = Expression<Int>("familiarity_level")
        let recordMemoryLevel = Expression<Int>("memory_level")
        let recordLastReviewedAt = Expression<String?>("last_reviewed_at")
        let recordReviewCount = Expression<Int>("review_count")
        let recordIsMastered = Expression<Int>("is_mastered")
        let recordCreatedAt = Expression<String>("created_at")
        let recordUpdatedAt = Expression<String>("updated_at")
        
        var records: [WordLearningRecord] = []
        
        do {
            for row in try connection.prepare(
                wordLearningRecords.filter(recordDeckId == Int64(deckId))
            ) {
                var rowDict: [String: Any] = [:]
                rowDict["id"] = Int(row[recordId])
                rowDict["word_id"] = Int(row[recordWordId])
                rowDict["deck_id"] = Int(row[recordDeckId])
                rowDict["familiarity_level"] = row[recordFamiliarityLevel]
                rowDict["memory_level"] = row[recordMemoryLevel]
                rowDict["last_reviewed_at"] = row[recordLastReviewedAt]
                rowDict["review_count"] = row[recordReviewCount]
                rowDict["is_mastered"] = row[recordIsMastered]
                rowDict["created_at"] = row[recordCreatedAt]
                rowDict["updated_at"] = row[recordUpdatedAt]
                
                if let record = WordLearningRecord(fromDatabaseRow: rowDict) {
                    records.append(record)
                }
            }
        } catch {
            throw DatabaseError.queryFailed("查询学习记录失败: \(error.localizedDescription)")
        }
        
        return records
    }
    
    /// 获取单词在所有词书中的学习记录
    /// - Parameter wordId: 单词 ID
    /// - Returns: 学习记录数组
    /// - Throws: DatabaseError 或其他错误
    public func getLearningRecords(wordId: Int) async throws -> [WordLearningRecord] {
        let connection = try databaseService.getConnection()
        let wordLearningRecords = Table("word_learning_records")
        let recordId = Expression<Int64>("id")
        let recordWordId = Expression<Int64>("word_id")
        let recordDeckId = Expression<Int64>("deck_id")
        let recordFamiliarityLevel = Expression<Int>("familiarity_level")
        let recordMemoryLevel = Expression<Int>("memory_level")
        let recordLastReviewedAt = Expression<String?>("last_reviewed_at")
        let recordReviewCount = Expression<Int>("review_count")
        let recordIsMastered = Expression<Int>("is_mastered")
        let recordCreatedAt = Expression<String>("created_at")
        let recordUpdatedAt = Expression<String>("updated_at")
        
        var records: [WordLearningRecord] = []
        
        do {
            for row in try connection.prepare(
                wordLearningRecords.filter(recordWordId == Int64(wordId))
            ) {
                var rowDict: [String: Any] = [:]
                rowDict["id"] = Int(row[recordId])
                rowDict["word_id"] = Int(row[recordWordId])
                rowDict["deck_id"] = Int(row[recordDeckId])
                rowDict["familiarity_level"] = row[recordFamiliarityLevel]
                rowDict["memory_level"] = row[recordMemoryLevel]
                rowDict["last_reviewed_at"] = row[recordLastReviewedAt]
                rowDict["review_count"] = row[recordReviewCount]
                rowDict["is_mastered"] = row[recordIsMastered]
                rowDict["created_at"] = row[recordCreatedAt]
                rowDict["updated_at"] = row[recordUpdatedAt]
                
                if let record = WordLearningRecord(fromDatabaseRow: rowDict) {
                    records.append(record)
                }
            }
        } catch {
            throw DatabaseError.queryFailed("查询学习记录失败: \(error.localizedDescription)")
        }
        
        return records
    }
    
    /// 删除学习记录
    /// - Parameter id: 记录 ID
    /// - Throws: DatabaseError 或其他错误
    public func deleteLearningRecord(id: Int) async throws {
        let connection = try databaseService.getConnection()
        let wordLearningRecords = Table("word_learning_records")
        let recordId = Expression<Int64>("id")
        
        do {
            try connection.run(wordLearningRecords.filter(recordId == Int64(id)).delete())
        } catch {
            throw DatabaseError.deleteFailed("删除学习记录失败: \(error.localizedDescription)")
        }
    }
    
    // MARK: - 记忆度计算
    
    /// 计算记忆度
    /// - Parameter familiarityLevel: 熟悉度等级（0-5）
    /// - Returns: 记忆度（0-100）
    public func calculateMemoryLevel(familiarityLevel: Int) -> Int {
        // memoryLevel = (familiarityLevel / 5) * 100
        let level = max(0, min(5, familiarityLevel)) // 限制在 0-5 范围内
        return (level * 100) / 5
    }
    
    // MARK: - 学习进度统计
    
    /// 获取已背单词数
    /// - Parameter deckId: 词书 ID
    /// - Returns: 已背单词数
    /// - Throws: DatabaseError 或其他错误
    public func getWordsLearnedCount(deckId: Int) async throws -> Int {
        let connection = try databaseService.getConnection()
        let wordLearningRecords = Table("word_learning_records")
        let recordDeckId = Expression<Int64>("deck_id")
        
        do {
            let count = try connection.scalar(
                wordLearningRecords.filter(recordDeckId == Int64(deckId)).count
            )
            return Int(count)
        } catch {
            throw DatabaseError.queryFailed("查询已背单词数失败: \(error.localizedDescription)")
        }
    }
    
    /// 获取已掌握单词数
    /// - Parameter deckId: 词书 ID
    /// - Returns: 已掌握单词数
    /// - Throws: DatabaseError 或其他错误
    public func getWordsMasteredCount(deckId: Int) async throws -> Int {
        let connection = try databaseService.getConnection()
        let wordLearningRecords = Table("word_learning_records")
        let recordDeckId = Expression<Int64>("deck_id")
        let recordIsMastered = Expression<Int>("is_mastered")
        
        do {
            let count = try connection.scalar(
                wordLearningRecords.filter(recordDeckId == Int64(deckId) && recordIsMastered == 1).count
            )
            return Int(count)
        } catch {
            throw DatabaseError.queryFailed("查询已掌握单词数失败: \(error.localizedDescription)")
        }
    }
    
    /// 获取总单词数
    /// - Parameter deckId: 词书 ID
    /// - Returns: 总单词数
    /// - Throws: DatabaseError 或其他错误
    public func getTotalWordsCount(deckId: Int) async throws -> Int {
        let words = try await deckService.getDeckWords(deckId: deckId)
        return words.count
    }
    
    /// 获取学习进度
    /// - Parameter deckId: 词书 ID
    /// - Returns: 学习进度结构体
    /// - Throws: DatabaseError 或其他错误
    public func getLearningProgress(deckId: Int) async throws -> WordLearningProgress {
        let wordsLearnedCount = try await getWordsLearnedCount(deckId: deckId)
        let wordsMasteredCount = try await getWordsMasteredCount(deckId: deckId)
        let totalWordsCount = try await getTotalWordsCount(deckId: deckId)
        
        return WordLearningProgress(
            wordsLearnedCount: wordsLearnedCount,
            wordsMasteredCount: wordsMasteredCount,
            totalWordsCount: totalWordsCount
        )
    }
    
    // MARK: - 记忆度分类
    
    /// 记忆度类别枚举
    public enum MemoryLevelCategory {
        case high    // ≥80
        case medium  // 60-79
        case low     // <60
    }
    
    /// 记忆度分类结果
    public struct MemoryLevelCategories: Equatable {
        public let highMemoryWords: [Int]
        public let mediumMemoryWords: [Int]
        public let lowMemoryWords: [Int]
        
        public init(highMemoryWords: [Int] = [], mediumMemoryWords: [Int] = [], lowMemoryWords: [Int] = []) {
            self.highMemoryWords = highMemoryWords
            self.mediumMemoryWords = mediumMemoryWords
            self.lowMemoryWords = lowMemoryWords
        }
    }
    
    /// 将单词按记忆度分类
    /// - Parameters:
    ///   - wordIds: 单词 ID 列表
    ///   - deckId: 词书 ID
    /// - Returns: 记忆度分类结果
    /// - Throws: DatabaseError 或其他错误
    public func categorizeByMemoryLevel(wordIds: [Int], deckId: Int) async throws -> MemoryLevelCategories {
        var highMemoryWords: [Int] = []
        var mediumMemoryWords: [Int] = []
        var lowMemoryWords: [Int] = []
        
        for wordId in wordIds {
            if let record = try await getLearningRecord(wordId: wordId, deckId: deckId) {
                let memoryLevel = record.memoryLevel
                if memoryLevel >= 80 {
                    highMemoryWords.append(wordId)
                } else if memoryLevel >= 60 {
                    mediumMemoryWords.append(wordId)
                } else {
                    lowMemoryWords.append(wordId)
                }
            } else {
                // 如果没有学习记录，默认为低记忆度
                lowMemoryWords.append(wordId)
            }
        }
        
        return MemoryLevelCategories(
            highMemoryWords: highMemoryWords,
            mediumMemoryWords: mediumMemoryWords,
            lowMemoryWords: lowMemoryWords
        )
    }
    
    /// 获取记忆度类别
    /// - Parameter memoryLevel: 记忆度（0-100）
    /// - Returns: 记忆度类别
    public func getMemoryLevelCategory(memoryLevel: Int) -> MemoryLevelCategory {
        if memoryLevel >= 80 {
            return .high
        } else if memoryLevel >= 60 {
            return .medium
        } else {
            return .low
        }
    }
    
    /// 获取记忆度颜色
    /// - Parameter memoryLevel: 记忆度（0-100）
    /// - Returns: SwiftUI Color
    @MainActor
    public func getMemoryLevelColor(memoryLevel: Int) -> Color {
        switch getMemoryLevelCategory(memoryLevel: memoryLevel) {
        case .high:
            return Theme.Colors.success // 绿色
        case .medium:
            return Theme.Colors.warning // 黄色
        case .low:
            return Theme.Colors.error // 红色
        }
    }
}

