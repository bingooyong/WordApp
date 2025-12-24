//
//  UserProfileService.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  用户信息服务，管理用户基本信息
//

import Foundation
import SQLite

/// 用户信息服务协议
@MainActor
public protocol UserProfileServiceProtocol {
    /// 获取当前用户信息（单用户模式，返回默认用户）
    /// - Returns: 用户信息，如果不存在返回 nil
    /// - Throws: DatabaseError 或其他错误
    func getCurrentUserProfile() async throws -> UserProfile?
    
    /// 获取指定用户信息（为多用户扩展预留）
    /// - Parameter id: 用户 ID
    /// - Returns: 用户信息，如果不存在返回 nil
    /// - Throws: DatabaseError 或其他错误
    func getUserProfile(id: Int) async throws -> UserProfile?
    
    /// 创建用户信息
    /// - Parameters:
    ///   - username: 用户名
    ///   - avatar: 头像路径或URL（可选）
    ///   - email: 邮箱（可选）
    /// - Returns: 创建的用户信息
    /// - Throws: DatabaseError 或其他错误
    func createUserProfile(username: String, avatar: String?, email: String?) async throws -> UserProfile
    
    /// 更新用户信息
    /// - Parameter profile: 用户信息对象
    /// - Throws: DatabaseError 或其他错误
    func updateUserProfile(_ profile: UserProfile) async throws
    
    /// 删除用户信息（可选，为多用户扩展预留）
    /// - Parameter id: 用户 ID
    /// - Throws: DatabaseError 或其他错误
    func deleteUserProfile(id: Int) async throws
    
    /// 确保默认用户存在
    /// - Throws: DatabaseError 或其他错误
    func ensureDefaultUserExists() async throws
}

/// 用户信息服务实现
@MainActor
public class UserProfileService: UserProfileServiceProtocol, ObservableObject {
    /// DatabaseService 依赖
    private let databaseService: DatabaseService
    
    /// 默认用户 ID
    private let defaultUserId = 1
    
    /// 初始化方法
    /// - Parameter databaseService: DatabaseService 实例（默认使用单例）
    public init(databaseService: DatabaseService = DatabaseService.shared) {
        self.databaseService = databaseService
    }
    
    /// 获取当前用户信息（单用户模式，返回默认用户）
    /// - Returns: 用户信息，如果不存在返回 nil
    /// - Throws: DatabaseError 或其他错误
    public func getCurrentUserProfile() async throws -> UserProfile? {
        return try await getUserProfile(id: defaultUserId)
    }
    
    /// 获取指定用户信息（为多用户扩展预留）
    /// - Parameter id: 用户 ID
    /// - Returns: 用户信息，如果不存在返回 nil
    /// - Throws: DatabaseError 或其他错误
    public func getUserProfile(id: Int) async throws -> UserProfile? {
        let connection = try databaseService.getConnection()
        let userProfiles = Table("user_profiles")
        let userId = Expression<Int64>("id")
        let userUsername = Expression<String>("username")
        let userAvatar = Expression<String?>("avatar")
        let userEmail = Expression<String?>("email")
        let userCreatedAt = Expression<String>("created_at")
        let userUpdatedAt = Expression<String>("updated_at")
        
        guard let row = try connection.pluck(userProfiles.filter(userId == Int64(id))) else {
            return nil
        }
        
        var rowDict: [String: Any] = [:]
        rowDict["id"] = Int(row[userId])
        rowDict["username"] = row[userUsername]
        rowDict["avatar"] = row[userAvatar]
        rowDict["email"] = row[userEmail]
        rowDict["created_at"] = row[userCreatedAt]
        rowDict["updated_at"] = row[userUpdatedAt]
        
        return UserProfile(fromDatabaseRow: rowDict)
    }
    
    /// 创建用户信息
    /// - Parameters:
    ///   - username: 用户名
    ///   - avatar: 头像路径或URL（可选）
    ///   - email: 邮箱（可选）
    /// - Returns: 创建的用户信息
    /// - Throws: DatabaseError 或其他错误
    public func createUserProfile(username: String, avatar: String?, email: String?) async throws -> UserProfile {
        let connection = try databaseService.getConnection()
        let userProfiles = Table("user_profiles")
        let userUsername = Expression<String>("username")
        let userAvatar = Expression<String?>("avatar")
        let userEmail = Expression<String?>("email")
        let userCreatedAt = Expression<String>("created_at")
        let userUpdatedAt = Expression<String>("updated_at")
        
        let now = ISO8601DateFormatter().string(from: Date())
        
        let insert = userProfiles.insert(
            userUsername <- username,
            userAvatar <- avatar,
            userEmail <- email,
            userCreatedAt <- now,
            userUpdatedAt <- now
        )
        
        let userId = try connection.run(insert)
        
        return UserProfile(
            id: Int(userId),
            username: username,
            avatar: avatar,
            email: email,
            createdAt: now,
            updatedAt: now
        )
    }
    
    /// 更新用户信息
    /// - Parameter profile: 用户信息对象
    /// - Throws: DatabaseError 或其他错误
    public func updateUserProfile(_ profile: UserProfile) async throws {
        guard let id = profile.id else {
            throw DatabaseError.updateFailed("用户 ID 不能为空")
        }
        
        let connection = try databaseService.getConnection()
        let userProfiles = Table("user_profiles")
        let userId = Expression<Int64>("id")
        let userUsername = Expression<String>("username")
        let userAvatar = Expression<String?>("avatar")
        let userEmail = Expression<String?>("email")
        let userUpdatedAt = Expression<String>("updated_at")
        
        let now = ISO8601DateFormatter().string(from: Date())
        
        do {
            try connection.run(userProfiles.filter(userId == Int64(id)).update(
                userUsername <- profile.username,
                userAvatar <- profile.avatar,
                userEmail <- profile.email,
                userUpdatedAt <- now
            ))
        } catch {
            throw DatabaseError.updateFailed("更新用户信息失败: \(error.localizedDescription)")
        }
    }
    
    /// 删除用户信息（可选，为多用户扩展预留）
    /// - Parameter id: 用户 ID
    /// - Throws: DatabaseError 或其他错误
    public func deleteUserProfile(id: Int) async throws {
        let connection = try databaseService.getConnection()
        let userProfiles = Table("user_profiles")
        let userId = Expression<Int64>("id")
        
        do {
            try connection.run(userProfiles.filter(userId == Int64(id)).delete())
        } catch {
            throw DatabaseError.deleteFailed("删除用户信息失败: \(error.localizedDescription)")
        }
    }
    
    /// 确保默认用户存在
    /// - Throws: DatabaseError 或其他错误
    public func ensureDefaultUserExists() async throws {
        // 检查默认用户是否存在
        if let _ = try await getUserProfile(id: defaultUserId) {
            // 用户已存在，无需创建
            return
        }
        
        // 创建默认用户
        _ = try await createUserProfile(
            username: "用户",
            avatar: nil,
            email: nil
        )
    }
}

