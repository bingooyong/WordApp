//
//  UserProfile.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  用户信息数据模型，表示用户的基本信息
//

import Foundation

/// 用户信息结构体
/// 表示用户的基本信息，包括用户名、头像等
public struct UserProfile: Codable, Identifiable, Equatable {
    /// 用户 ID（数据库主键，**注意：id就是用户标识，不需要额外的userId字段**）
    public var id: Int?
    
    /// 用户名
    public var username: String
    
    /// 头像路径或URL（可选）
    public var avatar: String?
    
    /// 邮箱（可选）
    public var email: String?
    
    /// 创建时间（ISO 8601 格式）
    public let createdAt: String
    
    /// 更新时间（ISO 8601 格式）
    public var updatedAt: String
    
    /// 初始化方法
    /// - Parameters:
    ///   - id: 用户 ID（可选，用于数据库操作）
    ///   - username: 用户名
    ///   - avatar: 头像路径或URL（可选）
    ///   - email: 邮箱（可选）
    ///   - createdAt: 创建时间（可选，默认当前时间）
    ///   - updatedAt: 更新时间（可选，默认当前时间）
    public init(
        id: Int? = nil,
        username: String,
        avatar: String? = nil,
        email: String? = nil,
        createdAt: String? = nil,
        updatedAt: String? = nil
    ) {
        self.id = id
        self.username = username
        self.avatar = avatar
        self.email = email
        
        let now = ISO8601DateFormatter().string(from: Date())
        self.createdAt = createdAt ?? now
        self.updatedAt = updatedAt ?? now
    }
}

// MARK: - Codable 实现

extension UserProfile {
    /// 自定义 CodingKeys，处理 JSON 字段名与 Swift 属性名的映射
    private enum CodingKeys: String, CodingKey {
        case id
        case username
        case avatar
        case email
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

// MARK: - 数据库操作辅助方法扩展

extension UserProfile {
    /// 从数据库行创建 UserProfile
    /// - Parameter row: 数据库行数据（包含 user_profiles 表的所有字段）
    public init?(fromDatabaseRow row: [String: Any]) {
        guard let username = row["username"] as? String else {
            return nil
        }
        
        self.id = row["id"] as? Int
        self.username = username
        self.avatar = row["avatar"] as? String
        self.email = row["email"] as? String
        self.createdAt = row["created_at"] as? String ?? ISO8601DateFormatter().string(from: Date())
        self.updatedAt = row["updated_at"] as? String ?? ISO8601DateFormatter().string(from: Date())
    }
    
    /// 将 UserProfile 转换为数据库行数据
    /// - Returns: 数据库行字典
    public func toDatabaseRow() -> [String: Any] {
        var row: [String: Any] = [:]
        
        if let id = id {
            row["id"] = id
        }
        row["username"] = username
        if let avatar = avatar {
            row["avatar"] = avatar
        }
        if let email = email {
            row["email"] = email
        }
        row["created_at"] = createdAt
        row["updated_at"] = updatedAt
        
        return row
    }
}

