//
//  CheckInRecord.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_Data on 2024-01-15.
//  打卡记录数据模型
//

import Foundation
import SQLite

/// 打卡记录结构体
public struct CheckInRecord: Codable, Identifiable, Equatable {
    /// 记录 ID（数据库主键）
    public var id: Int?
    
    /// 日期（ISO 8601 格式，YYYY-MM-DD）
    public let date: String
    
    /// 学习任务 ID（外键，关联到 learning_tasks.id）
    public let taskId: Int
    
    /// 是否补卡（默认 false）
    public var isMakeup: Bool
    
    /// 创建时间（ISO 8601 格式）
    public let createdAt: String
    
    /// 用户 ID（可选，关联到 UserProfile.id，为多用户扩展预留）
    public var userId: Int?
    
    public init(
        id: Int? = nil,
        date: String,
        taskId: Int,
        isMakeup: Bool = false,
        createdAt: String? = nil,
        userId: Int? = nil
    ) {
        self.id = id
        self.date = date
        self.taskId = taskId
        self.isMakeup = isMakeup
        let now = ISO8601DateFormatter().string(from: Date())
        self.createdAt = createdAt ?? now
        self.userId = userId
    }
}

extension CheckInRecord {
    private enum CodingKeys: String, CodingKey {
        case id
        case date
        case taskId = "task_id"
        case isMakeup = "is_makeup"
        case createdAt = "created_at"
        case userId = "user_id"
    }
    
    public init?(fromDatabaseRow row: [String: Any]) {
        guard let date = row["date"] as? String,
              let taskId = row["task_id"] as? Int,
              let isMakeupInt = row["is_makeup"] as? Int,
              let createdAt = row["created_at"] as? String
        else {
            return nil
        }
        
        self.id = row["id"] as? Int
        self.date = date
        self.taskId = taskId
        self.isMakeup = (isMakeupInt == 1)
        self.createdAt = createdAt
        self.userId = row["user_id"] as? Int
    }
    
    public func toDatabaseRow() -> [String: Any] {
        var row: [String: Any] = [
            "date": date,
            "task_id": taskId,
            "is_makeup": isMakeup ? 1 : 0,
            "created_at": createdAt
        ]
        if let id = id {
            row["id"] = id
        }
        if let userId = userId {
            row["user_id"] = userId
        }
        return row
    }
}

