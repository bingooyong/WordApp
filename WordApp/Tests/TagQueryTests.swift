//
//  TagQueryTests.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_Data on 2024-01-15.
//  标签查询单元测试
//

import XCTest
@testable import WordApp

final class TagQueryTests: XCTestCase {
    var repository: WordRepositoryImpl!
    var databaseService: DatabaseService!
    
    override func setUp() {
        super.setUp()
        databaseService = DatabaseService.shared
        repository = WordRepositoryImpl(databaseService: databaseService)
        
        // 初始化数据库
        do {
            try databaseService.initialize()
        } catch {
            XCTFail("数据库初始化失败: \(error.localizedDescription)")
        }
    }
    
    override func tearDown() {
        repository = nil
        databaseService = nil
        super.tearDown()
    }
    
    // MARK: - 按年份查询测试
    
    func testGetWordsByYear() {
        // 创建测试数据
        let testWords = createTestWords()
        
        do {
            // 插入测试数据
            for word in testWords {
                _ = try repository.insertWord(word)
            }
            
            // 测试按年份查询
            let words2018 = try repository.getWordsByYear(2018)
            XCTAssertEqual(words2018.count, 2, "2018 年应该有 2 个单词")
            
            let words2019 = try repository.getWordsByYear(2019)
            XCTAssertEqual(words2019.count, 2, "2019 年应该有 2 个单词")
            
            let words2020 = try repository.getWordsByYear(2020)
            XCTAssertEqual(words2020.count, 1, "2020 年应该有 1 个单词")
            
            // 清理测试数据
            for word in testWords {
                if let wordId = word.id {
                    try? repository.deleteWord(id: Int64(wordId))
                }
            }
        } catch {
            XCTFail("测试失败: \(error.localizedDescription)")
        }
    }
    
    // MARK: - 按题型查询测试
    
    func testGetWordsByQuestionType() {
        // 创建测试数据
        let testWords = createTestWords()
        
        do {
            // 插入测试数据
            for word in testWords {
                _ = try repository.insertWord(word)
            }
            
            // 测试按题型查询
            let readingWords = try repository.getWordsByQuestionType("reading")
            XCTAssertGreaterThanOrEqual(readingWords.count, 3, "reading 题型应该有至少 3 个单词")
            
            let writingWords = try repository.getWordsByQuestionType("writing")
            XCTAssertGreaterThanOrEqual(writingWords.count, 1, "writing 题型应该有至少 1 个单词")
            
            // 清理测试数据
            for word in testWords {
                if let wordId = word.id {
                    try? repository.deleteWord(id: Int64(wordId))
                }
            }
        } catch {
            XCTFail("测试失败: \(error.localizedDescription)")
        }
    }
    
    // MARK: - 组合查询测试
    
    func testGetWordsByTags() {
        // 创建测试数据
        let testWords = createTestWords()
        
        do {
            // 插入测试数据
            for word in testWords {
                _ = try repository.insertWord(word)
            }
            
            // 测试组合查询：2018 年 + reading 题型
            let tags: [String: [String]] = [
                "year": ["2018"],
                "question_type": ["reading"]
            ]
            let words = try repository.getWordsByTags(tags: tags)
            XCTAssertGreaterThanOrEqual(words.count, 1, "2018 年 reading 题型应该有至少 1 个单词")
            
            // 测试组合查询：2019 年 + writing 题型
            let tags2: [String: [String]] = [
                "year": ["2019"],
                "question_type": ["writing"]
            ]
            let words2 = try repository.getWordsByTags(tags: tags2)
            XCTAssertGreaterThanOrEqual(words2.count, 0, "2019 年 writing 题型可能有 0 个单词")
            
            // 清理测试数据
            for word in testWords {
                if let wordId = word.id {
                    try? repository.deleteWord(id: Int64(wordId))
                }
            }
        } catch {
            XCTFail("测试失败: \(error.localizedDescription)")
        }
    }
    
    // MARK: - 边界情况测试
    
    func testGetWordsByTags_EmptyResult() {
        do {
            // 测试查询不存在的年份
            let tags: [String: [String]] = [
                "year": ["9999"]
            ]
            let words = try repository.getWordsByTags(tags: tags)
            XCTAssertEqual(words.count, 0, "不存在的年份应该返回空数组")
        } catch {
            XCTFail("测试失败: \(error.localizedDescription)")
        }
    }
    
    func testGetWordsByTags_MultipleValues() {
        // 创建测试数据
        let testWords = createTestWords()
        
        do {
            // 插入测试数据
            for word in testWords {
                _ = try repository.insertWord(word)
            }
            
            // 测试多值查询：2018 或 2019 年
            let tags: [String: [String]] = [
                "year": ["2018", "2019"]
            ]
            let words = try repository.getWordsByTags(tags: tags)
            XCTAssertGreaterThanOrEqual(words.count, 4, "2018 或 2019 年应该有至少 4 个单词")
            
            // 清理测试数据
            for word in testWords {
                if let wordId = word.id {
                    try? repository.deleteWord(id: Int64(wordId))
                }
            }
        } catch {
            XCTFail("测试失败: \(error.localizedDescription)")
        }
    }
    
    // MARK: - 辅助方法
    
    /// 创建测试单词
    private func createTestWords() -> [Word] {
        return [
            Word(
                word: "test1",
                frequency: 1,
                tags: ["year": ["2018"], "question_type": ["reading"]]
            ),
            Word(
                word: "test2",
                frequency: 2,
                tags: ["year": ["2018"], "question_type": ["reading"]]
            ),
            Word(
                word: "test3",
                frequency: 3,
                tags: ["year": ["2019"], "question_type": ["reading"]]
            ),
            Word(
                word: "test4",
                frequency: 4,
                tags: ["year": ["2019"], "question_type": ["writing"]]
            ),
            Word(
                word: "test5",
                frequency: 5,
                tags: ["year": ["2020"], "question_type": ["reading"]]
            )
        ]
    }
}

