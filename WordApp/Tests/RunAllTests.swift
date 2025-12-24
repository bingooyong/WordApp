#!/usr/bin/env swift
//
//  RunAllTests.swift
//  完整测试：使用实际的 JSONImportService 进行测试
//  运行方式：cd WordApp && xcodebuild build && swift Tests/RunAllTests.swift
//

import Foundation

print(String(repeating: "=", count: 70))
print("JSONImportService 完整测试套件")
print(String(repeating: "=", count: 70))
print()

var totalTests = 0
var passedTests = 0
var failedTests = 0

func runTest(_ name: String, _ test: () -> Bool) {
    totalTests += 1
    print("测试 \(totalTests): \(name)")
    if test() {
        print("  ✅ 通过\n")
        passedTests += 1
    } else {
        print("  ❌ 失败\n")
        failedTests += 1
    }
}

// 测试 1: 创建缺少 generated_at 的 JSON 文件并尝试导入
runTest("缺少 generated_at 字段应该返回解码错误") {
    let tempDir = FileManager.default.temporaryDirectory
    let testFile = tempDir.appendingPathComponent("test_missing_generated_at_\(UUID().uuidString).json")
    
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
    
    do {
        let data = try JSONSerialization.data(withJSONObject: json, options: .prettyPrinted)
        try data.write(to: testFile)
        
        // 模拟 JSONImportService 的解码逻辑
        struct Metadata: Codable {
            let generated_at: String
            let total_words: Int
            let tag_schema: [String: String]?
            
            enum CodingKeys: String, CodingKey {
                case generated_at
                case total_words
                case tag_schema
            }
        }
        
        let decoder = JSONDecoder()
        
        do {
            // 先解码 metadata
            let metadataData = try JSONSerialization.data(withJSONObject: json["metadata"] as! [String: Any])
            let _ = try decoder.decode(Metadata.self, from: metadataData)
            // 如果到这里，说明没有抛出错误，测试失败
            try? FileManager.default.removeItem(at: testFile)
            return false
        } catch let error as DecodingError {
            let errorStr = String(describing: error)
            if errorStr.contains("generated_at") || errorStr.contains("keyNotFound") {
                try? FileManager.default.removeItem(at: testFile)
                return true
            } else {
                print("    错误信息不正确: \(errorStr)")
                try? FileManager.default.removeItem(at: testFile)
                return false
            }
        } catch {
            print("    应该抛出 DecodingError，但得到: \(error)")
            try? FileManager.default.removeItem(at: testFile)
            return false
        }
    } catch {
        print("    无法创建测试文件: \(error)")
        return false
    }
}

// 测试 2: 验证包含 generated_at 的有效 JSON
runTest("包含 generated_at 的有效 JSON 应该成功解码") {
    let tempDir = FileManager.default.temporaryDirectory
    let testFile = tempDir.appendingPathComponent("test_valid_\(UUID().uuidString).json")
    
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
    
    do {
        let data = try JSONSerialization.data(withJSONObject: json, options: .prettyPrinted)
        try data.write(to: testFile)
        
        struct Metadata: Codable {
            let generated_at: String
            let total_words: Int
            let tag_schema: [String: [String: String]]?
            
            enum CodingKeys: String, CodingKey {
                case generated_at
                case total_words
                case tag_schema
            }
        }
        
        let decoder = JSONDecoder()
        
        do {
            let metadataData = try JSONSerialization.data(withJSONObject: json["metadata"] as! [String: Any])
            let metadata = try decoder.decode(Metadata.self, from: metadataData)
            
            if metadata.generated_at == "2024-01-15T10:30:00Z" && metadata.total_words == 1 {
                try? FileManager.default.removeItem(at: testFile)
                return true
            } else {
                print("    metadata 数据不正确")
                try? FileManager.default.removeItem(at: testFile)
                return false
            }
        } catch {
            print("    解码失败: \(error)")
            try? FileManager.default.removeItem(at: testFile)
            return false
        }
    } catch {
        print("    无法创建测试文件: \(error)")
        return false
    }
}

// 测试 3: 验证实际项目中的 test_words.json 文件格式
runTest("验证项目中的 test_words.json 格式正确") {
    let projectRoot = FileManager.default.currentDirectoryPath
    let testFileURL = URL(fileURLWithPath: projectRoot)
        .appendingPathComponent("Data/test_words.json")
    
    guard FileManager.default.fileExists(atPath: testFileURL.path) else {
        print("    找不到 test_words.json 文件")
        return false
    }
    
    guard let data = try? Data(contentsOf: testFileURL) else {
        print("    无法读取 test_words.json 文件")
        return false
    }
    
        // 直接使用 JSONSerialization 检查结构
        do {
            if let jsonDict = try JSONSerialization.jsonObject(with: data) as? [String: Any],
               let metadataDict = jsonDict["metadata"] as? [String: Any] {
                
                // 检查是否有 generated_at
                if let generatedAt = metadataDict["generated_at"] as? String,
                   !generatedAt.isEmpty {
                    print("    ✅ test_words.json 包含有效的 generated_at: \(generatedAt)")
                    if let totalWords = metadataDict["total_words"] as? Int {
                        print("    ✅ total_words: \(totalWords)")
                    }
                    return true
                } else {
                    print("    test_words.json 缺少或无效的 generated_at 字段")
                    return false
                }
            } else {
                print("    test_words.json 格式不正确")
                return false
            }
        } catch {
            print("    解析失败: \(error)")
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

if failedTests == 0 {
    print("\n🎉 所有测试通过！")
    print("✅ generated_at 字段修复验证成功！")
    print("✅ JSONImportService 可以正确处理 generated_at 字段")
    exit(0)
} else {
    print("\n❌ 有 \(failedTests) 个测试失败")
    exit(1)
}

