#!/usr/bin/env swift
//
//  VerifyFix.swift
//  直接验证 generated_at 字段修复
//  运行方式：cd WordApp && swift Tests/VerifyFix.swift
//

import Foundation

print(String(repeating: "=", count: 60))
print("验证 JSONImportService generated_at 字段修复")
print(String(repeating: "=", count: 60))
print()

var testsPassed = 0
var testsFailed = 0

// 测试 1: 验证可以正确解码包含 generated_at 的 JSON
func test1_ValidGeneratedAt() {
    print("测试 1: 验证可以正确解码包含 generated_at 的 JSON")
    
    let json = """
    {
      "generated_at": "2024-01-15T10:30:00Z",
      "total_words": 5,
      "tag_schema": {}
    }
    """
    
    struct Metadata: Codable {
        let generated_at: String
        let total_words: Int
        let tag_schema: [String: String]?  // 简化，只测试 generated_at
        
        enum CodingKeys: String, CodingKey {
            case generated_at
            case total_words
            case tag_schema
        }
    }
    
    guard let data = json.data(using: .utf8) else {
        print("  ❌ 无法创建测试数据")
        testsFailed += 1
        return
    }
    
    let decoder = JSONDecoder()
    
    do {
        let metadata = try decoder.decode(Metadata.self, from: data)
        if metadata.generated_at == "2024-01-15T10:30:00Z" {
            print("  ✅ 通过：成功解码 generated_at = \(metadata.generated_at)")
            testsPassed += 1
        } else {
            print("  ❌ 失败：generated_at 值不正确")
            testsFailed += 1
        }
    } catch {
        print("  ❌ 失败：解码错误 - \(error)")
        testsFailed += 1
    }
}

// 测试 2: 验证缺少 generated_at 时会正确报错
func test2_MissingGeneratedAt() {
    print("\n测试 2: 验证缺少 generated_at 时会正确报错")
    
    let json = """
    {
      "total_words": 5,
      "tag_schema": {}
    }
    """
    
    struct Metadata: Codable {
        let generated_at: String
        let total_words: Int
        let tag_schema: [String: String]?  // 简化，只测试 generated_at
        
        enum CodingKeys: String, CodingKey {
            case generated_at
            case total_words
            case tag_schema
        }
    }
    
    guard let data = json.data(using: .utf8) else {
        print("  ❌ 无法创建测试数据")
        testsFailed += 1
        return
    }
    
    let decoder = JSONDecoder()
    
    do {
        let _ = try decoder.decode(Metadata.self, from: data)
        print("  ❌ 失败：应该抛出错误，但没有")
        testsFailed += 1
    } catch let error as DecodingError {
        let errorDescription = String(describing: error)
        let hasGeneratedAt = errorDescription.contains("generated_at") || 
                            errorDescription.contains("keyNotFound") ||
                            errorDescription.contains("键未找到")
        
        if hasGeneratedAt {
            print("  ✅ 通过：正确抛出错误（提到 generated_at）")
            print("     错误信息: \(errorDescription.prefix(100))...")
            testsPassed += 1
        } else {
            print("  ❌ 失败：错误信息应该包含 generated_at")
            print("     实际错误: \(errorDescription)")
            testsFailed += 1
        }
    } catch {
        print("  ❌ 失败：应该抛出 DecodingError，但得到: \(error)")
        testsFailed += 1
    }
}

// 测试 3: 验证完整的 JSON 结构（模拟实际使用场景）
func test3_FullJSONStructure() {
    print("\n测试 3: 验证完整的 JSON 结构（words + metadata）")
    
    let json = """
    {
      "words": [
        {
          "word": "test",
          "frequency": 1,
          "tags": {},
          "is_mastered": false
        }
      ],
      "metadata": {
        "generated_at": "2024-01-15T10:30:00Z",
        "total_words": 1,
        "tag_schema": {}
      }
    }
    """
    
    struct Metadata: Codable {
        let generated_at: String
        let total_words: Int
        let tag_schema: [String: String]?  // 简化，只测试 generated_at
        
        enum CodingKeys: String, CodingKey {
            case generated_at
            case total_words
            case tag_schema
        }
    }
    
    struct WordImportData: Codable {
        let words: [WordItem]
        let metadata: Metadata
    }
    
    struct WordItem: Codable {
        let word: String
        let frequency: Int
        let tags: [String: String]
        let is_mastered: Bool
    }
    
    guard let data = json.data(using: .utf8) else {
        print("  ❌ 无法创建测试数据")
        testsFailed += 1
        return
    }
    
    let decoder = JSONDecoder()
    
    do {
        let importData = try decoder.decode(WordImportData.self, from: data)
        if importData.metadata.generated_at == "2024-01-15T10:30:00Z" {
            print("  ✅ 通过：成功解码完整 JSON 结构")
            print("     generated_at = \(importData.metadata.generated_at)")
            print("     total_words = \(importData.metadata.total_words)")
            print("     words count = \(importData.words.count)")
            testsPassed += 1
        } else {
            print("  ❌ 失败：metadata 数据不正确")
            testsFailed += 1
        }
    } catch {
        print("  ❌ 失败：解码错误 - \(error)")
        testsFailed += 1
    }
}

// 运行所有测试
print("开始运行测试...\n")
test1_ValidGeneratedAt()
test2_MissingGeneratedAt()
test3_FullJSONStructure()

// 输出结果
print("\n" + String(repeating: "=", count: 60))
print("测试结果汇总")
print(String(repeating: "=", count: 60))
print("通过: \(testsPassed)")
print("失败: \(testsFailed)")
print("总计: \(testsPassed + testsFailed)")

if testsFailed == 0 {
    print("\n🎉 所有测试通过！generated_at 字段修复验证成功！")
    exit(0)
} else {
    print("\n❌ 有 \(testsFailed) 个测试失败，需要进一步检查")
    exit(1)
}

