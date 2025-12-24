//
//  AlgorithmPerformanceTests.swift
//  WordApp
//
//  Created by Agent_AlgorithmEngineer_Core on 2024-01-15.
//  算法性能测试
//

import XCTest
@testable import WordApp

final class AlgorithmPerformanceTests: XCTestCase {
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
    
    // MARK: - 大量单词的调度性能测试
    
    func testReviewQueueGenerationPerformance() {
        // 测试大量单词的调度性能：创建 1000+ 单词的测试数据
        var words: [Word] = []
        let formatter = ISO8601DateFormatter()
        let now = Date()
        
        for i in 0..<1000 {
            let calendar = Calendar.current
            let reviewDate = calendar.date(byAdding: .day, value: -i % 30, to: now)!
            let reviewTimeString = formatter.string(from: reviewDate)
            
            let word = Word(
                word: "word\(i)",
                frequency: 1,
                tags: [:],
                familiarityLevel: i % 6,
                nextReviewTime: reviewTimeString
            )
            words.append(word)
        }
        
        // 测量排序时间
        measure {
            _ = reviewScheduler.sortByPriority(words)
        }
    }
    
    // MARK: - 算法计算性能测试
    
    func testFamiliarityLevelCalculationPerformance() {
        // 测量熟悉度等级计算时间
        measure {
            for _ in 0..<1000 {
                _ = sm2Algorithm.calculateFamiliarityLevel(
                    currentLevel: Int.random(in: 0...5),
                    feedback: .known
                )
            }
        }
    }
    
    func testIntervalCalculationPerformance() {
        // 测量间隔时间计算时间
        measure {
            for _ in 0..<1000 {
                _ = sm2Algorithm.calculateInterval(
                    currentInterval: Int.random(in: 1...365),
                    easeFactor: Double.random(in: 1.3...2.5),
                    isFirstTime: false
                )
            }
        }
    }
    
    func testEaseFactorAdjustmentPerformance() {
        // 测量难度因子调整时间
        measure {
            for _ in 0..<1000 {
                _ = sm2Algorithm.adjustEaseFactor(
                    currentEaseFactor: Double.random(in: 1.3...2.5),
                    feedback: .known,
                    consecutiveFailures: Int.random(in: 0...10)
                )
            }
        }
    }
    
    // MARK: - 综合性能测试
    
    func testCompleteReviewUpdatePerformance() {
        // 测试完整的复习更新性能
        var word = Word(
            word: "test",
            frequency: 1,
            tags: [:],
            familiarityLevel: 2,
            interval: 5,
            easeFactor: 2.5,
            consecutiveFailures: 0
        )
        
        measure {
            for _ in 0..<100 {
                // 计算新的熟悉度等级
                _ = sm2Algorithm.calculateFamiliarityLevel(
                    currentLevel: word.familiarityLevel,
                    feedback: .known
                )
                
                // 调整难度因子
                _ = sm2Algorithm.adjustEaseFactor(
                    currentEaseFactor: word.easeFactor,
                    feedback: .known,
                    consecutiveFailures: word.consecutiveFailures
                )
                
                // 计算间隔时间
                _ = sm2Algorithm.calculateInterval(
                    currentInterval: word.interval,
                    easeFactor: word.easeFactor,
                    isFirstTime: false
                )
            }
        }
    }
}

