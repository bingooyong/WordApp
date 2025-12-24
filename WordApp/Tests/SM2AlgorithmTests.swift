//
//  SM2AlgorithmTests.swift
//  WordApp
//
//  Created by Agent_AlgorithmEngineer_Core on 2024-01-15.
//  SM-2 算法单元测试
//

import XCTest
@testable import WordApp

final class SM2AlgorithmTests: XCTestCase {
    var sm2Algorithm: SM2Algorithm!
    var configManager: SM2ConfigManager!
    
    override func setUp() {
        super.setUp()
        configManager = SM2ConfigManager.shared
        sm2Algorithm = SM2Algorithm.shared
    }
    
    override func tearDown() {
        sm2Algorithm = nil
        configManager = nil
        super.tearDown()
    }
    
    // MARK: - 间隔时间计算测试
    
    func testCalculateInterval_FirstTime() {
        // 测试首次学习：interval = 1
        let config = configManager.config
        let interval = sm2Algorithm.calculateInterval(
            currentInterval: 0,
            easeFactor: config.initialEaseFactor,
            isFirstTime: true
        )
        
        XCTAssertEqual(interval, config.minInterval, "首次学习间隔应为最小间隔（1天）")
    }
    
    func testCalculateInterval_StandardFormula() {
        // 测试标准公式：interval = previous_interval * ease_factor
        let config = configManager.config
        let previousInterval = 5
        let easeFactor = 2.5
        
        let interval = sm2Algorithm.calculateInterval(
            currentInterval: previousInterval,
            easeFactor: easeFactor,
            isFirstTime: false
        )
        
        let expectedInterval = Int(ceil(Double(previousInterval) * easeFactor))
        let clampedInterval = max(config.minInterval, min(config.maxInterval, expectedInterval))
        
        XCTAssertEqual(interval, clampedInterval, "间隔时间应等于 previous_interval * ease_factor")
    }
    
    func testCalculateInterval_MinBoundary() {
        // 测试最小边界
        let config = configManager.config
        let interval = sm2Algorithm.calculateInterval(
            currentInterval: 0,
            easeFactor: 0.5, // 很小的难度因子
            isFirstTime: false
        )
        
        XCTAssertGreaterThanOrEqual(interval, config.minInterval, "间隔时间不应小于最小间隔")
    }
    
    func testCalculateInterval_MaxBoundary() {
        // 测试最大边界
        let config = configManager.config
        let interval = sm2Algorithm.calculateInterval(
            currentInterval: 200,
            easeFactor: 3.0, // 很大的难度因子
            isFirstTime: false
        )
        
        XCTAssertLessThanOrEqual(interval, config.maxInterval, "间隔时间不应大于最大间隔")
    }
    
    // MARK: - 熟悉度更新测试
    
    func testCalculateFamiliarityLevel_Known() {
        // 测试 known 反馈：familiarityLevel + 1
        let currentLevel = 2
        let newLevel = sm2Algorithm.calculateFamiliarityLevel(
            currentLevel: currentLevel,
            feedback: .known
        )
        
        XCTAssertEqual(newLevel, currentLevel + 1, "认识反馈应使熟悉度等级 + 1")
    }
    
    func testCalculateFamiliarityLevel_Fuzzy() {
        // 测试 fuzzy 反馈：familiarityLevel + 0
        let currentLevel = 2
        let newLevel = sm2Algorithm.calculateFamiliarityLevel(
            currentLevel: currentLevel,
            feedback: .fuzzy
        )
        
        XCTAssertEqual(newLevel, currentLevel, "模糊反馈应使熟悉度等级不变")
    }
    
    func testCalculateFamiliarityLevel_Unknown() {
        // 测试 unknown 反馈：familiarityLevel - 1
        let currentLevel = 2
        let newLevel = sm2Algorithm.calculateFamiliarityLevel(
            currentLevel: currentLevel,
            feedback: .unknown
        )
        
        XCTAssertEqual(newLevel, currentLevel - 1, "不认识反馈应使熟悉度等级 - 1")
    }
    
    func testCalculateFamiliarityLevel_MinBoundary() {
        // 测试最小边界（0）
        let currentLevel = 0
        let newLevel = sm2Algorithm.calculateFamiliarityLevel(
            currentLevel: currentLevel,
            feedback: .unknown
        )
        
        XCTAssertGreaterThanOrEqual(newLevel, 0, "熟悉度等级不应小于 0")
    }
    
    func testCalculateFamiliarityLevel_MaxBoundary() {
        // 测试最大边界（5）
        let currentLevel = 5
        let newLevel = sm2Algorithm.calculateFamiliarityLevel(
            currentLevel: currentLevel,
            feedback: .known
        )
        
        XCTAssertLessThanOrEqual(newLevel, 5, "熟悉度等级不应大于 5")
    }
    
    // MARK: - 难度因子调整测试
    
    func testAdjustEaseFactor_Known() {
        // 测试成功时：ease_factor += 0.1
        let config = configManager.config
        let currentEaseFactor = 2.5
        let newEaseFactor = sm2Algorithm.adjustEaseFactor(
            currentEaseFactor: currentEaseFactor,
            feedback: .known,
            consecutiveFailures: 0
        )
        
        let expectedEaseFactor = currentEaseFactor + config.easeFactorIncrease
        let clampedEaseFactor = max(config.minEaseFactor, min(config.maxEaseFactor, expectedEaseFactor))
        
        XCTAssertEqual(newEaseFactor, clampedEaseFactor, "认识反馈应增加难度因子")
    }
    
    func testAdjustEaseFactor_Fuzzy() {
        // 测试模糊时：ease_factor 不变
        let currentEaseFactor = 2.5
        let newEaseFactor = sm2Algorithm.adjustEaseFactor(
            currentEaseFactor: currentEaseFactor,
            feedback: .fuzzy,
            consecutiveFailures: 0
        )
        
        XCTAssertEqual(newEaseFactor, currentEaseFactor, "模糊反馈应使难度因子不变")
    }
    
    func testAdjustEaseFactor_Unknown() {
        // 测试失败时：ease_factor -= 0.2
        let config = configManager.config
        let currentEaseFactor = 2.5
        let newEaseFactor = sm2Algorithm.adjustEaseFactor(
            currentEaseFactor: currentEaseFactor,
            feedback: .unknown,
            consecutiveFailures: 0
        )
        
        let expectedEaseFactor = currentEaseFactor - config.easeFactorDecrease
        let clampedEaseFactor = max(config.minEaseFactor, min(config.maxEaseFactor, expectedEaseFactor))
        
        XCTAssertEqual(newEaseFactor, clampedEaseFactor, "不认识反馈应减少难度因子")
    }
    
    func testAdjustEaseFactor_MinBoundary() {
        // 测试最小边界（1.3）
        let config = configManager.config
        let currentEaseFactor = 1.3
        let newEaseFactor = sm2Algorithm.adjustEaseFactor(
            currentEaseFactor: currentEaseFactor,
            feedback: .unknown,
            consecutiveFailures: 0
        )
        
        XCTAssertGreaterThanOrEqual(newEaseFactor, config.minEaseFactor, "难度因子不应小于最小值")
    }
    
    func testAdjustEaseFactor_MaxBoundary() {
        // 测试最大边界（2.5）
        let config = configManager.config
        let currentEaseFactor = 2.5
        let newEaseFactor = sm2Algorithm.adjustEaseFactor(
            currentEaseFactor: currentEaseFactor,
            feedback: .known,
            consecutiveFailures: 0
        )
        
        XCTAssertLessThanOrEqual(newEaseFactor, config.maxEaseFactor, "难度因子不应大于最大值")
    }
    
    // MARK: - 各种熟悉度等级测试
    
    func testFamiliarityLevel_0() {
        // 测试熟悉度 0
        let level = 0
        let knownLevel = sm2Algorithm.calculateFamiliarityLevel(currentLevel: level, feedback: .known)
        let unknownLevel = sm2Algorithm.calculateFamiliarityLevel(currentLevel: level, feedback: .unknown)
        
        XCTAssertEqual(knownLevel, 1, "熟悉度 0 时，认识反馈应变为 1")
        XCTAssertEqual(unknownLevel, 0, "熟悉度 0 时，不认识反馈应保持为 0")
    }
    
    func testFamiliarityLevel_5() {
        // 测试熟悉度 5（已掌握）
        let level = 5
        let knownLevel = sm2Algorithm.calculateFamiliarityLevel(currentLevel: level, feedback: .known)
        let unknownLevel = sm2Algorithm.calculateFamiliarityLevel(currentLevel: level, feedback: .unknown)
        
        XCTAssertLessThanOrEqual(knownLevel, 5, "熟悉度 5 时，认识反馈不应超过 5")
        XCTAssertEqual(unknownLevel, 4, "熟悉度 5 时，不认识反馈应变为 4")
    }
    
    func testFamiliarityLevel_AllLevels() {
        // 测试所有熟悉度等级（0-5）
        for level in 0...5 {
            let knownLevel = sm2Algorithm.calculateFamiliarityLevel(currentLevel: level, feedback: .known)
            let fuzzyLevel = sm2Algorithm.calculateFamiliarityLevel(currentLevel: level, feedback: .fuzzy)
            let unknownLevel = sm2Algorithm.calculateFamiliarityLevel(currentLevel: level, feedback: .unknown)
            
            XCTAssertGreaterThanOrEqual(knownLevel, 0, "熟悉度等级不应小于 0")
            XCTAssertLessThanOrEqual(knownLevel, 5, "熟悉度等级不应大于 5")
            XCTAssertEqual(fuzzyLevel, level, "模糊反馈应保持熟悉度等级不变")
            XCTAssertGreaterThanOrEqual(unknownLevel, 0, "熟悉度等级不应小于 0")
        }
    }
    
    // MARK: - 下次复习时间计算测试
    
    func testCalculateNextReviewTime() {
        let currentTime = Date()
        let interval = 7 // 7 天
        
        let nextReviewTimeString = sm2Algorithm.calculateNextReviewTime(
            currentTime: currentTime,
            interval: interval
        )
        
        // 验证返回的是有效的 ISO 8601 格式字符串
        let formatter = ISO8601DateFormatter()
        let nextReviewTime = formatter.date(from: nextReviewTimeString)
        
        XCTAssertNotNil(nextReviewTime, "下次复习时间应为有效的 ISO 8601 格式")
        
        // 验证时间差约为 7 天
        if let nextReviewTime = nextReviewTime {
            let timeDifference = nextReviewTime.timeIntervalSince(currentTime)
            let daysDifference = timeDifference / (24 * 60 * 60)
            
            XCTAssertEqual(daysDifference, Double(interval), accuracy: 0.1, "时间差应约为 \(interval) 天")
        }
    }
}

