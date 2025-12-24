//
//  LearningQueueService.swift
//  WordApp
//
//  Created by Agent_AlgorithmEngineer_Core on 2024-01-15.
//  学习队列管理服务，支持新词队列和复习队列的生成、更新和持久化
//

import Foundation
import SQLite

/// 学习队列服务协议
@MainActor
public protocol LearningQueueServiceProtocol {
    /// 生成学习队列
    /// - Parameters:
    ///   - newGoal: 每日新词目标
    ///   - reviewGoal: 每日复习目标
    ///   - deckIds: 选中的词书 ID 列表（可选，如果提供则只从这些词书中获取单词）
    /// - Returns: LearningQueue 对象
    /// - Throws: DatabaseError 或其他错误
    func generateLearningQueue(newGoal: Int, reviewGoal: Int, deckIds: [Int]?) async throws -> LearningQueue
    
    /// 自评后更新队列
    /// - Parameters:
    ///   - wordId: 单词 ID
    ///   - type: 队列类型
    /// - Throws: DatabaseError 或其他错误
    func updateQueueAfterFeedback(wordId: Int, type: QueueType) async throws
    
    /// 获取当前单词
    /// - Parameter type: 队列类型
    /// - Returns: 当前单词，如果队列为空返回 nil
    func getCurrentWord(type: QueueType) -> Word?
    
    /// 获取下一个单词
    /// - Parameter type: 队列类型
    /// - Returns: 下一个单词，如果队列为空或已到末尾返回 nil
    func getNextWord(type: QueueType) -> Word?
    
    /// 获取进度
    /// - Parameter type: 队列类型
    /// - Returns: (completed: 已完成数量, total: 总数量)
    func getProgress(type: QueueType) -> (completed: Int, total: Int)
    
    /// 保存学习进度
    /// - Throws: DatabaseError 或其他错误
    func saveLearningProgress() async throws
    
    /// 恢复学习队列
    /// - Returns: LearningQueue 对象
    /// - Throws: DatabaseError 或其他错误
    func restoreLearningQueue() async throws -> LearningQueue
}

/// 学习队列服务实现
@MainActor
public class LearningQueueService: LearningQueueServiceProtocol, ObservableObject {
    /// DatabaseService 依赖
    private let databaseService: DatabaseService
    
    /// WordRepository 依赖
    private let wordRepository: WordRepository
    
    /// UserFeedbackService 依赖
    private let userFeedbackService: UserFeedbackServiceProtocol
    
    /// DeckService 依赖
    private let deckService: DeckService
    
    /// 当前学习队列
    @Published public var currentQueue: LearningQueue
    
    /// 初始化方法
    /// - Parameters:
    ///   - databaseService: DatabaseService 实例（默认使用单例）
    ///   - wordRepository: WordRepository 实例（默认创建新实例）
    ///   - userFeedbackService: UserFeedbackService 实例（默认创建新实例）
    ///   - deckService: DeckService 实例（默认创建新实例）
    public init(
        databaseService: DatabaseService = DatabaseService.shared,
        wordRepository: WordRepository? = nil,
        userFeedbackService: UserFeedbackServiceProtocol? = nil,
        deckService: DeckService? = nil
    ) {
        self.databaseService = databaseService
        self.wordRepository = wordRepository ?? WordRepositoryImpl(databaseService: databaseService)
        self.userFeedbackService = userFeedbackService ?? UserFeedbackService(databaseService: databaseService)
        self.deckService = deckService ?? DeckService(databaseService: databaseService, wordRepository: wordRepository ?? WordRepositoryImpl(databaseService: databaseService))
        self.currentQueue = LearningQueue()
    }
    
    // MARK: - 队列生成逻辑
    
    /// 生成新词队列
    /// - Parameters:
    ///   - goal: 每日新词目标
    ///   - deckIds: 选中的词书 ID 列表（可选，如果提供则只从这些词书中获取单词）
    /// - Returns: Word 对象数组
    /// - Throws: DatabaseError 或其他错误
    public func generateNewWordsQueue(goal: Int, deckIds: [Int]? = nil) async throws -> [Word] {
        // 获取单词（根据是否提供了词书 ID）
        let allWords: [Word]
        if let deckIds = deckIds, !deckIds.isEmpty {
            // 从选中的词书中获取单词
            var deckWords: [Word] = []
            for deckId in deckIds {
                let words = try await deckService.getDeckWords(deckId: deckId)
                deckWords.append(contentsOf: words)
            }
            // 去重（根据单词 ID）
            var uniqueWords: [Int: Word] = [:]
            for word in deckWords {
                if let wordId = word.id {
                    uniqueWords[wordId] = word
                }
            }
            allWords = Array(uniqueWords.values)
        } else {
            // 获取所有未掌握的单词
            allWords = try wordRepository.getUnmasteredWords()
        }
        
        // 核心修复：使用 SRS 数据筛选新词
        // 新词定义：familiarityLevel = 0 且 is_mastered = 0
        // 这样更准确，因为 SRS 数据是学习状态的真实反映
        let unlearnedWords = allWords.filter { word in
            // 排除已掌握的单词
            guard !word.isMastered else { return false }
            // 筛选熟悉度等级为 0 的单词（未学习过）
            return word.familiarityLevel == 0
        }
        
        // 按优先级排序：频率降序、年份降序
        let sortedWords = unlearnedWords.sorted { word1, word2 in
            // 首先按频率降序
            if word1.frequency != word2.frequency {
                return word1.frequency > word2.frequency
            }
            
            // 如果频率相同，按年份降序（从标签中提取年份）
            let year1 = extractYear(from: word1)
            let year2 = extractYear(from: word2)
            
            if let y1 = year1, let y2 = year2 {
                return y1 > y2
            }
            
            // 如果年份不存在，频率高的优先
            return word1.frequency > word2.frequency
        }
        
        // 取前 goal 个单词
        let result = Array(sortedWords.prefix(goal))
        
        return result
    }
    
    /// 生成复习队列
    /// - Parameters:
    ///   - goal: 每日复习目标
    ///   - deckIds: 选中的词书 ID 列表（可选，如果提供则只从这些词书中获取单词）
    /// - Returns: Word 对象数组
    /// - Throws: DatabaseError 或其他错误
    /// - Note: 复习队列自动排除已标记为已掌握的单词（is_mastered = true）
    public func generateReviewWordsQueue(goal: Int, deckIds: [Int]? = nil) async throws -> [Word] {
        // 使用 ReviewScheduler 生成复习队列（自动排除已标记单词）
        let reviewScheduler = ReviewScheduler.shared
        let allReviewWords = try await reviewScheduler.generateReviewQueue()
        
        // 如果提供了词书 ID，筛选出属于这些词书的单词
        var reviewWords = allReviewWords
        if let deckIds = deckIds, !deckIds.isEmpty {
            var deckWordIds = Set<Int>()
            for deckId in deckIds {
                let words = try await deckService.getDeckWords(deckId: deckId)
                for word in words {
                    if let wordId = word.id {
                        deckWordIds.insert(wordId)
                    }
                }
            }
            // 只保留属于选中词书的单词
            reviewWords = reviewWords.filter { word in
                guard let wordId = word.id else { return false }
                return deckWordIds.contains(wordId)
            }
        }
        
        // 取前 goal 个单词
        let result = Array(reviewWords.prefix(goal))
        
        return result
    }
    
    /// 生成学习队列
    /// - Parameters:
    ///   - newGoal: 每日新词目标
    ///   - reviewGoal: 每日复习目标
    ///   - deckIds: 选中的词书 ID 列表（可选，如果提供则只从这些词书中获取单词）
    /// - Returns: LearningQueue 对象
    /// - Throws: DatabaseError 或其他错误
    public func generateLearningQueue(newGoal: Int, reviewGoal: Int, deckIds: [Int]?) async throws -> LearningQueue {
        // 生成新词队列
        let newWords = try await generateNewWordsQueue(goal: newGoal, deckIds: deckIds)
        
        // 生成复习队列
        let reviewWords = try await generateReviewWordsQueue(goal: reviewGoal, deckIds: deckIds)
        
        // 创建学习队列（记录初始总数用于进度显示）
        var queue = LearningQueue(
            newWords: newWords,
            reviewWords: reviewWords,
            currentNewWordIndex: 0,
            currentReviewWordIndex: 0,
            dailyNewWordGoal: newGoal,
            dailyReviewGoal: reviewGoal,
            initialNewWordCount: newWords.count,
            initialReviewWordCount: reviewWords.count
        )
        
        // 保存当前队列
        self.currentQueue = queue
        
        // 自动保存学习进度
        try await saveLearningProgress()
        
        return queue
    }
    
    // MARK: - 队列更新逻辑
    
    /// 自评后更新队列
    /// - Parameters:
    ///   - wordId: 单词 ID
    ///   - type: 队列类型
    /// - Throws: DatabaseError 或其他错误
    public func updateQueueAfterFeedback(wordId: Int, type: QueueType) async throws {
        // 移除已学习的单词
        currentQueue.removeCurrentWord(type: type)
        
        // 更新学习进度
        // 注意：removeCurrentWord 已经处理了索引更新
        
        // 如果当前队列为空，尝试切换到下一个队列
        if currentQueue.isQueueEmpty(type: type) {
            // 如果新词队列完成，切换到复习队列
            if type == .new && !currentQueue.isQueueEmpty(type: .review) {
                // 已经在复习队列，不需要切换
            } else if type == .review && !currentQueue.isQueueEmpty(type: .new) {
                // 复习队列完成，但新词队列还有，可以继续新词
            }
        }
        
        // 自动保存学习进度
        try await saveLearningProgress()
    }
    
    /// 移动到下一个单词
    /// - Parameter type: 队列类型
    /// - Returns: 下一个单词，如果已到末尾返回 nil
    @discardableResult
    public func moveToNextWord(type: QueueType) -> Word? {
        return currentQueue.moveToNextWord(type: type)
    }
    
    /// 切换到下一个队列
    /// - Returns: 下一个队列类型，如果所有队列都完成返回 nil
    public func switchToNextQueue() -> QueueType? {
        // 如果新词队列未完成，继续新词队列
        if !currentQueue.isQueueEmpty(type: .new) {
            let progress = currentQueue.getProgress(type: .new)
            if progress.completed < progress.total {
                return .new
            }
        }
        
        // 如果复习队列未完成，切换到复习队列
        if !currentQueue.isQueueEmpty(type: .review) {
            let progress = currentQueue.getProgress(type: .review)
            if progress.completed < progress.total {
                return .review
            }
        }
        
        // 所有队列都完成
        return nil
    }
    
    // MARK: - 队列查询方法
    
    /// 获取当前单词
    /// - Parameter type: 队列类型
    /// - Returns: 当前单词，如果队列为空返回 nil
    public func getCurrentWord(type: QueueType) -> Word? {
        return currentQueue.getCurrentWord(type: type)
    }
    
    /// 获取下一个单词
    /// - Parameter type: 队列类型
    /// - Returns: 下一个单词，如果队列为空或已到末尾返回 nil
    public func getNextWord(type: QueueType) -> Word? {
        return currentQueue.getNextWord(type: type)
    }
    
    /// 获取进度
    /// - Parameter type: 队列类型
    /// - Returns: (completed: 已完成数量, total: 总数量)
    public func getProgress(type: QueueType) -> (completed: Int, total: Int) {
        return currentQueue.getProgress(type: type)
    }
    
    // MARK: - 队列持久化
    
    /// 保存学习进度
    /// - Throws: DatabaseError 或其他错误
    public func saveLearningProgress() async throws {
        let progress = LearningProgress(from: currentQueue)
        
        // 使用数据库存储（方案 1）
        let connection = try databaseService.getConnection()
        
        // 创建 learning_progress 表（如果不存在）
        let learningProgress = Table("learning_progress")
        let id = Expression<Int64>("id")
        let currentNewWordIndex = Expression<Int>("current_new_word_index")
        let currentReviewWordIndex = Expression<Int>("current_review_word_index")
        let newWordsQueue = Expression<String>("new_words_queue")
        let reviewWordsQueue = Expression<String>("review_words_queue")
        let dailyNewWordGoal = Expression<Int>("daily_new_word_goal")
        let dailyReviewGoal = Expression<Int>("daily_review_goal")
        let initialNewWordCount = Expression<Int>("initial_new_word_count")
        let initialReviewWordCount = Expression<Int>("initial_review_word_count")
        let lastUpdated = Expression<String>("last_updated")
        
        // 创建表（如果不存在）
        do {
            try connection.run(learningProgress.create(ifNotExists: true) { t in
                t.column(id, primaryKey: .autoincrement)
                t.column(currentNewWordIndex, defaultValue: 0)
                t.column(currentReviewWordIndex, defaultValue: 0)
                t.column(newWordsQueue, defaultValue: "[]")
                t.column(reviewWordsQueue, defaultValue: "[]")
                t.column(dailyNewWordGoal, defaultValue: 20)
                t.column(dailyReviewGoal, defaultValue: 30)
                t.column(initialNewWordCount, defaultValue: 0)
                t.column(initialReviewWordCount, defaultValue: 0)
                t.column(lastUpdated)
            })
            
            // 如果表已存在但缺少新字段，尝试添加（数据库迁移）
            // 使用 ALTER TABLE 添加字段（如果不存在）
            do {
                try connection.execute("ALTER TABLE learning_progress ADD COLUMN initial_new_word_count INTEGER DEFAULT 0")
            } catch {
                // 字段可能已存在，忽略
            }
            do {
                try connection.execute("ALTER TABLE learning_progress ADD COLUMN initial_review_word_count INTEGER DEFAULT 0")
            } catch {
                // 字段可能已存在，忽略
            }
        } catch {
            // 表可能已存在，继续执行
        }
        
        // 将队列 ID 列表序列化为 JSON
        let encoder = JSONEncoder()
        let newWordsQueueJSON = try encoder.encode(progress.newWordsQueue)
        let reviewWordsQueueJSON = try encoder.encode(progress.reviewWordsQueue)
        let newWordsQueueString = String(data: newWordsQueueJSON, encoding: .utf8) ?? "[]"
        let reviewWordsQueueString = String(data: reviewWordsQueueJSON, encoding: .utf8) ?? "[]"
        
        // 检查是否已存在记录
        let existingCount = try connection.scalar(learningProgress.count)
        
        if existingCount == 0 {
            // 插入新记录
            try connection.run(learningProgress.insert(
                currentNewWordIndex <- progress.currentNewWordIndex,
                currentReviewWordIndex <- progress.currentReviewWordIndex,
                newWordsQueue <- newWordsQueueString,
                reviewWordsQueue <- reviewWordsQueueString,
                dailyNewWordGoal <- progress.dailyNewWordGoal,
                dailyReviewGoal <- progress.dailyReviewGoal,
                initialNewWordCount <- progress.initialNewWordCount,
                initialReviewWordCount <- progress.initialReviewWordCount,
                lastUpdated <- progress.lastUpdated
            ))
        } else {
            // 更新现有记录（只保留一条记录）
            try connection.run(learningProgress.update(
                currentNewWordIndex <- progress.currentNewWordIndex,
                currentReviewWordIndex <- progress.currentReviewWordIndex,
                newWordsQueue <- newWordsQueueString,
                reviewWordsQueue <- reviewWordsQueueString,
                dailyNewWordGoal <- progress.dailyNewWordGoal,
                dailyReviewGoal <- progress.dailyReviewGoal,
                initialNewWordCount <- progress.initialNewWordCount,
                initialReviewWordCount <- progress.initialReviewWordCount,
                lastUpdated <- progress.lastUpdated
            ))
        }
    }
    
    /// 加载学习进度
    /// - Returns: LearningProgress 对象，如果不存在返回 nil
    /// - Throws: DatabaseError 或其他错误
    public func loadLearningProgress() async throws -> LearningProgress? {
        let connection = try databaseService.getConnection()
        
        let learningProgress = Table("learning_progress")
        let id = Expression<Int64>("id")
        let currentNewWordIndex = Expression<Int>("current_new_word_index")
        let currentReviewWordIndex = Expression<Int>("current_review_word_index")
        let newWordsQueue = Expression<String>("new_words_queue")
        let reviewWordsQueue = Expression<String>("review_words_queue")
        let dailyNewWordGoal = Expression<Int>("daily_new_word_goal")
        let dailyReviewGoal = Expression<Int>("daily_review_goal")
        let initialNewWordCount = Expression<Int>("initial_new_word_count")
        let initialReviewWordCount = Expression<Int>("initial_review_word_count")
        let lastUpdated = Expression<String>("last_updated")
        
        // 查询记录（只取第一条）
        // 如果表不存在，返回 nil 而不是抛出错误
        do {
            guard let row = try connection.pluck(learningProgress) else {
                return nil
            }
            
            // 解析 JSON 数组
            let decoder = JSONDecoder()
            let newWordsQueueData = row[newWordsQueue].data(using: .utf8) ?? Data()
            let reviewWordsQueueData = row[reviewWordsQueue].data(using: .utf8) ?? Data()
            
            let newWordsQueueArray = try decoder.decode([Int].self, from: newWordsQueueData)
            let reviewWordsQueueArray = try decoder.decode([Int].self, from: reviewWordsQueueData)
            
            // 读取初始总数（如果字段不存在，使用队列长度作为默认值）
            let savedInitialNewWordCount: Int
            let savedInitialReviewWordCount: Int
            if let initialNewWordCountValue = try? row.get(initialNewWordCount),
               let initialReviewWordCountValue = try? row.get(initialReviewWordCount) {
                savedInitialNewWordCount = initialNewWordCountValue
                savedInitialReviewWordCount = initialReviewWordCountValue
            } else {
                // 字段不存在（旧数据），使用队列长度作为初始值
                savedInitialNewWordCount = newWordsQueueArray.count
                savedInitialReviewWordCount = reviewWordsQueueArray.count
            }
            
            // 创建 LearningProgress 对象
            let progress = LearningProgress(
                currentNewWordIndex: row[currentNewWordIndex],
                currentReviewWordIndex: row[currentReviewWordIndex],
                newWordsQueue: newWordsQueueArray,
                reviewWordsQueue: reviewWordsQueueArray,
                dailyNewWordGoal: row[dailyNewWordGoal],
                dailyReviewGoal: row[dailyReviewGoal],
                initialNewWordCount: savedInitialNewWordCount,
                initialReviewWordCount: savedInitialReviewWordCount,
                lastUpdated: row[lastUpdated]
            )
            
            return progress
        } catch {
            // 如果表不存在或查询失败，返回 nil（让调用者生成新队列）
            #if DEBUG
            print("⚠️ 加载学习进度失败: \(error.localizedDescription)，将生成新队列")
            #endif
            return nil
        }
    }
    
    // MARK: - 队列恢复逻辑
    
    /// 恢复学习队列
    /// - Returns: LearningQueue 对象
    /// - Throws: DatabaseError 或其他错误
    public func restoreLearningQueue() async throws -> LearningQueue {
        // 加载持久化数据
        guard let progress = try await loadLearningProgress() else {
            // 如果数据不存在，生成新的队列
            return try await generateLearningQueue(
                newGoal: 20,
                reviewGoal: 30,
                deckIds: nil
            )
        }
        
        // 验证队列有效性
        if progress.isExpired() {
            // 如果队列过期（超过一天），重新生成
            return try await generateLearningQueue(
                newGoal: progress.dailyNewWordGoal,
                reviewGoal: progress.dailyReviewGoal,
                deckIds: nil
            )
        }
        
        // 恢复队列：根据保存的 word_id 列表，从 Repository 查询对应的 Word 对象
        var newWords: [Word] = []
        var reviewWords: [Word] = []
        
        // 恢复新词队列
        for wordId in progress.newWordsQueue {
            if let word = try wordRepository.getWord(id: Int64(wordId)) {
                newWords.append(word)
            }
        }
        
        // 恢复复习队列
        for wordId in progress.reviewWordsQueue {
            if let word = try wordRepository.getWord(id: Int64(wordId)) {
                reviewWords.append(word)
            }
        }
        
        // 验证队列有效性（使用保存的初始总数）
        let queue = LearningQueue(
            newWords: newWords,
            reviewWords: reviewWords,
            currentNewWordIndex: progress.currentNewWordIndex,
            currentReviewWordIndex: progress.currentReviewWordIndex,
            dailyNewWordGoal: progress.dailyNewWordGoal,
            dailyReviewGoal: progress.dailyReviewGoal,
            initialNewWordCount: progress.initialNewWordCount, // 使用保存的初始总数
            initialReviewWordCount: progress.initialReviewWordCount
        )
        
        if !validateQueue(queue: queue) {
            // 如果队列无效，重新生成
            return try await generateLearningQueue(
                newGoal: progress.dailyNewWordGoal,
                reviewGoal: progress.dailyReviewGoal,
                deckIds: nil
            )
        }
        
        // 保存当前队列
        self.currentQueue = queue
        
        return queue
    }
    
    /// 验证队列有效性
    /// - Parameter queue: LearningQueue 对象
    /// - Returns: 如果队列有效返回 true
    public func validateQueue(queue: LearningQueue) -> Bool {
        // 检查队列中的单词是否仍然存在
        for word in queue.newWords {
            guard let wordId = word.id else {
                return false
            }
            // 验证单词是否存在（简单检查：ID 不为 nil）
            if wordId <= 0 {
                return false
            }
        }
        
        for word in queue.reviewWords {
            guard let wordId = word.id else {
                return false
            }
            if wordId <= 0 {
                return false
            }
        }
        
        // 检查索引是否有效
        if queue.currentNewWordIndex < 0 || 
           (!queue.newWords.isEmpty && queue.currentNewWordIndex >= queue.newWords.count) {
            return false
        }
        
        if queue.currentReviewWordIndex < 0 || 
           (!queue.reviewWords.isEmpty && queue.currentReviewWordIndex >= queue.reviewWords.count) {
            return false
        }
        
        return true
    }
    
    // MARK: - 辅助方法
    
    /// 从单词标签中提取年份
    /// - Parameter word: Word 对象
    /// - Returns: 年份，如果不存在返回 nil
    private func extractYear(from word: Word) -> Int? {
        guard let yearValues = word.tags["year"] else {
            return nil
        }
        
        // 获取第一个年份值
        for value in yearValues {
            if case .int(let year) = value {
                return year
            }
        }
        
        return nil
    }
}

