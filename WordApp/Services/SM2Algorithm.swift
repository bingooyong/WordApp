//
//  SM2Algorithm.swift
//  WordApp
//
//  Created by Agent_AlgorithmEngineer_Core on 2024-01-15.
//  SM-2 遗忘曲线算法实现
//

import Foundation

/// SM-2 算法配置结构体
public struct SM2Config: Codable, Equatable {
    /// 初始难度因子（默认 2.5）
    public var initialEaseFactor: Double
    
    /// 成功时增加的难度因子（默认 0.1）
    public var easeFactorIncrease: Double
    
    /// 失败时减少的难度因子（默认 0.2）
    public var easeFactorDecrease: Double
    
    /// 最小难度因子（默认 1.3）
    public var minEaseFactor: Double
    
    /// 最大难度因子（默认 2.5）
    public var maxEaseFactor: Double
    
    /// 最小间隔时间（默认 1）
    public var minInterval: Int
    
    /// 最大间隔时间（默认 365）
    public var maxInterval: Int
    
    /// 初始化方法
    public init(
        initialEaseFactor: Double = 2.5,
        easeFactorIncrease: Double = 0.1,
        easeFactorDecrease: Double = 0.2,
        minEaseFactor: Double = 1.3,
        maxEaseFactor: Double = 2.5,
        minInterval: Int = 1,
        maxInterval: Int = 365
    ) {
        self.initialEaseFactor = initialEaseFactor
        self.easeFactorIncrease = easeFactorIncrease
        self.easeFactorDecrease = easeFactorDecrease
        self.minEaseFactor = minEaseFactor
        self.maxEaseFactor = maxEaseFactor
        self.minInterval = minInterval
        self.maxInterval = maxInterval
    }
    
    /// 默认配置
    public static let `default` = SM2Config()
}

/// SM-2 算法配置管理器
@MainActor
public class SM2ConfigManager: ObservableObject {
    /// 单例实例
    public static let shared = SM2ConfigManager()
    
    /// 当前配置
    @Published public var config: SM2Config
    
    /// UserDefaults key
    private let configKey = "SM2Config"
    
    /// 私有初始化方法（单例模式）
    private init() {
        // 尝试加载配置
        if let loadedConfig = Self.loadConfigFromUserDefaults() {
            self.config = loadedConfig
        } else {
            self.config = SM2Config.default
        }
    }
    
    /// 保存配置
    /// - Parameter config: 配置对象
    /// - Returns: 是否保存成功
    public func saveConfig(_ config: SM2Config) -> Bool {
        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(config)
            UserDefaults.standard.set(data, forKey: configKey)
            
            // 更新当前配置
            self.config = config
            
            return true
        } catch {
            print("保存 SM-2 配置失败: \(error.localizedDescription)")
            return false
        }
    }
    
    /// 加载配置
    /// - Returns: 配置对象，如果不存在返回默认配置
    public func loadConfig() -> SM2Config {
        if let loadedConfig = Self.loadConfigFromUserDefaults() {
            self.config = loadedConfig
            return loadedConfig
        } else {
            let defaultConfig = SM2Config.default
            self.config = defaultConfig
            return defaultConfig
        }
    }
    
    /// 从 UserDefaults 加载配置（静态方法）
    /// - Returns: 配置对象，如果不存在返回 nil
    private static func loadConfigFromUserDefaults() -> SM2Config? {
        guard let data = UserDefaults.standard.data(forKey: "SM2Config") else {
            return nil
        }
        
        do {
            let decoder = JSONDecoder()
            let config = try decoder.decode(SM2Config.self, from: data)
            return config
        } catch {
            print("加载 SM-2 配置失败: \(error.localizedDescription)")
            return nil
        }
    }
    
    /// 重置为默认配置
    public func resetToDefault() {
        let defaultConfig = SM2Config.default
        _ = saveConfig(defaultConfig)
    }
}

/// SM-2 算法实现
@MainActor
public class SM2Algorithm {
    /// 单例实例
    public static let shared = SM2Algorithm()
    
    /// DatabaseService 依赖
    private let databaseService: DatabaseService
    
    /// WordRepository 依赖
    private let wordRepository: WordRepository
    
    /// 配置管理器
    private let configManager: SM2ConfigManager
    
    /// 私有初始化方法（单例模式）
    private init(
        databaseService: DatabaseService = DatabaseService.shared,
        wordRepository: WordRepository? = nil,
        configManager: SM2ConfigManager = SM2ConfigManager.shared
    ) {
        self.databaseService = databaseService
        self.wordRepository = wordRepository ?? WordRepositoryImpl(databaseService: databaseService)
        self.configManager = configManager
    }
    
    // MARK: - 熟悉度等级计算
    
    /// 计算熟悉度等级
    /// - Parameters:
    ///   - currentLevel: 当前熟悉度等级（0-5）
    ///   - feedback: 用户反馈类型
    /// - Returns: 新的熟悉度等级（0-5）
    public func calculateFamiliarityLevel(currentLevel: Int, feedback: FeedbackType) -> Int {
        var newLevel = currentLevel
        
        switch feedback {
        case .known:
            // 认识：+1
            newLevel += 1
        case .fuzzy:
            // 模糊：+0
            break
        case .unknown:
            // 不认识：-1
            newLevel -= 1
        }
        
        // 边界检查
        return max(0, min(5, newLevel))
    }
    
    // MARK: - 间隔时间计算
    
    /// 计算间隔时间
    /// - Parameters:
    ///   - currentInterval: 当前间隔时间（天数）
    ///   - easeFactor: 难度因子
    ///   - isFirstTime: 是否首次学习
    /// - Returns: 新的间隔时间（天数）
    public func calculateInterval(currentInterval: Int, easeFactor: Double, isFirstTime: Bool) -> Int {
        let config = configManager.config
        
        if isFirstTime {
            // 首次学习：固定为 1 天
            return config.minInterval
        }
        
        // 使用 SM-2 公式：interval = previous_interval * ease_factor
        let newInterval = Double(currentInterval) * easeFactor
        
        // 向上取整
        let roundedInterval = Int(ceil(newInterval))
        
        // 边界检查
        return max(config.minInterval, min(config.maxInterval, roundedInterval))
    }
    
    // MARK: - 难度因子调整
    
    /// 调整难度因子
    /// - Parameters:
    ///   - currentEaseFactor: 当前难度因子
    ///   - feedback: 用户反馈类型
    ///   - consecutiveFailures: 连续失败次数
    /// - Returns: 新的难度因子
    public func adjustEaseFactor(currentEaseFactor: Double, feedback: FeedbackType, consecutiveFailures: Int) -> Double {
        let config = configManager.config
        var newEaseFactor = currentEaseFactor
        
        switch feedback {
        case .known:
            // 认识：增加难度因子
            newEaseFactor += config.easeFactorIncrease
        case .fuzzy:
            // 模糊：不变
            break
        case .unknown:
            // 不认识：减少难度因子
            newEaseFactor -= config.easeFactorDecrease
        }
        
        // 边界检查
        return max(config.minEaseFactor, min(config.maxEaseFactor, newEaseFactor))
    }
    
    // MARK: - 复习时间更新
    
    /// 计算下次复习时间
    /// - Parameters:
    ///   - currentTime: 当前时间
    ///   - interval: 间隔时间（天数）
    /// - Returns: 下次复习时间（ISO 8601 格式字符串）
    public func calculateNextReviewTime(currentTime: Date, interval: Int) -> String {
        let calendar = Calendar.current
        guard let nextReviewDate = calendar.date(byAdding: .day, value: interval, to: currentTime) else {
            // 如果计算失败，返回当前时间
            return ISO8601DateFormatter().string(from: currentTime)
        }
        
        return ISO8601DateFormatter().string(from: nextReviewDate)
    }
    
    // MARK: - 单词更新
    
    /// 更新单词的复习信息（根据用户反馈）
    /// - Parameters:
    ///   - word: 单词对象
    ///   - feedback: 用户反馈类型
    /// - Returns: 更新后的单词对象
    /// - Throws: DatabaseError 或其他错误
    public func updateWordAfterReview(word: Word, feedback: FeedbackType) async throws -> Word {
        let config = configManager.config
        
        // 判断是否首次学习（熟悉度等级为 0 且没有复习记录）
        let isFirstTime = word.familiarityLevel == 0 && word.nextReviewTime == nil
        
        // 计算新的熟悉度等级
        let newFamiliarityLevel = calculateFamiliarityLevel(
            currentLevel: word.familiarityLevel,
            feedback: feedback
        )
        
        // 更新连续失败次数
        var newConsecutiveFailures = word.consecutiveFailures
        if feedback == .unknown {
            newConsecutiveFailures += 1
        } else {
            newConsecutiveFailures = 0
        }
        
        // 调整难度因子
        let newEaseFactor = adjustEaseFactor(
            currentEaseFactor: word.easeFactor,
            feedback: feedback,
            consecutiveFailures: newConsecutiveFailures
        )
        
        // 计算新的间隔时间
        let newInterval = calculateInterval(
            currentInterval: word.interval,
            easeFactor: newEaseFactor,
            isFirstTime: isFirstTime
        )
        
        // 计算下次复习时间
        let now = Date()
        let newNextReviewTime = calculateNextReviewTime(currentTime: now, interval: newInterval)
        
        // 创建更新后的单词对象
        var updatedWord = word
        updatedWord.familiarityLevel = newFamiliarityLevel
        updatedWord.interval = newInterval
        updatedWord.easeFactor = newEaseFactor
        updatedWord.nextReviewTime = newNextReviewTime
        updatedWord.consecutiveFailures = newConsecutiveFailures
        updatedWord.updatedAt = ISO8601DateFormatter().string(from: now)
        
        // 如果熟悉度等级达到 5，标记为已掌握
        if newFamiliarityLevel >= 5 {
            updatedWord.isMastered = true
        }
        
        // 保存到数据库
        try await wordRepository.updateWordReviewInfo(updatedWord)
        
        return updatedWord
    }
}

