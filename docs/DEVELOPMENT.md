# 开发指南

本文档提供 WordApp 项目的开发环境设置、构建说明、开发规范和测试指南。

**版本**: 1.0  
**创建日期**: 2024-01-15  
**维护者**: Agent_DataArchitect

---

## 目录

1. [环境要求](#环境要求)
2. [项目设置](#项目设置)
3. [依赖管理](#依赖管理)
4. [构建说明](#构建说明)
5. [运行说明](#运行说明)
6. [测试说明](#测试说明)
7. [开发规范](#开发规范)
8. [代码风格](#代码风格)
9. [提交规范](#提交规范)
10. [故障排除](#故障排除)

---

## 环境要求

### 必需软件

- **macOS**: 14.0 或更高版本
- **Xcode**: 15.0 或更高版本
- **Swift**: 5.9 或更高版本（随 Xcode 安装）

### 可选工具

- **xcodegen**: 用于从 `project.yml` 生成 Xcode 项目（可选）
  ```bash
  brew install xcodegen
  ```

### 验证环境

```bash
# 检查 Xcode 版本
xcodebuild -version

# 检查 Swift 版本
swift --version

# 检查 xcodegen（如果使用）
xcodegen --version
```

---

## 项目设置

### 1. 克隆项目

```bash
git clone <repository-url>
cd mba
```

### 2. 生成 Xcode 项目（如果使用 xcodegen）

```bash
cd WordApp
xcodegen generate
```

这将根据 `project.yml` 文件生成 `WordApp.xcodeproj`。

### 3. 打开项目

```bash
open WordApp.xcodeproj
```

或在 Xcode 中：
- File → Open → 选择 `WordApp.xcodeproj`

### 4. 配置项目

项目配置已在 `project.yml` 中定义，包括：
- Bundle Identifier: `com.mba.wordapp`
- Minimum Deployment: macOS 14.0
- Swift Version: 5.9

---

## 依赖管理

### Swift Package Manager

项目使用 Swift Package Manager (SPM) 管理依赖。

#### 当前依赖

- **SQLite.swift**: SQLite 数据库操作库
  - URL: `https://github.com/stephencelis/SQLite.swift`
  - 版本: 0.15.0 或更高

#### 添加依赖

1. 在 Xcode 中：
   - 选择项目文件（WordApp.xcodeproj）
   - 选择项目（不是 Target），点击 "Package Dependencies" 标签页
   - 点击 "+" 按钮
   - 输入 Package URL
   - 选择版本
   - 点击 "Add Package"

2. 或编辑 `project.yml`：
   ```yaml
   packages:
     SQLite.swift:
       url: https://github.com/stephencelis/SQLite.swift
       from: "0.15.0"
   ```

#### 更新依赖

在 Xcode 中：
- File → Packages → Update to Latest Package Versions

或使用命令行：
```bash
xcodebuild -resolvePackageDependencies
```

---

## 构建说明

### 使用 Xcode

1. **选择 Scheme**: 在 Xcode 顶部选择 "WordApp" scheme
2. **选择目标**: 选择 "My Mac" 或 "Any Mac"
3. **构建**: 按 `⌘+B` 或 Product → Build
4. **运行**: 按 `⌘+R` 或 Product → Run

### 使用命令行

```bash
cd WordApp

# 构建项目
xcodebuild -scheme WordApp -configuration Debug build

# 运行测试
xcodebuild -scheme WordApp -configuration Debug test

# 清理构建
xcodebuild -scheme WordApp -configuration Debug clean
```

### 构建配置

- **Debug**: 开发调试配置
  - 包含调试符号
  - 启用断言
  - 优化级别：None

- **Release**: 发布配置
  - 优化代码
  - 移除调试符号
  - 优化级别：Optimize for Speed

---

## 运行说明

### 首次运行

1. 构建项目（`⌘+B`）
2. 运行项目（`⌘+R`）
3. 应用将启动并显示主界面

### 测试数据

项目包含测试数据文件：
- `WordApp/Data/test_words.json`: 示例 JSON 数据

可以在应用中导入此文件进行测试。

### 数据库位置

数据库文件存储在：
```
~/Library/Application Support/com.mba.wordapp/wordapp.db
```

---

## 测试说明

### 运行测试

#### 使用 Xcode

1. 按 `⌘+U` 或 Product → Test
2. 查看测试结果在 Test Navigator（`⌘+6`）

#### 使用命令行

```bash
cd WordApp
xcodebuild -scheme WordApp -configuration Debug test
```

### 测试结构

```
WordApp/Tests/
├── SM2AlgorithmTests.swift          # SM-2 算法测试
├── LeitnerAlgorithmTests.swift      # Leitner 算法测试
├── AlgorithmSimulationTests.swift   # 算法模拟测试
├── AlgorithmPerformanceTests.swift  # 算法性能测试
├── TagQueryTests.swift              # 标签查询测试
├── MasteredWordTests.swift          # 熟练掌握标记测试
├── DifficultWordDetectorTests.swift # 易忘词检测测试
└── IntegrationTests.swift           # 集成测试
```

### 测试报告

测试报告位于：
- `WordApp/Tests/AlgorithmTestReport.md`: 算法测试报告
- `WordApp/Tests/IntegrationTestReport.md`: 集成测试报告

### 编写测试

```swift
import XCTest
@testable import WordApp

class MyTests: XCTestCase {
    func testExample() {
        // 测试代码
        XCTAssertEqual(1 + 1, 2)
    }
}
```

---

## 开发规范

### 项目结构

```
WordApp/
├── WordAppApp.swift          # App 入口
├── ContentView.swift         # 根视图
├── Models/                   # 数据模型
│   ├── Word.swift
│   ├── Tag.swift
│   └── ...
├── Views/                    # 视图组件
│   ├── MainView.swift
│   ├── LearningView.swift
│   └── Components/          # 可复用组件
├── ViewModels/              # 视图模型
│   └── BaseViewModel.swift
├── Services/                # 服务层
│   ├── DatabaseService.swift
│   ├── WordRepository.swift
│   └── ...
├── Resources/               # 资源文件
│   └── Help.md
├── Data/                    # 数据文件
│   └── test_words.json
└── Tests/                   # 测试文件
```

### 文件命名规范

- **Swift 文件**: 使用 PascalCase，如 `WordRepository.swift`
- **视图文件**: 以 `View` 结尾，如 `LearningView.swift`
- **服务文件**: 以 `Service` 结尾，如 `DatabaseService.swift`
- **模型文件**: 使用模型名称，如 `Word.swift`

### 代码组织

- **导入顺序**: Foundation → SwiftUI → 第三方库 → 项目模块
- **MARK 注释**: 使用 `// MARK: -` 分隔代码块
- **访问控制**: 使用 `public`, `internal`, `private` 明确访问级别

---

## 代码风格

### Swift 风格指南

遵循 [Swift API Design Guidelines](https://swift.org/documentation/api-design-guidelines/)。

#### 命名规范

- **类型**: PascalCase
  ```swift
  struct Word { }
  class DatabaseService { }
  ```

- **函数和变量**: camelCase
  ```swift
  func getWord(id: Int) { }
  let wordCount = 10
  ```

- **常量**: camelCase（或 PascalCase 用于全局常量）
  ```swift
  let maxWords = 100
  ```

#### 代码格式

- **缩进**: 使用 4 个空格（Xcode 默认）
- **行长度**: 建议不超过 120 个字符
- **大括号**: 使用 Allman 风格（开括号换行）

```swift
func example()
{
    if condition
    {
        // 代码
    }
}
```

#### 注释规范

- **文档注释**: 使用 `///` 为公共 API 编写文档
  ```swift
  /// 获取单词
  /// - Parameter id: 单词 ID
  /// - Returns: Word 对象，如果不存在返回 nil
  func getWord(id: Int) -> Word?
  ```

- **代码注释**: 使用 `//` 解释复杂逻辑
  ```swift
  // 计算复习间隔，基于熟悉度等级和难度因子
  let interval = calculateInterval(level: familiarityLevel, ease: easeFactor)
  ```

#### SwiftUI 视图

- 使用 `@State`, `@StateObject`, `@EnvironmentObject` 管理状态
- 将复杂视图拆分为私有计算属性
- 使用 `@ViewBuilder` 标记返回视图的函数

```swift
struct MyView: View {
    @State private var isFlipped = false
    
    var body: some View {
        cardView
    }
    
    @ViewBuilder
    private var cardView: some View {
        // 视图代码
    }
}
```

---

## 提交规范

### Git 提交消息格式

使用 [Conventional Commits](https://www.conventionalcommits.org/) 格式：

```
<type>(<scope>): <subject>

<body>

<footer>
```

#### Type 类型

- `feat`: 新功能
- `fix`: 修复 bug
- `docs`: 文档更新
- `style`: 代码格式（不影响功能）
- `refactor`: 重构
- `test`: 测试相关
- `chore`: 构建/工具相关

#### 示例

```
feat(learning): 添加易忘词强化学习功能

- 实现易忘词识别算法
- 添加易忘词词书自动生成
- 添加易忘词学习界面

Closes #123
```

### 分支策略

- **main**: 主分支，稳定版本
- **develop**: 开发分支
- **feature/**: 功能分支
- **fix/**: 修复分支

---

## 故障排除

### 常见问题

#### 1. 编译错误：找不到 SQLite.swift

**解决方案**:
1. 在 Xcode 中：File → Packages → Reset Package Caches
2. 重新解析包：File → Packages → Resolve Package Versions
3. 清理构建：Product → Clean Build Folder (`⌘+Shift+K`)

#### 2. 数据库连接失败

**检查**:
- 数据库文件路径是否正确
- Application Support 目录权限
- 数据库文件是否被锁定

**解决方案**:
```swift
// 检查数据库路径
let dbPath = DatabaseService.shared.dbPath
print("Database path: \(dbPath)")
```

#### 3. 新文件未添加到项目

**解决方案**:
1. 在 Xcode 中手动添加文件到项目
2. 或使用 xcodegen 重新生成项目：
   ```bash
   xcodegen generate
   ```

#### 4. MainActor 隔离错误

**解决方案**:
- 使用 `@MainActor` 标记需要主线程的类/方法
- 使用 `Task { @MainActor in ... }` 在主线程执行代码

#### 5. 测试失败

**检查**:
- 测试目标是否正确配置
- 测试数据是否正确
- 模拟对象是否正确设置

---

## 开发工具推荐

### Xcode 插件

- **SwiftLint**: 代码风格检查（可选）
- **InjectionIII**: 热重载（可选）

### 调试技巧

1. **断点调试**: 使用断点和 LLDB 调试器
2. **打印日志**: 使用 `print()` 或 `os.log`
3. **视图调试**: 使用 Xcode 的视图调试器（`⌘+Shift+Y`）

### 性能分析

- **Instruments**: 使用 Xcode Instruments 分析性能
- **Time Profiler**: 分析 CPU 使用
- **Allocations**: 分析内存使用

---

## 参考资源

- [Swift 官方文档](https://swift.org/documentation/)
- [SwiftUI 教程](https://developer.apple.com/tutorials/swiftui)
- [SQLite.swift 文档](https://github.com/stephencelis/SQLite.swift)
- [Swift API Design Guidelines](https://swift.org/documentation/api-design-guidelines/)

---

**文档版本**: 1.0  
**最后更新**: 2024-01-15

