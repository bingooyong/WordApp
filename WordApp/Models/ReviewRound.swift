//
//  ReviewRound.swift
//  WordApp
//
//  Created by Agent_AlgorithmEngineer_Core on 2024-01-15.
//  复习轮次数据模型
//

import Foundation
import SQLite

/// 复习轮次结构体
public struct ReviewRound: Codable, Identifiable, Equatable {
    /// 轮次 ID（数据库主键）
    public var id: Int?
    
    /// 学习任务 ID（外键，关联到 learning_tasks.id）
    public let taskId: Int
    
    /// 轮次编号（1, 2, 3...）
    public let roundNumber: Int
    
    /// 单词 ID 列表
    public var wordIds: [Int]
    
    /// 已完成数量（默认 0）
    public var completedCount: Int
    
    /// 目标数量（默认 50）
    public var targetCount: Int
    
    /// 开始时间（ISO 8601 格式，可选）
    public var startedAt: String?
    
    /// 完成时间（ISO 8601 格式，可选）
    public var completedAt: String?
    
    /// 创建时间（ISO 8601 格式）
    public let createdAt: String
    
    /// 更新时间（ISO 8601 格式）
    public var updatedAt: String
    
    public init(
        id: Int? = nil,
        taskId: Int,
        roundNumber: Int,
        wordIds: [Int],
        completedCount: Int = 0,
        targetCount: Int = 50,
        startedAt: String? = nil,
        completedAt: String? = nil,
        createdAt: String? = nil,
        updatedAt: String? = nil
    ) {
        self.id = id
        self.taskId = taskId
        self.roundNumber = roundNumber
        self.wordIds = wordIds
        self.completedCount = completedCount
        self.targetCount = targetCount
        self.startedAt = startedAt
        self.completedAt = completedAt
        let now = ISO8601DateFormatter().string(from: Date())
        self.createdAt = createdAt ?? now
        self.updatedAt = updatedAt ?? now
    }
}

extension ReviewRound {
    private enum CodingKeys: String, CodingKey {
        case id
        case taskId = "task_id"
        case roundNumber = "round_number"
        case wordIds = "word_ids"
        case completedCount = "completed_count"
        case targetCount = "target_count"
        case startedAt = "started_at"
        case completedAt = "completed_at"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
    
    public init?(fromDatabaseRow row: [String: Any]) {
        guard let taskId = row["task_id"] as? Int,
              let roundNumber = row["round_number"] as? Int,
              let wordIdsJson = row["word_ids"] as? String,
              let completedCount = row["completed_count"] as? Int,
              let targetCount = row["target_count"] as? Int,
              let createdAt = row["created_at"] as? String,
              let updatedAt = row["updated_at"] as? String
        else {
            return nil
        }
        
        self.id = row["id"] as? Int
        self.taskId = taskId
        self.roundNumber = roundNumber
        
        // 解析 wordIds JSON
        if let data = wordIdsJson.data(using: .utf8),
           let decodedWordIds = try? JSONDecoder().decode([Int].self, from: data) {
            self.wordIds = decodedWordIds
        } else {
            self.wordIds = []
        }
        
        self.completedCount = completedCount
        self.targetCount = targetCount
        self.startedAt = row["started_at"] as? String
        self.completedAt = row["completed_at"] as? String
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
    
    public func toDatabaseRow() -> [String: Any] {
        let now = ISO8601DateFormatter().string(from: Date())
        
        // 编码 wordIds 为 JSON
        let wordIdsJson: String
        if let data = try? JSONEncoder().encode(wordIds),
           let jsonString = String(data: data, encoding: .utf8) {
            wordIdsJson = jsonString
        } else {
            wordIdsJson = "[]"
        }
        
        var row: [String: Any] = [
            "task_id": taskId,
            "round_number": roundNumber,
            "word_ids": wordIdsJson,
            "completed_count": completedCount,
            "target_count": targetCount,
            "created_at": createdAt,
            "updated_at": now
        ]
        
        if let id = id {
            row["id"] = id
        }
        if let startedAt = startedAt {
            row["started_at"] = startedAt
        }
        if let completedAt = completedAt {
            row["completed_at"] = completedAt
        }
        
        return row
    }
}

