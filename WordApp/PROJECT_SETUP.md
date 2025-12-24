# Xcode 项目设置说明

本文档说明如何在 Xcode 中创建和配置 WordApp 项目。

## 快速开始

### 方法 1：使用 Xcode 手动创建（推荐）

按照下面的详细步骤在 Xcode 中手动创建项目。

### 方法 2：使用 xcodegen（如果已安装）

如果已安装 xcodegen，可以运行：

```bash
cd WordApp
xcodegen generate
```

这将根据 `project.yml` 文件自动生成 Xcode 项目。

## 项目信息

- **项目名称**: WordApp
- **项目类型**: macOS App
- **界面框架**: SwiftUI
- **最低版本**: macOS 14.0
- **Bundle Identifier**: com.mba.wordapp
- **版本号**: 1.0.0

## 创建项目步骤

### 1. 在 Xcode 中创建新项目

1. 打开 Xcode
2. 选择 "Create a new Xcode project"
3. 选择 "macOS" → "App"
4. 填写项目信息：
   - Product Name: `WordApp`
   - Team: 选择你的开发团队（或 None）
   - Organization Identifier: `com.mba`
   - Bundle Identifier: `com.mba.wordapp`
   - Interface: `SwiftUI`
   - Language: `Swift`
   - Storage: `None`（我们使用 SQLite）
5. 选择项目位置：`/Users/bingooyong/00Documents/00Code/mba/`
6. 点击 "Create"

### 2. 配置项目设置

1. 选择项目文件（WordApp.xcodeproj）
2. 选择 Target "WordApp"
3. 在 "General" 标签页：
   - Version: `1.0.0`
   - Build: `1`
   - Minimum Deployments: `macOS 14.0`
4. 在 "Build Settings" 标签页：
   - 搜索 "INFOPLIST_FILE"，设置为 `WordApp/Info.plist`
   - 或者搜索 "GENERATE_INFOPLIST_FILE"，设置为 `YES`（推荐，如果不想使用自定义 Info.plist）
5. 在 "Signing & Capabilities" 标签页：
   - 配置代码签名（如果需要）
   - 如果不需要代码签名，可以取消选择 "Automatically manage signing"

### 3. 添加现有文件到项目

1. 在 Xcode 项目导航器中，右键点击项目根目录
2. 选择 "Add Files to WordApp..."
3. 选择以下文件/目录：
   - `WordApp/Models/` 目录（包含所有 .swift 文件）
   - `WordApp/WordAppApp.swift`
   - `WordApp/ContentView.swift`
   - `WordApp/Info.plist`（如果使用自定义 Info.plist）
4. 确保选择 "Copy items if needed"（如果需要）
5. 确保选择 "Create groups"（不是 "Create folder references"）
6. 确保 "Add to targets: WordApp" 被选中
7. 点击 "Add"

### 4. 创建目录结构（Groups）

在 Xcode 项目导航器中创建以下 Groups（右键点击项目根目录 → "New Group"）：

- `Models/` - 数据模型（已存在，包含模型文件）
- `Views/` - 视图组件
- `ViewModels/` - 视图模型
- `Services/` - 服务层
- `Data/` - 数据相关文件

### 5. 添加 Swift Package Manager 依赖

1. 在 Xcode 中，选择项目文件（WordApp.xcodeproj）
2. 选择项目（不是 Target），点击 "Package Dependencies" 标签页
3. 点击 "+" 按钮
4. 输入 Package URL: `https://github.com/stephencelis/SQLite.swift`（注意：不要包含 .git 后缀）
5. 选择版本：最新稳定版（或指定版本，如 0.15.0）
6. 点击 "Add Package"
7. 在 "Add Package" 对话框中，选择 "SQLite" 产品（不是 "SQLite.swift"）
8. 确保 Target "WordApp" 被选中
9. 点击 "Add Package"
10. 等待包解析完成（可能需要一些时间）
11. 如果遇到 "Missing package product" 错误：
    - 确保网络连接正常
    - 尝试清理构建文件夹（Product → Clean Build Folder，或 Shift+⌘+K）
    - 重新解析包（File → Packages → Reset Package Caches）
    - 重新添加包依赖

### 6. 验证项目设置

1. 构建项目（⌘+B），确保没有编译错误
2. 运行项目（⌘+R），确保可以运行并显示界面
3. 检查所有文件都在正确的 Groups 中

## 项目结构

```
WordApp/
├── WordAppApp.swift          # App 入口
├── ContentView.swift         # 主内容视图
├── Models/                   # 数据模型
│   ├── AnyCodable.swift
│   ├── Word.swift
│   ├── Tag.swift
│   └── TagTypes.swift
├── Views/                    # 视图组件
├── ViewModels/               # 视图模型
├── Services/                 # 服务层
└── Data/                     # 数据相关文件
```

## 注意事项

- 确保所有 Swift 文件都添加到项目的 Target 中
- 确保 SQLite.swift 依赖正确添加并可以解析
- 如果模型文件有编译错误，检查导入语句（应包含 `import Foundation`）
- 项目应该可以成功编译和运行

