//
//  LearningCalendarService.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  学习日历服务，生成日历数据和统计信息
//

import Foundation

/// 日历日期数据模型
public struct CalendarDate: Identifiable, Equatable {
    public let id: String
    public let date: Date
    public let isCurrentMonth: Bool
    public let isToday: Bool
    public let isCheckedIn: Bool
    public let learningData: DailyLearningRecord?
    
    public init(
        date: Date,
        isCurrentMonth: Bool,
        isToday: Bool = false,
        isCheckedIn: Bool = false,
        learningData: DailyLearningRecord? = nil
    ) {
        self.id = ISO8601DateFormatter().string(from: date)
        self.date = date
        self.isCurrentMonth = isCurrentMonth
        self.isToday = isToday
        self.isCheckedIn = isCheckedIn
        self.learningData = learningData
    }
}

/// 学习日历统计信息
public struct CalendarStatistics: Codable, Equatable {
    public let consecutiveDays: Int
    public let totalDays: Int
    public let wordsLearnedCount: Int
    
    public init(
        consecutiveDays: Int = 0,
        totalDays: Int = 0,
        wordsLearnedCount: Int = 0
    ) {
        self.consecutiveDays = consecutiveDays
        self.totalDays = totalDays
        self.wordsLearnedCount = wordsLearnedCount
    }
}

/// 学习日历服务协议
@MainActor
public protocol LearningCalendarServiceProtocol {
    /// 生成指定月份的日历数据
    /// - Parameters:
    ///   - month: 月份（1-12）
    ///   - year: 年份
    ///   - taskId: 学习任务 ID（可选，nil 表示查询所有任务）
    /// - Returns: 日历日期数组
    /// - Throws: DatabaseError 或其他错误
    func generateCalendar(month: Int, year: Int, taskId: Int?) async throws -> [CalendarDate]
    
    /// 获取指定日期的打卡状态
    /// - Parameters:
    ///   - date: 日期（YYYY-MM-DD）
    ///   - taskId: 学习任务 ID（可选，nil 表示检查是否有任何任务打卡）
    /// - Returns: 是否已打卡
    /// - Throws: DatabaseError 或其他错误
    func getCheckInStatus(date: String, taskId: Int?) async throws -> Bool
    
    /// 获取指定日期的学习数据
    /// - Parameters:
    ///   - date: 日期（YYYY-MM-DD）
    ///   - taskId: 学习任务 ID（可选，nil 表示查询所有任务）
    /// - Returns: 每日学习记录，如果不存在返回 nil（查询所有任务时返回聚合数据）
    /// - Throws: DatabaseError 或其他错误
    func getLearningData(date: String, taskId: Int?) async throws -> DailyLearningRecord?
    
    /// 获取统计信息
    /// - Parameter taskId: 学习任务 ID（可选，nil 表示统计所有任务）
    /// - Returns: 统计信息
    /// - Throws: DatabaseError 或其他错误
    func getStatistics(taskId: Int?) async throws -> CalendarStatistics
}

/// 学习日历服务实现
@MainActor
public class LearningCalendarService: LearningCalendarServiceProtocol, ObservableObject {
    private let checkInService: CheckInService
    private let dailyLearningRecordService: DailyLearningRecordService
    private let learningStatisticsService: LearningStatisticsService
    
    public init(
        checkInService: CheckInService = CheckInService(),
        dailyLearningRecordService: DailyLearningRecordService = DailyLearningRecordService(),
        learningStatisticsService: LearningStatisticsService = LearningStatisticsService()
    ) {
        self.checkInService = checkInService
        self.dailyLearningRecordService = dailyLearningRecordService
        self.learningStatisticsService = learningStatisticsService
    }
    
    /// 生成指定月份的日历数据
    public func generateCalendar(month: Int, year: Int, taskId: Int?) async throws -> [CalendarDate] {
        let calendar = Calendar.current
        let dateFormatter = ISO8601DateFormatter()
        dateFormatter.formatOptions = [.withFullDate]
        
        // 创建月份的第一天
        var dateComponents = DateComponents()
        dateComponents.year = year
        dateComponents.month = month
        dateComponents.day = 1
        guard let firstDayOfMonth = calendar.date(from: dateComponents) else {
            return []
        }
        
        // 获取月份的第一天是星期几（1=周日，2=周一，...，7=周六）
        let weekday = calendar.component(.weekday, from: firstDayOfMonth)
        let firstWeekday = (weekday == 1) ? 7 : weekday - 1 // 转换为周一=1，周日=7
        
        // 获取月份的最后一天
        guard let lastDayOfMonth = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: firstDayOfMonth) else {
            return []
        }
        
        let lastDay = calendar.component(.day, from: lastDayOfMonth)
        
        // 生成日历日期数组（包括前后月份的日期）
        var calendarDates: [CalendarDate] = []
        
        // 添加前一个月的日期（用于完整显示第一周）
        if firstWeekday > 1 {
            let daysToAdd = firstWeekday - 1
            for i in (1...daysToAdd).reversed() {
                if let date = calendar.date(byAdding: .day, value: -i, to: firstDayOfMonth) {
                    let dateString = dateFormatter.string(from: date)
                    let isCheckedIn = try await getCheckInStatus(date: dateString, taskId: taskId)
                    let learningData = try await getLearningData(date: dateString, taskId: taskId)
                    let isToday = calendar.isDateInToday(date)
                    
                    calendarDates.append(CalendarDate(
                        date: date,
                        isCurrentMonth: false,
                        isToday: isToday,
                        isCheckedIn: isCheckedIn,
                        learningData: learningData
                    ))
                }
            }
        }
        
        // 添加当前月份的日期
        let today = Date()
        for day in 1...lastDay {
            var dateComponents = DateComponents()
            dateComponents.year = year
            dateComponents.month = month
            dateComponents.day = day
            if let date = calendar.date(from: dateComponents) {
                let dateString = dateFormatter.string(from: date)
                let isCheckedIn = try await getCheckInStatus(date: dateString, taskId: taskId)
                let learningData = try await getLearningData(date: dateString, taskId: taskId)
                let isToday = calendar.isDateInToday(date)
                
                calendarDates.append(CalendarDate(
                    date: date,
                    isCurrentMonth: true,
                    isToday: isToday,
                    isCheckedIn: isCheckedIn,
                    learningData: learningData
                ))
            }
        }
        
        // 添加下一个月的日期（用于完整显示最后一周）
        let totalDays = calendarDates.count
        let remainingDays = 42 - totalDays // 6周 × 7天 = 42天
        if remainingDays > 0 {
            for i in 1...remainingDays {
                if let date = calendar.date(byAdding: .day, value: i, to: lastDayOfMonth) {
                    let dateString = dateFormatter.string(from: date)
                    let isCheckedIn = try await getCheckInStatus(date: dateString, taskId: taskId)
                    let learningData = try await getLearningData(date: dateString, taskId: taskId)
                    let isToday = calendar.isDateInToday(date)
                    
                    calendarDates.append(CalendarDate(
                        date: date,
                        isCurrentMonth: false,
                        isToday: isToday,
                        isCheckedIn: isCheckedIn,
                        learningData: learningData
                    ))
                }
            }
        }
        
        return calendarDates
    }
    
    /// 获取指定日期的打卡状态
    public func getCheckInStatus(date: String, taskId: Int?) async throws -> Bool {
        return try await checkInService.hasCheckedIn(date: date, taskId: taskId)
    }
    
    /// 获取指定日期的学习数据
    public func getLearningData(date: String, taskId: Int?) async throws -> DailyLearningRecord? {
        if let taskId = taskId {
            // 查询指定任务的学习数据
            return try await dailyLearningRecordService.getRecord(date: date, taskId: taskId)
        } else {
            // taskId=nil 时，优先使用汇总记录（taskId=0）
            // 这样即使没有激活任务，也能显示学习历史
            if let summaryRecord = try await dailyLearningRecordService.getRecord(date: date, taskId: 0) {
                return summaryRecord
            }
            
            // 如果没有汇总记录，则聚合所有任务的数据（向后兼容）
            let records = try await dailyLearningRecordService.getRecords(taskId: nil, startDate: date, endDate: date)
            if records.isEmpty {
                return nil
            }
            // 聚合所有任务的数据（排除 taskId=0，避免重复计算）
            let taskRecords = records.filter { $0.taskId != 0 }
            let totalNewWords = taskRecords.reduce(0) { $0 + $1.newWordCount }
            let totalReviewWords = taskRecords.reduce(0) { $0 + $1.reviewWordCount }
            let totalDuration = taskRecords.reduce(0) { $0 + $1.studyDuration }
            let hasCheckedIn = records.contains { $0.isCheckedIn }
            
            return DailyLearningRecord(
                date: date,
                taskId: 0, // 聚合记录使用 0 作为 taskId
                newWordCount: totalNewWords,
                reviewWordCount: totalReviewWords,
                studyDuration: totalDuration,
                isCheckedIn: hasCheckedIn
            )
        }
    }
    
    /// 获取统计信息
    public func getStatistics(taskId: Int?) async throws -> CalendarStatistics {
        // 打卡统计：taskId=nil 时查询所有任务的打卡记录（包括汇总记录 taskId=0）
        let consecutiveDays = try await checkInService.getConsecutiveDays(taskId: taskId)
        let totalDays = try await checkInService.getTotalDays(taskId: taskId)
        
        // 获取学过词数（累计 newWordCount + reviewWordCount）
        let wordsLearnedCount: Int
        if let taskId = taskId {
            // 查询指定任务的记录
            let records = try await dailyLearningRecordService.getRecords(taskId: taskId, startDate: nil, endDate: nil)
            wordsLearnedCount = records.reduce(0) { $0 + $1.newWordCount + $1.reviewWordCount }
        } else {
            // taskId=nil 时，优先使用汇总记录（taskId=0）
            // 这样即使没有激活任务，也能显示学习历史
            let summaryRecords = try await dailyLearningRecordService.getRecords(taskId: 0, startDate: nil, endDate: nil)
            if !summaryRecords.isEmpty {
                // 使用汇总记录
                wordsLearnedCount = summaryRecords.reduce(0) { $0 + $1.newWordCount + $1.reviewWordCount }
            } else {
                // 如果没有汇总记录，聚合所有任务（向后兼容）
                let allRecords = try await dailyLearningRecordService.getRecords(taskId: nil, startDate: nil, endDate: nil)
                let taskRecords = allRecords.filter { $0.taskId != 0 } // 排除 taskId=0，避免重复计算
                wordsLearnedCount = taskRecords.reduce(0) { $0 + $1.newWordCount + $1.reviewWordCount }
            }
        }
        
        return CalendarStatistics(
            consecutiveDays: consecutiveDays,
            totalDays: totalDays,
            wordsLearnedCount: wordsLearnedCount
        )
    }
}

