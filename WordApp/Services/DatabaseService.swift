//
//  DatabaseService.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_Data on 2024-01-15.
//  数据库服务层，提供 SQLite 数据库连接管理、表结构初始化、CRUD 操作和查询功能
//

import Foundation
import SQLite

// 导入 UserFeedback 模型（需要在使用前导入）
// 注意：由于循环依赖，这里使用前向声明或延迟导入

/// 数据库错误类型
public enum DatabaseError: LocalizedError {
    case connectionFailed
    case initializationFailed(String)
    case schemaFileNotFound
    case schemaExecutionFailed(String)
    case migrationFailed(String)
    case insertFailed(String)
    case updateFailed(String)
    case deleteFailed(String)
    case queryFailed(String)
    case transactionFailed(String)
    
    public var errorDescription: String? {
        switch self {
        case .connectionFailed:
            return "数据库连接失败"
        case .initializationFailed(let reason):
            return "数据库初始化失败: \(reason)"
        case .schemaFileNotFound:
            return "Schema SQL 文件未找到"
        case .schemaExecutionFailed(let reason):
            return "Schema 执行失败: \(reason)"
        case .migrationFailed(let reason):
            return "数据库迁移失败: \(reason)"
        case .insertFailed(let reason):
            return "插入数据失败: \(reason)"
        case .updateFailed(let reason):
            return "更新数据失败: \(reason)"
        case .deleteFailed(let reason):
            return "删除数据失败: \(reason)"
        case .queryFailed(let reason):
            return "查询数据失败: \(reason)"
        case .transactionFailed(let reason):
            return "事务处理失败: \(reason)"
        }
    }
}

/// 数据库服务类
/// 提供 SQLite 数据库连接管理、表结构初始化、CRUD 操作和查询功能
public class DatabaseService {
    /// 单例实例
    public static let shared = DatabaseService()
    
    /// 数据库连接
    private var db: Connection?
    
    /// 数据库文件路径
    /// 使用 Application Support 目录，这是 macOS 应用存储数据的标准位置
    /// 不需要用户授权，且符合 macOS 沙盒规范
    private var dbPath: String {
        let fileManager = FileManager.default
        let appSupportURL = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let appBundleID = Bundle.main.bundleIdentifier ?? "com.mba.wordapp"
        let appSupportDir = appSupportURL.appendingPathComponent(appBundleID, isDirectory: true)
        
        // 确保目录存在
        if !fileManager.fileExists(atPath: appSupportDir.path) {
            try? fileManager.createDirectory(at: appSupportDir, withIntermediateDirectories: true)
        }
        
        return appSupportDir.appendingPathComponent("wordapp.db").path
    }
    
    /// 数据库版本（用于迁移管理）
    private let currentVersion = 10
    
    /// 私有初始化方法（单例模式）
    private init() {
        // 单例模式，不允许外部创建实例
    }
    
    /// 获取数据库连接
    /// - Returns: Connection 对象
    /// - Throws: DatabaseError 如果连接失败
    internal func getConnection() throws -> Connection {
        if let db = db {
            return db
        }
        
        do {
            let connection = try Connection(dbPath)
            db = connection
            return connection
        } catch {
            throw DatabaseError.connectionFailed
        }
    }
    
    // MARK: - 数据库初始化
    
    /// 初始化数据库（创建表结构和索引）
    /// - Throws: DatabaseError 如果初始化失败
    public func initialize() throws {
        let connection = try getConnection()
        
        // 尝试读取 Schema SQL 文件
        // 首先尝试从项目根目录读取（开发环境）
        let projectRoot = FileManager.default.currentDirectoryPath
        let schemaPath = (projectRoot as NSString).appendingPathComponent(".apm/Data/schema.sql")
        
        if FileManager.default.fileExists(atPath: schemaPath) {
            try executeSchemaFile(at: schemaPath, connection: connection)
        } else {
            // 如果文件不存在，使用内嵌的 SQLite.swift Table API 创建表结构
            try executeEmbeddedSchema(connection: connection)
        }
        
        // 确保初始标签类型存在（即使表已存在，也要检查并插入缺失的初始标签）
        try insertInitialTags(connection: connection)
        
        // 初始化数据库版本
        try initializeVersion(connection: connection)
        
        #if DEBUG
        print("✅ 数据库初始化成功")
        #endif
    }
    
    /// 执行 Schema SQL 文件
    /// - Parameters:
    ///   - path: Schema SQL 文件路径
    ///   - connection: 数据库连接
    /// - Throws: DatabaseError 如果执行失败
    private func executeSchemaFile(at path: String, connection: Connection) throws {
        guard let sql = try? String(contentsOfFile: path, encoding: .utf8) else {
            throw DatabaseError.schemaFileNotFound
        }
        
        do {
            try connection.execute(sql)
        } catch {
            throw DatabaseError.schemaExecutionFailed(error.localizedDescription)
        }
    }
    
    /// 执行内嵌的 Schema SQL（当文件不存在时使用）
    /// - Parameter connection: 数据库连接
    /// - Throws: DatabaseError 如果执行失败
    private func executeEmbeddedSchema(connection: Connection) throws {
        // 这里直接使用 SQLite.swift 的 Table API 创建表结构
        // 因为 Schema SQL 文件可能不在 Bundle 中
        
        let words = Table("words")
        let id = Expression<Int64>("id")
        let word = Expression<String>("word")
        let frequency = Expression<Int>("frequency")
        let pos = Expression<String?>("pos")
        let meanings = Expression<String?>("meanings")
        let posMeanings = Expression<String?>("pos_meanings")
        let phonetic = Expression<String?>("phonetic")
        let examples = Expression<String?>("examples")
        let isMastered = Expression<Int>("is_mastered")
        let createdAt = Expression<String>("created_at")
        let updatedAt = Expression<String>("updated_at")
        
        let tags = Table("tags")
        let tagId = Expression<Int64>("id")
        let tagName = Expression<String>("name")
        let tagType = Expression<String>("type")
        let tagDescription = Expression<String?>("description")
        
        let wordTags = Table("word_tags")
        let wordId = Expression<Int64>("word_id")
        let tagIdFK = Expression<Int64>("tag_id")
        let value = Expression<String>("value")
        
        do {
            // 创建 words 表
            try connection.run(words.create(ifNotExists: true) { t in
                t.column(id, primaryKey: .autoincrement)
                t.column(word, unique: true)
                t.column(frequency)
                t.column(pos)
                t.column(meanings)
                t.column(posMeanings)
                t.column(phonetic)
                t.column(examples)
                t.column(isMastered, defaultValue: 0)
                t.column(createdAt)
                t.column(updatedAt)
            })
            
            // 创建 tags 表
            try connection.run(tags.create(ifNotExists: true) { t in
                t.column(tagId, primaryKey: .autoincrement)
                t.column(tagName)
                t.column(tagType, unique: true)
                t.column(tagDescription)
            })
            
            // 创建 word_tags 表
            try connection.run(wordTags.create(ifNotExists: true) { t in
                t.column(wordId)
                t.column(tagIdFK)
                t.column(value)
                t.primaryKey(wordId, tagIdFK, value)
                t.foreignKey(wordId, references: words, id, delete: .cascade)
                t.foreignKey(tagIdFK, references: tags, tagId, delete: .cascade)
            })
            
            // 创建 user_feedback 表
            let userFeedback = Table("user_feedback")
            let feedbackId = Expression<Int64>("id")
            let feedbackWordId = Expression<Int64>("word_id")
            let feedbackType = Expression<String>("feedback_type")
            let feedbackTimestamp = Expression<String>("timestamp")
            let feedbackCreatedAt = Expression<String>("created_at")
            
            try connection.run(userFeedback.create(ifNotExists: true) { t in
                t.column(feedbackId, primaryKey: .autoincrement)
                t.column(feedbackWordId)
                t.column(feedbackType)
                t.column(feedbackTimestamp)
                t.column(feedbackCreatedAt)
                t.foreignKey(feedbackWordId, references: words, id, delete: .cascade)
            })
            
            // 创建 decks 表
            let decks = Table("decks")
            let deckId = Expression<Int64>("id")
            let deckName = Expression<String>("name")
            let deckDescription = Expression<String?>("description")
            let deckIsAutoGenerated = Expression<Int>("is_auto_generated")
            let deckCreatedAt = Expression<String>("created_at")
            
            try connection.run(decks.create(ifNotExists: true) { t in
                t.column(deckId, primaryKey: .autoincrement)
                t.column(deckName)
                t.column(deckDescription)
                t.column(deckIsAutoGenerated, defaultValue: 0)
                t.column(deckCreatedAt)
            })
            
            // 创建 word_decks 关联表
            let wordDecks = Table("word_decks")
            let wordDeckWordId = Expression<Int64>("word_id")
            let wordDeckDeckId = Expression<Int64>("deck_id")
            
            try connection.run(wordDecks.create(ifNotExists: true) { t in
                t.column(wordDeckWordId)
                t.column(wordDeckDeckId)
                t.primaryKey(wordDeckWordId, wordDeckDeckId)
                t.foreignKey(wordDeckWordId, references: words, id, delete: .cascade)
                t.foreignKey(wordDeckDeckId, references: decks, deckId, delete: .cascade)
            })
            
            // 创建 learning_tasks 表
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
            let taskUserId = Expression<Int?>("user_id")
            
            try connection.run(learningTasks.create(ifNotExists: true) { t in
                t.column(taskId, primaryKey: .autoincrement)
                t.column(taskDeckId)
                t.column(taskDailyNewWordGoal)
                t.column(taskDailyReviewGoal)
                t.column(taskDailyReviewLimit)
                t.column(taskStartDate)
                t.column(taskCurrentProgress, defaultValue: 0)
                t.column(taskTotalWords)
                t.column(taskIsActive, defaultValue: 0)
                t.column(taskCreatedAt)
                t.column(taskUpdatedAt)
                t.column(taskUserId)
                t.foreignKey(taskDeckId, references: decks, deckId, delete: .cascade)
            })
            
            // 创建索引
            try connection.run(words.createIndex(isMastered, ifNotExists: true))
            try connection.run(wordTags.createIndex(wordId, tagIdFK, ifNotExists: true))
            try connection.run(wordTags.createIndex(tagIdFK, value, ifNotExists: true))
            try connection.run(wordTags.createIndex(wordId, ifNotExists: true))
            try connection.run(wordTags.createIndex(tagIdFK, ifNotExists: true))
            try connection.run(userFeedback.createIndex(feedbackWordId, ifNotExists: true))
            try connection.run(userFeedback.createIndex(feedbackTimestamp, ifNotExists: true))
            try connection.run(wordDecks.createIndex(wordDeckDeckId, ifNotExists: true))
            try connection.run(wordDecks.createIndex(wordDeckWordId, ifNotExists: true))
            try connection.run(learningTasks.createIndex(taskDeckId, ifNotExists: true))
            try connection.run(learningTasks.createIndex(taskIsActive, ifNotExists: true))
            try connection.run(learningTasks.createIndex(taskUserId, ifNotExists: true))
            
            // 创建 word_learning_records 表
            let wordLearningRecords = Table("word_learning_records")
            let recordId = Expression<Int64>("id")
            let recordWordId = Expression<Int64>("word_id")
            let recordDeckId = Expression<Int64>("deck_id")
            let recordFamiliarityLevel = Expression<Int>("familiarity_level")
            let recordMemoryLevel = Expression<Int>("memory_level")
            let recordLastReviewedAt = Expression<String?>("last_reviewed_at")
            let recordReviewCount = Expression<Int>("review_count")
            let recordIsMastered = Expression<Int>("is_mastered")
            let recordCreatedAt = Expression<String>("created_at")
            let recordUpdatedAt = Expression<String>("updated_at")
            let wordLearningRecordUserId = Expression<Int?>("user_id")
            
            let words = Table("words")
            let wordId = Expression<Int64>("id")
            // 重用之前声明的 decks 和 deckId
            // let decks = Table("decks")
            // let deckId = Expression<Int64>("id")
            
            try connection.run(wordLearningRecords.create(ifNotExists: true) { t in
                t.column(recordId, primaryKey: .autoincrement)
                t.column(recordWordId)
                t.column(recordDeckId)
                t.column(recordFamiliarityLevel, defaultValue: 0)
                t.column(recordMemoryLevel, defaultValue: 0)
                t.column(recordLastReviewedAt)
                t.column(recordReviewCount, defaultValue: 0)
                t.column(recordIsMastered, defaultValue: 0)
                t.column(recordCreatedAt)
                t.column(recordUpdatedAt)
                t.column(wordLearningRecordUserId)
                t.foreignKey(recordWordId, references: words, wordId, delete: .cascade)
                t.foreignKey(recordDeckId, references: decks, deckId, delete: .cascade)
            })
            
            // 创建复合索引
            try connection.run(wordLearningRecords.createIndex(recordWordId, recordDeckId, ifNotExists: true))
            try connection.run(wordLearningRecords.createIndex(recordDeckId, recordFamiliarityLevel, ifNotExists: true))
            try connection.run(wordLearningRecords.createIndex(recordDeckId, recordMemoryLevel, ifNotExists: true))
            try connection.run(wordLearningRecords.createIndex(wordLearningRecordUserId, ifNotExists: true))
            
            // 创建 review_rounds 表
            let reviewRounds = Table("review_rounds")
            let roundId = Expression<Int64>("id")
            let roundTaskId = Expression<Int64>("task_id")
            let roundRoundNumber = Expression<Int>("round_number")
            let roundWordIds = Expression<String>("word_ids")
            let roundCompletedCount = Expression<Int>("completed_count")
            let roundTargetCount = Expression<Int>("target_count")
            let roundStartedAt = Expression<String?>("started_at")
            let roundCompletedAt = Expression<String?>("completed_at")
            let roundCreatedAt = Expression<String>("created_at")
            let roundUpdatedAt = Expression<String>("updated_at")
            
            try connection.run(reviewRounds.create(ifNotExists: true) { t in
                t.column(roundId, primaryKey: .autoincrement)
                t.column(roundTaskId)
                t.column(roundRoundNumber)
                t.column(roundWordIds)
                t.column(roundCompletedCount, defaultValue: 0)
                t.column(roundTargetCount, defaultValue: 50)
                t.column(roundStartedAt)
                t.column(roundCompletedAt)
                t.column(roundCreatedAt)
                t.column(roundUpdatedAt)
                t.foreignKey(roundTaskId, references: learningTasks, taskId, delete: .cascade)
            })
            
            // 创建复合索引
            try connection.run(reviewRounds.createIndex(roundTaskId, roundRoundNumber, ifNotExists: true))
            
            // 创建 user_profiles 表
            let userProfiles = Table("user_profiles")
            let userId = Expression<Int64>("id")
            let userUsername = Expression<String>("username")
            let userAvatar = Expression<String?>("avatar")
            let userEmail = Expression<String?>("email")
            let userCreatedAt = Expression<String>("created_at")
            let userUpdatedAt = Expression<String>("updated_at")
            
            try connection.run(userProfiles.create(ifNotExists: true) { t in
                t.column(userId, primaryKey: .autoincrement)
                t.column(userUsername)
                t.column(userAvatar)
                t.column(userEmail)
                t.column(userCreatedAt)
                t.column(userUpdatedAt)
            })
            
            // 创建索引
            try connection.run(userProfiles.createIndex(userUsername, ifNotExists: true))
            
            // 创建 daily_learning_records 表
            let dailyLearningRecords = Table("daily_learning_records")
            let dailyRecordId = Expression<Int64>("id")
            let recordDate = Expression<String>("date")
            let recordTaskId = Expression<Int64>("task_id")
            let recordNewWordCount = Expression<Int>("new_word_count")
            let recordReviewWordCount = Expression<Int>("review_word_count")
            let recordStudyDuration = Expression<Int>("study_duration")
            let recordIsCheckedIn = Expression<Int>("is_checked_in")
            let recordAchievements = Expression<String>("achievements")
            let dailyRecordCreatedAt = Expression<String>("created_at")
            let dailyRecordUpdatedAt = Expression<String>("updated_at")
            let recordUserId = Expression<Int?>("user_id")
            
            try connection.run(dailyLearningRecords.create(ifNotExists: true) { t in
                t.column(dailyRecordId, primaryKey: .autoincrement)
                t.column(recordDate)
                t.column(recordTaskId)
                t.column(recordNewWordCount, defaultValue: 0)
                t.column(recordReviewWordCount, defaultValue: 0)
                t.column(recordStudyDuration, defaultValue: 0)
                t.column(recordIsCheckedIn, defaultValue: 0)
                t.column(recordAchievements, defaultValue: "[]")
                t.column(dailyRecordCreatedAt)
                t.column(dailyRecordUpdatedAt)
                t.column(recordUserId)
                t.foreignKey(recordTaskId, references: learningTasks, taskId, delete: .cascade)
            })
            
            // 创建索引
            try connection.run(dailyLearningRecords.createIndex(recordDate, recordTaskId, ifNotExists: true))
            try connection.run(dailyLearningRecords.createIndex(recordTaskId, recordDate, ifNotExists: true))
            try connection.run(dailyLearningRecords.createIndex(recordUserId, ifNotExists: true))
            
            // 创建 check_in_records 表
            let checkInRecords = Table("check_in_records")
            let checkInId = Expression<Int64>("id")
            let checkInDate = Expression<String>("date")
            let checkInTaskId = Expression<Int64>("task_id")
            let checkInIsMakeup = Expression<Int>("is_makeup")
            let checkInCreatedAt = Expression<String>("created_at")
            let checkInUserId = Expression<Int?>("user_id")
            
            try connection.run(checkInRecords.create(ifNotExists: true) { t in
                t.column(checkInId, primaryKey: .autoincrement)
                t.column(checkInDate)
                t.column(checkInTaskId)
                t.column(checkInIsMakeup, defaultValue: 0)
                t.column(checkInCreatedAt)
                t.column(checkInUserId)
                t.foreignKey(checkInTaskId, references: learningTasks, taskId, delete: .cascade)
            })
            
            // 创建复合索引
            try connection.run(checkInRecords.createIndex(checkInDate, checkInTaskId, ifNotExists: true))
            try connection.run(checkInRecords.createIndex(checkInTaskId, checkInDate, ifNotExists: true))
            try connection.run(checkInRecords.createIndex(checkInUserId, ifNotExists: true))
            
            // 创建 reminder_settings 表
            let reminderSettings = Table("reminder_settings")
            let settingId = Expression<Int64>("id")
            let settingEnabled = Expression<Int>("enabled")
            let settingReminderTime = Expression<String>("reminder_time")
            let settingReminderDays = Expression<String>("reminder_days")
            let settingUserId = Expression<Int?>("user_id")
            let settingCreatedAt = Expression<String>("created_at")
            let settingUpdatedAt = Expression<String>("updated_at")
            
            try connection.run(reminderSettings.create(ifNotExists: true) { t in
                t.column(settingId, primaryKey: .autoincrement)
                t.column(settingEnabled, defaultValue: 0)
                t.column(settingReminderTime)
                t.column(settingReminderDays)
                t.column(settingUserId)
                t.column(settingCreatedAt)
                t.column(settingUpdatedAt)
            })
            
            // 创建索引
            try connection.run(reminderSettings.createIndex(settingUserId, ifNotExists: true))
            
            // 插入初始标签类型
            try insertInitialTags(connection: connection)
        } catch {
            throw DatabaseError.schemaExecutionFailed(error.localizedDescription)
        }
    }
    
    /// 插入初始标签类型
    /// - Parameter connection: 数据库连接
    /// - Throws: DatabaseError 如果插入失败
    private func insertInitialTags(connection: Connection) throws {
        let tags = Table("tags")
        let name = Expression<String>("name")
        let type = Expression<String>("type")
        let description = Expression<String?>("description")
        
        let initialTags = [
            (name: "year", type: "year", description: "单词出现的年份"),
            (name: "question_type", type: "question_type", description: "单词出现的题型"),
            (name: "difficulty", type: "difficulty", description: "单词难度等级"),
            (name: "is_high_frequency", type: "is_high_frequency", description: "是否为高频词")
        ]
        
        for tag in initialTags {
            do {
                try connection.run(tags.insert(or: .ignore, name <- tag.name, type <- tag.type, description <- tag.description))
            } catch {
                // 忽略重复插入错误（使用 INSERT OR IGNORE）
            }
        }
    }
    
    /// 初始化数据库版本
    /// - Parameter connection: 数据库连接
    /// - Throws: DatabaseError 如果初始化失败
    private func initializeVersion(connection: Connection) throws {
        // 创建版本表（如果不存在）
        let versionTable = Table("schema_version")
        let version = Expression<Int>("version")
        
        do {
            try connection.run(versionTable.create(ifNotExists: true) { t in
                t.column(version, primaryKey: true)
            })
            
            // 检查是否已有版本记录
            let count = try connection.scalar(versionTable.count)
            if count == 0 {
                // 插入当前版本
                try connection.run(versionTable.insert(version <- currentVersion))
            }
        } catch {
            // 如果表已存在，忽略错误
        }
    }
    
    // MARK: - 基础 CRUD 操作
    
    /// 插入单词
    /// - Parameter word: Word 对象
    /// - Returns: 插入的单词 ID
    /// - Throws: DatabaseError 如果插入失败
    public func insertWord(_ word: Word) throws -> Int64 {
        let connection = try getConnection()
        
        // 验证单词数据
        try word.validate()
        
        var wordId: Int64 = 0
        
        try connection.transaction {
            let words = Table("words")
            let wordCol = Expression<String>("word")
            let frequencyCol = Expression<Int>("frequency")
            let posCol = Expression<String?>("pos")
            let meaningsCol = Expression<String?>("meanings")
            let phoneticCol = Expression<String?>("phonetic")
            let examplesCol = Expression<String?>("examples")
            let isMasteredCol = Expression<Int>("is_mastered")
            let createdAtCol = Expression<String>("created_at")
            let updatedAtCol = Expression<String>("updated_at")
            
            // 准备数据
            let row = word.toDatabaseRow()
            let now = ISO8601DateFormatter().string(from: Date())
            
            // 插入单词
            let insert = words.insert(
                wordCol <- row["word"] as! String,
                frequencyCol <- row["frequency"] as! Int,
                posCol <- row["pos"] as? String,
                meaningsCol <- row["meanings"] as? String,
                phoneticCol <- row["phonetic"] as? String,
                examplesCol <- row["examples"] as? String,
                isMasteredCol <- row["is_mastered"] as! Int,
                createdAtCol <- row["created_at"] as? String ?? now,
                updatedAtCol <- row["updated_at"] as? String ?? now
            )
            
            do {
                wordId = try connection.run(insert)
            } catch {
                throw DatabaseError.insertFailed(error.localizedDescription)
            }
            
            // 插入标签关联
            try insertWordTags(wordId: wordId, tags: word.tags, connection: connection)
        }
        
        return wordId
    }
    
    /// 插入单词标签关联
    /// - Parameters:
    ///   - wordId: 单词 ID
    ///   - tags: 标签字典
    ///   - connection: 数据库连接
    /// - Throws: DatabaseError 如果插入失败
    private func insertWordTags(wordId: Int64, tags: [String: [AnyCodable]], connection: Connection) throws {
        let tagsTable = Table("tags")
        let wordTagsTable = Table("word_tags")
        let tagTypeCol = Expression<String>("type")
        let tagIdCol = Expression<Int64>("id")
        let wordIdCol = Expression<Int64>("word_id")
        let tagIdFKCol = Expression<Int64>("tag_id")
        let valueCol = Expression<String>("value")
        
        for (tagType, tagValues) in tags {
            // 获取标签类型 ID
            guard let tagRow = try connection.pluck(tagsTable.filter(tagTypeCol == tagType)) else {
                // 如果标签类型不存在，跳过（或创建新标签类型）
                continue
            }
            
            let tagId = tagRow[tagIdCol]
            
            // 插入每个标签值
            for tagValue in tagValues {
                let valueString: String
                switch tagValue {
                case .int(let v):
                    valueString = String(v)
                case .bool(let v):
                    valueString = v ? "true" : "false"
                case .string(let v):
                    valueString = v
                case .array, .dictionary:
                    // 数组和字典类型不支持，跳过
                    continue
                }
                
                do {
                    try connection.run(wordTagsTable.insert(or: .ignore,
                        wordIdCol <- wordId,
                        tagIdFKCol <- tagId,
                        valueCol <- valueString
                    ))
                } catch {
                    // 忽略重复插入错误
                }
            }
        }
    }
    
    /// 获取单词（通过 ID）
    /// - Parameter id: 单词 ID
    /// - Returns: Word 对象，如果不存在返回 nil
    /// - Throws: DatabaseError 如果查询失败
    public func getWord(id: Int64) throws -> Word? {
        let connection = try getConnection()
        
        let words = Table("words")
        let idCol = Expression<Int64>("id")
        
        guard let row = try connection.pluck(words.filter(idCol == id)) else {
            return nil
        }
        
        // 转换为字典
        var rowDict: [String: Any] = [:]
        rowDict["id"] = Int(row[idCol])
        rowDict["word"] = row[Expression<String>("word")]
        rowDict["frequency"] = Int(row[Expression<Int>("frequency")])
        rowDict["is_mastered"] = Int(row[Expression<Int>("is_mastered")])
        rowDict["pos"] = row[Expression<String?>("pos")]
        rowDict["meanings"] = row[Expression<String?>("meanings")]
        rowDict["phonetic"] = row[Expression<String?>("phonetic")]
        rowDict["examples"] = row[Expression<String?>("examples")]
        rowDict["created_at"] = row[Expression<String>("created_at")]
        rowDict["updated_at"] = row[Expression<String>("updated_at")]
        
        // 获取标签
        let tags = try getTagsForWord(wordId: id, connection: connection)
        
        // 创建 Word 对象
        return Word(fromDatabaseRow: rowDict, tags: tags)
    }
    
    /// 获取所有单词
    /// - Returns: Word 对象数组
    /// - Throws: DatabaseError 如果查询失败
    public func getAllWords() throws -> [Word] {
        let connection = try getConnection()
        
        let words = Table("words")
        let idCol = Expression<Int64>("id")
        
        var result: [Word] = []
        
        do {
            for row in try connection.prepare(words) {
                let wordId = row[idCol]
                
                // 转换为字典
                var rowDict: [String: Any] = [:]
                rowDict["id"] = Int(wordId)
                rowDict["word"] = row[Expression<String>("word")]
                rowDict["frequency"] = Int(row[Expression<Int>("frequency")])
                rowDict["is_mastered"] = Int(row[Expression<Int>("is_mastered")])
                rowDict["pos"] = row[Expression<String?>("pos")]
                rowDict["meanings"] = row[Expression<String?>("meanings")]
                rowDict["phonetic"] = row[Expression<String?>("phonetic")]
                rowDict["examples"] = row[Expression<String?>("examples")]
                rowDict["created_at"] = row[Expression<String>("created_at")]
                rowDict["updated_at"] = row[Expression<String>("updated_at")]
                
                // 获取标签
                let tags = try getTagsForWord(wordId: wordId, connection: connection)
                
                // 创建 Word 对象
                if let word = Word(fromDatabaseRow: rowDict, tags: tags) {
                    result.append(word)
                }
            }
        } catch {
            throw DatabaseError.queryFailed(error.localizedDescription)
        }
        
        return result
    }
    
    /// 随机获取单词（跨词库全局随机）
    /// - Parameters:
    ///   - limit: 获取的单词数量（默认 20）
    ///   - excludeMastered: 是否排除已掌握的单词（默认 false，包含所有单词）
    /// - Returns: Word 对象数组
    /// - Throws: DatabaseError 如果查询失败
    public func getRandomWords(limit: Int = 20, excludeMastered: Bool = false) throws -> [Word] {
        let connection = try getConnection()
        
        let words = Table("words")
        let idCol = Expression<Int64>("id")
        let isMasteredCol = Expression<Int>("is_mastered")
        
        var result: [Word] = []
        
        do {
            // 先获取所有符合条件的单词 ID
            var allWordIds: [Int64] = []
            var query = words.select(idCol)
            
            if excludeMastered {
                query = query.filter(isMasteredCol == 0)
            }
            
            for row in try connection.prepare(query) {
                allWordIds.append(row[idCol])
            }
            
            // 如果单词数量不足，返回所有单词
            guard !allWordIds.isEmpty else {
                return []
            }
            
            // 随机选择单词 ID
            let selectedIds = allWordIds.shuffled().prefix(limit)
            
            // 获取选中的单词
            for wordId in selectedIds {
                if let word = try getWord(id: wordId) {
                    result.append(word)
                }
            }
        } catch {
            throw DatabaseError.queryFailed("随机获取单词失败: \(error.localizedDescription)")
        }
        
        return result
    }
    
    /// 获取单词的标签列表
    /// - Parameters:
    ///   - wordId: 单词 ID
    ///   - connection: 数据库连接
    /// - Returns: Tag 对象数组
    /// - Throws: DatabaseError 如果查询失败
    private func getTagsForWord(wordId: Int64, connection: Connection) throws -> [Tag] {
        let tagsTable = Table("tags")
        let wordTagsTable = Table("word_tags")
        let tagIdCol = Expression<Int64>("id")
        let tagNameCol = Expression<String>("name")
        let tagTypeCol = Expression<String>("type")
        let tagDescriptionCol = Expression<String?>("description")
        let wordIdCol = Expression<Int64>("word_id")
        let tagIdFKCol = Expression<Int64>("tag_id")
        let valueCol = Expression<String>("value")
        
        var result: [Tag] = []
        
        do {
            // JOIN 查询
            // 如果表不存在或标签表为空，查询会返回空结果，不会抛出错误
            let query = wordTagsTable
                .join(tagsTable, on: wordTagsTable[tagIdFKCol] == tagsTable[tagIdCol])
                .filter(wordTagsTable[wordIdCol] == wordId)
            
            for row in try connection.prepare(query) {
                let tagRow = (
                    id: Int(row[tagsTable[tagIdCol]]),
                    name: row[tagsTable[tagNameCol]],
                    type: row[tagsTable[tagTypeCol]],
                    description: row[tagsTable[tagDescriptionCol]]
                )
                let value = row[wordTagsTable[valueCol]]
                
                let tag = Tag(tagRow: tagRow, value: value)
                result.append(tag)
            }
        } catch {
            // 如果查询失败（例如表不存在），返回空数组而不是抛出错误
            // 这样单词仍然可以正常显示，只是没有标签
            #if DEBUG
            print("⚠️ 获取单词标签失败: \(error.localizedDescription)，返回空标签数组")
            #endif
            return result
        }
        
        return result
    }
    
    /// 更新单词
    /// - Parameter word: Word 对象（必须包含 id）
    /// - Throws: DatabaseError 如果更新失败
    public func updateWord(_ word: Word) throws {
        guard let wordId = word.id else {
            throw DatabaseError.updateFailed("单词 ID 不能为空")
        }
        
        let connection = try getConnection()
        
        // 验证单词数据
        try word.validate()
        
        try connection.transaction {
            let words = Table("words")
            let idCol = Expression<Int64>("id")
            let wordCol = Expression<String>("word")
            let frequencyCol = Expression<Int>("frequency")
            let posCol = Expression<String?>("pos")
            let meaningsCol = Expression<String?>("meanings")
            let phoneticCol = Expression<String?>("phonetic")
            let examplesCol = Expression<String?>("examples")
            let isMasteredCol = Expression<Int>("is_mastered")
            let updatedAtCol = Expression<String>("updated_at")
            
            // 准备数据
            let row = word.toDatabaseRow()
            let now = ISO8601DateFormatter().string(from: Date())
            
            // 更新单词
            let updateQuery = words.filter(idCol == Int64(wordId))
            do {
                try connection.run(updateQuery.update(
                    wordCol <- row["word"] as! String,
                    frequencyCol <- row["frequency"] as! Int,
                    posCol <- row["pos"] as? String,
                    meaningsCol <- row["meanings"] as? String,
                    phoneticCol <- row["phonetic"] as? String,
                    examplesCol <- row["examples"] as? String,
                    isMasteredCol <- row["is_mastered"] as! Int,
                    updatedAtCol <- now
                ))
            } catch {
                throw DatabaseError.updateFailed(error.localizedDescription)
            }
            
            // 删除旧标签关联
            try deleteWordTags(wordId: Int64(wordId), connection: connection)
            
            // 插入新标签关联
            try insertWordTags(wordId: Int64(wordId), tags: word.tags, connection: connection)
        }
    }
    
    /// 删除单词标签关联
    /// - Parameters:
    ///   - wordId: 单词 ID
    ///   - connection: 数据库连接
    /// - Throws: DatabaseError 如果删除失败
    private func deleteWordTags(wordId: Int64, connection: Connection) throws {
        let wordTagsTable = Table("word_tags")
        let wordIdCol = Expression<Int64>("word_id")
        
        do {
            try connection.run(wordTagsTable.filter(wordIdCol == wordId).delete())
        } catch {
            throw DatabaseError.deleteFailed(error.localizedDescription)
        }
    }
    
    /// 删除单词
    /// - Parameter id: 单词 ID
    /// - Throws: DatabaseError 如果删除失败
    public func deleteWord(id: Int64) throws {
        let connection = try getConnection()
        
        try connection.transaction {
            let words = Table("words")
            let idCol = Expression<Int64>("id")
            
            // 删除单词（CASCADE 会自动删除关联的标签）
            do {
                try connection.run(words.filter(idCol == id).delete())
            } catch {
                throw DatabaseError.deleteFailed(error.localizedDescription)
            }
        }
    }
    
    // MARK: - 标签查询功能
    
    /// 通过标签类型和值获取单词
    /// - Parameters:
    ///   - type: 标签类型（如 "year"）
    ///   - value: 标签值（如 "2018"）
    /// - Returns: Word 对象数组
    /// - Throws: DatabaseError 如果查询失败
    public func getWordsByTag(type: String, value: String) throws -> [Word] {
        let connection = try getConnection()
        
        let wordsTable = Table("words")
        let tagsTable = Table("tags")
        let wordTagsTable = Table("word_tags")
        let idCol = Expression<Int64>("id")
        let tagTypeCol = Expression<String>("type")
        let tagIdCol = Expression<Int64>("id")
        let wordIdCol = Expression<Int64>("word_id")
        let tagIdFKCol = Expression<Int64>("tag_id")
        let valueCol = Expression<String>("value")
        
        var result: [Word] = []
        
        do {
            // JOIN 查询
            let query = wordsTable
                .join(wordTagsTable, on: wordsTable[idCol] == wordTagsTable[wordIdCol])
                .join(tagsTable, on: wordTagsTable[tagIdFKCol] == tagsTable[tagIdCol])
                .filter(tagsTable[tagTypeCol] == type)
                .filter(wordTagsTable[valueCol] == value)
            
            var processedWordIds = Set<Int64>()
            
            for row in try connection.prepare(query) {
                let wordId = row[wordsTable[idCol]]
                
                // 避免重复处理同一个单词
                if processedWordIds.contains(wordId) {
                    continue
                }
                processedWordIds.insert(wordId)
                
                // 转换为字典
                var rowDict: [String: Any] = [:]
                rowDict["id"] = Int(wordId)
                rowDict["word"] = row[wordsTable[Expression<String>("word")]]
                rowDict["frequency"] = Int(row[wordsTable[Expression<Int>("frequency")]])
                rowDict["is_mastered"] = Int(row[wordsTable[Expression<Int>("is_mastered")]])
                rowDict["pos"] = row[wordsTable[Expression<String?>("pos")]]
                rowDict["meanings"] = row[wordsTable[Expression<String?>("meanings")]]
                rowDict["phonetic"] = row[wordsTable[Expression<String?>("phonetic")]]
                rowDict["examples"] = row[wordsTable[Expression<String?>("examples")]]
                rowDict["created_at"] = row[wordsTable[Expression<String>("created_at")]]
                rowDict["updated_at"] = row[wordsTable[Expression<String>("updated_at")]]
                
                // 获取标签
                let tags = try getTagsForWord(wordId: wordId, connection: connection)
                
                // 创建 Word 对象
                if let word = Word(fromDatabaseRow: rowDict, tags: tags) {
                    result.append(word)
                }
            }
        } catch {
            throw DatabaseError.queryFailed(error.localizedDescription)
        }
        
        return result
    }
    
    /// 通过多个标签筛选单词（多维度筛选）
    /// - Parameter tags: 标签字典，键为标签类型，值为标签值数组
    /// - Returns: Word 对象数组
    /// - Throws: DatabaseError 如果查询失败
    public func getWordsByTags(tags: [String: [String]]) throws -> [Word] {
        let connection = try getConnection()
        
        // 如果标签为空，返回所有单词
        if tags.isEmpty {
            return try getAllWords()
        }
        
        // 对于多个标签条件，使用子查询和交集
        var wordIdSets: [Set<Int64>] = []
        
        for (tagType, tagValues) in tags {
            for tagValue in tagValues {
                let words = try getWordsByTag(type: tagType, value: tagValue)
                let wordIds = Set(words.compactMap { $0.id.map { Int64($0) } })
                if !wordIds.isEmpty {
                    wordIdSets.append(wordIds)
                }
            }
        }
        
        // 如果没有匹配的单词，返回空数组
        if wordIdSets.isEmpty {
            return []
        }
        
        // 计算交集（所有标签条件都满足的单词）
        var resultWordIds = wordIdSets[0]
        for wordIdSet in wordIdSets.dropFirst() {
            resultWordIds = resultWordIds.intersection(wordIdSet)
        }
        
        // 获取完整的 Word 对象
        var result: [Word] = []
        for wordId in resultWordIds {
            if let word = try getWord(id: wordId) {
                result.append(word)
            }
        }
        
        return result
    }
    
    /// 通过年份获取单词（便捷方法）
    /// - Parameter year: 年份
    /// - Returns: Word 对象数组
    /// - Throws: DatabaseError 如果查询失败
    public func getWordsByYear(_ year: Int) throws -> [Word] {
        return try getWordsByTag(type: "year", value: String(year))
    }
    
    /// 通过题型获取单词（便捷方法）
    /// - Parameter type: 题型（如 "reading"）
    /// - Returns: Word 对象数组
    /// - Throws: DatabaseError 如果查询失败
    public func getWordsByQuestionType(_ type: String) throws -> [Word] {
        return try getWordsByTag(type: "question_type", value: type)
    }
    
    // MARK: - 数据库迁移
    
    /// 执行数据库迁移
    /// - Throws: DatabaseError 如果迁移失败
    public func migrate() throws {
        let connection = try getConnection()
        
        // 获取当前版本
        let currentDBVersion = try getCurrentVersion(connection: connection)
        
        if currentDBVersion < currentVersion {
            // 执行迁移
            try performMigration(from: currentDBVersion, to: currentVersion, connection: connection)
            
            // 更新版本号
            try updateVersion(version: currentVersion, connection: connection)
            
            print("数据库迁移成功：从版本 \(currentDBVersion) 升级到版本 \(currentVersion)")
        } else if currentDBVersion == currentVersion {
            print("数据库已是最新版本：\(currentVersion)")
        } else {
            print("警告：数据库版本（\(currentDBVersion)）高于当前代码版本（\(currentVersion)）")
        }
    }
    
    /// 获取当前数据库版本
    /// - Parameter connection: 数据库连接
    /// - Returns: 数据库版本号
    /// - Throws: DatabaseError 如果查询失败
    private func getCurrentVersion(connection: Connection) throws -> Int {
        let versionTable = Table("schema_version")
        let versionCol = Expression<Int>("version")
        
        do {
            if let row = try connection.pluck(versionTable) {
                return row[versionCol]
            } else {
                // 如果版本表不存在或为空，返回 0（需要初始化）
                return 0
            }
        } catch {
            // 如果版本表不存在，返回 0
            return 0
        }
    }
    
    /// 执行迁移
    /// - Parameters:
    ///   - from: 源版本
    ///   - to: 目标版本
    ///   - connection: 数据库连接
    /// - Throws: DatabaseError 如果迁移失败
    private func performMigration(from: Int, to: Int, connection: Connection) throws {
            // 版本 0 到 1 的迁移就是初始化
        if from == 0 && to == 1 {
            // 这已经在 initialize() 中完成
            return
        }
        
        // 版本 1 到 2：添加 user_feedback 表
        if from == 1 && to == 2 {
            let userFeedback = Table("user_feedback")
            let feedbackId = Expression<Int64>("id")
            let feedbackWordId = Expression<Int64>("word_id")
            let feedbackType = Expression<String>("feedback_type")
            let feedbackTimestamp = Expression<String>("timestamp")
            let feedbackCreatedAt = Expression<String>("created_at")
            
            let words = Table("words")
            let wordId = Expression<Int64>("id")
            
            do {
                // 创建 user_feedback 表
                try connection.run(userFeedback.create(ifNotExists: true) { t in
                    t.column(feedbackId, primaryKey: .autoincrement)
                    t.column(feedbackWordId)
                    t.column(feedbackType)
                    t.column(feedbackTimestamp)
                    t.column(feedbackCreatedAt)
                    t.foreignKey(feedbackWordId, references: words, wordId, delete: .cascade)
                })
                
                // 创建索引
                try connection.run(userFeedback.createIndex(feedbackWordId, ifNotExists: true))
                try connection.run(userFeedback.createIndex(feedbackTimestamp, ifNotExists: true))
            } catch {
                throw DatabaseError.migrationFailed("创建 user_feedback 表失败: \(error.localizedDescription)")
            }
        }
        
        // 版本 2 到 3：添加 decks 和 word_decks 表
        if from == 2 && to == 3 {
            let decks = Table("decks")
            let deckId = Expression<Int64>("id")
            let deckName = Expression<String>("name")
            let deckDescription = Expression<String?>("description")
            let deckIsAutoGenerated = Expression<Int>("is_auto_generated")
            let deckCreatedAt = Expression<String>("created_at")
            
            let wordDecks = Table("word_decks")
            let wordDeckWordId = Expression<Int64>("word_id")
            let wordDeckDeckId = Expression<Int64>("deck_id")
            
            let words = Table("words")
            let wordId = Expression<Int64>("id")
            
            do {
                // 创建 decks 表
                try connection.run(decks.create(ifNotExists: true) { t in
                    t.column(deckId, primaryKey: .autoincrement)
                    t.column(deckName)
                    t.column(deckDescription)
                    t.column(deckIsAutoGenerated, defaultValue: 0)
                    t.column(deckCreatedAt)
                })
                
                // 创建 word_decks 关联表
                try connection.run(wordDecks.create(ifNotExists: true) { t in
                    t.column(wordDeckWordId)
                    t.column(wordDeckDeckId)
                    t.primaryKey(wordDeckWordId, wordDeckDeckId)
                    t.foreignKey(wordDeckWordId, references: words, wordId, delete: .cascade)
                    t.foreignKey(wordDeckDeckId, references: decks, deckId, delete: .cascade)
                })
                
                // 创建索引
                try connection.run(wordDecks.createIndex(wordDeckDeckId, ifNotExists: true))
                try connection.run(wordDecks.createIndex(wordDeckWordId, ifNotExists: true))
            } catch {
                throw DatabaseError.migrationFailed("创建 decks 和 word_decks 表失败: \(error.localizedDescription)")
            }
        }
        
        // 版本 3 到 4：添加 SM-2 算法相关字段
        if from == 3 && to == 4 {
            do {
                // 使用 ALTER TABLE 添加新字段
                try connection.execute("ALTER TABLE words ADD COLUMN familiarity_level INTEGER DEFAULT 0")
                try connection.execute("ALTER TABLE words ADD COLUMN interval INTEGER DEFAULT 1")
                try connection.execute("ALTER TABLE words ADD COLUMN ease_factor REAL DEFAULT 2.5")
                try connection.execute("ALTER TABLE words ADD COLUMN next_review_time TEXT")
                try connection.execute("ALTER TABLE words ADD COLUMN consecutive_failures INTEGER DEFAULT 0")
                
                // 创建索引（优化查询性能）
                try connection.execute("CREATE INDEX IF NOT EXISTS idx_words_next_review_time ON words(next_review_time)")
                try connection.execute("CREATE INDEX IF NOT EXISTS idx_words_familiarity_level ON words(familiarity_level)")
                try connection.execute("CREATE INDEX IF NOT EXISTS idx_words_frequency ON words(frequency)")
                try connection.execute("CREATE INDEX IF NOT EXISTS idx_words_is_mastered_next_review ON words(is_mastered, next_review_time)")
            } catch {
                // 如果字段已存在，忽略错误
                #if DEBUG
                print("⚠️ 添加 SM-2 算法字段时出错（可能已存在）: \(error.localizedDescription)")
                #endif
            }
        }
        
        // 版本 4 到 5：添加 Leitner 系统相关字段
        if from == 4 && to == 5 {
            do {
                // 使用 ALTER TABLE 添加新字段
                try connection.execute("ALTER TABLE words ADD COLUMN box_index INTEGER DEFAULT 0")
                
                // 创建索引（优化查询性能）
                try connection.execute("CREATE INDEX IF NOT EXISTS idx_words_box_index ON words(box_index)")
            } catch {
                // 如果字段已存在，忽略错误
                #if DEBUG
                print("⚠️ 添加 Leitner 系统字段时出错（可能已存在）: \(error.localizedDescription)")
                #endif
            }
        }
        
        // 版本 5 到 6：添加 learning_tasks 表
        if from == 5 && to == 6 {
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
            
            let decks = Table("decks")
            let deckId = Expression<Int64>("id")
            
            do {
                // 创建 learning_tasks 表
                try connection.run(learningTasks.create(ifNotExists: true) { t in
                    t.column(taskId, primaryKey: .autoincrement)
                    t.column(taskDeckId)
                    t.column(taskDailyNewWordGoal)
                    t.column(taskDailyReviewGoal)
                    t.column(taskDailyReviewLimit)
                    t.column(taskStartDate)
                    t.column(taskCurrentProgress, defaultValue: 0)
                    t.column(taskTotalWords)
                    t.column(taskIsActive, defaultValue: 0)
                    t.column(taskCreatedAt)
                    t.column(taskUpdatedAt)
                    t.foreignKey(taskDeckId, references: decks, deckId, delete: .cascade)
                })
                
                // 创建索引
                try connection.run(learningTasks.createIndex(taskDeckId, ifNotExists: true))
                try connection.run(learningTasks.createIndex(taskIsActive, ifNotExists: true))
            } catch {
                throw DatabaseError.migrationFailed("创建 learning_tasks 表失败: \(error.localizedDescription)")
            }
        }
        
        // 版本 6 到 7：添加 word_learning_records 表、review_rounds 表和 daily_review_limit 字段（Task 10.2, 10.4, 10.6）
        if from == 6 && to == 7 {
            // 添加 daily_review_limit 字段到 learning_tasks 表
            do {
                try connection.execute("ALTER TABLE learning_tasks ADD COLUMN daily_review_limit INTEGER")
            } catch {
                // 如果字段已存在，忽略错误
                #if DEBUG
                print("⚠️ 添加 daily_review_limit 字段时出错（可能已存在）: \(error.localizedDescription)")
                #endif
            }
            
            let wordLearningRecords = Table("word_learning_records")
            let recordId = Expression<Int64>("id")
            let recordWordId = Expression<Int64>("word_id")
            let recordDeckId = Expression<Int64>("deck_id")
            let recordFamiliarityLevel = Expression<Int>("familiarity_level")
            let recordMemoryLevel = Expression<Int>("memory_level")
            let recordLastReviewedAt = Expression<String?>("last_reviewed_at")
            let recordReviewCount = Expression<Int>("review_count")
            let recordIsMastered = Expression<Int>("is_mastered")
            let recordCreatedAt = Expression<String>("created_at")
            let recordUpdatedAt = Expression<String>("updated_at")
            
            let words = Table("words")
            let wordId = Expression<Int64>("id")
            let decks = Table("decks")
            let deckId = Expression<Int64>("id")
            
            do {
                // 创建 word_learning_records 表
                try connection.run(wordLearningRecords.create(ifNotExists: true) { t in
                    t.column(recordId, primaryKey: .autoincrement)
                    t.column(recordWordId)
                    t.column(recordDeckId)
                    t.column(recordFamiliarityLevel, defaultValue: 0)
                    t.column(recordMemoryLevel, defaultValue: 0)
                    t.column(recordLastReviewedAt)
                    t.column(recordReviewCount, defaultValue: 0)
                    t.column(recordIsMastered, defaultValue: 0)
                    t.column(recordCreatedAt)
                    t.column(recordUpdatedAt)
                    t.foreignKey(recordWordId, references: words, wordId, delete: .cascade)
                    t.foreignKey(recordDeckId, references: decks, deckId, delete: .cascade)
                })
                
                // 创建复合索引
                try connection.run(wordLearningRecords.createIndex(recordWordId, recordDeckId, ifNotExists: true))
                try connection.run(wordLearningRecords.createIndex(recordDeckId, recordFamiliarityLevel, ifNotExists: true))
                try connection.run(wordLearningRecords.createIndex(recordDeckId, recordMemoryLevel, ifNotExists: true))
            } catch {
                throw DatabaseError.migrationFailed("创建 word_learning_records 表失败: \(error.localizedDescription)")
            }
            
            // 创建 review_rounds 表（Task 10.4）
            let reviewRounds = Table("review_rounds")
            let roundId = Expression<Int64>("id")
            let roundTaskId = Expression<Int64>("task_id")
            let roundRoundNumber = Expression<Int>("round_number")
            let roundWordIds = Expression<String>("word_ids")
            let roundCompletedCount = Expression<Int>("completed_count")
            let roundTargetCount = Expression<Int>("target_count")
            let roundStartedAt = Expression<String?>("started_at")
            let roundCompletedAt = Expression<String?>("completed_at")
            let roundCreatedAt = Expression<String>("created_at")
            let roundUpdatedAt = Expression<String>("updated_at")
            
            let learningTasks = Table("learning_tasks")
            let taskId = Expression<Int64>("id")
            
            do {
                try connection.run(reviewRounds.create(ifNotExists: true) { t in
                    t.column(roundId, primaryKey: .autoincrement)
                    t.column(roundTaskId)
                    t.column(roundRoundNumber)
                    t.column(roundWordIds)
                    t.column(roundCompletedCount, defaultValue: 0)
                    t.column(roundTargetCount, defaultValue: 50)
                    t.column(roundStartedAt)
                    t.column(roundCompletedAt)
                    t.column(roundCreatedAt)
                    t.column(roundUpdatedAt)
                    t.foreignKey(roundTaskId, references: learningTasks, taskId, delete: .cascade)
                })
                
                // 创建复合索引
                try connection.run(reviewRounds.createIndex(roundTaskId, roundRoundNumber, ifNotExists: true))
            } catch {
                throw DatabaseError.migrationFailed("创建 review_rounds 表失败: \(error.localizedDescription)")
            }
        }
        
        // 版本 6 到 8：添加 user_profiles 表（跳过版本 7，因为版本 7 的表会在 Task 10.2 和 10.4 中创建）
        if from == 6 && to == 8 {
            let userProfiles = Table("user_profiles")
            let userId = Expression<Int64>("id")
            let userUsername = Expression<String>("username")
            let userAvatar = Expression<String?>("avatar")
            let userEmail = Expression<String?>("email")
            let userCreatedAt = Expression<String>("created_at")
            let userUpdatedAt = Expression<String>("updated_at")
            
            do {
                // 创建 user_profiles 表
                try connection.run(userProfiles.create(ifNotExists: true) { t in
                    t.column(userId, primaryKey: .autoincrement)
                    t.column(userUsername)
                    t.column(userAvatar)
                    t.column(userEmail)
                    t.column(userCreatedAt)
                    t.column(userUpdatedAt)
                })
                
                // 创建索引
                try connection.run(userProfiles.createIndex(userUsername, ifNotExists: true))
            } catch {
                throw DatabaseError.migrationFailed("创建 user_profiles 表失败: \(error.localizedDescription)")
            }
        }
        
        // 版本 7 到 8：添加 daily_learning_records, check_in_records, user_profiles, reminder_settings 表
        if from == 7 && to == 8 {
            // 创建 daily_learning_records 表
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
            
            let learningTasks = Table("learning_tasks")
            let taskId = Expression<Int64>("id")
            
            do {
                // 创建 daily_learning_records 表
                try connection.run(dailyLearningRecords.create(ifNotExists: true) { t in
                    t.column(recordId, primaryKey: .autoincrement)
                    t.column(recordDate)
                    t.column(recordTaskId)
                    t.column(recordNewWordCount, defaultValue: 0)
                    t.column(recordReviewWordCount, defaultValue: 0)
                    t.column(recordStudyDuration, defaultValue: 0)
                    t.column(recordIsCheckedIn, defaultValue: 0)
                    t.column(recordAchievements, defaultValue: "[]")
                    t.column(recordCreatedAt)
                    t.column(recordUpdatedAt)
                    t.foreignKey(recordTaskId, references: learningTasks, taskId, delete: .cascade)
                })
                
                // 创建复合索引
                try connection.run(dailyLearningRecords.createIndex(recordDate, recordTaskId, ifNotExists: true))
                try connection.run(dailyLearningRecords.createIndex(recordTaskId, recordDate, ifNotExists: true))
            } catch {
                throw DatabaseError.migrationFailed("创建 daily_learning_records 表失败: \(error.localizedDescription)")
            }
            
            // 创建 user_profiles 表
            let userProfiles = Table("user_profiles")
            let userId = Expression<Int64>("id")
            let userUsername = Expression<String>("username")
            let userAvatar = Expression<String?>("avatar")
            let userEmail = Expression<String?>("email")
            let userCreatedAt = Expression<String>("created_at")
            let userUpdatedAt = Expression<String>("updated_at")
            
            do {
                // 创建 user_profiles 表
                try connection.run(userProfiles.create(ifNotExists: true) { t in
                    t.column(userId, primaryKey: .autoincrement)
                    t.column(userUsername)
                    t.column(userAvatar)
                    t.column(userEmail)
                    t.column(userCreatedAt)
                    t.column(userUpdatedAt)
                })
                
                // 创建索引
                try connection.run(userProfiles.createIndex(userUsername, ifNotExists: true))
            } catch {
                throw DatabaseError.migrationFailed("创建 user_profiles 表失败: \(error.localizedDescription)")
            }
            
            // 创建 check_in_records 表
            let checkInRecords = Table("check_in_records")
            let checkInId = Expression<Int64>("id")
            let checkInDate = Expression<String>("date")
            let checkInTaskId = Expression<Int64>("task_id")
            let checkInIsMakeup = Expression<Int>("is_makeup")
            let checkInCreatedAt = Expression<String>("created_at")
            
            do {
                // 创建 check_in_records 表
                try connection.run(checkInRecords.create(ifNotExists: true) { t in
                    t.column(checkInId, primaryKey: .autoincrement)
                    t.column(checkInDate)
                    t.column(checkInTaskId)
                    t.column(checkInIsMakeup, defaultValue: 0)
                    t.column(checkInCreatedAt)
                    t.foreignKey(checkInTaskId, references: learningTasks, taskId, delete: .cascade)
                })
                
                // 创建复合索引
                try connection.run(checkInRecords.createIndex(checkInDate, checkInTaskId, ifNotExists: true))
                try connection.run(checkInRecords.createIndex(checkInTaskId, checkInDate, ifNotExists: true))
            } catch {
                throw DatabaseError.migrationFailed("创建 check_in_records 表失败: \(error.localizedDescription)")
            }
            
            // 创建 reminder_settings 表
            let reminderSettings = Table("reminder_settings")
            let settingId = Expression<Int64>("id")
            let settingEnabled = Expression<Int>("enabled")
            let settingReminderTime = Expression<String>("reminder_time")
            let settingReminderDays = Expression<String>("reminder_days")
            let settingUserId = Expression<Int?>("user_id")
            let settingCreatedAt = Expression<String>("created_at")
            let settingUpdatedAt = Expression<String>("updated_at")
            
            do {
                // 创建 reminder_settings 表
                try connection.run(reminderSettings.create(ifNotExists: true) { t in
                    t.column(settingId, primaryKey: .autoincrement)
                    t.column(settingEnabled, defaultValue: 0)
                    t.column(settingReminderTime)
                    t.column(settingReminderDays)
                    t.column(settingUserId)
                    t.column(settingCreatedAt)
                    t.column(settingUpdatedAt)
                })
                
                // 创建索引
                try connection.run(reminderSettings.createIndex(settingUserId, ifNotExists: true))
            } catch {
                throw DatabaseError.migrationFailed("创建 reminder_settings 表失败: \(error.localizedDescription)")
            }
        }
        
        // 版本 8 到 9：添加 user_id 字段到相关表（Task 10.22 - 多用户扩展）
        if from == 8 && to == 9 {
            do {
                // 为 learning_tasks 表添加 user_id 字段
                try connection.execute("ALTER TABLE learning_tasks ADD COLUMN user_id INTEGER")
                try connection.execute("CREATE INDEX IF NOT EXISTS idx_learning_tasks_user_id ON learning_tasks(user_id)")
                
                // 为 daily_learning_records 表添加 user_id 字段
                try connection.execute("ALTER TABLE daily_learning_records ADD COLUMN user_id INTEGER")
                try connection.execute("CREATE INDEX IF NOT EXISTS idx_daily_learning_records_user_id ON daily_learning_records(user_id)")
                
                // 为 check_in_records 表添加 user_id 字段
                try connection.execute("ALTER TABLE check_in_records ADD COLUMN user_id INTEGER")
                try connection.execute("CREATE INDEX IF NOT EXISTS idx_check_in_records_user_id ON check_in_records(user_id)")
                
                // 为 word_learning_records 表添加 user_id 字段
                try connection.execute("ALTER TABLE word_learning_records ADD COLUMN user_id INTEGER")
                try connection.execute("CREATE INDEX IF NOT EXISTS idx_word_learning_records_user_id ON word_learning_records(user_id)")
                
                // reminder_settings 表已经有 user_id 字段（Task 10.20），不需要添加
            } catch {
                // 如果字段已存在，忽略错误
                #if DEBUG
                print("⚠️ 添加 user_id 字段时出错（可能已存在）: \(error.localizedDescription)")
                #endif
            }
        }
        
        // 版本 9 到 10：添加 pos_meanings 字段到 words 表（支持词性和含义配对）
        if from == 9 && to == 10 {
            do {
                // 添加 pos_meanings 字段（TEXT 类型，存储 JSON 字符串）
                try connection.execute("ALTER TABLE words ADD COLUMN pos_meanings TEXT")
            } catch {
                // 如果字段已存在，忽略错误
                #if DEBUG
                print("⚠️ 添加 pos_meanings 字段时出错（可能已存在）: \(error.localizedDescription)")
                #endif
            }
        }
        
        // 处理跨版本迁移（例如从 0 直接到 10）
        if from < 10 && to >= 10 {
            // 先迁移到版本 1
            if from < 1 {
                try performMigration(from: from, to: 1, connection: connection)
            }
            // 再迁移到版本 2
            if from < 2 {
                try performMigration(from: max(from, 1), to: 2, connection: connection)
            }
            // 再迁移到版本 3
            if from < 3 {
                try performMigration(from: max(from, 2), to: 3, connection: connection)
            }
            // 再迁移到版本 4
            if from < 4 {
                try performMigration(from: max(from, 3), to: 4, connection: connection)
            }
            // 再迁移到版本 5
            if from < 5 {
                try performMigration(from: max(from, 4), to: 5, connection: connection)
            }
            // 再迁移到版本 6
            if from < 6 {
                try performMigration(from: max(from, 5), to: 6, connection: connection)
            }
            // 再迁移到版本 7
            if from < 7 {
                try performMigration(from: max(from, 6), to: 7, connection: connection)
            }
            // 再迁移到版本 8
            if from < 8 {
                try performMigration(from: max(from, 7), to: 8, connection: connection)
            }
            // 再迁移到版本 9
            if from < 9 {
                try performMigration(from: max(from, 8), to: 9, connection: connection)
            }
            // 最后迁移到版本 10
            if from < 10 {
                try performMigration(from: max(from, 9), to: 10, connection: connection)
            }
        }
    }
    
    /// 更新数据库版本
    /// - Parameters:
    ///   - version: 新版本号
    ///   - connection: 数据库连接
    /// - Throws: DatabaseError 如果更新失败
    private func updateVersion(version: Int, connection: Connection) throws {
        let versionTable = Table("schema_version")
        let versionCol = Expression<Int>("version")
        
        do {
            let count = try connection.scalar(versionTable.count)
            if count == 0 {
                try connection.run(versionTable.insert(versionCol <- version))
            } else {
                try connection.run(versionTable.update(versionCol <- version))
            }
        } catch {
            throw DatabaseError.migrationFailed("更新版本号失败: \(error.localizedDescription)")
        }
    }
    
    // MARK: - 用户反馈操作
    
    /// 保存用户反馈（如果已存在则更新，否则插入）
    /// - Parameter feedback: UserFeedback 对象
    /// - Returns: 反馈 ID
    /// - Throws: DatabaseError 如果保存失败
    public func saveUserFeedback(_ feedback: UserFeedback) throws -> Int64 {
        let connection = try getConnection()
        
        let userFeedback = Table("user_feedback")
        let feedbackId = Expression<Int64>("id")
        let feedbackWordId = Expression<Int64>("word_id")
        let feedbackType = Expression<String>("feedback_type")
        let feedbackTimestamp = Expression<String>("timestamp")
        let feedbackCreatedAt = Expression<String>("created_at")
        
        do {
            // 先检查是否已存在该单词的反馈
            let existingQuery = userFeedback.filter(feedbackWordId == Int64(feedback.wordId))
            if let existingRow = try connection.pluck(existingQuery) {
                // 如果存在，更新记录
                let existingId = existingRow[feedbackId]
                try connection.run(existingQuery.update(
                    feedbackType <- feedback.feedbackType.rawValue,
                    feedbackTimestamp <- feedback.timestamp,
                    feedbackCreatedAt <- feedback.createdAt
                ))
                return existingId
            } else {
                // 如果不存在，插入新记录
                let insert = userFeedback.insert(
                    feedbackWordId <- Int64(feedback.wordId),
                    feedbackType <- feedback.feedbackType.rawValue,
                    feedbackTimestamp <- feedback.timestamp,
                    feedbackCreatedAt <- feedback.createdAt
                )
                return try connection.run(insert)
            }
        } catch {
            throw DatabaseError.insertFailed("保存用户反馈失败: \(error.localizedDescription)")
        }
    }
    
    /// 获取用户反馈（按单词 ID）
    /// - Parameter wordId: 单词 ID
    /// - Returns: UserFeedback 对象数组（按时间降序）
    /// - Throws: DatabaseError 如果查询失败
    public func getUserFeedback(wordId: Int64) throws -> [UserFeedback] {
        let connection = try getConnection()
        
        let userFeedback = Table("user_feedback")
        let feedbackId = Expression<Int64>("id")
        let feedbackWordId = Expression<Int64>("word_id")
        let feedbackType = Expression<String>("feedback_type")
        let feedbackTimestamp = Expression<String>("timestamp")
        let feedbackCreatedAt = Expression<String>("created_at")
        
        var result: [UserFeedback] = []
        
        do {
            let query = userFeedback
                .filter(feedbackWordId == wordId)
                .order(feedbackTimestamp.desc)
            
            for row in try connection.prepare(query) {
                var rowDict: [String: Any] = [:]
                rowDict["id"] = Int(row[feedbackId])
                rowDict["word_id"] = row[feedbackWordId]
                rowDict["feedback_type"] = row[feedbackType]
                rowDict["timestamp"] = row[feedbackTimestamp]
                rowDict["created_at"] = row[feedbackCreatedAt]
                
                if let feedback = UserFeedback(fromDatabaseRow: rowDict) {
                    result.append(feedback)
                }
            }
        } catch {
            throw DatabaseError.queryFailed("查询用户反馈失败: \(error.localizedDescription)")
        }
        
        return result
    }
    
    /// 获取用户反馈统计
    /// - Returns: FeedbackStats 对象
    /// - Throws: DatabaseError 如果查询失败
    public func getUserFeedbackStats() throws -> FeedbackStats {
        let connection = try getConnection()
        
        let userFeedback = Table("user_feedback")
        let feedbackType = Expression<String>("feedback_type")
        let feedbackTimestamp = Expression<String>("timestamp")
        
        // 获取今天的日期（ISO 8601 格式，只取日期部分）
        let today = ISO8601DateFormatter().string(from: Date())
        let todayPrefix = String(today.prefix(10)) // 取前 10 个字符（YYYY-MM-DD）
        
        var todayCount = 0
        var knownCount = 0
        var fuzzyCount = 0
        var unknownCount = 0
        
        do {
            // 查询当日所有反馈
            let query = userFeedback.filter(feedbackTimestamp.like("\(todayPrefix)%"))
            
            for row in try connection.prepare(query) {
                todayCount += 1
                let type = row[feedbackType]
                switch type {
                case "known":
                    knownCount += 1
                case "fuzzy":
                    fuzzyCount += 1
                case "unknown":
                    unknownCount += 1
                default:
                    break
                }
            }
        } catch {
            throw DatabaseError.queryFailed("查询用户反馈统计失败: \(error.localizedDescription)")
        }
        
        // 计算正确率（认识反馈占比）
        let accuracy = todayCount > 0 ? Double(knownCount) / Double(todayCount) : 0.0
        
        return FeedbackStats(
            todayCount: todayCount,
            accuracy: accuracy,
            knownCount: knownCount,
            fuzzyCount: fuzzyCount,
            unknownCount: unknownCount
        )
    }
    
    /// 获取所有用户反馈（用于历史记录）
    /// - Parameters:
    ///   - limit: 限制数量（可选）
    ///   - offset: 偏移量（可选）
    /// - Returns: UserFeedback 对象数组（按时间降序）
    /// - Throws: DatabaseError 如果查询失败
    public func getAllUserFeedback(limit: Int? = nil, offset: Int? = nil) throws -> [UserFeedback] {
        let connection = try getConnection()
        
        let userFeedback = Table("user_feedback")
        let feedbackId = Expression<Int64>("id")
        let feedbackWordId = Expression<Int64>("word_id")
        let feedbackType = Expression<String>("feedback_type")
        let feedbackTimestamp = Expression<String>("timestamp")
        let feedbackCreatedAt = Expression<String>("created_at")
        
        var result: [UserFeedback] = []
        
        do {
            var query = userFeedback.order(feedbackTimestamp.desc)
            
            if let limit = limit {
                query = query.limit(limit, offset: offset ?? 0)
            }
            
            for row in try connection.prepare(query) {
                var rowDict: [String: Any] = [:]
                rowDict["id"] = Int(row[feedbackId])
                rowDict["word_id"] = row[feedbackWordId]
                rowDict["feedback_type"] = row[feedbackType]
                rowDict["timestamp"] = row[feedbackTimestamp]
                rowDict["created_at"] = row[feedbackCreatedAt]
                
                if let feedback = UserFeedback(fromDatabaseRow: rowDict) {
                    result.append(feedback)
                }
            }
        } catch {
            throw DatabaseError.queryFailed("查询所有用户反馈失败: \(error.localizedDescription)")
        }
        
        return result
    }
    
    // MARK: - 数据管理功能
    
    /// 删除所有单词
    /// - Throws: DatabaseError 如果删除失败
    public func deleteAllWords() throws {
        let connection = try getConnection()
        
        try connection.transaction {
            let words = Table("words")
            let wordTags = Table("word_tags")
            
            // 删除所有单词标签关联（级联删除会自动处理，但为了确保，手动删除）
            do {
                try connection.run(wordTags.delete())
            } catch {
                throw DatabaseError.deleteFailed("删除单词标签关联失败: \(error.localizedDescription)")
            }
            
            // 删除所有单词
            do {
                try connection.run(words.delete())
            } catch {
                throw DatabaseError.deleteFailed("删除单词失败: \(error.localizedDescription)")
            }
        }
    }
    
    /// 删除所有学习记录
    /// - Throws: DatabaseError 如果删除失败
    public func deleteAllLearningRecords() throws {
        let connection = try getConnection()
        
        try connection.transaction {
            let userFeedback = Table("user_feedback")
            let learningProgress = Table("learning_progress")
            
            // 删除所有用户反馈
            do {
                try connection.run(userFeedback.delete())
            } catch {
                // 如果表不存在，忽略错误
            }
            
            // 删除所有学习进度
            do {
                try connection.run(learningProgress.delete())
            } catch {
                // 如果表不存在，忽略错误
            }
        }
    }
    
    /// 删除所有标签
    /// - Throws: DatabaseError 如果删除失败
    public func deleteAllTags() throws {
        let connection = try getConnection()
        
        try connection.transaction {
            let wordTags = Table("word_tags")
            let tags = Table("tags")
            
            // 删除所有单词标签关联
            do {
                try connection.run(wordTags.delete())
            } catch {
                throw DatabaseError.deleteFailed("删除单词标签关联失败: \(error.localizedDescription)")
            }
            
            // 删除所有标签类型（包括初始标签类型）
            // 注意：删除后，如果需要使用标签功能，需要重新初始化数据库或重新插入初始标签
            do {
                try connection.run(tags.delete())
            } catch {
                throw DatabaseError.deleteFailed("删除标签类型失败: \(error.localizedDescription)")
            }
        }
    }
    
    /// 重置数据库（删除所有表并重新初始化）
    /// - Throws: DatabaseError 如果重置失败
    public func resetDatabase() throws {
        let connection = try getConnection()
        
        try connection.transaction {
            // 删除所有表
            let tables = ["learning_progress", "user_feedback", "word_tags", "tags", "words", "schema_version"]
            
            for tableName in tables {
                do {
                    try connection.execute("DROP TABLE IF EXISTS \(tableName)")
                } catch {
                    // 如果表不存在，忽略错误
                }
            }
        }
        
        // 重新初始化数据库
        try initialize()
    }
    
    // MARK: - CheckInRecord 操作
    
    /// 保存打卡记录
    /// - Parameter record: CheckInRecord 对象
    /// - Returns: 记录 ID
    /// - Throws: DatabaseError 如果保存失败
    public func saveCheckInRecord(_ record: CheckInRecord) throws -> Int64 {
        let connection = try getConnection()
        let checkInRecords = Table("check_in_records")
        let checkInDate = Expression<String>("date")
        let checkInTaskId = Expression<Int64>("task_id")
        let checkInIsMakeup = Expression<Int>("is_makeup")
        let checkInCreatedAt = Expression<String>("created_at")
        let checkInUserId = Expression<Int?>("user_id")
        
        let insert = checkInRecords.insert(
            checkInDate <- record.date,
            checkInTaskId <- Int64(record.taskId),
            checkInIsMakeup <- record.isMakeup ? 1 : 0,
            checkInCreatedAt <- record.createdAt,
            checkInUserId <- record.userId
        )
        
        do {
            return try connection.run(insert)
        } catch {
            throw DatabaseError.insertFailed("保存打卡记录失败: \(error.localizedDescription)")
        }
    }
    
    /// 获取指定日期的打卡记录
    /// - Parameters:
    ///   - date: 日期（YYYY-MM-DD）
    ///   - taskId: 学习任务 ID
    /// - Returns: 打卡记录，如果不存在返回 nil
    /// - Throws: DatabaseError 如果查询失败
    public func getCheckInRecord(date: String, taskId: Int) throws -> CheckInRecord? {
        let connection = try getConnection()
        let checkInRecords = Table("check_in_records")
        let checkInId = Expression<Int64>("id")
        let checkInDate = Expression<String>("date")
        let checkInTaskId = Expression<Int64>("task_id")
        let checkInIsMakeup = Expression<Int>("is_makeup")
        let checkInCreatedAt = Expression<String>("created_at")
        let checkInUserId = Expression<Int?>("user_id")
        
        guard let row = try connection.pluck(
            checkInRecords.filter(checkInDate == date && checkInTaskId == Int64(taskId))
        ) else {
            return nil
        }
        
        var rowDict: [String: Any] = [:]
        rowDict["id"] = Int(row[checkInId])
        rowDict["date"] = row[checkInDate]
        rowDict["task_id"] = Int(row[checkInTaskId])
        rowDict["is_makeup"] = row[checkInIsMakeup]
        rowDict["created_at"] = row[checkInCreatedAt]
        rowDict["user_id"] = row[checkInUserId]
        
        return CheckInRecord(fromDatabaseRow: rowDict)
    }
    
    /// 获取日期范围内的打卡记录
    /// - Parameters:
    ///   - taskId: 学习任务 ID（可选，nil 表示查询所有任务）
    ///   - startDate: 开始日期（可选）
    ///   - endDate: 结束日期（可选）
    /// - Returns: 打卡记录数组
    /// - Throws: DatabaseError 如果查询失败
    public func getCheckInRecords(taskId: Int?, startDate: String?, endDate: String?) throws -> [CheckInRecord] {
        let connection = try getConnection()
        let checkInRecords = Table("check_in_records")
        let checkInId = Expression<Int64>("id")
        let checkInDate = Expression<String>("date")
        let checkInTaskId = Expression<Int64>("task_id")
        let checkInIsMakeup = Expression<Int>("is_makeup")
        let checkInCreatedAt = Expression<String>("created_at")
        let checkInUserId = Expression<Int?>("user_id")
        
        var query: Table = checkInRecords
        if let taskId = taskId {
            query = query.filter(checkInTaskId == Int64(taskId))
        }
        
        if let start = startDate {
            query = query.filter(checkInDate >= start)
        }
        if let end = endDate {
            query = query.filter(checkInDate <= end)
        }
        
        var records: [CheckInRecord] = []
        
        do {
            for row in try connection.prepare(query.order(checkInDate.desc)) {
                var rowDict: [String: Any] = [:]
                rowDict["id"] = Int(row[checkInId])
                rowDict["date"] = row[checkInDate]
                rowDict["task_id"] = Int(row[checkInTaskId])
                rowDict["is_makeup"] = row[checkInIsMakeup]
                rowDict["created_at"] = row[checkInCreatedAt]
                rowDict["user_id"] = row[checkInUserId]
                
                if let record = CheckInRecord(fromDatabaseRow: rowDict) {
                    records.append(record)
                }
            }
        } catch {
            throw DatabaseError.queryFailed("查询打卡记录失败: \(error.localizedDescription)")
        }
        
        return records
    }
    
    /// 检查指定日期是否有任何任务的打卡记录
    /// - Parameter date: 日期（YYYY-MM-DD）
    /// - Returns: 是否已打卡（任何任务）
    /// - Throws: DatabaseError 如果查询失败
    public func hasAnyCheckIn(date: String) throws -> Bool {
        let connection = try getConnection()
        let checkInRecords = Table("check_in_records")
        let checkInDate = Expression<String>("date")
        
        let count = try connection.scalar(checkInRecords.filter(checkInDate == date).count)
        return count > 0
    }
    
    // MARK: - ReviewRound 操作
    
    /// 保存复习轮次
    /// - Parameter round: ReviewRound 对象
    /// - Returns: 轮次 ID
    /// - Throws: DatabaseError 如果保存失败
    public func saveReviewRound(_ round: ReviewRound) throws -> Int64 {
        let connection = try getConnection()
        let reviewRounds = Table("review_rounds")
        let roundTaskId = Expression<Int64>("task_id")
        let roundRoundNumber = Expression<Int>("round_number")
        let roundWordIds = Expression<String>("word_ids")
        let roundCompletedCount = Expression<Int>("completed_count")
        let roundTargetCount = Expression<Int>("target_count")
        let roundStartedAt = Expression<String?>("started_at")
        let roundCompletedAt = Expression<String?>("completed_at")
        let roundCreatedAt = Expression<String>("created_at")
        let roundUpdatedAt = Expression<String>("updated_at")
        
        let row = round.toDatabaseRow()
        
        let insert = reviewRounds.insert(
            roundTaskId <- Int64(round.taskId),
            roundRoundNumber <- round.roundNumber,
            roundWordIds <- row["word_ids"] as! String,
            roundCompletedCount <- round.completedCount,
            roundTargetCount <- round.targetCount,
            roundStartedAt <- row["started_at"] as? String,
            roundCompletedAt <- row["completed_at"] as? String,
            roundCreatedAt <- round.createdAt,
            roundUpdatedAt <- round.updatedAt
        )
        
        do {
            return try connection.run(insert)
        } catch {
            throw DatabaseError.insertFailed("保存复习轮次失败: \(error.localizedDescription)")
        }
    }
    
    /// 获取指定轮次
    /// - Parameter id: 轮次 ID
    /// - Returns: 复习轮次，如果不存在返回 nil
    /// - Throws: DatabaseError 如果查询失败
    public func getReviewRound(id: Int) throws -> ReviewRound? {
        let connection = try getConnection()
        let reviewRounds = Table("review_rounds")
        let roundId = Expression<Int64>("id")
        let roundTaskId = Expression<Int64>("task_id")
        let roundRoundNumber = Expression<Int>("round_number")
        let roundWordIds = Expression<String>("word_ids")
        let roundCompletedCount = Expression<Int>("completed_count")
        let roundTargetCount = Expression<Int>("target_count")
        let roundStartedAt = Expression<String?>("started_at")
        let roundCompletedAt = Expression<String?>("completed_at")
        let roundCreatedAt = Expression<String>("created_at")
        let roundUpdatedAt = Expression<String>("updated_at")
        
        guard let row = try connection.pluck(reviewRounds.filter(roundId == Int64(id))) else {
            return nil
        }
        
        var rowDict: [String: Any] = [:]
        rowDict["id"] = Int(row[roundId])
        rowDict["task_id"] = Int(row[roundTaskId])
        rowDict["round_number"] = row[roundRoundNumber]
        rowDict["word_ids"] = row[roundWordIds]
        rowDict["completed_count"] = row[roundCompletedCount]
        rowDict["target_count"] = row[roundTargetCount]
        rowDict["started_at"] = row[roundStartedAt]
        rowDict["completed_at"] = row[roundCompletedAt]
        rowDict["created_at"] = row[roundCreatedAt]
        rowDict["updated_at"] = row[roundUpdatedAt]
        
        return ReviewRound(fromDatabaseRow: rowDict)
    }
    
    /// 获取学习任务的所有轮次
    /// - Parameter taskId: 学习任务 ID
    /// - Returns: 复习轮次数组
    /// - Throws: DatabaseError 如果查询失败
    public func getReviewRounds(taskId: Int) throws -> [ReviewRound] {
        let connection = try getConnection()
        let reviewRounds = Table("review_rounds")
        let roundId = Expression<Int64>("id")
        let roundTaskId = Expression<Int64>("task_id")
        let roundRoundNumber = Expression<Int>("round_number")
        let roundWordIds = Expression<String>("word_ids")
        let roundCompletedCount = Expression<Int>("completed_count")
        let roundTargetCount = Expression<Int>("target_count")
        let roundStartedAt = Expression<String?>("started_at")
        let roundCompletedAt = Expression<String?>("completed_at")
        let roundCreatedAt = Expression<String>("created_at")
        let roundUpdatedAt = Expression<String>("updated_at")
        
        var rounds: [ReviewRound] = []
        
        do {
            for row in try connection.prepare(
                reviewRounds.filter(roundTaskId == Int64(taskId)).order(roundRoundNumber)
            ) {
                var rowDict: [String: Any] = [:]
                rowDict["id"] = Int(row[roundId])
                rowDict["task_id"] = Int(row[roundTaskId])
                rowDict["round_number"] = row[roundRoundNumber]
                rowDict["word_ids"] = row[roundWordIds]
                rowDict["completed_count"] = row[roundCompletedCount]
                rowDict["target_count"] = row[roundTargetCount]
                rowDict["started_at"] = row[roundStartedAt]
                rowDict["completed_at"] = row[roundCompletedAt]
                rowDict["created_at"] = row[roundCreatedAt]
                rowDict["updated_at"] = row[roundUpdatedAt]
                
                if let round = ReviewRound(fromDatabaseRow: rowDict) {
                    rounds.append(round)
                }
            }
        } catch {
            throw DatabaseError.queryFailed("查询复习轮次失败: \(error.localizedDescription)")
        }
        
        return rounds
    }
    
    /// 更新复习轮次
    /// - Parameter round: 复习轮次对象
    /// - Throws: DatabaseError 如果更新失败
    public func updateReviewRound(_ round: ReviewRound) throws {
        guard let id = round.id else {
            throw DatabaseError.updateFailed("复习轮次 ID 不能为空")
        }
        
        let connection = try getConnection()
        let reviewRounds = Table("review_rounds")
        let roundId = Expression<Int64>("id")
        let roundTaskId = Expression<Int64>("task_id")
        let roundRoundNumber = Expression<Int>("round_number")
        let roundWordIds = Expression<String>("word_ids")
        let roundCompletedCount = Expression<Int>("completed_count")
        let roundTargetCount = Expression<Int>("target_count")
        let roundStartedAt = Expression<String?>("started_at")
        let roundCompletedAt = Expression<String?>("completed_at")
        let roundUpdatedAt = Expression<String>("updated_at")
        
        let row = round.toDatabaseRow()
        let now = ISO8601DateFormatter().string(from: Date())
        
        do {
            try connection.run(reviewRounds.filter(roundId == Int64(id)).update(
                roundTaskId <- Int64(round.taskId),
                roundRoundNumber <- round.roundNumber,
                roundWordIds <- row["word_ids"] as! String,
                roundCompletedCount <- round.completedCount,
                roundTargetCount <- round.targetCount,
                roundStartedAt <- row["started_at"] as? String,
                roundCompletedAt <- row["completed_at"] as? String,
                roundUpdatedAt <- now
            ))
        } catch {
            throw DatabaseError.updateFailed("更新复习轮次失败: \(error.localizedDescription)")
        }
    }
    
    /// 获取数据统计
    /// - Returns: 数据统计字典
    /// - Throws: DatabaseError 如果查询失败
    public func getDataStatistics() throws -> DataStatistics {
        let connection = try getConnection()
        
        var stats = DataStatistics()
        
        // 统计单词数量
        do {
            let words = Table("words")
            stats.wordCount = try Int(connection.scalar(words.count))
        } catch {
            stats.wordCount = 0
        }
        
        // 统计标签数量
        do {
            let tags = Table("tags")
            stats.tagCount = try Int(connection.scalar(tags.count))
        } catch {
            stats.tagCount = 0
        }
        
        // 统计学习记录数量
        do {
            let userFeedback = Table("user_feedback")
            stats.learningRecordCount = try Int(connection.scalar(userFeedback.count))
        } catch {
            stats.learningRecordCount = 0
        }
        
        // 统计学习进度数量
        do {
            let learningProgress = Table("learning_progress")
            stats.learningProgressCount = try Int(connection.scalar(learningProgress.count))
        } catch {
            stats.learningProgressCount = 0
        }
        
        return stats
    }
}

/// 数据统计结构体
public struct DataStatistics {
    public var wordCount: Int = 0
    public var tagCount: Int = 0
    public var learningRecordCount: Int = 0
    public var learningProgressCount: Int = 0
    
    public init() {}
}

