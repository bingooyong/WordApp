//
//  DailyLearningRecordService.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_Data on 2024-01-15.
//  每日学习记录服务，管理每天的学习数据记录
//

import Foundation
import SQLite

/// 每日学习记录服务协议
@MainActor
public protocol DailyLearningRecordServiceProtocol {
    /// 创建或更新学习记录
    /// - Parameters:
    ///   - date: 日期（YYYY-MM-DD）
    ///   - taskId: 学习任务 ID
    ///   - newWordCount: 新学单词数量（可选，用于增量更新）
    ///   - reviewWordCount: 复习单词数量（可选，用于增量更新）
    ///   - studyDuration: 学习时长（分钟，可选，用于增量更新）
    /// - Returns: 学习记录
    /// - Throws: DatabaseError 或其他错误
    func createOrUpdateRecord(date: String, taskId: Int, newWordCount: Int?, reviewWordCount: Int?, studyDuration: Int?) async throws -> DailyLearningRecord
    
    /// 获取指定日期的学习记录
    /// - Parameters:
    ///   - date: 日期（YYYY-MM-DD）
    ///   - taskId: 学习任务 ID
    /// - Returns: 学习记录，如果不存在返回 nil
    /// - Throws: DatabaseError 或其他错误
    func getRecord(date: String, taskId: Int) async throws -> DailyLearningRecord?
    
    /// 获取日期范围内的学习记录
    /// - Parameters:
    ///   - taskId: 学习任务 ID（可选，nil 表示查询所有任务）
    ///   - startDate: 开始日期（可选）
    ///   - endDate: 结束日期（可选）
    /// - Returns: 学习记录数组
    /// - Throws: DatabaseError 或其他错误
    func getRecords(taskId: Int?, startDate: String?, endDate: String?) async throws -> [DailyLearningRecord]
    
    /// 获取某一天新学的单词列表
    /// - Parameters:
    ///   - date: 日期（YYYY-MM-DD）
    ///   - taskId: 学习任务 ID
    /// - Returns: 单词数组
    /// - Throws: DatabaseError 或其他错误
    func getNewWords(date: String, taskId: Int) async throws -> [Word]
    
    /// 获取某一天复习的单词列表
    /// - Parameters:
    ///   - date: 日期（YYYY-MM-DD）
    ///   - taskId: 学习任务 ID
    /// - Returns: 单词数组
    /// - Throws: DatabaseError 或其他错误
    func getReviewWords(date: String, taskId: Int) async throws -> [Word]
    
    /// 更新打卡状态
    /// - Parameters:
    ///   - date: 日期（YYYY-MM-DD）
    ///   - taskId: 学习任务 ID
    ///   - isCheckedIn: 是否已打卡
    /// - Throws: DatabaseError 或其他错误
    func updateCheckInStatus(date: String, taskId: Int, isCheckedIn: Bool) async throws
}

/// 每日学习记录服务实现
@MainActor
public class DailyLearningRecordService: DailyLearningRecordServiceProtocol, ObservableObject {
    /// DatabaseService 依赖
    private let databaseService: DatabaseService
    
    /// UserFeedbackService 依赖（用于查询单词列表）
    private let userFeedbackService: UserFeedbackService
    
    /// WordRepository 依赖
    private let wordRepository: WordRepository
    
    /// LearningTaskService 依赖（用于获取词书 ID）
    private let learningTaskService: LearningTaskService
    
    /// 初始化方法
    /// - Parameters:
    ///   - databaseService: DatabaseService 实例（默认使用单例）
    ///   - userFeedbackService: UserFeedbackService 实例（默认创建新实例）
    ///   - wordRepository: WordRepository 实例（默认创建新实例）
    ///   - learningTaskService: LearningTaskService 实例（默认创建新实例）
    nonisolated public init(
        databaseService: DatabaseService = DatabaseService.shared,
        userFeedbackService: UserFeedbackService? = nil,
        wordRepository: WordRepository? = nil,
        learningTaskService: LearningTaskService? = nil
    ) {
        self.databaseService = databaseService
        self.userFeedbackService = userFeedbackService ?? UserFeedbackService(databaseService: databaseService)
        self.wordRepository = wordRepository ?? WordRepositoryImpl(databaseService: databaseService)
        self.learningTaskService = learningTaskService ?? LearningTaskService()
    }
    
    /// 创建或更新学习记录
    /// - Parameters:
    ///   - date: 日期（YYYY-MM-DD）
    ///   - taskId: 学习任务 ID
    ///   - newWordCount: 新学单词数量（可选，用于增量更新）
    ///   - reviewWordCount: 复习单词数量（可选，用于增量更新）
    ///   - studyDuration: 学习时长（分钟，可选，用于增量更新）
    /// - Returns: 学习记录
    /// - Throws: DatabaseError 或其他错误
    public func createOrUpdateRecord(date: String, taskId: Int, newWordCount: Int?, reviewWordCount: Int?, studyDuration: Int?) async throws -> DailyLearningRecord {
        let connection = try databaseService.getConnection()
        let dailyLearningRecords = Table("daily_learning_records")
        let recordId = Expression<Int64>("id")
        let recordDate = Expression<String>("date")
        let recordTaskId = Expression<Int64>("task_id")
        let recordNewWordCount = Expression<Int>("new_word_count")
        let recordReviewWordCount = Expression<Int>("review_word_count")
        let recordStudyDuration = Expression<Int>("study_duration")
        let recordIsCheckedIn = Expression<Int>("is_checked_in")
        let recordAchievements = Expression<String>("achievements")
        let recordCreatedAt = Expression<String>("created_at")
        let recordUpdatedAt = Expression<String>("updated_at")
        
        // 检查是否已存在记录
        if let existingRow = try connection.pluck(
            dailyLearningRecords.filter(recordDate == date && recordTaskId == Int64(taskId))
        ) {
            // 更新现有记录
            guard var existingRecord = DailyLearningRecord(fromDatabaseRow: rowToDictionary(
                existingRow,
                recordId,
                recordDate,
                recordTaskId,
                recordNewWordCount,
                recordReviewWordCount,
                recordStudyDuration,
                recordIsCheckedIn,
                recordAchievements,
                recordCreatedAt,
                recordUpdatedAt
            )) else {
                throw DatabaseError.queryFailed("无法解析现有记录")
            }
            
            // 增量更新
            if let newCount = newWordCount {
                existingRecord.newWordCount += newCount
            }
            if let reviewCount = reviewWordCount {
                existingRecord.reviewWordCount += reviewCount
            }
            if let duration = studyDuration {
                existingRecord.studyDuration += duration
            }
            
            let now = ISO8601DateFormatter().string(from: Date())
            
            try connection.run(
                dailyLearningRecords.filter(recordDate == date && recordTaskId == Int64(taskId)).update(
                    recordNewWordCount <- existingRecord.newWordCount,
                    recordReviewWordCount <- existingRecord.reviewWordCount,
                    recordStudyDuration <- existingRecord.studyDuration,
                    recordUpdatedAt <- now
                )
            )
            
            existingRecord.updatedAt = now
            return existingRecord
        } else {
            // 创建新记录
            let record = DailyLearningRecord(
                date: date,
                taskId: taskId,
                newWordCount: newWordCount ?? 0,
                reviewWordCount: reviewWordCount ?? 0,
                studyDuration: studyDuration ?? 0
            )
            
            let insert = dailyLearningRecords.insert(
                recordDate <- date,
                recordTaskId <- Int64(taskId),
                recordNewWordCount <- record.newWordCount,
                recordReviewWordCount <- record.reviewWordCount,
                recordStudyDuration <- record.studyDuration,
                recordIsCheckedIn <- 0,
                recordAchievements <- "[]",
                recordCreatedAt <- record.createdAt,
                recordUpdatedAt <- record.updatedAt
            )
            
            let recordIdValue = try connection.run(insert)
            
            var createdRecord = record
            createdRecord.id = Int(recordIdValue)
            return createdRecord
        }
    }
    
    /// 获取指定日期的学习记录
    /// - Parameters:
    ///   - date: 日期（YYYY-MM-DD）
    ///   - taskId: 学习任务 ID
    /// - Returns: 学习记录，如果不存在返回 nil
    /// - Throws: DatabaseError 或其他错误
    public func getRecord(date: String, taskId: Int) async throws -> DailyLearningRecord? {
        let connection = try databaseService.getConnection()
        let dailyLearningRecords = Table("daily_learning_records")
        let recordId = Expression<Int64>("id")
        let recordDate = Expression<String>("date")
        let recordTaskId = Expression<Int64>("task_id")
        let recordNewWordCount = Expression<Int>("new_word_count")
        let recordReviewWordCount = Expression<Int>("review_word_count")
        let recordStudyDuration = Expression<Int>("study_duration")
        let recordIsCheckedIn = Expression<Int>("is_checked_in")
        let recordAchievements = Expression<String>("achievements")
        let recordCreatedAt = Expression<String>("created_at")
        let recordUpdatedAt = Expression<String>("updated_at")
        
        guard let row = try connection.pluck(
            dailyLearningRecords.filter(recordDate == date && recordTaskId == Int64(taskId))
        ) else {
            return nil
        }
        
        return DailyLearningRecord(fromDatabaseRow: rowToDictionary(row, recordId, recordDate, recordTaskId, recordNewWordCount, recordReviewWordCount, recordStudyDuration, recordIsCheckedIn, recordAchievements, recordCreatedAt, recordUpdatedAt))
    }
    
    /// 获取日期范围内的学习记录
    /// - Parameters:
    ///   - taskId: 学习任务 ID（可选，nil 表示查询所有任务）
    ///   - startDate: 开始日期（可选）
    ///   - endDate: 结束日期（可选）
    /// - Returns: 学习记录数组
    /// - Throws: DatabaseError 或其他错误
    public func getRecords(taskId: Int?, startDate: String?, endDate: String?) async throws -> [DailyLearningRecord] {
        let connection = try databaseService.getConnection()
        let dailyLearningRecords = Table("daily_learning_records")
        let recordId = Expression<Int64>("id")
        let recordDate = Expression<String>("date")
        let recordTaskId = Expression<Int64>("task_id")
        let recordNewWordCount = Expression<Int>("new_word_count")
        let recordReviewWordCount = Expression<Int>("review_word_count")
        let recordStudyDuration = Expression<Int>("study_duration")
        let recordIsCheckedIn = Expression<Int>("is_checked_in")
        let recordAchievements = Expression<String>("achievements")
        let recordCreatedAt = Expression<String>("created_at")
        let recordUpdatedAt = Expression<String>("updated_at")
        
        var query: Table = dailyLearningRecords
        if let taskId = taskId {
            query = query.filter(recordTaskId == Int64(taskId))
        }
        
        if let start = startDate {
            query = query.filter(recordDate >= start)
        }
        if let end = endDate {
            query = query.filter(recordDate <= end)
        }
        
        var records: [DailyLearningRecord] = []
        
        do {
            for row in try connection.prepare(query.order(recordDate.desc)) {
                if let record = DailyLearningRecord(fromDatabaseRow: rowToDictionary(row, recordId, recordDate, recordTaskId, recordNewWordCount, recordReviewWordCount, recordStudyDuration, recordIsCheckedIn, recordAchievements, recordCreatedAt, recordUpdatedAt)) {
                    records.append(record)
                }
            }
        } catch {
            throw DatabaseError.queryFailed("查询学习记录失败: \(error.localizedDescription)")
        }
        
        return records
    }
    
    /// 获取某一天新学的单词列表
    /// - Parameters:
    ///   - date: 日期（YYYY-MM-DD）
    ///   - taskId: 学习任务 ID
    /// - Returns: 单词数组
    /// - Throws: DatabaseError 或其他错误
    public func getNewWords(date: String, taskId: Int) async throws -> [Word] {
        // 获取学习任务以获取词书 ID
        guard let task = try await learningTaskService.getLearningTask(id: taskId) else {
            return []
        }
        
        // 获取词书中的单词
        let deckService = DeckService()
        let deckWords = try await deckService.getDeckWords(deckId: task.deckId)
        
        // 查询该日期的用户反馈（首次反馈）
        let datePrefix = String(date.prefix(10)) // 确保格式为 YYYY-MM-DD
        var newWords: [Word] = []
        
        for word in deckWords {
            if let wordId = word.id {
                let feedbacks = try await userFeedbackService.getFeedback(wordId: wordId)
                // 检查是否有该日期的反馈（首次反馈视为新学）
                let dateFeedbacks = feedbacks.filter { feedback in
                    feedback.timestamp.hasPrefix(datePrefix)
                }
                if !dateFeedbacks.isEmpty {
                    // 检查是否是首次反馈（该单词的第一次反馈）
                    let allFeedbacks = try await userFeedbackService.getFeedback(wordId: wordId)
                    if allFeedbacks.count == dateFeedbacks.count {
                        // 这是首次反馈，视为新学
                        newWords.append(word)
                    }
                }
            }
        }
        
        return newWords
    }
    
    /// 获取某一天复习的单词列表
    /// - Parameters:
    ///   - date: 日期（YYYY-MM-DD）
    ///   - taskId: 学习任务 ID
    /// - Returns: 单词数组
    /// - Throws: DatabaseError 或其他错误
    public func getReviewWords(date: String, taskId: Int) async throws -> [Word] {
        // 获取学习任务以获取词书 ID
        guard let task = try await learningTaskService.getLearningTask(id: taskId) else {
            return []
        }
        
        // 获取词书中的单词
        let deckService = DeckService()
        let deckWords = try await deckService.getDeckWords(deckId: task.deckId)
        
        // 查询该日期的用户反馈（非首次反馈视为复习）
        let datePrefix = String(date.prefix(10))
        var reviewWords: [Word] = []
        
        for word in deckWords {
            if let wordId = word.id {
                let allFeedbacks = try await userFeedbackService.getFeedback(wordId: wordId)
                // 检查是否有该日期的反馈
                let dateFeedbacks = allFeedbacks.filter { feedback in
                    feedback.timestamp.hasPrefix(datePrefix)
                }
                if !dateFeedbacks.isEmpty {
                    // 检查是否不是首次反馈（该单词有之前的反馈）
                    if allFeedbacks.count > dateFeedbacks.count {
                        // 有之前的反馈，视为复习
                        reviewWords.append(word)
                    }
                }
            }
        }
        
        return reviewWords
    }
    
    /// 更新打卡状态
    /// - Parameters:
    ///   - date: 日期（YYYY-MM-DD）
    ///   - taskId: 学习任务 ID
    ///   - isCheckedIn: 是否已打卡
    /// - Throws: DatabaseError 或其他错误
    public func updateCheckInStatus(date: String, taskId: Int, isCheckedIn: Bool) async throws {
        let connection = try databaseService.getConnection()
        let dailyLearningRecords = Table("daily_learning_records")
        let recordDate = Expression<String>("date")
        let recordTaskId = Expression<Int64>("task_id")
        let recordIsCheckedIn = Expression<Int>("is_checked_in")
        let recordUpdatedAt = Expression<String>("updated_at")
        
        let now = ISO8601DateFormatter().string(from: Date())
        
        do {
            try connection.run(
                dailyLearningRecords.filter(recordDate == date && recordTaskId == Int64(taskId)).update(
                    recordIsCheckedIn <- (isCheckedIn ? 1 : 0),
                    recordUpdatedAt <- now
                )
            )
        } catch {
            throw DatabaseError.updateFailed("更新打卡状态失败: \(error.localizedDescription)")
        }
    }
    
    // MARK: - 辅助方法
    
    /// 将 SQLite Row 转换为字典
    private func rowToDictionary(
        _ row: Row,
        _ recordId: SQLite.Expression<Int64>,
        _ recordDate: SQLite.Expression<String>,
        _ recordTaskId: SQLite.Expression<Int64>,
        _ recordNewWordCount: SQLite.Expression<Int>,
        _ recordReviewWordCount: SQLite.Expression<Int>,
        _ recordStudyDuration: SQLite.Expression<Int>,
        _ recordIsCheckedIn: SQLite.Expression<Int>,
        _ recordAchievements: SQLite.Expression<String>,
        _ recordCreatedAt: SQLite.Expression<String>,
        _ recordUpdatedAt: SQLite.Expression<String>
    ) -> [String: Any] {
        var rowDict: [String: Any] = [:]
        rowDict["id"] = Int(row[recordId])
        rowDict["date"] = row[recordDate]
        rowDict["task_id"] = Int(row[recordTaskId])
        rowDict["new_word_count"] = row[recordNewWordCount]
        rowDict["review_word_count"] = row[recordReviewWordCount]
        rowDict["study_duration"] = row[recordStudyDuration]
        rowDict["is_checked_in"] = row[recordIsCheckedIn]
        rowDict["achievements"] = row[recordAchievements]
        rowDict["created_at"] = row[recordCreatedAt]
        rowDict["updated_at"] = row[recordUpdatedAt]
        return rowDict
    }
}

