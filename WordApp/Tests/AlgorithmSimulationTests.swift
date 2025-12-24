//
//  AlgorithmSimulationTests.swift
//  WordApp
//
//  Created by Agent_AlgorithmEngineer_Core on 2024-01-15.
//  算法模拟测试，测试算法在不同数据下的表现
//

import XCTest
@testable import WordApp

final class AlgorithmSimulationTests: XCTestCase {
    var sm2Algorithm: SM2Algorithm!
    var reviewScheduler: ReviewScheduler!
    
    override func setUp() {
        super.setUp()
        sm2Algorithm = SM2Algorithm.shared
        reviewScheduler = ReviewScheduler.shared
    }
    
    override func tearDown() {
        sm2Algorithm = nil
        reviewScheduler = nil
        super.tearDown()
    }
    
    // MARK: - 模拟学习数据测试
    
    func testGenerateSimulatedWords() {
        // 生成模拟学习记录：创建 100+ 单词的测试数据
        var words: [Word] = []
        
        for i in 0..<100 {
            let word = Word(
                word: "word\(i)",
                frequency: i % 10 + 1,
                tags: ["year": ["2020"], "question_type": ["reading"]],
                familiarityLevel: i % 6, // 0-5
                interval: (i % 30) + 1, // 1-30
                easeFactor: 2.0 + Double(i % 10) * 0.1, // 2.0-2.9
                consecutiveFailures: i % 5 // 0-4
            )
            words.append(word)
        }
        
        XCTAssertEqual(words.count, 100, "应生成 100 个单词")
        
        // 验证数据分布
        let familiarityLevels = Set(words.map { $0.familiarityLevel })
        XCTAssertEqual(familiarityLevels.count, 6, "熟悉度等级应分布在 0-5")
    }
    
    func testReviewQueueGeneration() {
        // 测试复习队列生成
        // 注意：这需要实际的数据库操作，这里简化测试
        // 实际测试需要：
        // 1. 创建测试数据并插入数据库
        // 2. 调用 generateReviewQueue
        // 3. 验证返回的队列符合预期
    }
    
    func testPrioritySorting() {
        // 测试优先级排序
        var words: [Word] = []
        
        // 创建不同 next_review_time 的单词
        let now = Date()
        let formatter = ISO8601DateFormatter()
        
        for i in 0..<10 {
            let calendar = Calendar.current
            let reviewDate = calendar.date(byAdding: .day, value: -i, to: now)!
            let reviewTimeString = formatter.string(from: reviewDate)
            
            let word = Word(
                word: "word\(i)",
                frequency: 1,
                tags: [:],
                familiarityLevel: i % 3,
                nextReviewTime: reviewTimeString
            )
            words.append(word)
        }
        
        // 测试排序
        let sortedWords = reviewScheduler.sortByPriority(words)
        
        // 验证排序结果：next_review_time 越早越优先
        for i in 0..<sortedWords.count - 1 {
            let current = sortedWords[i]
            let next = sortedWords[i + 1]
            
            if let currentTime = current.nextReviewTime,
               let nextTime = next.nextReviewTime,
               let currentDate = formatter.date(from: currentTime),
               let nextDate = formatter.date(from: nextTime) {
                XCTAssertLessThanOrEqual(currentDate, nextDate, "应按 next_review_time 升序排序")
            }
        }
    }
    
    func testLearningProgressSimulation() {
        // 测试学习进度模拟：模拟多天的学习过程
        var word = Word(
            word: "test",
            frequency: 1,
            tags: [:],
            familiarityLevel: 0,
            interval: 1,
            easeFactor: 2.5,
            consecutiveFailures: 0
        )
        
        // 模拟 5 天的学习过程
        for day in 1...5 {
            // 模拟用户反馈（交替 known 和 unknown）
            let feedback: FeedbackType = day % 2 == 0 ? .known : .unknown
            
            // 更新熟悉度等级
            let newFamiliarityLevel = sm2Algorithm.calculateFamiliarityLevel(
                currentLevel: word.familiarityLevel,
                feedback: feedback
            )
            
            // 更新难度因子
            let newEaseFactor = sm2Algorithm.adjustEaseFactor(
                currentEaseFactor: word.easeFactor,
                feedback: feedback,
                consecutiveFailures: word.consecutiveFailures
            )
            
            // 更新间隔时间
            let isFirstTime = (day == 1)
            let newInterval = sm2Algorithm.calculateInterval(
                currentInterval: word.interval,
                easeFactor: newEaseFactor,
                isFirstTime: isFirstTime
            )
            
            // 更新单词
            word.familiarityLevel = newFamiliarityLevel
            word.easeFactor = newEaseFactor
            word.interval = newInterval
            
            // 验证熟悉度等级变化
            if feedback == .known {
                XCTAssertGreaterThanOrEqual(word.familiarityLevel, 0, "熟悉度等级不应小于 0")
            } else {
                XCTAssertGreaterThanOrEqual(word.familiarityLevel, 0, "熟悉度等级不应小于 0")
            }
        }
        
        // 验证最终状态
        XCTAssertGreaterThanOrEqual(word.familiarityLevel, 0, "最终熟悉度等级不应小于 0")
        XCTAssertLessThanOrEqual(word.familiarityLevel, 5, "最终熟悉度等级不应大于 5")
    }
}

