//
//  LearningStatisticsService.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_Data on 2024-01-15.
//  学习统计服务，统计见过、学过、记住了的单词数量和坚持天数
//

import Foundation
import SQLite

/// 学习统计服务协议
@MainActor
public protocol LearningStatisticsServiceProtocol {
    /// 获取见过词数
    /// - Parameter taskId: 学习任务 ID（可选，nil 表示统计所有）
    /// - Returns: 见过词数
    /// - Throws: DatabaseError 或其他错误
    func getWordsSeenCount(taskId: Int?) async throws -> Int
    
    /// 获取学过词数
    /// - Parameter taskId: 学习任务 ID（可选，nil 表示统计所有）
    /// - Returns: 学过词数
    /// - Throws: DatabaseError 或其他错误
    func getWordsLearnedCount(taskId: Int?) async throws -> Int
    
    /// 获取记住词数
    /// - Parameter taskId: 学习任务 ID（可选，nil 表示统计所有）
    /// - Returns: 记住词数
    /// - Throws: DatabaseError 或其他错误
    func getWordsRememberedCount(taskId: Int?) async throws -> Int
    
    /// 获取坚持天数
    /// - Parameter taskId: 学习任务 ID（可选，nil 表示统计所有）
    /// - Returns: 坚持天数
    /// - Throws: DatabaseError 或其他错误
    func getConsecutiveDays(taskId: Int?) async throws -> Int
    
    /// 获取所有统计信息
    /// - Parameter taskId: 学习任务 ID（可选，nil 表示统计所有）
    /// - Returns: 学习统计对象
    /// - Throws: DatabaseError 或其他错误
    func getLearningStatistics(taskId: Int?) async throws -> LearningStatistics
}

/// 学习统计服务实现
@MainActor
public class LearningStatisticsService: LearningStatisticsServiceProtocol, ObservableObject {
    private var _wordLearningRecordService: WordLearningRecordService?
    private var _checkInService: CheckInService?
    private var _userFeedbackService: UserFeedbackService?
    private var _learningTaskService: LearningTaskService?
    private var _deckService: DeckService?
    private let databaseService: DatabaseService
    
    nonisolated public init(
        wordLearningRecordService: WordLearningRecordService? = nil,
        checkInService: CheckInService? = nil,
        userFeedbackService: UserFeedbackService? = nil,
        learningTaskService: LearningTaskService? = nil,
        deckService: DeckService? = nil,
        databaseService: DatabaseService = DatabaseService.shared
    ) {
        self._wordLearningRecordService = wordLearningRecordService
        self._checkInService = checkInService
        self._userFeedbackService = userFeedbackService
        self._learningTaskService = learningTaskService
        self._deckService = deckService
        self.databaseService = databaseService
    }
    
    private var wordLearningRecordService: WordLearningRecordService {
        if let service = _wordLearningRecordService {
            return service
        }
        let service = WordLearningRecordService()
        _wordLearningRecordService = service
        return service
    }
    
    private var checkInService: CheckInService {
        if let service = _checkInService {
            return service
        }
        let service = CheckInService()
        _checkInService = service
        return service
    }
    
    private var userFeedbackService: UserFeedbackService {
        if let service = _userFeedbackService {
            return service
        }
        let service = UserFeedbackService()
        _userFeedbackService = service
        return service
    }
    
    private var learningTaskService: LearningTaskService {
        if let service = _learningTaskService {
            return service
        }
        let service = LearningTaskService()
        _learningTaskService = service
        return service
    }
    
    private var deckService: DeckService {
        if let service = _deckService {
            return service
        }
        let service = DeckService()
        _deckService = service
        return service
    }
    
    /// 获取见过词数
    public func getWordsSeenCount(taskId: Int?) async throws -> Int {
        let connection = try databaseService.getConnection()
        
        if let taskId = taskId {
            // 统计指定学习任务的词书中的单词
            guard let task = try await learningTaskService.getLearningTask(id: taskId) else {
                return 0
            }
            
            // 获取词书中的单词 ID
            let deckWords = try await deckService.getDeckWords(deckId: task.deckId)
            let deckWordIds = Set(deckWords.compactMap { $0.id })
            
            // 统计有学习记录或自评记录的单词数量
            var seenWordIds = Set<Int>()
            
            // 从 WordLearningRecord 查询
            let learningRecords = try await wordLearningRecordService.getLearningRecords(deckId: task.deckId)
            for record in learningRecords {
                seenWordIds.insert(record.wordId)
            }
            
            // 从 UserFeedback 查询
            for wordId in deckWordIds {
                let feedbacks = try await userFeedbackService.getFeedback(wordId: wordId)
                if !feedbacks.isEmpty {
                    seenWordIds.insert(wordId)
                }
            }
            
            return seenWordIds.count
        } else {
            // 统计所有单词
            let connection = try databaseService.getConnection()
            let wordLearningRecords = Table("word_learning_records")
            let recordWordId = Expression<Int64>("word_id")
            
            var seenWordIds = Set<Int64>()
            
            // 从 WordLearningRecord 查询
            do {
                for row in try connection.prepare(wordLearningRecords.select(recordWordId)) {
                    seenWordIds.insert(row[recordWordId])
                }
            } catch {
                throw DatabaseError.queryFailed("查询见过词数失败: \(error.localizedDescription)")
            }
            
            // 从 UserFeedback 查询
            let userFeedback = Table("user_feedback")
            let feedbackWordId = Expression<Int64>("word_id")
            
            do {
                for row in try connection.prepare(userFeedback.select(feedbackWordId)) {
                    seenWordIds.insert(row[feedbackWordId])
                }
            } catch {
                // 忽略错误，继续统计
            }
            
            return seenWordIds.count
        }
    }
    
    /// 获取学过词数
    public func getWordsLearnedCount(taskId: Int?) async throws -> Int {
        let connection = try databaseService.getConnection()
        
        if let taskId = taskId {
            // 统计指定学习任务的词书中的单词
            guard let task = try await learningTaskService.getLearningTask(id: taskId) else {
                return 0
            }
            
            // 获取词书中的单词 ID
            let deckWords = try await deckService.getDeckWords(deckId: task.deckId)
            let deckWordIds = Set(deckWords.compactMap { $0.id })
            
            // 统计有自评记录的单词数量
            var learnedWordIds = Set<Int>()
            
            for wordId in deckWordIds {
                let feedbacks = try await userFeedbackService.getFeedback(wordId: wordId)
                if !feedbacks.isEmpty {
                    learnedWordIds.insert(wordId)
                }
            }
            
            return learnedWordIds.count
        } else {
            // 统计所有单词
            let userFeedback = Table("user_feedback")
            let feedbackWordId = Expression<Int64>("word_id")
            
            var learnedWordIds = Set<Int64>()
            
            do {
                for row in try connection.prepare(userFeedback.select(feedbackWordId)) {
                    learnedWordIds.insert(row[feedbackWordId])
                }
            } catch {
                throw DatabaseError.queryFailed("查询学过词数失败: \(error.localizedDescription)")
            }
            
            return learnedWordIds.count
        }
    }
    
    /// 获取记住词数
    public func getWordsRememberedCount(taskId: Int?) async throws -> Int {
        if let taskId = taskId {
            // 统计指定学习任务的词书中的单词
            guard let task = try await learningTaskService.getLearningTask(id: taskId) else {
                return 0
            }
            
            // 从 WordLearningRecord 查询已掌握的单词
            let learningRecords = try await wordLearningRecordService.getLearningRecords(deckId: task.deckId)
            let masteredCount = learningRecords.filter { $0.isMastered || $0.familiarityLevel >= 5 }.count
            
            return masteredCount
        } else {
            // 统计所有单词
            let connection = try databaseService.getConnection()
            let wordLearningRecords = Table("word_learning_records")
            let recordIsMastered = Expression<Int>("is_mastered")
            let recordFamiliarityLevel = Expression<Int>("familiarity_level")
            
            var masteredCount = 0
            
            do {
                for row in try connection.prepare(wordLearningRecords) {
                    let isMastered = row[recordIsMastered] == 1
                    let familiarityLevel = row[recordFamiliarityLevel]
                    if isMastered || familiarityLevel >= 5 {
                        masteredCount += 1
                    }
                }
            } catch {
                throw DatabaseError.queryFailed("查询记住词数失败: \(error.localizedDescription)")
            }
            
            return masteredCount
        }
    }
    
    /// 获取坚持天数
    public func getConsecutiveDays(taskId: Int?) async throws -> Int {
        if let taskId = taskId {
            return try await checkInService.getConsecutiveDays(taskId: taskId)
        } else {
            // 如果没有提供 taskId，返回所有任务中的最大连续天数
            let tasks = try await learningTaskService.getAllLearningTasks()
            var maxConsecutiveDays = 0
            
            for task in tasks {
                if let taskId = task.id {
                    let days = try await checkInService.getConsecutiveDays(taskId: taskId)
                    maxConsecutiveDays = max(maxConsecutiveDays, days)
                }
            }
            
            return maxConsecutiveDays
        }
    }
    
    /// 获取所有统计信息
    public func getLearningStatistics(taskId: Int?) async throws -> LearningStatistics {
        // 并行查询所有统计
        async let wordsSeenCount = getWordsSeenCount(taskId: taskId)
        async let wordsLearnedCount = getWordsLearnedCount(taskId: taskId)
        async let wordsRememberedCount = getWordsRememberedCount(taskId: taskId)
        async let consecutiveDays = getConsecutiveDays(taskId: taskId)
        
        return try await LearningStatistics(
            wordsSeenCount: wordsSeenCount,
            wordsLearnedCount: wordsLearnedCount,
            wordsRememberedCount: wordsRememberedCount,
            consecutiveDays: consecutiveDays
        )
    }
}

