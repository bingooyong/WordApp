//
//  DifficultWordDetectorTests.swift
//  WordApp
//
//  Created by Agent_AlgorithmEngineer_Advanced on 2024-01-15.
//  易忘词识别单元测试
//

import XCTest
@testable import WordApp

final class DifficultWordDetectorTests: XCTestCase {
    var detector: DifficultWordDetector!
    var userFeedbackService: UserFeedbackService!
    var wordRepository: WordRepositoryImpl!
    var databaseService: DatabaseService!
    
    override func setUp() {
        super.setUp()
        databaseService = DatabaseService.shared
        wordRepository = WordRepositoryImpl(databaseService: databaseService)
        userFeedbackService = UserFeedbackService(databaseService: databaseService)
        detector = DifficultWordDetector(
            userFeedbackService: userFeedbackService,
            wordRepository: wordRepository
        )
        
        // 初始化数据库
        do {
            try databaseService.initialize()
        } catch {
            XCTFail("数据库初始化失败: \(error.localizedDescription)")
        }
    }
    
    override func tearDown() {
        detector = nil
        userFeedbackService = nil
        wordRepository = nil
        databaseService = nil
        super.tearDown()
    }
    
    // MARK: - 识别规则测试
    
    func testConsecutiveFailureRule() async throws {
        // 创建测试单词
        let word = Word(word: "test", frequency: 1, tags: [:])
        let wordId = try wordRepository.insertWord(word)
        
        // 创建连续失败的自评历史
        for _ in 0..<3 {
            _ = try await userFeedbackService.saveFeedback(wordId: Int(wordId), feedbackType: .unknown)
        }
        
        // 识别易忘词
        let difficultWords = try await detector.detectDifficultWords()
        
        // 验证识别结果
        let isDifficult = difficultWords.contains { $0.id == Int(wordId) }
        XCTAssertTrue(isDifficult, "连续失败 3 次的单词应该被识别为易忘词")
        
        // 清理测试数据
        try wordRepository.deleteWord(id: wordId)
    }
    
    func testFailureRateRule() async throws {
        // 创建测试单词
        let word = Word(word: "test", frequency: 1, tags: [:])
        let wordId = try wordRepository.insertWord(word)
        
        // 创建失败率 > 50% 的自评历史（10 次中 6 次失败）
        for i in 0..<10 {
            let feedbackType: FeedbackType = i < 6 ? .unknown : .known
            _ = try await userFeedbackService.saveFeedback(wordId: Int(wordId), feedbackType: feedbackType)
        }
        
        // 识别易忘词
        let difficultWords = try await detector.detectDifficultWords()
        
        // 验证识别结果
        let isDifficult = difficultWords.contains { $0.id == Int(wordId) }
        XCTAssertTrue(isDifficult, "失败率 > 50% 的单词应该被识别为易忘词")
        
        // 清理测试数据
        try wordRepository.deleteWord(id: wordId)
    }
    
    // MARK: - 评分计算测试
    
    func testCalculateDifficultyScore() async throws {
        // 创建测试单词
        let word = Word(word: "test", frequency: 1, tags: [:])
        let wordId = try wordRepository.insertWord(word)
        
        // 创建自评历史
        var feedbacks: [UserFeedback] = []
        for _ in 0..<5 {
            let feedback = try await userFeedbackService.saveFeedback(wordId: Int(wordId), feedbackType: .unknown)
            // 注意：saveFeedback 返回的是 ID，我们需要获取反馈对象
            // 这里简化处理，直接使用 calculateDifficultyScore 方法
        }
        
        // 获取反馈历史
        let allFeedbacks = try await userFeedbackService.getFeedback(wordId: Int(wordId))
        
        // 计算评分
        let consecutiveFailures = 5
        let failureRate = 1.0 // 全部失败
        let score = detector.calculateDifficultyScore(
            word: word,
            consecutiveFailures: consecutiveFailures,
            failureRate: failureRate,
            feedbacks: allFeedbacks
        )
        
        // 验证评分
        XCTAssertGreaterThanOrEqual(score, 0.0, "评分应该 >= 0")
        XCTAssertLessThanOrEqual(score, 100.0, "评分应该 <= 100")
        
        // 清理测试数据
        try wordRepository.deleteWord(id: wordId)
    }
    
    func testCalculateDifficultyScore_Boundary() async throws {
        // 测试边界情况：连续失败次数为 0
        let word = Word(word: "test", frequency: 1, tags: [:])
        let score = detector.calculateDifficultyScore(
            word: word,
            consecutiveFailures: 0,
            failureRate: 0.0,
            feedbacks: []
        )
        
        XCTAssertEqual(score, 0.0, "连续失败次数为 0 时，评分应该为 0")
    }
    
    // MARK: - 排序逻辑测试
    
    func testSortByDifficulty() {
        // 创建测试单词和评分
        let words = [
            Word(word: "word1", frequency: 1, tags: [:]),
            Word(word: "word2", frequency: 2, tags: [:]),
            Word(word: "word3", frequency: 3, tags: [:])
        ]
        
        let scores: [Int: Double] = [
            words[0].id ?? -1: 50.0,
            words[1].id ?? -1: 80.0,
            words[2].id ?? -1: 30.0
        ]
        
        // 排序
        let sortedWords = detector.sortByDifficulty(words, scores: scores)
        
        // 验证排序结果：评分高的在前
        XCTAssertEqual(sortedWords[0].word, "word2", "评分最高的单词应该排在第一位")
        XCTAssertEqual(sortedWords[1].word, "word1", "评分第二高的单词应该排在第二位")
        XCTAssertEqual(sortedWords[2].word, "word3", "评分最低的单词应该排在最后")
    }
    
    // MARK: - 配置测试
    
    func testDifficultWordConfig() {
        let config = DifficultWordConfig(
            consecutiveFailureThreshold: 3,
            failureRateThreshold: 0.6,
            enableConsecutiveFailureRule: true,
            enableFailureRateRule: true
        )
        
        XCTAssertEqual(config.consecutiveFailureThreshold, 3, "连续失败次数阈值应该为 3")
        XCTAssertEqual(config.failureRateThreshold, 0.6, "失败率阈值应该为 0.6")
        XCTAssertTrue(config.enableConsecutiveFailureRule, "连续失败规则应该启用")
        XCTAssertTrue(config.enableFailureRateRule, "失败率规则应该启用")
    }
    
    func testDifficultWordConfigManager() {
        let configManager = DifficultWordConfigManager.shared
        
        // 测试默认配置
        let defaultConfig = configManager.loadConfig()
        XCTAssertEqual(defaultConfig.consecutiveFailureThreshold, 2, "默认连续失败次数阈值应该为 2")
        XCTAssertEqual(defaultConfig.failureRateThreshold, 0.5, "默认失败率阈值应该为 0.5")
        
        // 测试保存和加载配置
        let newConfig = DifficultWordConfig(
            consecutiveFailureThreshold: 3,
            failureRateThreshold: 0.6
        )
        let saved = configManager.saveConfig(newConfig)
        XCTAssertTrue(saved, "配置应该保存成功")
        
        let loadedConfig = configManager.loadConfig()
        XCTAssertEqual(loadedConfig.consecutiveFailureThreshold, 3, "加载的配置应该与保存的配置一致")
        
        // 重置为默认配置
        configManager.resetToDefault()
    }
}

