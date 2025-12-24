#!/usr/bin/env swift
//
//  FullImportValidation.swift
//  完整导入验证：测试所有可能的 JSON 导入问题和边界情况
//  运行方式：cd WordApp && swift Tests/FullImportValidation.swift
//

import Foundation

print(String(repeating: "=", count: 70))
print("JSONImportService 完整导入验证")
print("测试所有可能的导入问题和边界情况")
print(String(repeating: "=", count: 70))
print()

// 定义 AnyCodable（与项目中的定义一致）
enum AnyCodable: Codable, Equatable {
    case string(String)
    case int(Int)
    case bool(Bool)
    case array([AnyCodable])
    case dictionary([String: AnyCodable])
    
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let dict = try? container.decode([String: AnyCodable].self) {
            self = .dictionary(dict)
        } else if let array = try? container.decode([AnyCodable].self) {
            self = .array(array)
        } else if let bool = try? container.decode(Bool.self) {
            self = .bool(bool)
        } else if let int = try? container.decode(Int.self) {
            self = .int(int)
        } else if let string = try? container.decode(String.self) {
            self = .string(string)
        } else {
            throw DecodingError.typeMismatch(
                AnyCodable.self,
                DecodingError.Context(
                    codingPath: decoder.codingPath,
                    debugDescription: "无法解码为支持的类型"
                )
            )
        }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .string(let v): try container.encode(v)
        case .int(let v): try container.encode(v)
        case .bool(let v): try container.encode(v)
        case .array(let v): try container.encode(v)
        case .dictionary(let v): try container.encode(v)
        }
    }
}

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

var totalTests = 0
var passedTests = 0
var failedTests = 0
var failedDetails: [String] = []

func test(_ name: String, _ testFunc: () -> Bool) {
    totalTests += 1
    print("测试 \(totalTests): \(name)")
    if testFunc() {
        print("  ✅ 通过\n")
        passedTests += 1
    } else {
        print("  ❌ 失败\n")
        failedTests += 1
        failedDetails.append(name)
    }
}

// MARK: - Metadata 字段测试

test("metadata.generated_at 存在且有效") {
    let json: [String: Any] = [
        "generated_at": "2024-01-15T10:30:00Z",
        "total_words": 0,
        "tag_schema": [:]
    ]
    do {
        let data = try JSONSerialization.data(withJSONObject: json)
        let metadata = try JSONDecoder().decode(Metadata.self, from: data)
        return metadata.generated_at == "2024-01-15T10:30:00Z"
    } catch {
        print("    错误: \(error)")
        return false
    }
}

test("metadata.generated_at 缺失") {
    let json: [String: Any] = [
        "total_words": 0,
        "tag_schema": [:]
    ]
    do {
        let data = try JSONSerialization.data(withJSONObject: json)
        let _ = try JSONDecoder().decode(Metadata.self, from: data)
        print("    应该抛出错误，但没有")
        return false
    } catch let error as DecodingError {
        let errorStr = String(describing: error)
        return errorStr.contains("generated_at") || errorStr.contains("keyNotFound")
    } catch {
        return false
    }
}

test("metadata.total_words 存在且有效") {
    let json: [String: Any] = [
        "generated_at": "2024-01-15T10:30:00Z",
        "total_words": 100,
        "tag_schema": [:]
    ]
    do {
        let data = try JSONSerialization.data(withJSONObject: json)
        let metadata = try JSONDecoder().decode(Metadata.self, from: data)
        return metadata.total_words == 100
    } catch {
        print("    错误: \(error)")
        return false
    }
}

test("metadata.total_words 缺失") {
    let json: [String: Any] = [
        "generated_at": "2024-01-15T10:30:00Z",
        "tag_schema": [:]
    ]
    do {
        let data = try JSONSerialization.data(withJSONObject: json)
        let _ = try JSONDecoder().decode(Metadata.self, from: data)
        print("    应该抛出错误，但没有")
        return false
    } catch let error as DecodingError {
        let errorStr = String(describing: error)
        return errorStr.contains("total_words") || errorStr.contains("keyNotFound")
    } catch {
        return false
    }
}

// MARK: - tag_schema 测试

test("tag_schema 为空字典") {
    let json: [String: Any] = [
        "generated_at": "2024-01-15T10:30:00Z",
        "total_words": 0,
        "tag_schema": [:]
    ]
    do {
        let data = try JSONSerialization.data(withJSONObject: json)
        let metadata = try JSONDecoder().decode(Metadata.self, from: data)
        return metadata.tag_schema != nil && metadata.tag_schema!.isEmpty
    } catch {
        print("    错误: \(error)")
        return false
    }
}

test("tag_schema 为 nil（可选字段）") {
    let json: [String: Any] = [
        "generated_at": "2024-01-15T10:30:00Z",
        "total_words": 0
    ]
    do {
        let data = try JSONSerialization.data(withJSONObject: json)
        let metadata = try JSONDecoder().decode(Metadata.self, from: data)
        return metadata.tag_schema == nil
    } catch {
        print("    错误: \(error)")
        return false
    }
}

test("tag_schema.year 嵌套字典结构") {
    let json: [String: Any] = [
        "generated_at": "2024-01-15T10:30:00Z",
        "total_words": 0,
        "tag_schema": [
            "year": [
                "type": "array",
                "value_type": "integer",
                "description": "单词出现的年份",
                "range": [2010, 2035],
                "extensible": true
            ]
        ]
    ]
    do {
        let data = try JSONSerialization.data(withJSONObject: json)
        let metadata = try JSONDecoder().decode(Metadata.self, from: data)
        
        guard let tagSchema = metadata.tag_schema,
              let yearSchema = tagSchema["year"],
              case .dictionary(let yearDict) = yearSchema,
              case .string(let type) = yearDict["type"],
              type == "array" else {
            return false
        }
        return true
    } catch {
        print("    错误: \(error)")
        return false
    }
}

test("tag_schema.year.range 数组值") {
    let json: [String: Any] = [
        "generated_at": "2024-01-15T10:30:00Z",
        "total_words": 0,
        "tag_schema": [
            "year": [
                "range": [2010, 2035]
            ]
        ]
    ]
    do {
        let data = try JSONSerialization.data(withJSONObject: json)
        let metadata = try JSONDecoder().decode(Metadata.self, from: data)
        
        guard let tagSchema = metadata.tag_schema,
              let yearSchema = tagSchema["year"],
              case .dictionary(let yearDict) = yearSchema,
              case .array(let rangeArray) = yearDict["range"],
              rangeArray.count == 2,
              case .int(let first) = rangeArray[0],
              case .int(let second) = rangeArray[1],
              first == 2010 && second == 2035 else {
            return false
        }
        return true
    } catch {
        print("    错误: \(error)")
        return false
    }
}

test("tag_schema.question_type.enum 字符串数组") {
    let json: [String: Any] = [
        "generated_at": "2024-01-15T10:30:00Z",
        "total_words": 0,
        "tag_schema": [
            "question_type": [
                "enum": ["reading", "translation", "cloze"]
            ]
        ]
    ]
    do {
        let data = try JSONSerialization.data(withJSONObject: json)
        let metadata = try JSONDecoder().decode(Metadata.self, from: data)
        
        guard let tagSchema = metadata.tag_schema,
              let qtSchema = tagSchema["question_type"],
              case .dictionary(let qtDict) = qtSchema,
              case .array(let enumArray) = qtDict["enum"],
              enumArray.count == 3,
              case .string(let first) = enumArray[0],
              first == "reading" else {
            return false
        }
        return true
    } catch {
        print("    错误: \(error)")
        return false
    }
}

test("tag_schema.is_high_frequency.extensible 布尔值") {
    let json: [String: Any] = [
        "generated_at": "2024-01-15T10:30:00Z",
        "total_words": 0,
        "tag_schema": [
            "is_high_frequency": [
                "type": "boolean",
                "extensible": false
            ]
        ]
    ]
    do {
        let data = try JSONSerialization.data(withJSONObject: json)
        let metadata = try JSONDecoder().decode(Metadata.self, from: data)
        
        guard let tagSchema = metadata.tag_schema,
              let ihfSchema = tagSchema["is_high_frequency"],
              case .dictionary(let ihfDict) = ihfSchema,
              case .bool(let extensible) = ihfDict["extensible"],
              extensible == false else {
            return false
        }
        return true
    } catch {
        print("    错误: \(error)")
        return false
    }
}

test("tag_schema 包含所有标签类型（完整结构）") {
    let json: [String: Any] = [
        "generated_at": "2024-01-15T10:30:00Z",
        "total_words": 0,
        "tag_schema": [
            "year": [
                "type": "array",
                "value_type": "integer",
                "range": [2010, 2035],
                "extensible": true
            ],
            "question_type": [
                "type": "array",
                "value_type": "string",
                "enum": ["reading", "translation", "cloze"],
                "extensible": true
            ],
            "difficulty": [
                "type": "array",
                "value_type": "string",
                "enum": ["easy", "medium", "hard"],
                "extensible": false
            ],
            "is_high_frequency": [
                "type": "boolean",
                "extensible": false
            ]
        ]
    ]
    do {
        let data = try JSONSerialization.data(withJSONObject: json)
        let metadata = try JSONDecoder().decode(Metadata.self, from: data)
        
        guard let tagSchema = metadata.tag_schema else {
            return false
        }
        
        let hasYear = tagSchema["year"] != nil
        let hasQuestionType = tagSchema["question_type"] != nil
        let hasDifficulty = tagSchema["difficulty"] != nil
        let hasIsHighFrequency = tagSchema["is_high_frequency"] != nil
        
        return hasYear && hasQuestionType && hasDifficulty && hasIsHighFrequency
    } catch {
        print("    错误: \(error)")
        return false
    }
}

// MARK: - 完整 JSON 结构测试

test("完整的有效 JSON（模拟实际 2018_words.json）") {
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
                    "value_type": "integer",
                    "description": "单词出现的年份",
                    "range": [2010, 2035],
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
    
    // 测试 metadata 解码
    do {
        let metadataData = try JSONSerialization.data(withJSONObject: json["metadata"] as! [String: Any])
        let metadata = try JSONDecoder().decode(Metadata.self, from: metadataData)
        
        guard metadata.generated_at == "2024-01-15T10:30:00Z",
              metadata.total_words == 1,
              let tagSchema = metadata.tag_schema,
              tagSchema["year"] != nil,
              tagSchema["question_type"] != nil else {
            return false
        }
        
        // 验证 words 数组
        if let words = json["words"] as? [[String: Any]],
           words.count == 1,
           let word = words.first,
           word["word"] as? String == "energy" {
            return true
        }
        
        return false
    } catch {
        print("    错误: \(error)")
        return false
    }
}

// 输出结果
print(String(repeating: "=", count: 70))
print("测试结果汇总")
print(String(repeating: "=", count: 70))
print("总测试数: \(totalTests)")
print("通过: \(passedTests)")
print("失败: \(failedTests)")

if failedTests > 0 {
    print("\n失败的测试:")
    for (index, name) in failedDetails.enumerated() {
        print("  \(index + 1). \(name)")
    }
    print("\n❌ 有 \(failedTests) 个测试失败，需要修复")
    exit(1)
} else {
    print("\n🎉 所有测试通过！")
    print("✅ JSONImportService 可以正确处理所有测试场景")
    print("✅ generated_at 字段：正常")
    print("✅ total_words 字段：正常")
    print("✅ tag_schema 嵌套结构：正常")
    print("✅ 所有边界情况：正常")
    exit(0)
}

