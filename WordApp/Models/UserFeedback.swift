//
//  UserFeedback.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  用户自评反馈数据模型
//

import Foundation

/// 反馈类型枚举
public enum FeedbackType: String, Codable, CaseIterable {
    case known = "known"      // 认识
    case fuzzy = "fuzzy"      // 模糊
    case unknown = "unknown" // 不认识
    
    /// 显示名称
    public var displayName: String {
        switch self {
        case .known:
            return "认识"
        case .fuzzy:
            return "模糊"
        case .unknown:
            return "不认识"
        }
    }
    
    /// 图标名称
    public var iconName: String {
        switch self {
        case .known:
            return "hand.thumbsup.fill"
        case .fuzzy:
            return "questionmark.circle.fill"
        case .unknown:
            return "hand.thumbsdown.fill"
        }
    }
    
    /// 颜色（用于按钮）
    public var color: String {
        switch self {
        case .known:
            return "green"
        case .fuzzy:
            return "yellow"
        case .unknown:
            return "red"
        }
    }
}

/// 用户反馈数据模型
public struct UserFeedback: Codable, Identifiable, Equatable {
    /// 反馈 ID（数据库主键）
    public var id: Int?
    
    /// 单词 ID（外键）
    public let wordId: Int
    
    /// 反馈类型
    public let feedbackType: FeedbackType
    
    /// 时间戳（ISO 8601 格式）
    public let timestamp: String
    
    /// 创建时间（ISO 8601 格式）
    public let createdAt: String
    
    /// 初始化方法
    /// - Parameters:
    ///   - id: 反馈 ID（可选）
    ///   - wordId: 单词 ID
    ///   - feedbackType: 反馈类型
    ///   - timestamp: 时间戳（可选，默认当前时间）
    ///   - createdAt: 创建时间（可选，默认当前时间）
    public init(
        id: Int? = nil,
        wordId: Int,
        feedbackType: FeedbackType,
        timestamp: String? = nil,
        createdAt: String? = nil
    ) {
        self.id = id
        self.wordId = wordId
        self.feedbackType = feedbackType
        let now = ISO8601DateFormatter().string(from: Date())
        self.timestamp = timestamp ?? now
        self.createdAt = createdAt ?? now
    }
    
    /// 从数据库行创建 UserFeedback
    /// - Parameter row: 数据库行数据
    public init?(fromDatabaseRow row: [String: Any]) {
        guard let wordId = row["word_id"] as? Int64,
              let feedbackTypeString = row["feedback_type"] as? String,
              let feedbackType = FeedbackType(rawValue: feedbackTypeString),
              let timestamp = row["timestamp"] as? String,
              let createdAt = row["created_at"] as? String else {
            return nil
        }
        
        self.id = row["id"] as? Int
        self.wordId = Int(wordId)
        self.feedbackType = feedbackType
        self.timestamp = timestamp
        self.createdAt = createdAt
    }
    
    /// 转换为数据库行数据
    /// - Returns: 数据库行字典
    public func toDatabaseRow() -> [String: Any] {
        var row: [String: Any] = [:]
        if let id = id {
            row["id"] = id
        }
        row["word_id"] = wordId
        row["feedback_type"] = feedbackType.rawValue
        row["timestamp"] = timestamp
        row["created_at"] = createdAt
        return row
    }
}

/// 自评统计数据结构
public struct FeedbackStats {
    /// 当日自评总次数
    public let todayCount: Int
    
    /// 正确率（认识反馈占比）
    public let accuracy: Double
    
    /// 认识次数
    public let knownCount: Int
    
    /// 模糊次数
    public let fuzzyCount: Int
    
    /// 不认识次数
    public let unknownCount: Int
    
    /// 初始化方法
    public init(
        todayCount: Int = 0,
        accuracy: Double = 0.0,
        knownCount: Int = 0,
        fuzzyCount: Int = 0,
        unknownCount: Int = 0
    ) {
        self.todayCount = todayCount
        self.accuracy = accuracy
        self.knownCount = knownCount
        self.fuzzyCount = fuzzyCount
        self.unknownCount = unknownCount
    }
}

