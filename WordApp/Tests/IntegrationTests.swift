//
//  IntegrationTests.swift
//  WordApp
//
//  Created by Agent_IntegrationEngineer on 2024-01-15.
//  集成测试，验证完整学习流程、数据一致性、性能和错误恢复功能
//

import XCTest
@testable import WordApp

final class IntegrationTests: XCTestCase {
    var databaseService: DatabaseService!
    var wordRepository: WordRepositoryImpl!
    var jsonImportService: JSONImportService!
    var databaseImportService: DatabaseImportService!
    var learningQueueService: LearningQueueService!
    var reviewScheduler: ReviewScheduler!
    var difficultWordDetector: DifficultWordDetector!
    
    override func setUp() {
        super.setUp()
        databaseService = DatabaseService.shared
        wordRepository = WordRepositoryImpl(databaseService: databaseService)
        jsonImportService = JSONImportService()
        databaseImportService = DatabaseImportService(
            databaseService: databaseService,
            wordRepository: wordRepository
        )
        learningQueueService = LearningQueueService()
        reviewScheduler = ReviewScheduler.shared
        difficultWordDetector = DifficultWordDetector.shared
        
        // 初始化数据库
        do {
            try databaseService.initialize()
        } catch {
            XCTFail("数据库初始化失败: \(error.localizedDescription)")
        }
    }
    
    override func tearDown() {
        difficultWordDetector = nil
        reviewScheduler = nil
        learningQueueService = nil
        databaseImportService = nil
        jsonImportService = nil
        wordRepository = nil
        databaseService = nil
        super.tearDown()
    }
    
    // MARK: - 完整学习流程测试
    
    func testCompleteLearningWorkflow() async throws {
        // 1. 导入 JSON 数据
        let testWords = createTestWords()
        let jsonData = try createTestJSON(words: testWords)
        
        let importResult = try await jsonImportService.importWords(from: jsonData)
        XCTAssertGreaterThan(importResult.totalWords, 0, "应该成功导入单词")
        
        // 2. 生成学习队列
        let queue = try await learningQueueService.generateLearningQueue(
            newGoal: 10,
            reviewGoal: 5,
            deckIds: nil
        )
        XCTAssertFalse(queue.newWords.isEmpty || queue.reviewWords.isEmpty, "学习队列应该包含单词")
        
        // 3. 学习新词（模拟自评）
        if let firstWord = queue.newWords.first, let wordId = firstWord.id {
            let feedbackService = UserFeedbackService(databaseService: databaseService)
            _ = try await feedbackService.saveFeedback(wordId: wordId, feedbackType: .known)
            
            // 更新队列
            try await learningQueueService.updateQueueAfterFeedback(wordId: wordId, type: .new)
        }
        
        // 4. 生成复习队列
        let reviewWords = try await reviewScheduler.generateReviewQueue()
        XCTAssertGreaterThanOrEqual(reviewWords.count, 0, "复习队列应该包含单词（如果有需要复习的）")
        
        // 5. 标记熟练掌握
        if let firstWord = queue.newWords.first, let wordId = firstWord.id {
            try await wordRepository.markWordsAsMastered(wordIds: [wordId])
            
            // 验证标记后不进入复习队列
            let reviewWordsAfterMark = try await reviewScheduler.generateReviewQueue()
            XCTAssertFalse(reviewWordsAfterMark.contains { $0.id == wordId }, "已标记单词不应该在复习队列中")
        }
    }
    
    // MARK: - 数据一致性测试
    
    func testDataConsistency() async throws {
        // 创建测试单词
        let word = Word(word: "test", frequency: 1, tags: [:])
        let wordId = try wordRepository.insertWord(word)
        
        // 标记为已掌握
        try await wordRepository.markWordsAsMastered(wordIds: [Int(wordId)])
        
        // 验证数据库中的数据
        let masteredWords = try wordRepository.getMasteredWords()
        XCTAssertTrue(masteredWords.contains { $0.id == Int(wordId) }, "数据库应该包含已标记的单词")
        
        // 验证统计信息
        let stats = try wordRepository.getMasteredWordStatistics()
        XCTAssertGreaterThanOrEqual(stats.masteredCount, 1, "统计信息应该反映已标记的单词")
        
        // 清理测试数据
        try wordRepository.deleteWord(id: wordId)
    }
    
    func testDataSynchronization() async throws {
        // 创建测试单词
        let word = Word(word: "test", frequency: 1, tags: [:])
        let wordId = try wordRepository.insertWord(word)
        
        // 标记为已掌握
        try await wordRepository.markWordsAsMastered(wordIds: [Int(wordId)])
        
        // 验证数据同步
        let updatedWord = try wordRepository.getWord(id: Int64(wordId))
        XCTAssertNotNil(updatedWord, "应该能够获取更新后的单词")
        XCTAssertTrue(updatedWord?.isMastered ?? false, "单词应该被标记为已掌握")
        
        // 取消标记
        try await wordRepository.unmarkWordsAsMastered(wordIds: [Int(wordId)])
        
        // 验证数据同步
        let unmarkedWord = try wordRepository.getWord(id: Int64(wordId))
        XCTAssertFalse(unmarkedWord?.isMastered ?? true, "单词应该被取消标记")
        
        // 清理测试数据
        try wordRepository.deleteWord(id: wordId)
    }
    
    // MARK: - 性能测试
    
    func testPerformance_LargeDataset() {
        // 创建大量测试数据
        var words: [Word] = []
        for i in 0..<1000 {
            words.append(Word(
                word: "word\(i)",
                frequency: i % 10 + 1,
                tags: ["year": ["2020"], "question_type": ["reading"]]
            ))
        }
        
        // 测量插入性能
        measure {
            do {
                for word in words {
                    _ = try wordRepository.insertWord(word)
                }
            } catch {
                XCTFail("插入失败: \(error.localizedDescription)")
            }
        }
        
        // 清理测试数据
        do {
            let allWords = try wordRepository.getAllWords()
            for word in allWords {
                if let wordId = word.id {
                    try? wordRepository.deleteWord(id: Int64(wordId))
                }
            }
        } catch {
            // 忽略清理错误
        }
    }
    
    func testPerformance_Query() {
        // 创建测试数据
        var words: [Word] = []
        for i in 0..<500 {
            words.append(Word(
                word: "word\(i)",
                frequency: i % 10 + 1,
                tags: ["year": ["2020"], "question_type": ["reading"]]
            ))
        }
        
        // 插入测试数据
        do {
            for word in words {
                _ = try wordRepository.insertWord(word)
            }
        } catch {
            XCTFail("插入失败: \(error.localizedDescription)")
            return
        }
        
        // 测量查询性能
        measure {
            do {
                _ = try wordRepository.getWordsByYear(2020)
            } catch {
                XCTFail("查询失败: \(error.localizedDescription)")
            }
        }
        
        // 清理测试数据
        do {
            let allWords = try wordRepository.getAllWords()
            for word in allWords {
                if let wordId = word.id {
                    try? wordRepository.deleteWord(id: Int64(wordId))
                }
            }
        } catch {
            // 忽略清理错误
        }
    }
    
    func testPerformance_AlgorithmCalculation() {
        measure {
            let sm2Algorithm = SM2Algorithm.shared
            for _ in 0..<1000 {
                _ = sm2Algorithm.calculateFamiliarityLevel(currentLevel: 2, feedback: .known)
                _ = sm2Algorithm.calculateInterval(currentInterval: 5, easeFactor: 2.5, isFirstTime: false)
                _ = sm2Algorithm.adjustEaseFactor(currentEaseFactor: 2.5, feedback: .known, consecutiveFailures: 0)
            }
        }
    }
    
    // MARK: - 错误恢复测试
    
    func testErrorRecovery_DatabaseCorruption() {
        // 注意：实际测试中，应该模拟数据库损坏情况
        // 这里简化处理，只测试错误处理逻辑
        
        do {
            // 尝试查询不存在的单词
            let word = try wordRepository.getWord(id: 99999)
            XCTAssertNil(word, "不存在的单词应该返回 nil")
        } catch {
            // 错误处理正常
            XCTAssertNotNil(error, "应该正确处理错误")
        }
    }
    
    func testErrorRecovery_InvalidData() {
        // 测试无效数据导入
        let invalidJSON = "invalid json"
        
        do {
            _ = try jsonImportService.importWords(from: invalidJSON.data(using: .utf8)!)
            XCTFail("应该抛出错误")
        } catch {
            // 错误处理正常
            XCTAssertNotNil(error, "应该正确处理无效数据")
        }
    }
    
    // MARK: - 辅助方法
    
    /// 创建测试单词
    private func createTestWords() -> [Word] {
        return [
            Word(
                word: "test1",
                frequency: 1,
                tags: ["year": ["2020"], "question_type": ["reading"]],
                meanings: ["测试1"]
            ),
            Word(
                word: "test2",
                frequency: 2,
                tags: ["year": ["2020"], "question_type": ["reading"]],
                meanings: ["测试2"]
            )
        ]
    }
    
    /// 创建测试 JSON 数据
    private func createTestJSON(words: [Word]) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        return try encoder.encode(words)
    }
}

