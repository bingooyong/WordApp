//
//  LearningQueue.swift
//  WordApp
//
//  Created by Agent_AlgorithmEngineer_Core on 2024-01-15.
//  学习队列数据模型，支持新词队列和复习队列管理
//

import Foundation

/// 队列类型枚举
public enum QueueType: String, Codable, CaseIterable {
    case new = "new"           // 新词队列
    case review = "review"     // 复习队列
    
    /// 显示名称
    public var displayName: String {
        switch self {
        case .new:
            return "新词"
        case .review:
            return "复习"
        }
    }
}

/// 学习队列结构体
/// 管理新词队列和复习队列，支持队列操作和进度跟踪
public struct LearningQueue: Codable, Equatable {
    /// 新词队列
    public var newWords: [Word]
    
    /// 复习队列
    public var reviewWords: [Word]
    
    /// 当前新词索引
    public var currentNewWordIndex: Int
    
    /// 当前复习词索引
    public var currentReviewWordIndex: Int
    
    /// 每日新词目标
    public var dailyNewWordGoal: Int
    
    /// 每日复习目标
    public var dailyReviewGoal: Int
    
    /// 初始新词总数（用于进度显示，固定不变）
    public var initialNewWordCount: Int
    
    /// 初始复习词总数（用于进度显示，固定不变）
    public var initialReviewWordCount: Int
    
    /// 初始化方法
    /// - Parameters:
    ///   - newWords: 新词队列（默认空数组）
    ///   - reviewWords: 复习队列（默认空数组）
    ///   - currentNewWordIndex: 当前新词索引（默认 0）
    ///   - currentReviewWordIndex: 当前复习词索引（默认 0）
    ///   - dailyNewWordGoal: 每日新词目标（默认 20）
    ///   - dailyReviewGoal: 每日复习目标（默认 30）
    public init(
        newWords: [Word] = [],
        reviewWords: [Word] = [],
        currentNewWordIndex: Int = 0,
        currentReviewWordIndex: Int = 0,
        dailyNewWordGoal: Int = 20,
        dailyReviewGoal: Int = 30,
        initialNewWordCount: Int? = nil,
        initialReviewWordCount: Int? = nil
    ) {
        self.newWords = newWords
        self.reviewWords = reviewWords
        self.currentNewWordIndex = currentNewWordIndex
        self.currentReviewWordIndex = currentReviewWordIndex
        self.dailyNewWordGoal = dailyNewWordGoal
        self.dailyReviewGoal = dailyReviewGoal
        // 如果未指定初始总数，使用当前队列长度
        self.initialNewWordCount = initialNewWordCount ?? newWords.count
        self.initialReviewWordCount = initialReviewWordCount ?? reviewWords.count
    }
    
    // MARK: - 队列操作
    
    /// 添加新词到队列
    /// - Parameter word: 单词对象
    public mutating func addNewWord(_ word: Word) {
        newWords.append(word)
    }
    
    /// 添加复习词到队列
    /// - Parameter word: 单词对象
    public mutating func addReviewWord(_ word: Word) {
        reviewWords.append(word)
    }
    
    /// 移除当前单词
    /// - Parameter type: 队列类型
    public mutating func removeCurrentWord(type: QueueType) {
        switch type {
        case .new:
            guard !newWords.isEmpty && currentNewWordIndex < newWords.count else { return }
            newWords.remove(at: currentNewWordIndex)
            // 如果移除后索引超出范围，保持不变（会自动指向下一个）
            if currentNewWordIndex >= newWords.count && !newWords.isEmpty {
                currentNewWordIndex = newWords.count - 1
            }
        case .review:
            guard !reviewWords.isEmpty && currentReviewWordIndex < reviewWords.count else { return }
            reviewWords.remove(at: currentReviewWordIndex)
            // 如果移除后索引超出范围，保持不变（会自动指向下一个）
            if currentReviewWordIndex >= reviewWords.count && !reviewWords.isEmpty {
                currentReviewWordIndex = reviewWords.count - 1
            }
        }
    }
    
    /// 获取下一个单词
    /// - Parameter type: 队列类型
    /// - Returns: 下一个单词，如果队列为空或已到末尾返回 nil
    public func getNextWord(type: QueueType) -> Word? {
        switch type {
        case .new:
            let nextIndex = currentNewWordIndex + 1
            guard nextIndex < newWords.count else { return nil }
            return newWords[nextIndex]
        case .review:
            let nextIndex = currentReviewWordIndex + 1
            guard nextIndex < reviewWords.count else { return nil }
            return reviewWords[nextIndex]
        }
    }
    
    /// 获取当前单词
    /// - Parameter type: 队列类型
    /// - Returns: 当前单词，如果队列为空返回 nil
    public func getCurrentWord(type: QueueType) -> Word? {
        switch type {
        case .new:
            guard !newWords.isEmpty && currentNewWordIndex < newWords.count else { return nil }
            return newWords[currentNewWordIndex]
        case .review:
            guard !reviewWords.isEmpty && currentReviewWordIndex < reviewWords.count else { return nil }
            return reviewWords[currentReviewWordIndex]
        }
    }
    
    /// 检查队列是否为空
    /// - Parameter type: 队列类型
    /// - Returns: 如果队列为空返回 true
    public func isQueueEmpty(type: QueueType) -> Bool {
        switch type {
        case .new:
            return newWords.isEmpty
        case .review:
            return reviewWords.isEmpty
        }
    }
    
    /// 获取进度
    /// - Parameter type: 队列类型
    /// - Returns: (completed: 已完成数量, total: 总数量)
    /// - Note: completed 是已完成的单词数（初始总数 - 当前剩余数），total 是初始总数（固定不变）
    /// 修复：确保 total 始终使用 initialNewWordCount，如果为 0 则使用当前队列长度作为 fallback
    public func getProgress(type: QueueType) -> (completed: Int, total: Int) {
        switch type {
        case .new:
            // 如果 initialNewWordCount 为 0 或未设置，使用当前队列长度作为 total
            let total = initialNewWordCount > 0 ? initialNewWordCount : newWords.count
            // 已完成的 = 初始总数 - 当前剩余数
            let completed = total - newWords.count
            return (completed: max(0, completed), total: max(total, newWords.count))
        case .review:
            // 如果 initialReviewWordCount 为 0 或未设置，使用当前队列长度作为 total
            let total = initialReviewWordCount > 0 ? initialReviewWordCount : reviewWords.count
            // 已完成的 = 初始总数 - 当前剩余数
            let completed = total - reviewWords.count
            return (completed: max(0, completed), total: max(total, reviewWords.count))
        }
    }
    
    /// 移动到下一个单词
    /// - Parameter type: 队列类型
    /// - Returns: 下一个单词，如果已到末尾返回 nil
    @discardableResult
    public mutating func moveToNextWord(type: QueueType) -> Word? {
        switch type {
        case .new:
            guard !newWords.isEmpty else { return nil }
            currentNewWordIndex += 1
            guard currentNewWordIndex < newWords.count else {
                currentNewWordIndex = newWords.count - 1
                return nil
            }
            return newWords[currentNewWordIndex]
        case .review:
            guard !reviewWords.isEmpty else { return nil }
            currentReviewWordIndex += 1
            guard currentReviewWordIndex < reviewWords.count else {
                currentReviewWordIndex = reviewWords.count - 1
                return nil
            }
            return reviewWords[currentReviewWordIndex]
        }
    }
}

/// 学习进度结构体（用于持久化）
/// 存储队列状态到数据库或本地文件
public struct LearningProgress: Codable, Equatable {
    /// 当前新词索引
    public var currentNewWordIndex: Int
    
    /// 当前复习词索引
    public var currentReviewWordIndex: Int
    
    /// 新词队列（word_id 列表）
    public var newWordsQueue: [Int]
    
    /// 复习词队列（word_id 列表）
    public var reviewWordsQueue: [Int]
    
    /// 每日新词目标
    public var dailyNewWordGoal: Int
    
    /// 每日复习目标
    public var dailyReviewGoal: Int
    
    /// 初始新词总数（用于进度计算）
    public var initialNewWordCount: Int
    
    /// 初始复习词总数（用于进度计算）
    public var initialReviewWordCount: Int
    
    /// 最后更新时间（ISO 8601 格式）
    public var lastUpdated: String
    
    /// 初始化方法
    /// - Parameters:
    ///   - currentNewWordIndex: 当前新词索引（默认 0）
    ///   - currentReviewWordIndex: 当前复习词索引（默认 0）
    ///   - newWordsQueue: 新词队列 ID 列表（默认空数组）
    ///   - reviewWordsQueue: 复习词队列 ID 列表（默认空数组）
    ///   - dailyNewWordGoal: 每日新词目标（默认 20）
    ///   - dailyReviewGoal: 每日复习目标（默认 30）
    ///   - initialNewWordCount: 初始新词总数（默认 0）
    ///   - initialReviewWordCount: 初始复习词总数（默认 0）
    ///   - lastUpdated: 最后更新时间（默认当前时间）
    public init(
        currentNewWordIndex: Int = 0,
        currentReviewWordIndex: Int = 0,
        newWordsQueue: [Int] = [],
        reviewWordsQueue: [Int] = [],
        dailyNewWordGoal: Int = 20,
        dailyReviewGoal: Int = 30,
        initialNewWordCount: Int = 0,
        initialReviewWordCount: Int = 0,
        lastUpdated: String? = nil
    ) {
        self.currentNewWordIndex = currentNewWordIndex
        self.currentReviewWordIndex = currentReviewWordIndex
        self.newWordsQueue = newWordsQueue
        self.reviewWordsQueue = reviewWordsQueue
        self.dailyNewWordGoal = dailyNewWordGoal
        self.dailyReviewGoal = dailyReviewGoal
        self.initialNewWordCount = initialNewWordCount
        self.initialReviewWordCount = initialReviewWordCount
        let now = ISO8601DateFormatter().string(from: Date())
        self.lastUpdated = lastUpdated ?? now
    }
    
    /// 从 LearningQueue 创建 LearningProgress
    /// - Parameter queue: LearningQueue 对象
    public init(from queue: LearningQueue) {
        self.currentNewWordIndex = queue.currentNewWordIndex
        self.currentReviewWordIndex = queue.currentReviewWordIndex
        self.newWordsQueue = queue.newWords.compactMap { $0.id }
        self.reviewWordsQueue = queue.reviewWords.compactMap { $0.id }
        self.dailyNewWordGoal = queue.dailyNewWordGoal
        self.dailyReviewGoal = queue.dailyReviewGoal
        self.initialNewWordCount = queue.initialNewWordCount
        self.initialReviewWordCount = queue.initialReviewWordCount
        self.lastUpdated = ISO8601DateFormatter().string(from: Date())
    }
    
    /// 检查队列是否过期（超过一天）
    /// - Returns: 如果过期返回 true
    public func isExpired() -> Bool {
        guard let lastUpdatedDate = ISO8601DateFormatter().date(from: lastUpdated) else {
            return true
        }
        
        let calendar = Calendar.current
        let now = Date()
        
        // 检查是否超过一天
        if let daysSince = calendar.dateComponents([.day], from: lastUpdatedDate, to: now).day {
            return daysSince >= 1
        }
        
        return false
    }
}

