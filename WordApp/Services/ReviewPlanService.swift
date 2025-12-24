//
//  ReviewPlanService.swift
//  WordApp
//
//  Created by Agent_AlgorithmEngineer_Core on 2024-01-15.
//  复习计划服务，生成未来几天的复习计划
//

import Foundation

/// 复习计划服务协议
@MainActor
public protocol ReviewPlanServiceProtocol {
    /// 生成未来 N 天的复习计划（默认 5 天）
    /// - Parameters:
    ///   - taskId: 学习任务 ID
    ///   - days: 天数（默认 5）
    /// - Returns: 复习计划
    /// - Throws: DatabaseError 或其他错误
    func generateReviewPlan(taskId: Int, days: Int) async throws -> ReviewPlan
    
    /// 获取今日待复习总数
    /// - Parameter taskId: 学习任务 ID
    /// - Returns: 今日待复习总数
    /// - Throws: DatabaseError 或其他错误
    func getTodayReviewCount(taskId: Int) async throws -> Int
    
    /// 将单词按记忆度分为三类
    /// - Parameters:
    ///   - wordIds: 单词 ID 列表
    ///   - deckId: 词书 ID
    /// - Returns: 分类结果（highMemoryCount, mediumMemoryCount, lowMemoryCount）
    /// - Throws: DatabaseError 或其他错误
    func categorizeWordsByMemoryLevel(wordIds: [Int], deckId: Int) async throws -> (highMemory: [Int], mediumMemory: [Int], lowMemory: [Int])
}

/// 复习计划服务实现
@MainActor
public class ReviewPlanService: ReviewPlanServiceProtocol, ObservableObject {
    private let reviewScheduler: ReviewScheduler
    private var _wordLearningRecordService: WordLearningRecordService?
    private var _learningTaskService: LearningTaskService?
    private var _deckService: DeckService?
    private var _wordRepository: WordRepository?
    
    nonisolated public init(
        reviewScheduler: ReviewScheduler = ReviewScheduler.shared,
        wordLearningRecordService: WordLearningRecordService? = nil,
        learningTaskService: LearningTaskService? = nil,
        deckService: DeckService? = nil,
        wordRepository: WordRepository? = nil
    ) {
        self.reviewScheduler = reviewScheduler
        self._wordLearningRecordService = wordLearningRecordService
        self._learningTaskService = learningTaskService
        self._deckService = deckService
        self._wordRepository = wordRepository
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
    
    private var deckService: DeckService {
        if let service = _deckService {
            return service
        }
        let service = DeckService()
        _deckService = service
        return service
    }
    
    private var wordRepository: WordRepository {
        if let repo = _wordRepository {
            return repo
        }
        let repo = WordRepositoryImpl()
        _wordRepository = repo
        return repo
    }
    
    /// 生成未来 N 天的复习计划
    public func generateReviewPlan(taskId: Int, days: Int = 5) async throws -> ReviewPlan {
        // 获取学习任务
        guard let task = try await learningTaskService.getLearningTask(id: taskId) else {
            throw DatabaseError.queryFailed("学习任务不存在: \(taskId)")
        }
        
        // 获取词书中的单词
        let deckWords = try await deckService.getDeckWords(deckId: task.deckId)
        let deckWordIds = Set(deckWords.compactMap { $0.id })
        
        // 获取今日待复习总数
        let todayReviewCount = try await getTodayReviewCount(taskId: taskId)
        
        // 生成每日复习计划
        var dailyPlans: [DailyReviewPlan] = []
        let calendar = Calendar.current
        let dateFormatter = ISO8601DateFormatter()
        dateFormatter.formatOptions = [.withFullDate]
        
        for dayOffset in 0..<days {
            guard let date = calendar.date(byAdding: .day, value: dayOffset, to: Date()) else {
                continue
            }
            let dateString = dateFormatter.string(from: date)
            
            // 预测该日期需要复习的单词数量
            let reviewWords = try await reviewScheduler.predictReviewCount(taskId: taskId, date: date)
            
            // 获取该日期需要复习的单词 ID 列表
            let wordsForDate = try await reviewScheduler.getWordsForReviewByDate(taskId: taskId, date: date)
            let wordIds = wordsForDate.compactMap { $0.id }.filter { deckWordIds.contains($0) }
            
            // 按记忆度分类
            let (highMemory, mediumMemory, lowMemory) = try await categorizeWordsByMemoryLevel(wordIds: wordIds, deckId: task.deckId)
            
            let dailyPlan = DailyReviewPlan(
                date: dateString,
                totalCount: reviewWords,
                highMemoryCount: highMemory.count,
                mediumMemoryCount: mediumMemory.count,
                lowMemoryCount: lowMemory.count
            )
            dailyPlans.append(dailyPlan)
        }
        
        return ReviewPlan(
            taskId: taskId,
            dailyPlans: dailyPlans,
            totalReviewCount: todayReviewCount
        )
    }
    
    /// 获取今日待复习总数
    public func getTodayReviewCount(taskId: Int) async throws -> Int {
        return try await reviewScheduler.getTodayReviewCount(taskId: taskId)
    }
    
    /// 将单词按记忆度分为三类
    public func categorizeWordsByMemoryLevel(wordIds: [Int], deckId: Int) async throws -> (highMemory: [Int], mediumMemory: [Int], lowMemory: [Int]) {
        var highMemory: [Int] = []
        var mediumMemory: [Int] = []
        var lowMemory: [Int] = []
        
        for wordId in wordIds {
            if let record = try await wordLearningRecordService.getLearningRecord(wordId: wordId, deckId: deckId) {
                let memoryLevel = record.memoryLevel
                if memoryLevel >= 80 {
                    highMemory.append(wordId)
                } else if memoryLevel >= 60 {
                    mediumMemory.append(wordId)
                } else {
                    lowMemory.append(wordId)
                }
            } else {
                // 如果没有学习记录，默认为低记忆度
                lowMemory.append(wordId)
            }
        }
        
        return (highMemory, mediumMemory, lowMemory)
    }
}

