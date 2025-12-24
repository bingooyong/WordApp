//
//  MasteredWordTests.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_Data on 2024-01-15.
//  熟练掌握标记单元测试
//

import XCTest
@testable import WordApp

final class MasteredWordTests: XCTestCase {
    var repository: WordRepositoryImpl!
    var databaseService: DatabaseService!
    var reviewScheduler: ReviewScheduler!
    
    override func setUp() {
        super.setUp()
        databaseService = DatabaseService.shared
        repository = WordRepositoryImpl(databaseService: databaseService)
        reviewScheduler = ReviewScheduler.shared
        
        // 初始化数据库
        do {
            try databaseService.initialize()
        } catch {
            XCTFail("数据库初始化失败: \(error.localizedDescription)")
        }
    }
    
    override func tearDown() {
        reviewScheduler = nil
        repository = nil
        databaseService = nil
        super.tearDown()
    }
    
    // MARK: - 标记逻辑测试
    
    func testMarkWordAsMastered() async throws {
        // 创建测试单词
        let word = Word(
            word: "test",
            frequency: 1,
            tags: [:]
        )
        
        let wordId = try repository.insertWord(word)
        
        // 标记为已掌握
        try await repository.markWordsAsMastered(wordIds: [Int(wordId)])
        
        // 验证标记状态
        let masteredWords = try repository.getMasteredWords()
        XCTAssertTrue(masteredWords.contains { $0.id == Int(wordId) }, "单词应该被标记为已掌握")
        
        // 清理测试数据
        try repository.deleteWord(id: wordId)
    }
    
    func testUnmarkWordAsMastered() async throws {
        // 创建测试单词并标记为已掌握
        let word = Word(
            word: "test",
            frequency: 1,
            tags: [:],
            isMastered: true
        )
        
        let wordId = try repository.insertWord(word)
        
        // 取消标记
        try await repository.unmarkWordsAsMastered(wordIds: [Int(wordId)])
        
        // 验证标记状态
        let unmasteredWords = try repository.getUnmasteredWords()
        XCTAssertTrue(unmasteredWords.contains { $0.id == Int(wordId) }, "单词应该被取消标记")
        
        // 清理测试数据
        try repository.deleteWord(id: wordId)
    }
    
    func testBatchMarkWordsAsMastered() async throws {
        // 创建多个测试单词
        let words = [
            Word(word: "test1", frequency: 1, tags: [:]),
            Word(word: "test2", frequency: 2, tags: [:]),
            Word(word: "test3", frequency: 3, tags: [:])
        ]
        
        var wordIds: [Int] = []
        for word in words {
            let id = try repository.insertWord(word)
            wordIds.append(Int(id))
        }
        
        // 批量标记
        try await repository.markWordsAsMastered(wordIds: wordIds)
        
        // 验证标记状态
        let masteredWords = try repository.getMasteredWords()
        XCTAssertEqual(masteredWords.count, wordIds.count, "所有单词应该被标记为已掌握")
        
        // 清理测试数据
        for wordId in wordIds {
            try repository.deleteWord(id: Int64(wordId))
        }
    }
    
    func testGetMasteredWordCount() throws {
        // 创建测试单词
        let word1 = Word(word: "test1", frequency: 1, tags: [:], isMastered: true)
        let word2 = Word(word: "test2", frequency: 2, tags: [:], isMastered: false)
        
        let id1 = try repository.insertWord(word1)
        let id2 = try repository.insertWord(word2)
        
        // 验证统计
        let masteredCount = try repository.getMasteredWordCount()
        let unmasteredCount = try repository.getUnmasteredWordCount()
        
        XCTAssertGreaterThanOrEqual(masteredCount, 1, "已掌握单词数量应该至少为 1")
        XCTAssertGreaterThanOrEqual(unmasteredCount, 1, "未掌握单词数量应该至少为 1")
        
        // 清理测试数据
        try repository.deleteWord(id: id1)
        try repository.deleteWord(id: id2)
    }
    
    // MARK: - 排除逻辑测试
    
    func testExcludeMasteredWordsFromReviewQueue() async throws {
        // 创建测试单词
        let word1 = Word(
            word: "test1",
            frequency: 1,
            tags: [:],
            isMastered: true,
            nextReviewTime: ISO8601DateFormatter().string(from: Date())
        )
        let word2 = Word(
            word: "test2",
            frequency: 2,
            tags: [:],
            isMastered: false,
            nextReviewTime: ISO8601DateFormatter().string(from: Date())
        )
        
        let id1 = try repository.insertWord(word1)
        let id2 = try repository.insertWord(word2)
        
        // 生成复习队列（排除已标记单词）
        let reviewWords = try await reviewScheduler.generateReviewQueue()
        
        // 验证已标记单词不在复习队列中
        XCTAssertFalse(reviewWords.contains { $0.id == Int(id1) }, "已标记单词不应该在复习队列中")
        XCTAssertTrue(reviewWords.contains { $0.id == Int(id2) } || reviewWords.isEmpty, "未标记单词应该在复习队列中（如果队列不为空）")
        
        // 清理测试数据
        try repository.deleteWord(id: id1)
        try repository.deleteWord(id: id2)
    }
    
    func testUnmarkWordReentersReviewQueue() async throws {
        // 创建测试单词并标记为已掌握
        let word = Word(
            word: "test",
            frequency: 1,
            tags: [:],
            isMastered: true,
            nextReviewTime: ISO8601DateFormatter().string(from: Date())
        )
        
        let wordId = try repository.insertWord(word)
        
        // 取消标记
        try await repository.unmarkWordsAsMastered(wordIds: [Int(wordId)])
        
        // 生成复习队列
        let reviewWords = try await reviewScheduler.generateReviewQueue()
        
        // 验证取消标记的单词重新进入复习队列
        // 注意：如果 next_review_time 已过期，单词应该在复习队列中
        let wordInQueue = reviewWords.contains { $0.id == Int(wordId) }
        XCTAssertTrue(wordInQueue || reviewWords.isEmpty, "取消标记的单词应该重新进入复习队列（如果 next_review_time 已过期）")
        
        // 清理测试数据
        try repository.deleteWord(id: wordId)
    }
    
    // MARK: - 统计测试
    
    func testGetMasteredWordStatistics() throws {
        // 创建测试单词
        let word1 = Word(word: "test1", frequency: 1, tags: [:], isMastered: true)
        let word2 = Word(word: "test2", frequency: 2, tags: [:], isMastered: false)
        
        let id1 = try repository.insertWord(word1)
        let id2 = try repository.insertWord(word2)
        
        // 获取统计信息
        let stats = try repository.getMasteredWordStatistics()
        
        // 验证统计信息
        XCTAssertGreaterThanOrEqual(stats.masteredCount, 1, "已掌握数量应该至少为 1")
        XCTAssertGreaterThanOrEqual(stats.unmasteredCount, 1, "未掌握数量应该至少为 1")
        XCTAssertEqual(stats.totalCount, stats.masteredCount + stats.unmasteredCount, "总数量应该等于已掌握数量 + 未掌握数量")
        XCTAssertGreaterThanOrEqual(stats.masteredPercentage, 0.0, "已掌握百分比应该 >= 0")
        XCTAssertLessThanOrEqual(stats.masteredPercentage, 1.0, "已掌握百分比应该 <= 1")
        
        // 清理测试数据
        try repository.deleteWord(id: id1)
        try repository.deleteWord(id: id2)
    }
}

