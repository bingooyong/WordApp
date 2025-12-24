//
//  WordLearningRecord.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_Data on 2024-01-15.
//  单词学习记录数据模型，追踪每个单词在特定词书中的学习状态
//

import Foundation

/// 单词学习记录结构体
/// 追踪每个单词在特定词书中的学习状态、记忆度和复习历史
public struct WordLearningRecord: Codable, Identifiable, Equatable {
    /// 记录 ID（数据库主键）
    public var id: Int?
    
    /// 单词 ID（外键，关联到 words.id）
    public let wordId: Int
    
    /// 词书 ID（外键，关联到 decks.id）
    public let deckId: Int
    
    /// 熟悉度等级（0-5，默认 0）
    public var familiarityLevel: Int
    
    /// 记忆度（0-100，基于 familiarityLevel 计算）
    public var memoryLevel: Int
    
    /// 最后复习时间（ISO 8601 格式，可选）
    public var lastReviewedAt: String?
    
    /// 复习次数（默认 0）
    public var reviewCount: Int
    
    /// 是否已掌握（默认 false）
    public var isMastered: Bool
    
    /// 创建时间（ISO 8601 格式）
    public let createdAt: String
    
    /// 更新时间（ISO 8601 格式）
    public var updatedAt: String
    
    /// 用户 ID（可选，关联到 UserProfile.id，为多用户扩展预留）
    public var userId: Int?
    
    /// 初始化方法
    /// - Parameters:
    ///   - id: 记录 ID（可选，用于数据库操作）
    ///   - wordId: 单词 ID
    ///   - deckId: 词书 ID
    ///   - familiarityLevel: 熟悉度等级（默认 0）
    ///   - memoryLevel: 记忆度（默认 0，会自动计算）
    ///   - lastReviewedAt: 最后复习时间（可选）
    ///   - reviewCount: 复习次数（默认 0）
    ///   - isMastered: 是否已掌握（默认 false）
    ///   - createdAt: 创建时间（可选，默认当前时间）
    ///   - updatedAt: 更新时间（可选，默认当前时间）
    public init(
        id: Int? = nil,
        wordId: Int,
        deckId: Int,
        familiarityLevel: Int = 0,
        memoryLevel: Int? = nil,
        lastReviewedAt: String? = nil,
        reviewCount: Int = 0,
        isMastered: Bool = false,
        createdAt: String? = nil,
        updatedAt: String? = nil,
        userId: Int? = nil
    ) {
        self.id = id
        self.wordId = wordId
        self.deckId = deckId
        self.familiarityLevel = max(0, min(5, familiarityLevel)) // 限制在 0-5 范围内
        // 如果未提供 memoryLevel，则自动计算
        self.memoryLevel = memoryLevel ?? (familiarityLevel * 100 / 5)
        self.lastReviewedAt = lastReviewedAt
        self.reviewCount = reviewCount
        self.isMastered = isMastered
        let now = ISO8601DateFormatter().string(from: Date())
        self.createdAt = createdAt ?? now
        self.updatedAt = updatedAt ?? now
        self.userId = userId
    }
}

// MARK: - Codable 实现

extension WordLearningRecord {
    /// 自定义 CodingKeys，处理 JSON 字段名与 Swift 属性名的映射
    private enum CodingKeys: String, CodingKey {
        case id
        case wordId = "word_id"
        case deckId = "deck_id"
        case familiarityLevel = "familiarity_level"
        case memoryLevel = "memory_level"
        case lastReviewedAt = "last_reviewed_at"
        case reviewCount = "review_count"
        case isMastered = "is_mastered"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case userId = "user_id"
    }
}

// MARK: - 数据库操作辅助方法扩展

extension WordLearningRecord {
    /// 从数据库行创建 WordLearningRecord
    /// - Parameter row: 数据库行数据（包含 word_learning_records 表的所有字段）
    public init?(fromDatabaseRow row: [String: Any]) {
        guard let wordId = row["word_id"] as? Int,
              let deckId = row["deck_id"] as? Int else {
            return nil
        }
        
        self.id = row["id"] as? Int
        self.wordId = wordId
        self.deckId = deckId
        self.familiarityLevel = row["familiarity_level"] as? Int ?? 0
        self.memoryLevel = row["memory_level"] as? Int ?? 0
        self.lastReviewedAt = row["last_reviewed_at"] as? String
        self.reviewCount = row["review_count"] as? Int ?? 0
        self.isMastered = (row["is_mastered"] as? Int ?? 0) == 1
        self.createdAt = row["created_at"] as? String ?? ISO8601DateFormatter().string(from: Date())
        self.updatedAt = row["updated_at"] as? String ?? ISO8601DateFormatter().string(from: Date())
        self.userId = row["user_id"] as? Int
    }
    
    /// 将 WordLearningRecord 转换为数据库行数据
    /// - Returns: 数据库行字典
    public func toDatabaseRow() -> [String: Any] {
        var row: [String: Any] = [:]
        
        if let id = id {
            row["id"] = id
        }
        row["word_id"] = wordId
        row["deck_id"] = deckId
        row["familiarity_level"] = familiarityLevel
        row["memory_level"] = memoryLevel
        if let lastReviewedAt = lastReviewedAt {
            row["last_reviewed_at"] = lastReviewedAt
        }
        row["review_count"] = reviewCount
        row["is_mastered"] = isMastered ? 1 : 0
        row["created_at"] = createdAt
        row["updated_at"] = updatedAt
        if let userId = userId {
            row["user_id"] = userId
        }
        
        return row
    }
}

