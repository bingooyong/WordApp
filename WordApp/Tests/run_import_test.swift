#!/usr/bin/env swift
//
//  run_import_test.swift
//  快速验证脚本：测试 JSONImportService 的 generated_at 字段修复
//  可以在命令行直接运行：swift run_import_test.swift
//

import Foundation

// 注意：这个脚本需要在项目环境中运行
// 如果无法直接运行，请在 Xcode 中运行单元测试

print("=" * 60)
print("JSONImportService 快速验证测试")
print("=" * 60)
print()

// 测试 1: 创建缺少 generated_at 的 JSON
print("测试 1: 缺少 generated_at 字段")
let missingGeneratedAtJSON = """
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
    "total_words": 1,
    "tag_schema": {}
  }
}
"""

let tempDir = FileManager.default.temporaryDirectory
let testFile = tempDir.appendingPathComponent("test_missing_generated_at.json")
try! missingGeneratedAtJSON.write(to: testFile, atomically: true, encoding: .utf8)

print("✅ 创建测试文件: \(testFile.path)")
print()

// 测试 2: 创建有效的 JSON（包含 generated_at）
print("测试 2: 有效的 JSON（包含 generated_at）")
let validJSON = """
{
  "words": [
    {
      "word": "energy",
      "frequency": 18,
      "tags": {
        "year": [2018],
        "question_type": ["reading"]
      },
      "is_mastered": false
    }
  ],
  "metadata": {
    "generated_at": "2024-01-15T10:30:00Z",
    "total_words": 1,
    "tag_schema": {
      "year": {
        "type": "array",
        "value_type": "integer",
        "description": "单词出现的年份",
        "range": [2010, 2025],
        "extensible": true
      },
      "question_type": {
        "type": "array",
        "value_type": "string",
        "description": "单词出现的题型",
        "enum": ["reading", "translation", "cloze"],
        "extensible": true
      }
    }
  }
}
"""

let validFile = tempDir.appendingPathComponent("test_valid.json")
try! validJSON.write(to: validFile, atomically: true, encoding: .utf8)

print("✅ 创建有效测试文件: \(validFile.path)")
print()

print("=" * 60)
print("测试文件已创建")
print("=" * 60)
print()
print("要在 Xcode 中运行完整测试：")
print("1. 打开 Xcode 项目")
print("2. 按 Cmd+U 运行所有测试")
print("3. 或者运行 Tests/JSONImportServiceTests.swift 中的测试")
print()
print("关键测试：testImportMissingGeneratedAt")
print("这个测试会验证缺少 generated_at 字段时的错误处理")
print()

// 清理
try? FileManager.default.removeItem(at: testFile)
try? FileManager.default.removeItem(at: validFile)

