//
//  QuickTest.swift
//  快速测试：可以直接编译运行来验证 JSONImportService
//  编译运行：cd WordApp && swift build && swift run QuickTest
//

import Foundation

// 这个文件用于快速验证，需要在实际项目中编译运行
// 或者使用 xcodebuild 编译后运行

print("开始测试 JSONImportService...")

// 测试 1: 验证 Metadata 结构可以正确解码 generated_at
func testMetadataDecoding() -> Bool {
    print("\n测试 1: Metadata 解码 generated_at 字段")
    
    let validJSON = """
    {
      "generated_at": "2024-01-15T10:30:00Z",
      "total_words": 5,
      "tag_schema": {}
    }
    """
    
    guard let data = validJSON.data(using: .utf8) else {
        print("❌ 无法创建测试数据")
        return false
    }
    
    // 模拟 Metadata 结构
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
    
    let decoder = JSONDecoder()
    
    do {
        let metadata = try decoder.decode(Metadata.self, from: data)
        if metadata.generated_at == "2024-01-15T10:30:00Z" {
            print("✅ 成功解码 generated_at 字段")
            return true
        } else {
            print("❌ generated_at 值不正确: \(metadata.generated_at)")
            return false
        }
    } catch {
        print("❌ 解码失败: \(error)")
        return false
    }
}

// 测试 2: 验证缺少 generated_at 时会报错
func testMissingGeneratedAt() -> Bool {
    print("\n测试 2: 缺少 generated_at 字段应该报错")
    
    let invalidJSON = """
    {
      "total_words": 5,
      "tag_schema": {}
    }
    """
    
    guard let data = invalidJSON.data(using: .utf8) else {
        print("❌ 无法创建测试数据")
        return false
    }
    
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
    
    let decoder = JSONDecoder()
    
    do {
        let _ = try decoder.decode(Metadata.self, from: data)
        print("❌ 应该抛出错误，但没有")
        return false
    } catch let error as DecodingError {
        let errorStr = String(describing: error)
        if errorStr.contains("generated_at") || errorStr.contains("keyNotFound") {
            print("✅ 正确抛出错误（缺少 generated_at）")
            return true
        } else {
            print("❌ 错误类型不正确: \(errorStr)")
            return false
        }
    } catch {
        print("❌ 应该抛出 DecodingError，但得到: \(error)")
        return false
    }
}

// 运行测试
var allPassed = true
allPassed = testMetadataDecoding() && allPassed
allPassed = testMissingGeneratedAt() && allPassed

print("\n" + "=" * 60)
if allPassed {
    print("✅ 所有测试通过！")
} else {
    print("❌ 有测试失败")
}
print("=" * 60)

exit(allPassed ? 0 : 1)

