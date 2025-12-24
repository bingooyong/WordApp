//
//  ReviewRoundService.swift
//  WordApp
//
//  Created by Agent_AlgorithmEngineer_Core on 2024-01-15.
//  复习轮次服务，管理复习轮次和分轮逻辑
//

import Foundation
import SQLite

/// 复习轮次服务协议
@MainActor
public protocol ReviewRoundServiceProtocol {
    /// 创建复习轮次
    /// - Parameters:
    ///   - taskId: 学习任务 ID
    ///   - roundNumber: 轮次编号
    ///   - wordIds: 单词 ID 列表
    ///   - targetCount: 目标数量
    /// - Returns: 创建的复习轮次
    /// - Throws: DatabaseError 或其他错误
    func createReviewRound(taskId: Int, roundNumber: Int, wordIds: [Int], targetCount: Int) async throws -> ReviewRound
    
    /// 获取指定轮次
    /// - Parameter id: 轮次 ID
    /// - Returns: 复习轮次，如果不存在返回 nil
    /// - Throws: DatabaseError 或其他错误
    func getReviewRound(id: Int) async throws -> ReviewRound?
    
    /// 获取学习任务的所有轮次
    /// - Parameter taskId: 学习任务 ID
    /// - Returns: 复习轮次数组
    /// - Throws: DatabaseError 或其他错误
    func getReviewRounds(taskId: Int) async throws -> [ReviewRound]
    
    /// 获取当前进行中的轮次
    /// - Parameter taskId: 学习任务 ID
    /// - Returns: 当前轮次，如果不存在返回 nil
    /// - Throws: DatabaseError 或其他错误
    func getCurrentRound(taskId: Int) async throws -> ReviewRound?
    
    /// 更新复习轮次
    /// - Parameter round: 复习轮次对象
    /// - Throws: DatabaseError 或其他错误
    func updateReviewRound(_ round: ReviewRound) async throws
    
    /// 完成复习轮次
    /// - Parameter id: 轮次 ID
    /// - Throws: DatabaseError 或其他错误
    func completeReviewRound(id: Int) async throws
    
    /// 生成复习轮次（分轮逻辑）
    /// - Parameters:
    ///   - taskId: 学习任务 ID
    ///   - targetCount: 每轮目标数量（默认 50）
    /// - Returns: 复习轮次数组
    /// - Throws: DatabaseError 或其他错误
    func generateReviewRounds(taskId: Int, targetCount: Int) async throws -> [ReviewRound]
}

/// 复习轮次服务实现
@MainActor
public class ReviewRoundService: ReviewRoundServiceProtocol, ObservableObject {
    private let databaseService: DatabaseService
    private var _reviewPlanService: ReviewPlanService?
    private let reviewScheduler: ReviewScheduler
    private var _wordLearningRecordService: WordLearningRecordService?
    private var _learningTaskService: LearningTaskService?
    
    nonisolated public init(
        databaseService: DatabaseService = DatabaseService.shared,
        reviewPlanService: ReviewPlanService? = nil,
        reviewScheduler: ReviewScheduler = ReviewScheduler.shared,
        wordLearningRecordService: WordLearningRecordService? = nil,
        learningTaskService: LearningTaskService? = nil
    ) {
        self.databaseService = databaseService
        self._reviewPlanService = reviewPlanService
        self.reviewScheduler = reviewScheduler
        self._wordLearningRecordService = wordLearningRecordService
        self._learningTaskService = learningTaskService
    }
    
    private var reviewPlanService: ReviewPlanService {
        if let service = _reviewPlanService {
            return service
        }
        let service = ReviewPlanService()
        _reviewPlanService = service
        return service
    }
    
    private var wordLearningRecordService: WordLearningRecordService {
        if let service = _wordLearningRecordService {
            return service
        }
        let service = WordLearningRecordService()
        _wordLearningRecordService = service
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
    
    /// 创建复习轮次
    public func createReviewRound(taskId: Int, roundNumber: Int, wordIds: [Int], targetCount: Int) async throws -> ReviewRound {
        var round = ReviewRound(
            taskId: taskId,
            roundNumber: roundNumber,
            wordIds: wordIds,
            targetCount: targetCount
        )
        
        let roundId = try await databaseService.saveReviewRound(round)
        round.id = Int(roundId)
        return round
    }
    
    /// 获取指定轮次
    public func getReviewRound(id: Int) async throws -> ReviewRound? {
        return try await databaseService.getReviewRound(id: id)
    }
    
    /// 获取学习任务的所有轮次
    public func getReviewRounds(taskId: Int) async throws -> [ReviewRound] {
        return try await databaseService.getReviewRounds(taskId: taskId)
    }
    
    /// 获取当前进行中的轮次
    public func getCurrentRound(taskId: Int) async throws -> ReviewRound? {
        let rounds = try await getReviewRounds(taskId: taskId)
        return rounds.first { $0.completedAt == nil && $0.completedCount < $0.targetCount }
    }
    
    /// 更新复习轮次
    public func updateReviewRound(_ round: ReviewRound) async throws {
        try await databaseService.updateReviewRound(round)
    }
    
    /// 完成复习轮次
    public func completeReviewRound(id: Int) async throws {
        guard var round = try await getReviewRound(id: id) else {
            throw DatabaseError.updateFailed("复习轮次不存在: \(id)")
        }
        
        round.completedCount = round.targetCount
        round.completedAt = ISO8601DateFormatter().string(from: Date())
        try await updateReviewRound(round)
    }
    
    /// 生成复习轮次（分轮逻辑）
    public func generateReviewRounds(taskId: Int, targetCount: Int = 50) async throws -> [ReviewRound] {
        // 获取需要复习的单词列表
        let today = Date()
        let reviewWords = try await reviewScheduler.getWordsForReviewByDate(taskId: taskId, date: today)
        
        guard !reviewWords.isEmpty else {
            return []
        }
        
        // 获取学习任务以获取词书 ID
        guard let task = try await learningTaskService.getLearningTask(id: taskId) else {
            throw DatabaseError.queryFailed("学习任务不存在: \(taskId)")
        }
        
        // 按优先级排序单词
        let sortedWords = try await sortWordsByPriority(words: reviewWords, deckId: task.deckId)
        
        // 将单词列表分成多轮
        var rounds: [ReviewRound] = []
        var roundNumber = 1
        
        for i in stride(from: 0, to: sortedWords.count, by: targetCount) {
            let endIndex = min(i + targetCount, sortedWords.count)
            let wordIds = sortedWords[i..<endIndex].compactMap { $0.id }
            
            let round = try await createReviewRound(
                taskId: taskId,
                roundNumber: roundNumber,
                wordIds: wordIds,
                targetCount: targetCount
            )
            rounds.append(round)
            roundNumber += 1
        }
        
        return rounds
    }
    
    // MARK: - 辅助方法
    
    /// 按优先级排序单词
    private func sortWordsByPriority(words: [Word], deckId: Int) async throws -> [Word] {
        // 获取每个单词的记忆度
        var wordMemoryLevels: [Int: Int] = [:]
        
        for word in words {
            if let wordId = word.id {
                if let record = try await wordLearningRecordService.getLearningRecord(wordId: wordId, deckId: deckId) {
                    wordMemoryLevels[wordId] = record.memoryLevel
                } else {
                    wordMemoryLevels[wordId] = 0 // 默认记忆度为 0
                }
            }
        }
        
        // 排序：第一优先级是记忆度（低优先），第二优先级是 next_review_time（早优先）
        return words.sorted { word1, word2 in
            let memoryLevel1 = word1.id.flatMap { wordMemoryLevels[$0] } ?? 0
            let memoryLevel2 = word2.id.flatMap { wordMemoryLevels[$0] } ?? 0
            
            if memoryLevel1 != memoryLevel2 {
                return memoryLevel1 < memoryLevel2
            }
            
            // 如果记忆度相同，按 next_review_time 排序
            let time1 = word1.nextReviewTime
            let time2 = word2.nextReviewTime
            
            if time1 == nil && time2 == nil {
                return false
            }
            if time1 == nil {
                return false
            }
            if time2 == nil {
                return true
            }
            
            let formatter = ISO8601DateFormatter()
            if let date1 = formatter.date(from: time1!),
               let date2 = formatter.date(from: time2!) {
                return date1 < date2
            }
            
            return false
        }
    }
}

