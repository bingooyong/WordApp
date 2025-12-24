//
//  JSONImportServiceTests.swift
//  WordAppTests
//
//  Created on 2024-01-15.
//  单元测试：JSONImportService 的完整测试用例
//  测试 JSON 导入服务的各种场景，包括成功导入和错误处理
//

import XCTest
// 注意：由于这是一个应用项目，可能需要创建测试 target
// 如果无法导入，可以移除 @testable import，但需要确保所有类型是 public
// 或者直接在应用 target 中运行这些测试

final class JSONImportServiceTests: XCTestCase {
    
    var service: JSONImportService!
    var tempDirectory: URL!
    
    override func setUp() {
        super.setUp()
        service = JSONImportService.shared
        
        // 创建临时目录用于测试文件
        tempDirectory = FileManager.default.temporaryDirectory
            .appendingPathComponent("JSONImportTests_\(UUID().uuidString)")
        try? FileManager.default.createDirectory(at: tempDirectory, withIntermediateDirectories: true)
    }
    
    override func tearDown() {
        // 清理临时文件
        try? FileManager.default.removeItem(at: tempDirectory)
        super.tearDown()
    }
    
    // MARK: - 辅助方法
    
    /// 创建有效的测试 JSON 文件
    func createValidTestJSON(wordCount: Int = 2) -> URL {
        let words: [[String: Any]] = (0..<wordCount).map { index in
            [
                "word": "testword\(index)",
                "frequency": index + 1,
                "tags": [
                    "year": [2018],
                    "question_type": ["reading"]
                ],
                "is_mastered": false
            ]
        }
        
        let json: [String: Any] = [
            "words": words,
            "metadata": [
                "generated_at": "2024-01-15T10:30:00Z",
                "total_words": wordCount,
                "tag_schema": [
                    "year": [
                        "type": "array",
                        "value_type": "integer",
                        "description": "单词出现的年份",
                        "range": [2010, 2025],
                        "extensible": true
                    ],
                    "question_type": [
                        "type": "array",
                        "value_type": "string",
                        "description": "单词出现的题型",
                        "enum": ["reading", "translation", "cloze"],
                        "extensible": true
                    ]
                ]
            ]
        ]
        
        let fileURL = tempDirectory.appendingPathComponent("valid_test_\(wordCount).json")
        let data = try! JSONSerialization.data(withJSONObject: json, options: .prettyPrinted)
        try! data.write(to: fileURL)
        return fileURL
    }
    
    /// 创建缺少 metadata 的测试 JSON 文件
    func createMissingMetadataJSON() -> URL {
        let json: [String: Any] = [
            "words": [
                [
                    "word": "test",
                    "frequency": 1,
                    "tags": [:],
                    "is_mastered": false
                ]
            ]
        ]
        
        let fileURL = tempDirectory.appendingPathComponent("missing_metadata.json")
        let data = try! JSONSerialization.data(withJSONObject: json, options: .prettyPrinted)
        try! data.write(to: fileURL)
        return fileURL
    }
    
    /// 创建缺少 generated_at 的测试 JSON 文件
    func createMissingGeneratedAtJSON() -> URL {
        let json: [String: Any] = [
            "words": [
                [
                    "word": "test",
                    "frequency": 1,
                    "tags": [:],
                    "is_mastered": false
                ]
            ],
            "metadata": [
                "total_words": 1,
                "tag_schema": [:]
            ]
        ]
        
        let fileURL = tempDirectory.appendingPathComponent("missing_generated_at.json")
        let data = try! JSONSerialization.data(withJSONObject: json, options: .prettyPrinted)
        try! data.write(to: fileURL)
        return fileURL
    }
    
    /// 创建 total_words 不匹配的测试 JSON 文件
    func createMismatchedTotalWordsJSON() -> URL {
        let json: [String: Any] = [
            "words": [
                [
                    "word": "test",
                    "frequency": 1,
                    "tags": [:],
                    "is_mastered": false
                ]
            ],
            "metadata": [
                "generated_at": "2024-01-15T10:30:00Z",
                "total_words": 999, // 不匹配
                "tag_schema": [:]
            ]
        ]
        
        let fileURL = tempDirectory.appendingPathComponent("mismatched_total_words.json")
        let data = try! JSONSerialization.data(withJSONObject: json, options: .prettyPrinted)
        try! data.write(to: fileURL)
        return fileURL
    }
    
    /// 创建无效 JSON 语法的文件
    func createInvalidJSONSyntax() -> URL {
        let fileURL = tempDirectory.appendingPathComponent("invalid_syntax.json")
        let invalidJSON = "{ invalid json syntax }"
        try! invalidJSON.write(to: fileURL, atomically: true, encoding: .utf8)
        return fileURL
    }
    
    // MARK: - 成功场景测试
    
    func testImportValidJSONFile() {
        // Given: 有效的 JSON 文件
        let fileURL = createValidTestJSON(wordCount: 3)
        
        // When: 导入文件
        let result = service.importFromFile(filePath: fileURL.path)
        
        // Then: 应该成功导入
        switch result {
        case .success(let words):
            XCTAssertEqual(words.count, 3, "应该导入 3 个单词")
            XCTAssertEqual(words[0].word, "testword0")
            XCTAssertEqual(words[0].frequency, 1)
            XCTAssertEqual(words[1].word, "testword1")
            XCTAssertEqual(words[1].frequency, 2)
        case .failure(let error):
            XCTFail("导入应该成功，但失败了: \(error.localizedDescription ?? "未知错误")")
        }
    }
    
    func testImportFromData() {
        // Given: 有效的 JSON 数据
        let fileURL = createValidTestJSON(wordCount: 2)
        let data = try! Data(contentsOf: fileURL)
        
        // When: 从 Data 导入
        let result = service.importFromData(data: data)
        
        // Then: 应该成功导入
        switch result {
        case .success(let words):
            XCTAssertEqual(words.count, 2)
        case .failure(let error):
            XCTFail("导入应该成功，但失败了: \(error.localizedDescription ?? "未知错误")")
        }
    }
    
    func testImportFromURL() {
        // Given: 有效的 JSON 文件 URL
        let fileURL = createValidTestJSON(wordCount: 2)
        
        // When: 从 URL 导入
        let result = service.importFromURL(url: fileURL)
        
        // Then: 应该成功导入
        switch result {
        case .success(let words):
            XCTAssertEqual(words.count, 2)
        case .failure(let error):
            XCTFail("导入应该成功，但失败了: \(error.localizedDescription ?? "未知错误")")
        }
    }
    
    func testImportWithProgressCallback() {
        // Given: 有效的 JSON 文件和进度回调
        let fileURL = createValidTestJSON(wordCount: 5)
        var progressValues: [Double] = []
        var statusMessages: [String] = []
        
        let progressCallback: ProgressCallback = { progress, status in
            progressValues.append(progress)
            statusMessages.append(status)
        }
        
        // When: 导入文件并跟踪进度
        let result = service.importFromFile(filePath: fileURL.path, progressCallback: progressCallback)
        
        // Then: 应该成功导入，并且进度回调被调用
        switch result {
        case .success(let words):
            XCTAssertEqual(words.count, 5)
            XCTAssertFalse(progressValues.isEmpty, "进度回调应该被调用")
            XCTAssertFalse(statusMessages.isEmpty, "状态消息应该被调用")
            // 检查进度值是否递增
            if progressValues.count > 1 {
                for i in 1..<progressValues.count {
                    XCTAssertGreaterThanOrEqual(progressValues[i], progressValues[i-1], "进度应该递增")
                }
            }
        case .failure(let error):
            XCTFail("导入应该成功，但失败了: \(error.localizedDescription ?? "未知错误")")
        }
    }
    
    func testImportWithFullWordData() {
        // Given: 包含所有可选字段的完整单词数据
        let json: [String: Any] = [
            "words": [
                [
                    "word": "energy",
                    "frequency": 18,
                    "tags": [
                        "year": [2018, 2019],
                        "question_type": ["reading"],
                        "is_high_frequency": true
                    ],
                    "pos": ["n.", "adj."],
                    "meanings": ["能量", "活力"],
                    "phonetic": "/ˈɛnəd͡ʒi/",
                    "examples": [
                        "The energy is important.",
                        "Renewable energy sources are becoming more popular."
                    ],
                    "is_mastered": false
                ]
            ],
            "metadata": [
                "generated_at": "2024-01-15T10:30:00Z",
                "total_words": 1,
                "tag_schema": [
                    "year": [
                        "type": "array",
                        "value_type": "integer",
                        "description": "单词出现的年份",
                        "range": [2010, 2025],
                        "extensible": true
                    ],
                    "question_type": [
                        "type": "array",
                        "value_type": "string",
                        "description": "单词出现的题型",
                        "enum": ["reading", "translation", "cloze"],
                        "extensible": true
                    ],
                    "is_high_frequency": [
                        "type": "boolean",
                        "description": "是否为高频词",
                        "extensible": false
                    ]
                ]
            ]
        ]
        
        let fileURL = tempDirectory.appendingPathComponent("full_word_data.json")
        let data = try! JSONSerialization.data(withJSONObject: json, options: .prettyPrinted)
        try! data.write(to: fileURL)
        
        // When: 导入文件
        let result = service.importFromFile(filePath: fileURL.path)
        
        // Then: 应该成功导入，并且所有字段都被正确解析
        switch result {
        case .success(let words):
            XCTAssertEqual(words.count, 1)
            let word = words[0]
            XCTAssertEqual(word.word, "energy")
            XCTAssertEqual(word.frequency, 18)
            XCTAssertEqual(word.pos, ["n.", "adj."])
            XCTAssertEqual(word.meanings, ["能量", "活力"])
            XCTAssertEqual(word.phonetic, "/ˈɛnəd͡ʒi/")
            XCTAssertEqual(word.examples?.count, 2)
            XCTAssertFalse(word.isMastered)
            // 检查标签
            XCTAssertNotNil(word.tags["year"])
            XCTAssertNotNil(word.tags["question_type"])
        case .failure(let error):
            XCTFail("导入应该成功，但失败了: \(error.localizedDescription ?? "未知错误")")
        }
    }
    
    // MARK: - 错误场景测试
    
    func testImportNonExistentFile() {
        // Given: 不存在的文件路径
        let nonExistentPath = "/path/to/nonexistent/file.json"
        
        // When: 尝试导入
        let result = service.importFromFile(filePath: nonExistentPath)
        
        // Then: 应该返回文件未找到错误
        switch result {
        case .success:
            XCTFail("应该返回文件未找到错误")
        case .failure(let error):
            if case .fileNotFound = error {
                // 正确
            } else {
                XCTFail("应该返回 .fileNotFound 错误，但得到: \(error)")
            }
        }
    }
    
    func testImportMissingMetadata() {
        // Given: 缺少 metadata 的 JSON 文件
        let fileURL = createMissingMetadataJSON()
        
        // When: 尝试导入
        let result = service.importFromFile(filePath: fileURL.path)
        
        // Then: 应该返回解码错误
        switch result {
        case .success:
            XCTFail("应该返回解码错误")
        case .failure(let error):
            if case .decodingError = error {
                // 正确 - 缺少 metadata 字段
            } else {
                XCTFail("应该返回 .decodingError 错误，但得到: \(error)")
            }
        }
    }
    
    func testImportMissingGeneratedAt() {
        // Given: 缺少 generated_at 字段的 JSON 文件
        let fileURL = createMissingGeneratedAtJSON()
        
        // When: 尝试导入
        let result = service.importFromFile(filePath: fileURL.path)
        
        // Then: 应该返回解码错误，提示缺少 generated_at
        switch result {
        case .success:
            XCTFail("应该返回解码错误（缺少 generated_at）")
        case .failure(let error):
            if case .decodingError(let message) = error {
                XCTAssertTrue(
                    message.contains("generated_at") || message.contains("键未找到"),
                    "错误消息应该提到 generated_at，但得到: \(message)"
                )
            } else {
                XCTFail("应该返回 .decodingError 错误，但得到: \(error)")
            }
        }
    }
    
    func testImportMismatchedTotalWords() {
        // Given: total_words 与 words 数组长度不匹配的 JSON 文件
        let fileURL = createMismatchedTotalWordsJSON()
        
        // When: 尝试导入
        let result = service.importFromFile(filePath: fileURL.path)
        
        // Then: 应该返回格式错误
        switch result {
        case .success:
            XCTFail("应该返回格式错误（total_words 不匹配）")
        case .failure(let error):
            if case .invalidFormat(let message) = error {
                XCTAssertTrue(
                    message.contains("total_words") || message.contains("不一致"),
                    "错误消息应该提到 total_words 不匹配，但得到: \(message)"
                )
            } else {
                XCTFail("应该返回 .invalidFormat 错误，但得到: \(error)")
            }
        }
    }
    
    func testImportInvalidJSONSyntax() {
        // Given: 无效的 JSON 语法文件
        let fileURL = createInvalidJSONSyntax()
        
        // When: 尝试导入
        let result = service.importFromFile(filePath: fileURL.path)
        
        // Then: 应该返回 JSON 解析错误
        switch result {
        case .success:
            XCTFail("应该返回 JSON 解析错误")
        case .failure(let error):
            if case .jsonParseFailed = error {
                // 正确
            } else if case .decodingError = error {
                // 也可能是解码错误
            } else {
                XCTFail("应该返回 JSON 解析或解码错误，但得到: \(error)")
            }
        }
    }
    
    func testImportEmptyData() {
        // Given: 空数据
        let emptyData = Data()
        
        // When: 尝试导入
        let result = service.importFromData(data: emptyData)
        
        // Then: 应该返回格式错误
        switch result {
        case .success:
            XCTFail("应该返回格式错误（数据为空）")
        case .failure(let error):
            if case .invalidFormat(let message) = error {
                XCTAssertTrue(
                    message.contains("空"),
                    "错误消息应该提到数据为空，但得到: \(message)"
                )
            } else {
                XCTFail("应该返回 .invalidFormat 错误，但得到: \(error)")
            }
        }
    }
    
    // MARK: - 边界情况测试
    
    func testImportEmptyWordsArray() {
        // Given: 空的 words 数组
        let json: [String: Any] = [
            "words": [],
            "metadata": [
                "generated_at": "2024-01-15T10:30:00Z",
                "total_words": 0,
                "tag_schema": [:]
            ]
        ]
        
        let fileURL = tempDirectory.appendingPathComponent("empty_words.json")
        let data = try! JSONSerialization.data(withJSONObject: json, options: .prettyPrinted)
        try! data.write(to: fileURL)
        
        // When: 导入文件
        let result = service.importFromFile(filePath: fileURL.path)
        
        // Then: 应该成功导入（空数组是有效的）
        switch result {
        case .success(let words):
            XCTAssertEqual(words.count, 0)
        case .failure(let error):
            XCTFail("空数组应该可以成功导入，但失败了: \(error.localizedDescription ?? "未知错误")")
        }
    }
    
    func testImportLargeWordCount() {
        // Given: 大量单词的 JSON 文件
        let wordCount = 100
        let fileURL = createValidTestJSON(wordCount: wordCount)
        
        // When: 导入文件
        let result = service.importFromFile(filePath: fileURL.path)
        
        // Then: 应该成功导入所有单词
        switch result {
        case .success(let words):
            XCTAssertEqual(words.count, wordCount)
        case .failure(let error):
            XCTFail("应该成功导入 \(wordCount) 个单词，但失败了: \(error.localizedDescription ?? "未知错误")")
        }
    }
    
    // MARK: - 实际文件测试
    
    func testImportActualTestWordsFile() {
        // Given: 项目中的实际测试文件
        // 尝试从多个可能的位置查找文件
        var testFileURL: URL?
        
        // 方法1: 从 Bundle 查找
        if let bundleURL = Bundle.main.url(forResource: "test_words", withExtension: "json", subdirectory: "Data") {
            testFileURL = bundleURL
        }
        // 方法2: 从项目根目录查找
        else if let projectRoot = ProcessInfo.processInfo.environment["PROJECT_DIR"] {
            let projectURL = URL(fileURLWithPath: projectRoot)
            let dataURL = projectURL.appendingPathComponent("Data/test_words.json")
            if FileManager.default.fileExists(atPath: dataURL.path) {
                testFileURL = dataURL
            }
        }
        // 方法3: 从当前工作目录查找
        else {
            let currentDir = FileManager.default.currentDirectoryPath
            let dataURL = URL(fileURLWithPath: currentDir).appendingPathComponent("WordApp/Data/test_words.json")
            if FileManager.default.fileExists(atPath: dataURL.path) {
                testFileURL = dataURL
            }
        }
        
        guard let fileURL = testFileURL else {
            XCTFail("找不到 test_words.json 文件。请确保文件存在于 Data/test_words.json")
            return
        }
        
        // When: 导入文件
        let result = service.importFromFile(filePath: fileURL.path)
        
        // Then: 应该成功导入
        switch result {
        case .success(let words):
            XCTAssertGreaterThan(words.count, 0, "应该导入至少一个单词")
            // 验证第一个单词
            if let firstWord = words.first {
                XCTAssertEqual(firstWord.word, "energy")
                XCTAssertEqual(firstWord.frequency, 18)
            }
        case .failure(let error):
            XCTFail("应该成功导入 test_words.json，但失败了: \(error.localizedDescription ?? "未知错误")")
        }
    }
}

