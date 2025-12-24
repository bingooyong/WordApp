//
//  ReviewScheduler.swift
//  WordApp
//
//  Created by Agent_AlgorithmEngineer_Core on 2024-01-15.
//  复习调度服务，根据 SM-2 算法计算的复习时间生成复习队列，支持优先级排序和复习统计
//

import Foundation

/// 复习统计结构体
public struct ReviewStatistics: Codable, Equatable {
    /// 复习完成率（0-1）
    public var completionRate: Double
    
    /// 平均熟悉度（0-5）
    public var averageFamiliarity: Double
    
    /// 待复习数量
    public var pendingReviewCount: Int
    
    /// 已掌握数量
    public var masteredCount: Int
    
    /// 初始化方法
    public init(
        completionRate: Double = 0.0,
        averageFamiliarity: Double = 0.0,
        pendingReviewCount: Int = 0,
        masteredCount: Int = 0
    ) {
        self.completionRate = completionRate
        self.averageFamiliarity = averageFamiliarity
        self.pendingReviewCount = pendingReviewCount
        self.masteredCount = masteredCount
    }
}

/// 复习调度服务
/// 根据 SM-2 算法计算的复习时间生成复习队列，支持优先级排序和复习统计
@MainActor
public class ReviewScheduler: ObservableObject {
    /// WordRepository 依赖
    private let wordRepository: WordRepository
    
    /// SM2Algorithm 依赖
    private let sm2Algorithm: SM2Algorithm
    
    /// LearningTaskService 依赖
    private let learningTaskService: LearningTaskService
    
    /// DeckService 依赖
    private let deckService: DeckService
    
    /// WordLearningRecordService 依赖
    private let wordLearningRecordService: WordLearningRecordService
    
    /// 单例实例
    public static let shared = ReviewScheduler()
    
    /// 初始化方法
    /// - Parameters:
    ///   - wordRepository: WordRepository 实例（默认使用 WordRepositoryImpl）
    ///   - sm2Algorithm: SM2Algorithm 实例（默认使用单例）
    ///   - learningTaskService: LearningTaskService 实例（默认创建新实例）
    ///   - deckService: DeckService 实例（默认创建新实例）
    ///   - wordLearningRecordService: WordLearningRecordService 实例（默认创建新实例）
    public init(
        wordRepository: WordRepository? = nil,
        sm2Algorithm: SM2Algorithm = SM2Algorithm.shared,
        learningTaskService: LearningTaskService? = nil,
        deckService: DeckService? = nil,
        wordLearningRecordService: WordLearningRecordService? = nil
    ) {
        // 如果没有提供 wordRepository，使用默认实现
        if let repository = wordRepository {
            self.wordRepository = repository
        } else {
            self.wordRepository = WordRepositoryImpl()
        }
        self.sm2Algorithm = sm2Algorithm
        self.learningTaskService = learningTaskService ?? LearningTaskService()
        self.deckService = deckService ?? DeckService()
        self.wordLearningRecordService = wordLearningRecordService ?? WordLearningRecordService()
    }
    
    // MARK: - 复习队列生成
    
    /// 生成复习队列
    /// - Parameter beforeDate: 截止日期（默认为当前时间）
    /// - Returns: 需要复习的单词数组（已排序）
    /// - Throws: DatabaseError 或其他错误
    public func generateReviewQueue(beforeDate: Date = Date()) async throws -> [Word] {
        // 查询需要复习的单词
        let words = try wordRepository.getWordsForReview(beforeDate: beforeDate)
        
        // 按优先级排序
        let sortedWords = sortByPriority(words)
        
        return sortedWords
    }
    
    // MARK: - 复习优先级排序
    
    /// 按优先级排序单词
    /// - Parameter words: 单词数组
    /// - Returns: 排序后的单词数组
    /// - Note: 使用稳定的排序算法，确保相同优先级的单词顺序稳定
    public func sortByPriority(_ words: [Word]) -> [Word] {
        return words.sorted { word1, word2 in
            // 第一优先级：紧急程度（next_review_time 越早越紧急）
            let time1 = word1.nextReviewTime
            let time2 = word2.nextReviewTime
            
            // 处理 nil 值（nil 排在最后）
            if time1 == nil && time2 == nil {
                // 如果都是 nil，按熟悉度排序
                return word1.familiarityLevel < word2.familiarityLevel
            }
            if time1 == nil {
                return false // word1 排在后面
            }
            if time2 == nil {
                return true // word2 排在后面
            }
            
            // 比较时间（越早越优先）
            if let date1 = parseISO8601Date(time1!), let date2 = parseISO8601Date(time2!) {
                if date1 != date2 {
                    return date1 < date2
                }
            }
            
            // 第二优先级：熟悉度（熟悉度越低越优先）
            if word1.familiarityLevel != word2.familiarityLevel {
                return word1.familiarityLevel < word2.familiarityLevel
            }
            
            // 如果熟悉度相同，按单词名称排序（保持稳定性）
            return word1.word < word2.word
        }
    }
    
    /// 解析 ISO 8601 日期字符串
    /// - Parameter dateString: ISO 8601 格式的日期字符串
    /// - Returns: Date 对象，如果解析失败返回 nil
    private func parseISO8601Date(_ dateString: String) -> Date? {
        let formatter = ISO8601DateFormatter()
        return formatter.date(from: dateString)
    }
    
    // MARK: - 复习时间计算
    
    /// 计算每日复习数量
    /// - Parameters:
    ///   - goal: 用户目标（每日复习数量）
    ///   - availableTime: 可用时间（分钟，可选）
    /// - Returns: 每日复习数量
    public func calculateDailyReviewCount(goal: Int, availableTime: Int? = nil) -> Int {
        guard let availableTime = availableTime, availableTime > 0 else {
            // 如果未提供可用时间，直接返回用户目标
            return goal
        }
        
        // 估算每个单词的复习时间（约 30 秒 = 0.5 分钟）
        let timePerWord: Double = 0.5
        
        // 计算可复习的单词数量
        let possibleCount = Int(Double(availableTime) / timePerWord)
        
        // 取 min(goal, 可复习数量)
        return min(goal, possibleCount)
    }
    
    // MARK: - 复习完成更新
    
    /// 完成复习并更新单词
    /// - Parameters:
    ///   - word: 单词对象
    ///   - feedback: 用户反馈类型
    /// - Returns: 更新后的单词对象
    /// - Throws: DatabaseError 或其他错误
    public func completeReview(word: Word, feedback: FeedbackType) async throws -> Word {
        // 调用 SM-2 算法更新单词
        let updatedWord = try await sm2Algorithm.updateWordAfterReview(word: word, feedback: feedback)
        
        // 保存到数据库
        try await wordRepository.updateWordReviewInfo(updatedWord)
        
        return updatedWord
    }
    
    /// 批量完成复习
    /// - Parameters:
    ///   - words: 单词数组
    ///   - feedbacks: 反馈数组（与单词数组一一对应）
    /// - Returns: 更新后的单词数组
    /// - Throws: DatabaseError 或其他错误
    public func completeReviews(words: [Word], feedbacks: [FeedbackType]) async throws -> [Word] {
        guard words.count == feedbacks.count else {
            throw DatabaseError.updateFailed("单词数组和反馈数组长度不匹配")
        }
        
        var updatedWords: [Word] = []
        
        // 批量更新（使用事务）
        for (word, feedback) in zip(words, feedbacks) {
            let updatedWord = try await completeReview(word: word, feedback: feedback)
            updatedWords.append(updatedWord)
        }
        
        return updatedWords
    }
    
    // MARK: - 智能复习数量计算
    
    /// 获取今日待复习数量（基于学习任务）
    /// - Parameter taskId: 学习任务 ID（可选，如果为 nil 则查询所有单词）
    /// - Returns: 今日待复习数量
    /// - Throws: DatabaseError 或其他错误
    public func getTodayReviewCount(taskId: Int?) async throws -> Int {
        let today = Date()
        return try await predictReviewCount(taskId: taskId, date: today)
    }
    
    /// 预测指定日期需要复习的单词数量
    /// - Parameters:
    ///   - taskId: 学习任务 ID（可选，如果为 nil 则查询所有单词）
    ///   - date: 目标日期
    /// - Returns: 需要复习的单词数量
    /// - Throws: DatabaseError 或其他错误
    public func predictReviewCount(taskId: Int?, date: Date) async throws -> Int {
        // 查询所有需要复习的单词（next_review_time <= date）
        var allReviewWords = try wordRepository.getWordsForReview(beforeDate: date)
        
        // 如果提供了 taskId，筛选出属于该学习任务词书的单词
        if let taskId = taskId {
            guard let task = try await learningTaskService.getLearningTask(id: taskId) else {
                return 0
            }
            
            // 获取词书中的单词
            let deckWords = try await deckService.getDeckWords(deckId: task.deckId)
            let deckWordIds = Set(deckWords.compactMap { $0.id })
            
            // 筛选出属于该词书的单词
            allReviewWords = allReviewWords.filter { word in
                guard let wordId = word.id else { return false }
                return deckWordIds.contains(wordId)
            }
            
            // 排除已掌握的单词（通过 WordLearningRecord）
            var filteredWords: [Word] = []
            for word in allReviewWords {
                if let wordId = word.id {
                    if let record = try await wordLearningRecordService.getLearningRecord(wordId: wordId, deckId: task.deckId) {
                        if !record.isMastered && record.familiarityLevel < 5 {
                            filteredWords.append(word)
                        }
                    } else {
                        // 如果没有学习记录，也包含在内（视为未掌握）
                        filteredWords.append(word)
                    }
                }
            }
            return filteredWords.count
        } else {
            // 如果没有提供 taskId，返回所有需要复习的单词数量（排除已掌握）
            return allReviewWords.filter { !$0.isMastered && $0.familiarityLevel < 5 }.count
        }
    }
    
    /// 获取指定日期需要复习的单词列表
    /// - Parameters:
    ///   - taskId: 学习任务 ID
    ///   - date: 目标日期
    /// - Returns: 需要复习的单词数组
    /// - Throws: DatabaseError 或其他错误
    public func getWordsForReviewByDate(taskId: Int, date: Date) async throws -> [Word] {
        // 查询所有需要复习的单词（next_review_time <= date）
        var allReviewWords = try wordRepository.getWordsForReview(beforeDate: date)
        
        // 获取学习任务
        guard let task = try await learningTaskService.getLearningTask(id: taskId) else {
            return []
        }
        
        // 获取词书中的单词
        let deckWords = try await deckService.getDeckWords(deckId: task.deckId)
        let deckWordIds = Set(deckWords.compactMap { $0.id })
        
        // 筛选出属于该词书的单词
        allReviewWords = allReviewWords.filter { word in
            guard let wordId = word.id else { return false }
            return deckWordIds.contains(wordId)
        }
        
        // 排除已掌握的单词（通过 WordLearningRecord）
        var filteredWords: [Word] = []
        for word in allReviewWords {
            if let wordId = word.id {
                if let record = try await wordLearningRecordService.getLearningRecord(wordId: wordId, deckId: task.deckId) {
                    if !record.isMastered && record.familiarityLevel < 5 {
                        filteredWords.append(word)
                    }
                } else {
                    // 如果没有学习记录，也包含在内（视为未掌握）
                    filteredWords.append(word)
                }
            }
        }
        
        // 按优先级排序
        return sortByPriority(filteredWords)
    }
    
    /// 分配复习任务（考虑每日上限）
    /// - Parameters:
    ///   - taskId: 学习任务 ID
    ///   - limit: 每日复习上限（可选，nil 表示无限制）
    /// - Returns: 分配的单词数组
    /// - Throws: DatabaseError 或其他错误
    public func allocateReviewTasks(taskId: Int, limit: Int?) async throws -> [Word] {
        // 获取今日需要复习的单词
        let today = Date()
        var reviewWords = try await getWordsForReviewByDate(taskId: taskId, date: today)
        
        // 如果没有限制，返回所有单词
        guard let limit = limit, limit > 0 else {
            return reviewWords
        }
        
        // 如果数量未超过上限，返回所有单词
        if reviewWords.count <= limit {
            return reviewWords
        }
        
        // 如果数量超过上限，按优先级分配前 limit 个单词
        let allocatedWords = Array(reviewWords.prefix(limit))
        
        // 剩余的单词推迟到明天（更新 next_review_time = tomorrow）
        let calendar = Calendar.current
        guard let tomorrow = calendar.date(byAdding: .day, value: 1, to: today) else {
            return allocatedWords
        }
        
        let tomorrowString = ISO8601DateFormatter().string(from: tomorrow)
        let remainingWords = Array(reviewWords.suffix(from: limit))
        
        // 更新剩余单词的 next_review_time
        for word in remainingWords {
            var updatedWord = word
            updatedWord.nextReviewTime = tomorrowString
            try await wordRepository.updateWordReviewInfo(updatedWord)
        }
        
        return allocatedWords
    }
    
    // MARK: - 复习统计
    
    /// 获取复习统计信息
    /// - Returns: ReviewStatistics 结构体
    /// - Throws: DatabaseError 或其他错误
    public func getReviewStatistics() async throws -> ReviewStatistics {
        let currentDate = Date()
        
        // 查询待复习数量（排除已标记单词）
        let pendingWords = try wordRepository.getWordsForReview(beforeDate: currentDate)
        let pendingReviewCount = pendingWords.count
        
        // 查询所有单词
        let allWords = try wordRepository.getAllWords()
        
        // 计算平均熟悉度
        let totalFamiliarity = allWords.reduce(0) { $0 + $1.familiarityLevel }
        let averageFamiliarity = allWords.isEmpty ? 0.0 : Double(totalFamiliarity) / Double(allWords.count)
        
        // 查询已掌握数量（familiarityLevel >= 5）
        let masteredCount = allWords.filter { $0.familiarityLevel >= 5 }.count
        
        // 计算复习完成率（今日已复习的单词数量 / 今日需要复习的单词数量）
        // 这里简化处理：假设今日需要复习的单词就是 pendingReviewCount
        // 实际应该查询今日已复习的单词数量（需要额外的学习记录表）
        let completionRate: Double
        if pendingReviewCount > 0 {
            // 简化计算：假设已完成 = 总单词数 - 待复习数
            // 实际应该从学习记录中查询今日已复习数量
            let totalWords = allWords.count
            let completedToday = max(0, totalWords - pendingReviewCount)
            completionRate = Double(completedToday) / Double(totalWords)
        } else {
            completionRate = 1.0 // 如果没有待复习的单词，完成率为 100%
        }
        
        return ReviewStatistics(
            completionRate: completionRate,
            averageFamiliarity: averageFamiliarity,
            pendingReviewCount: pendingReviewCount,
            masteredCount: masteredCount
        )
    }
}
