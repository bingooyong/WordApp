//
//  ReminderService.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  提醒服务，管理学习提醒设置和本地通知
//

import Foundation
import SQLite
import UserNotifications

/// 提醒服务协议
@MainActor
public protocol ReminderServiceProtocol {
    /// 获取提醒设置
    /// - Parameter userId: 用户 ID（可选，当前使用默认 UserProfile.id）
    /// - Returns: 提醒设置，如果不存在返回 nil
    /// - Throws: DatabaseError 或其他错误
    func getReminderSettings(userId: Int?) async throws -> ReminderSettings?
    
    /// 更新提醒设置
    /// - Parameter settings: 提醒设置对象
    /// - Throws: DatabaseError 或其他错误
    func updateReminderSettings(_ settings: ReminderSettings) async throws
    
    /// 安排本地通知
    /// - Throws: DatabaseError 或其他错误
    func scheduleReminder() async throws
    
    /// 取消已安排的提醒
    func cancelReminder()
}

/// 提醒服务实现
@MainActor
public class ReminderService: ReminderServiceProtocol, ObservableObject {
    /// DatabaseService 依赖
    private let databaseService: DatabaseService
    
    /// UserProfileService 依赖
    private let userProfileService: UserProfileService
    
    /// 默认用户 ID
    private let defaultUserId = 1
    
    /// 初始化方法
    /// - Parameters:
    ///   - databaseService: DatabaseService 实例（默认使用单例）
    ///   - userProfileService: UserProfileService 实例（默认创建新实例）
    public init(
        databaseService: DatabaseService = DatabaseService.shared,
        userProfileService: UserProfileService? = nil
    ) {
        self.databaseService = databaseService
        self.userProfileService = userProfileService ?? UserProfileService(databaseService: databaseService)
    }
    
    /// 获取提醒设置
    /// - Parameter userId: 用户 ID（可选，当前使用默认 UserProfile.id）
    /// - Returns: 提醒设置，如果不存在返回 nil
    /// - Throws: DatabaseError 或其他错误
    public func getReminderSettings(userId: Int? = nil) async throws -> ReminderSettings? {
        let targetUserId = userId ?? defaultUserId
        let connection = try databaseService.getConnection()
        let reminderSettings = Table("reminder_settings")
        let settingId = Expression<Int64>("id")
        let settingEnabled = Expression<Int>("enabled")
        let settingReminderTime = Expression<String>("reminder_time")
        let settingReminderDays = Expression<String>("reminder_days")
        let settingUserId = Expression<Int?>("user_id")
        let settingCreatedAt = Expression<String>("created_at")
        let settingUpdatedAt = Expression<String>("updated_at")
        
        guard let row = try connection.pluck(
            reminderSettings.filter(settingUserId == targetUserId)
        ) else {
            return nil
        }
        
        var rowDict: [String: Any] = [:]
        rowDict["id"] = Int(row[settingId])
        rowDict["enabled"] = row[settingEnabled]
        rowDict["reminder_time"] = row[settingReminderTime]
        rowDict["reminder_days"] = row[settingReminderDays]
        rowDict["user_id"] = row[settingUserId]
        rowDict["created_at"] = row[settingCreatedAt]
        rowDict["updated_at"] = row[settingUpdatedAt]
        
        return ReminderSettings(fromDatabaseRow: rowDict)
    }
    
    /// 更新提醒设置
    /// - Parameter settings: 提醒设置对象
    /// - Throws: DatabaseError 或其他错误
    public func updateReminderSettings(_ settings: ReminderSettings) async throws {
        let connection = try databaseService.getConnection()
        let reminderSettings = Table("reminder_settings")
        let settingId = Expression<Int64>("id")
        let settingEnabled = Expression<Int>("enabled")
        let settingReminderTime = Expression<String>("reminder_time")
        let settingReminderDays = Expression<String>("reminder_days")
        let settingUserId = Expression<Int?>("user_id")
        let settingUpdatedAt = Expression<String>("updated_at")
        
        let now = ISO8601DateFormatter().string(from: Date())
        
        // 序列化提醒日期为 JSON
        let daysJson: String
        if let data = try? JSONEncoder().encode(settings.reminderDays),
           let jsonString = String(data: data, encoding: .utf8) {
            daysJson = jsonString
        } else {
            daysJson = "[]"
        }
        
        if let id = settings.id {
            // 更新现有记录
            do {
                try connection.run(
                    reminderSettings.filter(settingId == Int64(id)).update(
                        settingEnabled <- (settings.enabled ? 1 : 0),
                        settingReminderTime <- settings.reminderTime,
                        settingReminderDays <- daysJson,
                        settingUpdatedAt <- now
                    )
                )
            } catch {
                throw DatabaseError.updateFailed("更新提醒设置失败: \(error.localizedDescription)")
            }
        } else {
            // 创建新记录
            let insert = reminderSettings.insert(
                settingEnabled <- (settings.enabled ? 1 : 0),
                settingReminderTime <- settings.reminderTime,
                settingReminderDays <- daysJson,
                settingUserId <- settings.userId,
                settingUpdatedAt <- now
            )
            
            do {
                _ = try connection.run(insert)
            } catch {
                throw DatabaseError.insertFailed("创建提醒设置失败: \(error.localizedDescription)")
            }
        }
    }
    
    /// 安排本地通知
    /// - Throws: DatabaseError 或其他错误
    public func scheduleReminder() async throws {
        // 获取提醒设置
        guard let settings = try await getReminderSettings() else {
            return
        }
        
        // 检查是否启用
        guard settings.enabled else {
            // 如果未启用，取消所有通知
            cancelReminder()
            return
        }
        
        // 请求通知权限
        let center = UNUserNotificationCenter.current()
        let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
        
        guard granted else {
            throw DatabaseError.queryFailed("通知权限被拒绝")
        }
        
        // 取消旧通知
        cancelReminder()
        
        // 解析提醒时间
        let timeComponents = settings.reminderTime.split(separator: ":")
        guard timeComponents.count == 2,
              let hour = Int(timeComponents[0]),
              let minute = Int(timeComponents[1]) else {
            throw DatabaseError.queryFailed("提醒时间格式错误")
        }
        
        // 为每个选中的日期创建通知
        for day in settings.reminderDays {
            // 创建通知内容
            let content = UNMutableNotificationContent()
            content.title = "该学习了"
            content.body = "今天还没有学习，快来背单词吧！"
            content.sound = .default
            
            // 创建日期组件
            var dateComponents = DateComponents()
            dateComponents.weekday = day // 1=周日, 2=周一, ..., 7=周六
            dateComponents.hour = hour
            dateComponents.minute = minute
            
            // 创建触发器（每周重复）
            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            
            // 创建通知请求
            let identifier = "reminder_\(day)_\(hour)_\(minute)"
            let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
            
            // 添加到通知中心
            try await center.add(request)
        }
    }
    
    /// 取消已安排的提醒
    public func cancelReminder() {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
    }
}

