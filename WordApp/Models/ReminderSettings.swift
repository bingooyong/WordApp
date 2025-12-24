//
//  ReminderSettings.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  提醒设置数据模型，存储学习提醒配置
//

import Foundation

/// 提醒设置结构体
/// 存储学习提醒配置，包括提醒时间、提醒日期等
public struct ReminderSettings: Codable, Identifiable, Equatable {
    /// 设置 ID（数据库主键）
    public var id: Int?
    
    /// 是否启用提醒（默认 false）
    public var enabled: Bool
    
    /// 提醒时间（HH:mm 格式，如 "09:00"）
    public var reminderTime: String
    
    /// 提醒日期（周一到周日，1-7，多选）
    public var reminderDays: [Int]
    
    /// 用户 ID（可选，关联到 UserProfile.id，为多用户扩展预留）
    public var userId: Int?
    
    /// 创建时间（ISO 8601 格式）
    public let createdAt: String
    
    /// 更新时间（ISO 8601 格式）
    public var updatedAt: String
    
    /// 初始化方法
    /// - Parameters:
    ///   - id: 设置 ID（可选，用于数据库操作）
    ///   - enabled: 是否启用提醒（默认 false）
    ///   - reminderTime: 提醒时间（默认 "09:00"）
    ///   - reminderDays: 提醒日期（默认 [1,2,3,4,5,6,7]，即每天）
    ///   - userId: 用户 ID（可选，默认 1）
    ///   - createdAt: 创建时间（可选，默认当前时间）
    ///   - updatedAt: 更新时间（可选，默认当前时间）
    public init(
        id: Int? = nil,
        enabled: Bool = false,
        reminderTime: String = "09:00",
        reminderDays: [Int] = [1,2,3,4,5,6,7],
        userId: Int? = 1,
        createdAt: String? = nil,
        updatedAt: String? = nil
    ) {
        self.id = id
        self.enabled = enabled
        self.reminderTime = reminderTime
        self.reminderDays = reminderDays.sorted()
        self.userId = userId
        let now = ISO8601DateFormatter().string(from: Date())
        self.createdAt = createdAt ?? now
        self.updatedAt = updatedAt ?? now
    }
}

// MARK: - Codable 实现

extension ReminderSettings {
    /// 自定义 CodingKeys，处理 JSON 字段名与 Swift 属性名的映射
    private enum CodingKeys: String, CodingKey {
        case id
        case enabled
        case reminderTime = "reminder_time"
        case reminderDays = "reminder_days"
        case userId = "user_id"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

// MARK: - 数据库操作辅助方法扩展

extension ReminderSettings {
    /// 从数据库行创建 ReminderSettings
    /// - Parameter row: 数据库行数据（包含 reminder_settings 表的所有字段）
    public init?(fromDatabaseRow row: [String: Any]) {
        guard let reminderTime = row["reminder_time"] as? String,
              let reminderDaysJson = row["reminder_days"] as? String else {
            return nil
        }
        
        self.id = row["id"] as? Int
        self.enabled = (row["enabled"] as? Int ?? 0) == 1
        self.reminderTime = reminderTime
        
        // 解析提醒日期（JSON 格式）
        if let data = reminderDaysJson.data(using: .utf8),
           let days = try? JSONDecoder().decode([Int].self, from: data) {
            self.reminderDays = days.sorted()
        } else {
            self.reminderDays = []
        }
        
        self.userId = row["user_id"] as? Int
        self.createdAt = row["created_at"] as? String ?? ISO8601DateFormatter().string(from: Date())
        self.updatedAt = row["updated_at"] as? String ?? ISO8601DateFormatter().string(from: Date())
    }
    
    /// 将 ReminderSettings 转换为数据库行数据
    /// - Returns: 数据库行字典
    public func toDatabaseRow() -> [String: Any] {
        var row: [String: Any] = [:]
        
        if let id = id {
            row["id"] = id
        }
        row["enabled"] = enabled ? 1 : 0
        row["reminder_time"] = reminderTime
        
        // 序列化提醒日期为 JSON
        if let data = try? JSONEncoder().encode(reminderDays),
           let jsonString = String(data: data, encoding: .utf8) {
            row["reminder_days"] = jsonString
        } else {
            row["reminder_days"] = "[]"
        }
        
        if let userId = userId {
            row["user_id"] = userId
        }
        row["created_at"] = createdAt
        row["updated_at"] = updatedAt
        
        return row
    }
}

