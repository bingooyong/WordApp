#!/usr/bin/env swift
//
//  TestRunner.swift
//  独立测试运行器：可以直接运行来测试 JSONImportService
//  运行方式：cd WordApp && swift Tests/TestRunner.swift
//

import Foundation

// 由于这是独立脚本，我们需要直接测试 JSONImportService 的逻辑
// 或者通过编译后的二进制文件来测试

print("=" * 60)
print("JSONImportService 测试运行器")
print("=" * 60)
print()

// 测试计数器
var passedTests = 0
var failedTests = 0

func assert(_ condition: Bool, _ message: String, file: String = #file, line: Int = #line) {
    if condition {
        print("✅ PASS: \(message)")
        passedTests += 1
    } else {
        print("❌ FAIL: \(message) (at \(file):\(line))")
        failedTests += 1
    }
}

func testMissingGeneratedAt() {
    print("\n测试 1: 缺少 generated_at 字段")
    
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
    
    let tempDir = FileManager.default.temporaryDirectory
    let testFile = tempDir.appendingPathComponent("test_missing_generated_at.json")
    
    do {
        let data = try JSONSerialization.data(withJSONObject: json, options: .prettyPrinted)
        try data.write(to: testFile)
        
        // 尝试解码
        let decoder = JSONDecoder()
        
        // 定义 Metadata 结构（模拟 JSONImportService 中的结构）
        struct Metadata: Codable {
            let generated_at: String
            let total_words: Int
            let tag_schema: [String: AnyCodable]?
            
            enum CodingKeys: String, CodingKey {
                case generated_at
                case total_words
                case tag_schema
            }
        }
        
        struct WordImportData: Codable {
            let words: [[String: Any]]
            let metadata: Metadata
        }
        
        do {
            let _ = try decoder.decode(WordImportData.self, from: data)
            assert(false, "应该抛出解码错误（缺少 generated_at）")
        } catch let error as DecodingError {
            let errorDescription = String(describing: error)
            let hasGeneratedAt = errorDescription.contains("generated_at") || 
                                errorDescription.contains("键未找到")
            assert(hasGeneratedAt, "错误消息应该包含 generated_at，但得到: \(errorDescription)")
        } catch {
            assert(false, "应该抛出 DecodingError，但得到: \(error)")
        }
        
        // 清理
        try? FileManager.default.removeItem(at: testFile)
    } catch {
        assert(false, "无法创建测试文件: \(error)")
    }
}

func testValidJSON() {
    print("\n测试 2: 有效的 JSON（包含 generated_at）")
    
    let json: [String: Any] = [
        "words": [
            [
                "word": "energy",
                "frequency": 18,
                "tags": [
                    "year": [2018],
                    "question_type": ["reading"]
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
                    "value_type": "integer"
                ]
            ]
        ]
    ]
    
    let tempDir = FileManager.default.temporaryDirectory
    let testFile = tempDir.appendingPathComponent("test_valid.json")
    
    do {
        let data = try JSONSerialization.data(withJSONObject: json, options: .prettyPrinted)
        try data.write(to: testFile)
        
        // 尝试解码
        let decoder = JSONDecoder()
        
        struct Metadata: Codable {
            let generated_at: String
            let total_words: Int
            let tag_schema: [String: Any]?
            
            enum CodingKeys: String, CodingKey {
                case generated_at
                case total_words
                case tag_schema
            }
        }
        
        struct WordImportData: Codable {
            let words: [[String: Any]]
            let metadata: Metadata
        }
        
        do {
            let _ = try decoder.decode(WordImportData.self, from: data)
            assert(true, "有效 JSON 应该成功解码")
        } catch {
            assert(false, "有效 JSON 应该成功解码，但失败: \(error)")
        }
        
        // 清理
        try? FileManager.default.removeItem(at: testFile)
    } catch {
        assert(false, "无法创建测试文件: \(error)")
    }
}

// 运行测试
print("开始运行测试...\n")
testMissingGeneratedAt()
testValidJSON()

// 输出结果
print("\n" + "=" * 60)
print("测试结果")
print("=" * 60)
print("通过: \(passedTests)")
print("失败: \(failedTests)")
print("总计: \(passedTests + failedTests)")

if failedTests == 0 {
    print("\n🎉 所有测试通过！")
    exit(0)
} else {
    print("\n❌ 有测试失败，请检查")
    exit(1)
}

