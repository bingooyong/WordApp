//
//  LearningTaskService.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  学习任务服务，管理基于词书的学习任务
//

import Foundation
import SQLite

/// 学习任务服务协议
@MainActor
public protocol LearningTaskServiceProtocol {
    /// 创建学习任务
    /// - Parameters:
    ///   - deckId: 词书 ID
    ///   - dailyNewWordGoal: 每日新词目标
    ///   - dailyReviewGoal: 每日复习目标
    /// - Returns: 创建的学习任务
    /// - Throws: DatabaseError 或其他错误
    func createLearningTask(deckId: Int, dailyNewWordGoal: Int, dailyReviewGoal: Int) async throws -> LearningTask
    
    /// 获取所有学习任务
    /// - Returns: 学习任务数组
    /// - Throws: DatabaseError 或其他错误
    func getAllLearningTasks() async throws -> [LearningTask]
    
    /// 获取单个学习任务
    /// - Parameter id: 学习任务 ID
    /// - Returns: 学习任务，如果不存在返回 nil
    /// - Throws: DatabaseError 或其他错误
    func getLearningTask(id: Int) async throws -> LearningTask?
    
    /// 获取当前激活的学习任务
    /// - Returns: 激活的学习任务，如果不存在返回 nil
    /// - Throws: DatabaseError 或其他错误
    func getActiveLearningTask() async throws -> LearningTask?
    
    /// 更新学习任务
    /// - Parameter task: 学习任务对象
    /// - Throws: DatabaseError 或其他错误
    func updateLearningTask(_ task: LearningTask) async throws
    
    /// 删除学习任务
    /// - Parameter id: 学习任务 ID
    /// - Throws: DatabaseError 或其他错误
    func deleteLearningTask(id: Int) async throws
    
    /// 激活学习任务（停用其他任务）
    /// - Parameter id: 学习任务 ID
    /// - Throws: DatabaseError 或其他错误
    func activateLearningTask(id: Int) async throws
    
    /// 停用学习任务
    /// - Parameter id: 学习任务 ID
    /// - Throws: DatabaseError 或其他错误
    func deactivateLearningTask(id: Int) async throws
    
    /// 更新学习进度
    /// - Parameters:
    ///   - taskId: 学习任务 ID
    ///   - progress: 新的进度值
    /// - Throws: DatabaseError 或其他错误
    func updateProgress(taskId: Int, progress: Int) async throws
    
    /// 计算学习进度
    /// - Parameter taskId: 学习任务 ID
    /// - Returns: 已背单词数量
    /// - Throws: DatabaseError 或其他错误
    func calculateProgress(taskId: Int) async throws -> Int
    
    /// 原子化增加学习进度（用于实时更新）
    /// - Parameter taskId: 学习任务 ID
    /// - Throws: DatabaseError 或其他错误
    func incrementProgress(taskId: Int) async throws
}

/// 学习任务服务实现
@MainActor
public class LearningTaskService: LearningTaskServiceProtocol, ObservableObject {
    /// DatabaseService 依赖
    private let databaseService: DatabaseService
    
    /// DeckService 依赖
    private let deckService: DeckService
    
    /// UserFeedbackService 依赖（用于计算进度）
    private let userFeedbackService: UserFeedbackService
    
    /// 初始化方法
    /// - Parameters:
    ///   - databaseService: DatabaseService 实例（默认使用单例）
    ///   - deckService: DeckService 实例（默认创建新实例）
    ///   - userFeedbackService: UserFeedbackService 实例（默认创建新实例）
    nonisolated public init(
        databaseService: DatabaseService = DatabaseService.shared,
        deckService: DeckService? = nil,
        userFeedbackService: UserFeedbackService? = nil
    ) {
        self.databaseService = databaseService
        self.deckService = deckService ?? DeckService(databaseService: databaseService)
        self.userFeedbackService = userFeedbackService ?? UserFeedbackService(databaseService: databaseService)
    }
    
    // MARK: - 学习任务 CRUD 操作
    
    /// 创建学习任务
    /// - Parameters:
    ///   - deckId: 词书 ID
    ///   - dailyNewWordGoal: 每日新词目标
    ///   - dailyReviewGoal: 每日复习目标
    /// - Returns: 创建的学习任务
    /// - Throws: DatabaseError 或其他错误
    public func createLearningTask(deckId: Int, dailyNewWordGoal: Int, dailyReviewGoal: Int) async throws -> LearningTask {
        // 获取词书信息
        guard let deck = try await deckService.getDeck(id: deckId) else {
            throw DatabaseError.queryFailed("词书不存在: \(deckId)")
        }
        
        // 获取词书中的单词数量
        let words = try await deckService.getDeckWords(deckId: deckId)
        let totalWords = words.count
        
        // 创建学习任务对象
        let task = LearningTask(
            deckId: deckId,
            dailyNewWordGoal: dailyNewWordGoal,
            dailyReviewGoal: dailyReviewGoal,
            totalWords: totalWords,
            isActive: false
        )
        
        // 保存到数据库
        let connection = try databaseService.getConnection()
        let learningTasks = Table("learning_tasks")
        let taskDeckId = Expression<Int64>("deck_id")
        let taskDailyNewWordGoal = Expression<Int>("daily_new_word_goal")
        let taskDailyReviewGoal = Expression<Int>("daily_review_goal")
        let taskDailyReviewLimit = Expression<Int?>("daily_review_limit")
        let taskStartDate = Expression<String>("start_date")
        let taskCurrentProgress = Expression<Int>("current_progress")
        let taskTotalWords = Expression<Int>("total_words")
        let taskIsActive = Expression<Int>("is_active")
        let taskCreatedAt = Expression<String>("created_at")
        let taskUpdatedAt = Expression<String>("updated_at")
        
        let insert = learningTasks.insert(
            taskDeckId <- Int64(deckId),
            taskDailyNewWordGoal <- dailyNewWordGoal,
            taskDailyReviewGoal <- dailyReviewGoal,
            taskDailyReviewLimit <- nil, // 默认无限制
            taskStartDate <- task.startDate,
            taskCurrentProgress <- 0,
            taskTotalWords <- totalWords,
            taskIsActive <- 0,
            taskCreatedAt <- task.createdAt,
            taskUpdatedAt <- task.updatedAt
        )
        
        let taskId = try connection.run(insert)
        
        var createdTask = task
        createdTask.id = Int(taskId)
        return createdTask
    }
    
    /// 获取所有学习任务
    /// - Returns: 学习任务数组
    /// - Throws: DatabaseError 或其他错误
    public func getAllLearningTasks() async throws -> [LearningTask] {
        let connection = try databaseService.getConnection()
        let learningTasks = Table("learning_tasks")
        let taskId = Expression<Int64>("id")
        let taskDeckId = Expression<Int64>("deck_id")
        let taskDailyNewWordGoal = Expression<Int>("daily_new_word_goal")
        let taskDailyReviewGoal = Expression<Int>("daily_review_goal")
        let taskDailyReviewLimit = Expression<Int?>("daily_review_limit")
        let taskStartDate = Expression<String>("start_date")
        let taskCurrentProgress = Expression<Int>("current_progress")
        let taskTotalWords = Expression<Int>("total_words")
        let taskIsActive = Expression<Int>("is_active")
        let taskCreatedAt = Expression<String>("created_at")
        let taskUpdatedAt = Expression<String>("updated_at")
        
        var tasks: [LearningTask] = []
        
        do {
            for row in try connection.prepare(learningTasks.order(taskCreatedAt.desc)) {
                var rowDict: [String: Any] = [:]
                rowDict["id"] = Int(row[taskId])
                rowDict["deck_id"] = Int(row[taskDeckId])
                rowDict["daily_new_word_goal"] = row[taskDailyNewWordGoal]
                rowDict["daily_review_goal"] = row[taskDailyReviewGoal]
                rowDict["daily_review_limit"] = try? row.get(taskDailyReviewLimit)
                rowDict["start_date"] = row[taskStartDate]
                rowDict["current_progress"] = row[taskCurrentProgress]
                rowDict["total_words"] = row[taskTotalWords]
                rowDict["is_active"] = row[taskIsActive]
                rowDict["created_at"] = row[taskCreatedAt]
                rowDict["updated_at"] = row[taskUpdatedAt]
                
                if let task = LearningTask(fromDatabaseRow: rowDict) {
                    tasks.append(task)
                }
            }
        } catch {
            throw DatabaseError.queryFailed("查询学习任务失败: \(error.localizedDescription)")
        }
        
        return tasks
    }
    
    /// 获取单个学习任务
    /// - Parameter id: 学习任务 ID
    /// - Returns: 学习任务，如果不存在返回 nil
    /// - Throws: DatabaseError 或其他错误
    public func getLearningTask(id: Int) async throws -> LearningTask? {
        let connection = try databaseService.getConnection()
        let learningTasks = Table("learning_tasks")
        let taskId = Expression<Int64>("id")
        let taskDeckId = Expression<Int64>("deck_id")
        let taskDailyNewWordGoal = Expression<Int>("daily_new_word_goal")
        let taskDailyReviewGoal = Expression<Int>("daily_review_goal")
        let taskDailyReviewLimit = Expression<Int?>("daily_review_limit")
        let taskStartDate = Expression<String>("start_date")
        let taskCurrentProgress = Expression<Int>("current_progress")
        let taskTotalWords = Expression<Int>("total_words")
        let taskIsActive = Expression<Int>("is_active")
        let taskCreatedAt = Expression<String>("created_at")
        let taskUpdatedAt = Expression<String>("updated_at")
        
        guard let row = try connection.pluck(learningTasks.filter(taskId == Int64(id))) else {
            return nil
        }
        
        var rowDict: [String: Any] = [:]
        rowDict["id"] = Int(row[taskId])
        rowDict["deck_id"] = Int(row[taskDeckId])
        rowDict["daily_new_word_goal"] = row[taskDailyNewWordGoal]
        rowDict["daily_review_goal"] = row[taskDailyReviewGoal]
        rowDict["daily_review_limit"] = try? row.get(taskDailyReviewLimit)
        rowDict["start_date"] = row[taskStartDate]
        rowDict["current_progress"] = row[taskCurrentProgress]
        rowDict["total_words"] = row[taskTotalWords]
        rowDict["is_active"] = row[taskIsActive]
        rowDict["created_at"] = row[taskCreatedAt]
        rowDict["updated_at"] = row[taskUpdatedAt]
        
        return LearningTask(fromDatabaseRow: rowDict)
    }
    
    /// 获取当前激活的学习任务
    /// - Returns: 激活的学习任务，如果不存在返回 nil
    /// - Throws: DatabaseError 或其他错误
    public func getActiveLearningTask() async throws -> LearningTask? {
        let connection = try databaseService.getConnection()
        let learningTasks = Table("learning_tasks")
        let taskId = Expression<Int64>("id")
        let taskDeckId = Expression<Int64>("deck_id")
        let taskDailyNewWordGoal = Expression<Int>("daily_new_word_goal")
        let taskDailyReviewGoal = Expression<Int>("daily_review_goal")
        let taskDailyReviewLimit = Expression<Int?>("daily_review_limit")
        let taskStartDate = Expression<String>("start_date")
        let taskCurrentProgress = Expression<Int>("current_progress")
        let taskTotalWords = Expression<Int>("total_words")
        let taskIsActive = Expression<Int>("is_active")
        let taskCreatedAt = Expression<String>("created_at")
        let taskUpdatedAt = Expression<String>("updated_at")
        
        guard let row = try connection.pluck(learningTasks.filter(taskIsActive == 1)) else {
            return nil
        }
        
        var rowDict: [String: Any] = [:]
        rowDict["id"] = Int(row[taskId])
        rowDict["deck_id"] = Int(row[taskDeckId])
        rowDict["daily_new_word_goal"] = row[taskDailyNewWordGoal]
        rowDict["daily_review_goal"] = row[taskDailyReviewGoal]
        rowDict["daily_review_limit"] = try? row.get(taskDailyReviewLimit)
        rowDict["start_date"] = row[taskStartDate]
        rowDict["current_progress"] = row[taskCurrentProgress]
        rowDict["total_words"] = row[taskTotalWords]
        rowDict["is_active"] = row[taskIsActive]
        rowDict["created_at"] = row[taskCreatedAt]
        rowDict["updated_at"] = row[taskUpdatedAt]
        
        return LearningTask(fromDatabaseRow: rowDict)
    }
    
    /// 更新学习任务
    /// - Parameter task: 学习任务对象
    /// - Throws: DatabaseError 或其他错误
    public func updateLearningTask(_ task: LearningTask) async throws {
        guard let id = task.id else {
            throw DatabaseError.updateFailed("学习任务 ID 不能为空")
        }
        
        let connection = try databaseService.getConnection()
        let learningTasks = Table("learning_tasks")
        let taskId = Expression<Int64>("id")
        let taskDeckId = Expression<Int64>("deck_id")
        let taskDailyNewWordGoal = Expression<Int>("daily_new_word_goal")
        let taskDailyReviewGoal = Expression<Int>("daily_review_goal")
        let taskDailyReviewLimit = Expression<Int?>("daily_review_limit")
        let taskStartDate = Expression<String>("start_date")
        let taskCurrentProgress = Expression<Int>("current_progress")
        let taskTotalWords = Expression<Int>("total_words")
        let taskIsActive = Expression<Int>("is_active")
        let taskUpdatedAt = Expression<String>("updated_at")
        
        let now = ISO8601DateFormatter().string(from: Date())
        
        do {
            try connection.run(learningTasks.filter(taskId == Int64(id)).update(
                taskDeckId <- Int64(task.deckId),
                taskDailyNewWordGoal <- task.dailyNewWordGoal,
                taskDailyReviewGoal <- task.dailyReviewGoal,
                taskDailyReviewLimit <- task.dailyReviewLimit,
                taskStartDate <- task.startDate,
                taskCurrentProgress <- task.currentProgress,
                taskTotalWords <- task.totalWords,
                taskIsActive <- task.isActive ? 1 : 0,
                taskUpdatedAt <- now
            ))
        } catch {
            throw DatabaseError.updateFailed("更新学习任务失败: \(error.localizedDescription)")
        }
    }
    
    /// 删除学习任务
    /// - Parameter id: 学习任务 ID
    /// - Throws: DatabaseError 或其他错误
    public func deleteLearningTask(id: Int) async throws {
        let connection = try databaseService.getConnection()
        let learningTasks = Table("learning_tasks")
        let taskId = Expression<Int64>("id")
        
        do {
            try connection.run(learningTasks.filter(taskId == Int64(id)).delete())
        } catch {
            throw DatabaseError.deleteFailed("删除学习任务失败: \(error.localizedDescription)")
        }
    }
    
    /// 激活学习任务（停用其他任务）
    /// - Parameter id: 学习任务 ID
    /// - Throws: DatabaseError 或其他错误
    public func activateLearningTask(id: Int) async throws {
        let connection = try databaseService.getConnection()
        let learningTasks = Table("learning_tasks")
        let taskId = Expression<Int64>("id")
        let taskIsActive = Expression<Int>("is_active")
        let taskUpdatedAt = Expression<String>("updated_at")
        
        let now = ISO8601DateFormatter().string(from: Date())
        
        try connection.transaction {
            // 先停用所有任务
            try connection.run(learningTasks.update(
                taskIsActive <- 0,
                taskUpdatedAt <- now
            ))
            
            // 激活指定任务
            try connection.run(learningTasks.filter(taskId == Int64(id)).update(
                taskIsActive <- 1,
                taskUpdatedAt <- now
            ))
        }
    }
    
    /// 停用学习任务
    /// - Parameter id: 学习任务 ID
    /// - Throws: DatabaseError 或其他错误
    public func deactivateLearningTask(id: Int) async throws {
        let connection = try databaseService.getConnection()
        let learningTasks = Table("learning_tasks")
        let taskId = Expression<Int64>("id")
        let taskIsActive = Expression<Int>("is_active")
        let taskUpdatedAt = Expression<String>("updated_at")
        
        let now = ISO8601DateFormatter().string(from: Date())
        
        do {
            try connection.run(learningTasks.filter(taskId == Int64(id)).update(
                taskIsActive <- 0,
                taskUpdatedAt <- now
            ))
        } catch {
            throw DatabaseError.updateFailed("停用学习任务失败: \(error.localizedDescription)")
        }
    }
    
    /// 更新学习进度
    /// - Parameters:
    ///   - taskId: 学习任务 ID
    ///   - progress: 新的进度值
    /// - Throws: DatabaseError 或其他错误
    public func updateProgress(taskId: Int, progress: Int) async throws {
        guard var task = try await getLearningTask(id: taskId) else {
            throw DatabaseError.queryFailed("学习任务不存在: \(taskId)")
        }
        
        task.currentProgress = progress
        try await updateLearningTask(task)
    }
    
    /// 计算学习进度
    /// - Parameter taskId: 学习任务 ID
    /// - Returns: 已背单词数量
    /// - Throws: DatabaseError 或其他错误
    public func calculateProgress(taskId: Int) async throws -> Int {
        guard let task = try await getLearningTask(id: taskId) else {
            throw DatabaseError.queryFailed("学习任务不存在: \(taskId)")
        }
        
        // 获取词书中的单词
        let words = try await deckService.getDeckWords(deckId: task.deckId)
        
        // 统计有用户反馈记录的单词数量（已背单词）
        var learnedCount = 0
        for word in words {
            if let wordId = word.id {
                let feedbacks = try await userFeedbackService.getFeedback(wordId: wordId)
                if !feedbacks.isEmpty {
                    learnedCount += 1
                }
            }
        }
        
        // 更新进度
        try await updateProgress(taskId: taskId, progress: learnedCount)
        
        return learnedCount
    }
    
    /// 原子化增加学习进度（用于实时更新）
    /// 核心修复：使用 SQL UPDATE 直接增加 current_progress，避免重新计算
    /// - Parameter taskId: 学习任务 ID
    /// - Throws: DatabaseError 或其他错误
    public func incrementProgress(taskId: Int) async throws {
        let connection = try databaseService.getConnection()
        let learningTasks = Table("learning_tasks")
        let taskIdCol = Expression<Int64>("id")
        let currentProgress = Expression<Int>("current_progress")
        let updatedAt = Expression<String>("updated_at")
        
        let now = ISO8601DateFormatter().string(from: Date())
        
        do {
            // 原子化更新：直接增加进度计数器
            // UPDATE learning_tasks SET current_progress = current_progress + 1 WHERE id = ?
            try connection.run(
                learningTasks
                    .filter(taskIdCol == Int64(taskId))
                    .update(
                        currentProgress <- currentProgress + 1,
                        updatedAt <- now
                    )
            )
        } catch {
            throw DatabaseError.updateFailed("增加学习进度失败: \(error.localizedDescription)")
        }
    }
    
}

