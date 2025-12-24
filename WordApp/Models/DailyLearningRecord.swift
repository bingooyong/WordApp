//
//  DailyLearningRecord.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_Data on 2024-01-15.
//  每日学习记录数据模型，追踪每天的学习数据
//

import Foundation

/// 每日学习记录结构体
/// 追踪每天的学习数据，包括新学单词数量、复习单词数量和学习时长
public struct DailyLearningRecord: Codable, Identifiable, Equatable {
    /// 记录 ID（数据库主键）
    public var id: Int?
    
    /// 日期（ISO 8601 格式，YYYY-MM-DD）
    public let date: String
    
    /// 学习任务 ID（外键，关联到 learning_tasks.id）
    public let taskId: Int
    
    /// 新学单词数量（默认 0）
    public var newWordCount: Int
    
    /// 复习单词数量（默认 0）
    public var reviewWordCount: Int
    
    /// 学习时长（分钟，默认 0）
    public var studyDuration: Int
    
    /// 是否已打卡（默认 false）
    public var isCheckedIn: Bool
    
    /// 成就列表（JSON 格式存储，可选）
    public var achievements: [String]
    
    /// 创建时间（ISO 8601 格式）
    public let createdAt: String
    
    /// 更新时间（ISO 8601 格式）
    public var updatedAt: String
    
    /// 用户 ID（可选，关联到 UserProfile.id，为多用户扩展预留）
    public var userId: Int?
    
    /// 初始化方法
    /// - Parameters:
    ///   - id: 记录 ID（可选，用于数据库操作）
    ///   - date: 日期（可选，默认当前日期）
    ///   - taskId: 学习任务 ID
    ///   - newWordCount: 新学单词数量（默认 0）
    ///   - reviewWordCount: 复习单词数量（默认 0）
    ///   - studyDuration: 学习时长（分钟，默认 0）
    ///   - isCheckedIn: 是否已打卡（默认 false）
    ///   - achievements: 成就列表（默认空数组）
    ///   - createdAt: 创建时间（可选，默认当前时间）
    ///   - updatedAt: 更新时间（可选，默认当前时间）
    public init(
        id: Int? = nil,
        date: String? = nil,
        taskId: Int,
        newWordCount: Int = 0,
        reviewWordCount: Int = 0,
        studyDuration: Int = 0,
        isCheckedIn: Bool = false,
        achievements: [String] = [],
        createdAt: String? = nil,
        updatedAt: String? = nil,
        userId: Int? = nil
    ) {
        self.id = id
        self.taskId = taskId
        
        // 格式化日期为 YYYY-MM-DD
        let dateFormatter = ISO8601DateFormatter()
        dateFormatter.formatOptions = [.withFullDate]
        let now = Date()
        self.date = date ?? dateFormatter.string(from: now)
        
        self.newWordCount = newWordCount
        self.reviewWordCount = reviewWordCount
        self.studyDuration = studyDuration
        self.isCheckedIn = isCheckedIn
        self.achievements = achievements
        
        let fullDateFormatter = ISO8601DateFormatter()
        let nowString = fullDateFormatter.string(from: now)
        self.createdAt = createdAt ?? nowString
        self.updatedAt = updatedAt ?? nowString
        self.userId = userId
    }
}

// MARK: - Codable 实现

extension DailyLearningRecord {
    /// 自定义 CodingKeys，处理 JSON 字段名与 Swift 属性名的映射
    private enum CodingKeys: String, CodingKey {
        case id
        case date
        case taskId = "task_id"
        case newWordCount = "new_word_count"
        case reviewWordCount = "review_word_count"
        case studyDuration = "study_duration"
        case isCheckedIn = "is_checked_in"
        case achievements
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case userId = "user_id"
    }
}

// MARK: - 数据库操作辅助方法扩展

extension DailyLearningRecord {
    /// 从数据库行创建 DailyLearningRecord
    /// - Parameter row: 数据库行数据（包含 daily_learning_records 表的所有字段）
    public init?(fromDatabaseRow row: [String: Any]) {
        guard let date = row["date"] as? String,
              let taskId = row["task_id"] as? Int else {
            return nil
        }
        
        self.id = row["id"] as? Int
        self.date = date
        self.taskId = taskId
        self.newWordCount = row["new_word_count"] as? Int ?? 0
        self.reviewWordCount = row["review_word_count"] as? Int ?? 0
        self.studyDuration = row["study_duration"] as? Int ?? 0
        self.isCheckedIn = (row["is_checked_in"] as? Int ?? 0) == 1
        
        // 解析成就列表（JSON 格式）
        if let achievementsJson = row["achievements"] as? String,
           let data = achievementsJson.data(using: .utf8),
           let achievements = try? JSONDecoder().decode([String].self, from: data) {
            self.achievements = achievements
        } else {
            self.achievements = []
        }
        
        self.createdAt = row["created_at"] as? String ?? ISO8601DateFormatter().string(from: Date())
        self.updatedAt = row["updated_at"] as? String ?? ISO8601DateFormatter().string(from: Date())
        self.userId = row["user_id"] as? Int
    }
    
    /// 将 DailyLearningRecord 转换为数据库行数据
    /// - Returns: 数据库行字典
    public func toDatabaseRow() -> [String: Any] {
        var row: [String: Any] = [:]
        
        if let id = id {
            row["id"] = id
        }
        row["date"] = date
        row["task_id"] = taskId
        row["new_word_count"] = newWordCount
        row["review_word_count"] = reviewWordCount
        row["study_duration"] = studyDuration
        row["is_checked_in"] = isCheckedIn ? 1 : 0
        
        // 序列化成就列表为 JSON
        if let data = try? JSONEncoder().encode(achievements),
           let jsonString = String(data: data, encoding: .utf8) {
            row["achievements"] = jsonString
        } else {
            row["achievements"] = "[]"
        }
        
        row["created_at"] = createdAt
        row["updated_at"] = updatedAt
        if let userId = userId {
            row["user_id"] = userId
        }
        
        return row
    }
}

