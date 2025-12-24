//
//  DifficultWordDetector.swift
//  WordApp
//
//  Created by Agent_AlgorithmEngineer_Advanced on 2024-01-15.
//  易忘词识别服务，根据学习记录自动识别易忘单词
//

import Foundation

/// 易忘词配置结构体
public struct DifficultWordConfig: Codable, Equatable {
    /// 连续失败次数阈值（默认 2）
    public var consecutiveFailureThreshold: Int
    
    /// 失败率阈值（默认 0.5）
    public var failureRateThreshold: Double
    
    /// 启用连续失败规则（默认 true）
    public var enableConsecutiveFailureRule: Bool
    
    /// 启用失败率规则（默认 true）
    public var enableFailureRateRule: Bool
    
    /// 初始化方法
    public init(
        consecutiveFailureThreshold: Int = 2,
        failureRateThreshold: Double = 0.5,
        enableConsecutiveFailureRule: Bool = true,
        enableFailureRateRule: Bool = true
    ) {
        self.consecutiveFailureThreshold = consecutiveFailureThreshold
        self.failureRateThreshold = failureRateThreshold
        self.enableConsecutiveFailureRule = enableConsecutiveFailureRule
        self.enableFailureRateRule = enableFailureRateRule
    }
    
    /// 默认配置
    public static let `default` = DifficultWordConfig()
}

/// 易忘词配置管理器
@MainActor
public class DifficultWordConfigManager: ObservableObject {
    /// 单例实例
    public static let shared = DifficultWordConfigManager()
    
    /// 当前配置
    @Published public var config: DifficultWordConfig
    
    /// UserDefaults key
    private let configKey = "DifficultWordConfig"
    
    /// 私有初始化方法（单例模式）
    private init() {
        // 尝试加载配置
        if let loadedConfig = Self.loadConfigFromUserDefaults() {
            self.config = loadedConfig
        } else {
            self.config = DifficultWordConfig.default
        }
    }
    
    /// 保存配置
    /// - Parameter config: 配置对象
    /// - Returns: 是否保存成功
    public func saveConfig(_ config: DifficultWordConfig) -> Bool {
        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(config)
            UserDefaults.standard.set(data, forKey: configKey)
            
            // 更新当前配置
            self.config = config
            
            return true
        } catch {
            print("保存易忘词配置失败: \(error.localizedDescription)")
            return false
        }
    }
    
    /// 加载配置
    /// - Returns: 配置对象
    public func loadConfig() -> DifficultWordConfig {
        if let loadedConfig = Self.loadConfigFromUserDefaults() {
            self.config = loadedConfig
            return loadedConfig
        } else {
            let defaultConfig = DifficultWordConfig.default
            self.config = defaultConfig
            return defaultConfig
        }
    }
    
    /// 从 UserDefaults 加载配置（静态方法）
    /// - Returns: 配置对象，如果不存在返回 nil
    private static func loadConfigFromUserDefaults() -> DifficultWordConfig? {
        guard let data = UserDefaults.standard.data(forKey: "DifficultWordConfig") else {
            return nil
        }
        
        do {
            let decoder = JSONDecoder()
            let config = try decoder.decode(DifficultWordConfig.self, from: data)
            return config
        } catch {
            print("加载易忘词配置失败: \(error.localizedDescription)")
            return nil
        }
    }
    
    /// 重置为默认配置
    public func resetToDefault() {
        let defaultConfig = DifficultWordConfig.default
        _ = saveConfig(defaultConfig)
    }
}

/// 易忘词缓存结构体
public struct DifficultWordCache {
    /// 易忘词列表
    public var words: [Word]
    
    /// 单词 ID 到评分的映射
    public var scores: [Int: Double]
    
    /// 最后更新时间
    public var lastUpdated: Date
    
    /// 初始化方法
    public init(words: [Word] = [], scores: [Int: Double] = [:], lastUpdated: Date = Date()) {
        self.words = words
        self.scores = scores
        self.lastUpdated = lastUpdated
    }
    
    /// 检查缓存是否过期
    /// - Parameter expirationTime: 过期时间（秒，默认 3600 = 1 小时）
    /// - Returns: 是否过期
    public func isExpired(expirationTime: TimeInterval = 3600) -> Bool {
        let now = Date()
        return now.timeIntervalSince(lastUpdated) > expirationTime
    }
}

/// 易忘词识别服务
/// 根据学习记录自动识别易忘单词，计算易忘程度评分
@MainActor
public class DifficultWordDetector: ObservableObject {
    /// UserFeedbackService 依赖
    private let userFeedbackService: UserFeedbackServiceProtocol
    
    /// WordRepository 依赖
    private let wordRepository: WordRepository
    
    /// 配置管理器
    private let configManager: DifficultWordConfigManager
    
    /// 易忘词缓存
    @Published public var cache: DifficultWordCache?
    
    /// 缓存过期时间（秒，默认 1 小时）
    private let cacheExpirationTime: TimeInterval = 3600
    
    /// 单例实例
    public static let shared = DifficultWordDetector()
    
    /// 初始化方法
    /// - Parameters:
    ///   - userFeedbackService: UserFeedbackService 实例（默认创建新实例）
    ///   - wordRepository: WordRepository 实例（默认创建新实例）
    ///   - configManager: DifficultWordConfigManager 实例（默认使用单例）
    public init(
        userFeedbackService: UserFeedbackServiceProtocol? = nil,
        wordRepository: WordRepository? = nil,
        configManager: DifficultWordConfigManager = DifficultWordConfigManager.shared
    ) {
        let databaseService = DatabaseService.shared
        self.userFeedbackService = userFeedbackService ?? UserFeedbackService(databaseService: databaseService)
        self.wordRepository = wordRepository ?? WordRepositoryImpl(databaseService: databaseService)
        self.configManager = configManager
    }
    
    // MARK: - 易忘词检测
    
    /// 检测易忘词
    /// - Returns: 易忘词数组
    /// - Throws: DatabaseError 或其他错误
    public func detectDifficultWords() async throws -> [Word] {
        // 检查缓存
        if let cache = cache, !cache.isExpired(expirationTime: cacheExpirationTime) {
            return cache.words
        }
        
        // 查询所有单词
        let allWords = try wordRepository.getAllWords()
        
        var difficultWords: [Word] = []
        var scores: [Int: Double] = [:]
        
        // 对每个单词，查询其自评历史
        for word in allWords {
            guard let wordId = word.id else { continue }
            
            // 查询自评历史
            let feedbacks = try await userFeedbackService.getFeedback(wordId: wordId)
            
            // 统计连续失败次数和失败率
            let consecutiveFailures = calculateConsecutiveFailures(feedbacks: feedbacks)
            let failureRate = calculateFailureRate(feedbacks: feedbacks)
            
            // 根据规则识别易忘词
            let isDifficult = isDifficultWord(
                consecutiveFailures: consecutiveFailures,
                failureRate: failureRate
            )
            
            if isDifficult {
                difficultWords.append(word)
                
                // 计算易忘程度评分
                let score = calculateDifficultyScore(
                    word: word,
                    consecutiveFailures: consecutiveFailures,
                    failureRate: failureRate,
                    feedbacks: feedbacks
                )
                scores[wordId] = score
            }
        }
        
        // 按评分排序
        let sortedWords = sortByDifficulty(difficultWords, scores: scores)
        
        // 更新缓存
        cache = DifficultWordCache(words: sortedWords, scores: scores, lastUpdated: Date())
        
        return sortedWords
    }
    
    // MARK: - 统计方法
    
    /// 计算连续失败次数
    /// - Parameter feedbacks: 自评历史（按时间倒序）
    /// - Returns: 连续失败次数
    private func calculateConsecutiveFailures(feedbacks: [UserFeedback]) -> Int {
        var consecutiveFailures = 0
        
        // 从最新的反馈开始，统计连续 unknown 反馈的次数
        for feedback in feedbacks {
            if feedback.feedbackType == .unknown {
                consecutiveFailures += 1
            } else {
                break
            }
        }
        
        return consecutiveFailures
    }
    
    /// 计算失败率
    /// - Parameter feedbacks: 自评历史
    /// - Returns: 失败率（0-1）
    private func calculateFailureRate(feedbacks: [UserFeedback]) -> Double {
        guard !feedbacks.isEmpty else { return 0.0 }
        
        let unknownCount = feedbacks.filter { $0.feedbackType == .unknown }.count
        return Double(unknownCount) / Double(feedbacks.count)
    }
    
    /// 判断是否为易忘词
    /// - Parameters:
    ///   - consecutiveFailures: 连续失败次数
    ///   - failureRate: 失败率
    /// - Returns: 是否为易忘词
    private func isDifficultWord(consecutiveFailures: Int, failureRate: Double) -> Bool {
        let config = configManager.config
        
        var isDifficult = false
        
        // 规则 1：连续失败次数 >= 阈值
        if config.enableConsecutiveFailureRule {
            if consecutiveFailures >= config.consecutiveFailureThreshold {
                isDifficult = true
            }
        }
        
        // 规则 2：失败率 > 阈值
        if config.enableFailureRateRule {
            if failureRate > config.failureRateThreshold {
                isDifficult = true
            }
        }
        
        return isDifficult
    }
    
    // MARK: - 易忘词评分
    
    /// 计算易忘程度评分
    /// - Parameters:
    ///   - word: 单词对象
    ///   - consecutiveFailures: 连续失败次数
    ///   - failureRate: 失败率
    ///   - feedbacks: 自评历史
    /// - Returns: 易忘程度评分（0-100，越高越易忘）
    public func calculateDifficultyScore(
        word: Word,
        consecutiveFailures: Int,
        failureRate: Double,
        feedbacks: [UserFeedback]
    ) -> Double {
        // 连续失败次数得分（权重 0.4）
        let consecutiveFailureScore = min(Double(consecutiveFailures) / 10.0 * 100.0, 100.0) * 0.4
        
        // 失败率得分（权重 0.4）
        let failureRateScore = failureRate * 100.0 * 0.4
        
        // 最近失败时间得分（权重 0.2）
        let recentFailureScore = calculateRecentFailureScore(feedbacks: feedbacks) * 0.2
        
        // 总分
        let totalScore = consecutiveFailureScore + failureRateScore + recentFailureScore
        
        // 限制在 0-100 范围内
        return max(0.0, min(100.0, totalScore))
    }
    
    /// 计算最近失败时间得分
    /// - Parameter feedbacks: 自评历史（按时间倒序）
    /// - Returns: 最近失败时间得分（0-100，越近得分越高）
    private func calculateRecentFailureScore(feedbacks: [UserFeedback]) -> Double {
        guard let latestUnknownFeedback = feedbacks.first(where: { $0.feedbackType == .unknown }) else {
            return 0.0
        }
        
        // 计算时间差（小时）
        let now = Date()
        // 将 ISO 8601 字符串转换为 Date
        let formatter = ISO8601DateFormatter()
        guard let timestampDate = formatter.date(from: latestUnknownFeedback.timestamp) else {
            return 0.0
        }
        let timeDifference = now.timeIntervalSince(timestampDate) / 3600.0
        
        // 时间越近，得分越高（24 小时内为 100 分，超过 7 天为 0 分）
        if timeDifference <= 24 {
            return 100.0
        } else if timeDifference <= 168 { // 7 天
            return 100.0 * (1.0 - (timeDifference - 24) / 144.0)
        } else {
            return 0.0
        }
    }
    
    // MARK: - 易忘词排序
    
    /// 按易忘程度排序
    /// - Parameters:
    ///   - words: 易忘词数组
    ///   - scores: 单词 ID 到评分的映射
    /// - Returns: 排序后的易忘词数组
    public func sortByDifficulty(_ words: [Word], scores: [Int: Double]) -> [Word] {
        return words.sorted { word1, word2 in
            let score1 = scores[word1.id ?? -1] ?? 0.0
            let score2 = scores[word2.id ?? -1] ?? 0.0
            
            // 按评分降序排列（评分越高越易忘，越优先）
            if score1 != score2 {
                return score1 > score2
            }
            
            // 如果评分相同，按单词名称排序（保持稳定性）
            return word1.word < word2.word
        }
    }
    
    // MARK: - 缓存管理
    
    /// 清除缓存
    public func clearCache() {
        cache = nil
    }
    
    /// 强制刷新缓存
    /// - Returns: 易忘词数组
    /// - Throws: DatabaseError 或其他错误
    public func refreshCache() async throws -> [Word] {
        clearCache()
        return try await detectDifficultWords()
    }
}

