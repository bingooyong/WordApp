# JSONImportService 单元测试

## 概述

这个测试文件包含了 `JSONImportService` 的完整单元测试用例，覆盖了各种成功和失败场景。

## 测试用例

### 成功场景
- ✅ `testImportValidJSONFile` - 测试导入有效的 JSON 文件
- ✅ `testImportFromData` - 测试从 Data 导入
- ✅ `testImportFromURL` - 测试从 URL 导入
- ✅ `testImportWithProgressCallback` - 测试进度回调
- ✅ `testImportWithFullWordData` - 测试包含所有可选字段的完整数据
- ✅ `testImportEmptyWordsArray` - 测试空数组（边界情况）
- ✅ `testImportLargeWordCount` - 测试大量单词（性能测试）

### 错误场景
- ✅ `testImportNonExistentFile` - 测试文件不存在
- ✅ `testImportMissingMetadata` - 测试缺少 metadata
- ✅ `testImportMissingGeneratedAt` - 测试缺少 generated_at 字段（关键测试）
- ✅ `testImportMismatchedTotalWords` - 测试 total_words 不匹配
- ✅ `testImportInvalidJSONSyntax` - 测试无效的 JSON 语法
- ✅ `testImportEmptyData` - 测试空数据

### 实际文件测试
- ✅ `testImportActualTestWordsFile` - 测试项目中的实际测试文件

## 运行测试

### 方法 1: 在 Xcode 中运行
1. 打开 Xcode 项目
2. 按 `Cmd+U` 运行所有测试
3. 或者点击测试方法旁边的 ▶️ 按钮运行单个测试

### 方法 2: 命令行运行
```bash
# 在项目根目录运行
xcodebuild test -scheme WordApp -destination 'platform=macOS'
```

### 方法 3: 创建测试 Target（如果还没有）
如果项目还没有测试 target，需要：
1. 在 Xcode 中，选择 File > New > Target
2. 选择 "macOS Unit Testing Bundle"
3. 将测试文件添加到测试 target

## 测试数据

测试使用以下数据：
- **临时文件**: 测试过程中自动创建和清理
- **test_words.json**: 项目中的实际测试文件（`WordApp/Data/test_words.json`）

## 关键测试：generated_at 字段

`testImportMissingGeneratedAt` 测试专门验证了 `generated_at` 字段缺失时的错误处理。这个测试确保：
1. 缺少 `generated_at` 字段时返回正确的解码错误
2. 错误消息包含 "generated_at" 或 "键未找到"

## 注意事项

1. **模块导入**: 如果测试无法编译，可能需要：
   - 确保项目有测试 target
   - 检查 `@testable import WordApp` 是否正确
   - 或者移除 `@testable`，确保所有类型是 `public`

2. **文件路径**: `testImportActualTestWordsFile` 会尝试从多个位置查找测试文件

3. **临时文件**: 所有测试创建的临时文件会在 `tearDown` 中自动清理

## 验证修复

运行 `testImportMissingGeneratedAt` 测试可以验证 `generated_at` 字段的修复是否有效：
- ✅ 如果测试通过，说明错误处理正确
- ✅ 如果测试失败，说明需要进一步修复

