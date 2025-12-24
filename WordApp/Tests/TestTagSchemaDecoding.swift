#!/usr/bin/env swift
//
//  TestTagSchemaDecoding.swift
//  测试 tag_schema 解码：验证 AnyCodable 支持嵌套字典
//  运行方式：cd WordApp && swift Tests/TestTagSchemaDecoding.swift
//

import Foundation

print(String(repeating: "=", count: 70))
print("测试 tag_schema 解码（AnyCodable 嵌套字典支持）")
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

var testsPassed = 0
var testsFailed = 0

// 测试 1: tag_schema 包含嵌套字典（year）
print("测试 1: tag_schema.year 嵌套字典结构")
let json1: [String: Any] = [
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

do {
    let data = try JSONSerialization.data(withJSONObject: json1)
    let decoder = JSONDecoder()
    let metadata = try decoder.decode(Metadata.self, from: data)
    
    if let tagSchema = metadata.tag_schema,
       let yearSchema = tagSchema["year"],
       case .dictionary(let yearDict) = yearSchema,
       case .string(let type) = yearDict["type"],
       type == "array" {
        print("  ✅ 通过：成功解码 tag_schema.year 嵌套字典")
        testsPassed += 1
    } else {
        print("  ❌ 失败：无法正确解析 tag_schema.year")
        testsFailed += 1
    }
} catch {
    print("  ❌ 失败：解码错误 - \(error)")
    testsFailed += 1
}

// 测试 2: tag_schema 包含数组值（range）
print("\n测试 2: tag_schema.year.range 数组值")
do {
    let data = try JSONSerialization.data(withJSONObject: json1)
    let decoder = JSONDecoder()
    let metadata = try decoder.decode(Metadata.self, from: data)
    
    if let tagSchema = metadata.tag_schema,
       let yearSchema = tagSchema["year"],
       case .dictionary(let yearDict) = yearSchema,
       case .array(let rangeArray) = yearDict["range"],
       rangeArray.count == 2,
       case .int(let first) = rangeArray[0],
       case .int(let second) = rangeArray[1],
       first == 2010 && second == 2035 {
        print("  ✅ 通过：成功解码 range 数组 [2010, 2035]")
        testsPassed += 1
    } else {
        print("  ❌ 失败：无法正确解析 range 数组")
        testsFailed += 1
    }
} catch {
    print("  ❌ 失败：解码错误 - \(error)")
    testsFailed += 1
}

// 测试 3: tag_schema 包含布尔值（extensible）
print("\n测试 3: tag_schema.year.extensible 布尔值")
do {
    let data = try JSONSerialization.data(withJSONObject: json1)
    let decoder = JSONDecoder()
    let metadata = try decoder.decode(Metadata.self, from: data)
    
    if let tagSchema = metadata.tag_schema,
       let yearSchema = tagSchema["year"],
       case .dictionary(let yearDict) = yearSchema,
       case .bool(let extensible) = yearDict["extensible"],
       extensible == true {
        print("  ✅ 通过：成功解码 extensible 布尔值")
        testsPassed += 1
    } else {
        print("  ❌ 失败：无法正确解析 extensible 布尔值")
        testsFailed += 1
    }
} catch {
    print("  ❌ 失败：解码错误 - \(error)")
    testsFailed += 1
}

// 测试 4: tag_schema 包含多个标签类型
print("\n测试 4: tag_schema 包含多个标签类型（year, question_type, is_high_frequency）")
let json4: [String: Any] = [
    "generated_at": "2024-01-15T10:30:00Z",
    "total_words": 0,
    "tag_schema": [
        "year": [
            "type": "array",
            "value_type": "integer"
        ],
        "question_type": [
            "type": "array",
            "value_type": "string",
            "enum": ["reading", "translation", "cloze"]
        ],
        "is_high_frequency": [
            "type": "boolean",
            "extensible": false
        ]
    ]
]

do {
    let data = try JSONSerialization.data(withJSONObject: json4)
    let decoder = JSONDecoder()
    let metadata = try decoder.decode(Metadata.self, from: data)
    
    if let tagSchema = metadata.tag_schema {
        let hasYear = tagSchema["year"] != nil
        let hasQuestionType = tagSchema["question_type"] != nil
        let hasIsHighFrequency = tagSchema["is_high_frequency"] != nil
        
        if hasYear && hasQuestionType && hasIsHighFrequency {
            print("  ✅ 通过：成功解码所有标签类型")
            testsPassed += 1
        } else {
            print("  ❌ 失败：缺少某些标签类型")
            testsFailed += 1
        }
    } else {
        print("  ❌ 失败：tag_schema 为 nil")
        testsFailed += 1
    }
} catch {
    print("  ❌ 失败：解码错误 - \(error)")
    testsFailed += 1
}

// 测试 5: tag_schema 包含 enum 数组
print("\n测试 5: tag_schema.question_type.enum 字符串数组")
do {
    let data = try JSONSerialization.data(withJSONObject: json4)
    let decoder = JSONDecoder()
    let metadata = try decoder.decode(Metadata.self, from: data)
    
    if let tagSchema = metadata.tag_schema,
       let questionTypeSchema = tagSchema["question_type"],
       case .dictionary(let qtDict) = questionTypeSchema,
       case .array(let enumArray) = qtDict["enum"],
       enumArray.count == 3,
       case .string(let first) = enumArray[0],
       first == "reading" {
        print("  ✅ 通过：成功解码 enum 字符串数组")
        testsPassed += 1
    } else {
        print("  ❌ 失败：无法正确解析 enum 数组")
        testsFailed += 1
    }
} catch {
    print("  ❌ 失败：解码错误 - \(error)")
    testsFailed += 1
}

// 输出结果
print("\n" + String(repeating: "=", count: 70))
print("测试结果")
print(String(repeating: "=", count: 70))
print("通过: \(testsPassed)")
print("失败: \(testsFailed)")
print("总计: \(testsPassed + testsFailed)")

if testsFailed == 0 {
    print("\n🎉 所有测试通过！tag_schema 解码功能正常！")
    exit(0)
} else {
    print("\n❌ 有 \(testsFailed) 个测试失败")
    exit(1)
}

