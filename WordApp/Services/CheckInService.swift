//
//  CheckInService.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_Data on 2024-01-15.
//  打卡服务，管理每日打卡和补卡功能
//

import Foundation
import SQLite

/// 打卡服务协议
@MainActor
public protocol CheckInServiceProtocol {
    /// 打卡（创建打卡记录）
    /// - Parameters:
    ///   - date: 日期（YYYY-MM-DD，可选，默认今天）
    ///   - taskId: 学习任务 ID
    /// - Returns: 打卡记录
    /// - Throws: DatabaseError 或其他错误
    func checkIn(date: String?, taskId: Int) async throws -> CheckInRecord
    
    /// 补卡（创建补卡记录）
    /// - Parameters:
    ///   - date: 日期（YYYY-MM-DD）
    ///   - taskId: 学习任务 ID
    /// - Returns: 补卡记录
    /// - Throws: DatabaseError 或其他错误
    func makeUpCheckIn(date: String, taskId: Int) async throws -> CheckInRecord
    
    /// 获取指定日期的打卡记录
    /// - Parameters:
    ///   - date: 日期（YYYY-MM-DD）
    ///   - taskId: 学习任务 ID
    /// - Returns: 打卡记录，如果不存在返回 nil
    /// - Throws: DatabaseError 或其他错误
    func getCheckInRecord(date: String, taskId: Int) async throws -> CheckInRecord?
    
    /// 获取日期范围内的打卡记录
    /// - Parameters:
    ///   - taskId: 学习任务 ID（可选，nil 表示查询所有任务）
    ///   - startDate: 开始日期（可选）
    ///   - endDate: 结束日期（可选）
    /// - Returns: 打卡记录数组
    /// - Throws: DatabaseError 或其他错误
    func getCheckInRecords(taskId: Int?, startDate: String?, endDate: String?) async throws -> [CheckInRecord]
    
    /// 实时计算连续打卡天数
    /// - Parameter taskId: 学习任务 ID（可选，nil 表示计算所有任务）
    /// - Returns: 连续打卡天数
    /// - Throws: DatabaseError 或其他错误
    func getConsecutiveDays(taskId: Int?) async throws -> Int
    
    /// 统计总打卡天数
    /// - Parameter taskId: 学习任务 ID（可选，nil 表示统计所有任务）
    /// - Returns: 总打卡天数（去重后的日期数）
    /// - Throws: DatabaseError 或其他错误
    func getTotalDays(taskId: Int?) async throws -> Int
    
    /// 检查指定日期是否已打卡
    /// - Parameters:
    ///   - date: 日期（YYYY-MM-DD）
    ///   - taskId: 学习任务 ID（可选，nil 表示检查是否有任何任务打卡）
    /// - Returns: 是否已打卡
    /// - Throws: DatabaseError 或其他错误
    func hasCheckedIn(date: String, taskId: Int?) async throws -> Bool
}

/// 打卡服务实现
@MainActor
public class CheckInService: CheckInServiceProtocol, ObservableObject {
    private let databaseService: DatabaseService
    private var _dailyLearningRecordService: DailyLearningRecordService?
    
    /// 延迟获取 dailyLearningRecordService（在主线程上下文中初始化）
    private var dailyLearningRecordService: DailyLearningRecordService {
        if let service = _dailyLearningRecordService {
            return service
        }
        // 在主线程上下文中初始化
        let service = DailyLearningRecordService(databaseService: databaseService)
        _dailyLearningRecordService = service
        return service
    }
    
    /// 补卡时间范围（天数）
    private let makeupDaysLimit = 7
    
    nonisolated public init(
        databaseService: DatabaseService = DatabaseService.shared,
        dailyLearningRecordService: DailyLearningRecordService? = nil
    ) {
        self.databaseService = databaseService
        // 如果传入了服务实例，直接使用（需要在主线程上下文中调用）
        // 否则延迟初始化（在第一次使用时初始化）
        self._dailyLearningRecordService = dailyLearningRecordService
    }
    
    /// 打卡
    public func checkIn(date: String? = nil, taskId: Int) async throws -> CheckInRecord {
        let dateString = date ?? getTodayDateString()
        
        // 检查是否已打卡
        if try await hasCheckedIn(date: dateString, taskId: taskId) {
            throw DatabaseError.insertFailed("该日期已打卡")
        }
        
        // 创建打卡记录
        let record = CheckInRecord(date: dateString, taskId: taskId, isMakeup: false)
        let recordId = try await databaseService.saveCheckInRecord(record)
        
        // 更新每日学习记录的 isCheckedIn 字段
        try await dailyLearningRecordService.updateCheckInStatus(date: dateString, taskId: taskId, isCheckedIn: true)
        
        var createdRecord = record
        createdRecord.id = Int(recordId)
        return createdRecord
    }
    
    /// 补卡
    public func makeUpCheckIn(date: String, taskId: Int) async throws -> CheckInRecord {
        // 检查补卡时间范围
        let today = Date()
        let dateFormatter = ISO8601DateFormatter()
        dateFormatter.formatOptions = [.withFullDate]
        guard let targetDate = dateFormatter.date(from: date) else {
            throw DatabaseError.insertFailed("日期格式不正确")
        }
        
        let daysDiff = Calendar.current.dateComponents([.day], from: targetDate, to: today).day ?? 0
        
        if daysDiff < 0 {
            throw DatabaseError.insertFailed("不能补未来日期的打卡")
        }
        
        if daysDiff > makeupDaysLimit {
            throw DatabaseError.insertFailed("只能补最近 \(makeupDaysLimit) 天的打卡")
        }
        
        // 检查是否已打卡
        if try await hasCheckedIn(date: date, taskId: taskId) {
            throw DatabaseError.insertFailed("该日期已打卡")
        }
        
        // 创建补卡记录
        let record = CheckInRecord(date: date, taskId: taskId, isMakeup: true)
        let recordId = try await databaseService.saveCheckInRecord(record)
        
        // 更新每日学习记录的 isCheckedIn 字段
        try await dailyLearningRecordService.updateCheckInStatus(date: date, taskId: taskId, isCheckedIn: true)
        
        var createdRecord = record
        createdRecord.id = Int(recordId)
        return createdRecord
    }
    
    /// 获取指定日期的打卡记录
    public func getCheckInRecord(date: String, taskId: Int) async throws -> CheckInRecord? {
        return try await databaseService.getCheckInRecord(date: date, taskId: taskId)
    }
    
    /// 获取日期范围内的打卡记录
    public func getCheckInRecords(taskId: Int?, startDate: String?, endDate: String?) async throws -> [CheckInRecord] {
        return try await databaseService.getCheckInRecords(taskId: taskId, startDate: startDate, endDate: endDate)
    }
    
    /// 实时计算连续打卡天数
    public func getConsecutiveDays(taskId: Int?) async throws -> Int {
        let records = try await getCheckInRecords(taskId: taskId, startDate: nil, endDate: nil)
        
        // 如果查询所有任务，需要按日期去重
        let uniqueDates: Set<String>
        if taskId == nil {
            uniqueDates = Set(records.map { $0.date })
        } else {
            uniqueDates = Set(records.map { $0.date })
        }
        
        // 按日期降序排序
        let sortedDates = Array(uniqueDates).sorted { $0 > $1 }
        
        // 从今天开始往前计算连续打卡天数
        let calendar = Calendar.current
        let dateFormatter = ISO8601DateFormatter()
        dateFormatter.formatOptions = [.withFullDate]
        
        var consecutiveDays = 0
        var currentDate = Date()
        
        while true {
            let dateString = dateFormatter.string(from: currentDate)
            
            // 检查该日期是否已打卡
            if sortedDates.contains(dateString) {
                consecutiveDays += 1
            } else {
                // 如果今天未打卡，返回 0
                if consecutiveDays == 0 {
                    return 0
                }
                // 如果中间有断档，停止计算
                break
            }
            
            // 往前一天
            guard let previousDate = calendar.date(byAdding: .day, value: -1, to: currentDate) else {
                break
            }
            currentDate = previousDate
        }
        
        return consecutiveDays
    }
    
    /// 统计总打卡天数
    public func getTotalDays(taskId: Int?) async throws -> Int {
        let records = try await getCheckInRecords(taskId: taskId, startDate: nil, endDate: nil)
        // 如果查询所有任务，需要按日期去重
        if taskId == nil {
            let uniqueDates = Set(records.map { $0.date })
            return uniqueDates.count
        } else {
            return records.count
        }
    }
    
    /// 检查指定日期是否已打卡
    public func hasCheckedIn(date: String, taskId: Int?) async throws -> Bool {
        if let taskId = taskId {
            let record = try await getCheckInRecord(date: date, taskId: taskId)
            return record != nil
        } else {
            // 查询所有任务，检查是否有任何任务在该日期打卡
            return try await databaseService.hasAnyCheckIn(date: date)
        }
    }
    
    // MARK: - 辅助方法
    
    private func getTodayDateString() -> String {
        let dateFormatter = ISO8601DateFormatter()
        dateFormatter.formatOptions = [.withFullDate]
        return dateFormatter.string(from: Date())
    }
}

