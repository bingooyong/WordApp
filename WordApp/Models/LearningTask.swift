//
//  LearningTask.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  学习任务数据模型，表示一个基于词书的学习任务
//

import Foundation

/// 学习任务结构体
/// 表示一个基于词书的学习任务，包含学习目标、进度等信息
public struct LearningTask: Codable, Identifiable, Equatable, Hashable {
    /// 学习任务 ID（数据库主键）
    public var id: Int?
    
    /// 关联的词书 ID（外键，关联到 decks.id）
    public let deckId: Int
    
    /// 每日新词目标
    public var dailyNewWordGoal: Int
    
    /// 每日复习目标
    public var dailyReviewGoal: Int
    
    /// 每日复习上限（可选，nil 表示无限制）
    public var dailyReviewLimit: Int?
    
    /// 开始日期（ISO 8601 格式，YYYY-MM-DD）
    public let startDate: String
    
    /// 当前进度（已背单词数量）
    public var currentProgress: Int
    
    /// 总单词数量（从词书获取）
    public let totalWords: Int
    
    /// 是否激活（一个用户只能有一个激活的学习任务）
    public var isActive: Bool
    
    /// 创建时间（ISO 8601 格式）
    public let createdAt: String
    
    /// 更新时间（ISO 8601 格式）
    public var updatedAt: String
    
    /// 用户 ID（可选，关联到 UserProfile.id，为多用户扩展预留）
    public var userId: Int?
    
    /// 初始化方法
    /// - Parameters:
    ///   - id: 学习任务 ID（可选，用于数据库操作）
    ///   - deckId: 关联的词书 ID
    ///   - dailyNewWordGoal: 每日新词目标（默认 20）
    ///   - dailyReviewGoal: 每日复习目标（默认 30）
    ///   - dailyReviewLimit: 每日复习上限（可选，nil 表示无限制）
    ///   - startDate: 开始日期（可选，默认当前日期）
    ///   - currentProgress: 当前进度（默认 0）
    ///   - totalWords: 总单词数量
    ///   - isActive: 是否激活（默认 false）
    ///   - createdAt: 创建时间（可选，默认当前时间）
    ///   - updatedAt: 更新时间（可选，默认当前时间）
    public init(
        id: Int? = nil,
        deckId: Int,
        dailyNewWordGoal: Int = 20,
        dailyReviewGoal: Int = 30,
        dailyReviewLimit: Int? = nil,
        startDate: String? = nil,
        currentProgress: Int = 0,
        totalWords: Int,
        isActive: Bool = false,
        createdAt: String? = nil,
        updatedAt: String? = nil,
        userId: Int? = nil
    ) {
        self.id = id
        self.deckId = deckId
        self.dailyNewWordGoal = dailyNewWordGoal
        self.dailyReviewGoal = dailyReviewGoal
        self.dailyReviewLimit = dailyReviewLimit
        
        // 格式化开始日期为 YYYY-MM-DD
        let dateFormatter = ISO8601DateFormatter()
        dateFormatter.formatOptions = [.withFullDate]
        let now = Date()
        self.startDate = startDate ?? dateFormatter.string(from: now)
        
        self.currentProgress = currentProgress
        self.totalWords = totalWords
        self.isActive = isActive
        
        let fullDateFormatter = ISO8601DateFormatter()
        let nowString = fullDateFormatter.string(from: now)
        self.createdAt = createdAt ?? nowString
        self.updatedAt = updatedAt ?? nowString
        self.userId = userId
    }
}

// MARK: - Codable 实现

extension LearningTask {
    /// 自定义 CodingKeys，处理 JSON 字段名与 Swift 属性名的映射
    private enum CodingKeys: String, CodingKey {
        case id
        case deckId = "deck_id"
        case dailyNewWordGoal = "daily_new_word_goal"
        case dailyReviewGoal = "daily_review_goal"
        case dailyReviewLimit = "daily_review_limit"
        case startDate = "start_date"
        case currentProgress = "current_progress"
        case totalWords = "total_words"
        case isActive = "is_active"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case userId = "user_id"
    }
}

// MARK: - 数据库操作辅助方法扩展

extension LearningTask {
    /// 从数据库行创建 LearningTask
    /// - Parameter row: 数据库行数据（包含 learning_tasks 表的所有字段）
    public init?(fromDatabaseRow row: [String: Any]) {
        guard let deckId = row["deck_id"] as? Int,
              let dailyNewWordGoal = row["daily_new_word_goal"] as? Int,
              let dailyReviewGoal = row["daily_review_goal"] as? Int,
              let startDate = row["start_date"] as? String,
              let totalWords = row["total_words"] as? Int else {
            return nil
        }
        
        self.id = row["id"] as? Int
        self.deckId = deckId
        self.dailyNewWordGoal = dailyNewWordGoal
        self.dailyReviewGoal = dailyReviewGoal
        self.dailyReviewLimit = row["daily_review_limit"] as? Int
        self.startDate = startDate
        self.currentProgress = row["current_progress"] as? Int ?? 0
        self.totalWords = totalWords
        self.isActive = (row["is_active"] as? Int ?? 0) == 1
        self.createdAt = row["created_at"] as? String ?? ISO8601DateFormatter().string(from: Date())
        self.updatedAt = row["updated_at"] as? String ?? ISO8601DateFormatter().string(from: Date())
        self.userId = row["user_id"] as? Int
    }
    
    /// 将 LearningTask 转换为数据库行数据
    /// - Returns: 数据库行字典
    public func toDatabaseRow() -> [String: Any] {
        var row: [String: Any] = [:]
        
        if let id = id {
            row["id"] = id
        }
        row["deck_id"] = deckId
        row["daily_new_word_goal"] = dailyNewWordGoal
        row["daily_review_goal"] = dailyReviewGoal
        if let limit = dailyReviewLimit {
            row["daily_review_limit"] = limit
        }
        row["start_date"] = startDate
        row["current_progress"] = currentProgress
        row["total_words"] = totalWords
        row["is_active"] = isActive ? 1 : 0
        row["created_at"] = createdAt
        row["updated_at"] = updatedAt
        if let userId = userId {
            row["user_id"] = userId
        }
        
        return row
    }
}

