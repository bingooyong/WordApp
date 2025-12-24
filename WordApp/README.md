# WordApp - MBA 考研英语背单词 App

macOS 本地背单词 App，支持历年真题词汇导入、遗忘曲线复习、熟练掌握标记和易忘词自动沉淀。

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

## 项目设置

请参考 `PROJECT_SETUP.md` 了解如何在 Xcode 中创建和配置项目。

## 依赖

- **SQLite.swift**: SQLite 数据库操作库
  - Package URL: `https://github.com/stephencelis/SQLite.swift`
  - 版本: 0.15.0 或更高

## 系统要求

- macOS 14.0 或更高版本
- Xcode 15.0 或更高版本
- Swift 5.9 或更高版本

## 开发状态

✅ **v1.0.0 版本已完成** - 所有主要功能已实现并测试通过。

## 📚 参考文档

### v1.0.0 版本参考文档

开发新功能或新版本时，**强烈建议先阅读**以下文档：

- [项目实现总结](../../docs/v1.0.0-reference/PROJECT_IMPLEMENTATION_SUMMARY.md) ⭐⭐⭐
  - 所有已实现的数据模型（18 个）
  - 所有已实现的服务层（26 个）
  - 所有已实现的 UI 视图（30+ 个）
  - 数据库 Schema 详细说明

- [设计文档总结](../../docs/v1.0.0-reference/DESIGN_DOCUMENTATION_SUMMARY.md) ⭐⭐⭐
  - 架构设计原则（MVVM + Repository）
  - 关键设计决策
  - 算法设计（SM-2、Leitner、易忘词识别）

- [下个版本开发设置指南](../../docs/v1.0.0-reference/NEXT_VERSION_SETUP_GUIDE.md) ⭐⭐
  - 新版本开发流程
  - 关键信息速查
  - 常见问题解答

- [版本信息](../../docs/v1.0.0-reference/VERSION_INFO.md) ⭐⭐
  - 版本概述和技术栈
  - 核心功能模块
  - 已知限制

> 📖 **完整文档**：更多文档请查看 [docs/v1.0.0-reference/](../../docs/v1.0.0-reference/) 目录

## 🔗 相关文档

- [项目 README](../../README.md) - 项目概述和使用指南
- [技术架构文档](../../docs/ARCHITECTURE.md) - 系统架构、API 文档、数据库设计
- [开发指南](../../docs/DEVELOPMENT.md) - 环境设置、构建说明、开发规范

