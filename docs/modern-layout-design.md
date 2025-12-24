# 现代化布局设计规范

**版本：** 1.0.0  
**创建日期：** 2024-12-23  
**适用平台：** macOS 14.0+

## 概述

本文档描述了 WordApp 的现代化布局设计系统，基于 Apple Human Interface Guidelines，使用玻璃态效果（Glassmorphism）、Material 背景和响应式布局，提供原生 macOS 体验。

## 设计原则

### 1. Apple 设计美学
- **玻璃态效果**：使用 Material 背景实现毛玻璃效果
- **深度层次**：通过阴影和圆角创建视觉层次
- **响应式交互**：悬停效果和动画反馈
- **系统字体**：使用 `.rounded` 设计增强可读性

### 2. 组件化设计
- 每个功能模块独立封装为可复用组件
- 统一的样式和交互模式
- 易于维护和扩展

### 3. 响应式布局
- 使用 `LazyVGrid` 自适应不同屏幕尺寸
- 内容最大宽度限制（1000px）保持可读性
- 支持未来 iPad/iOS 适配

## 核心组件

### 1. GlassCardView（玻璃态卡片）

**位置：** `WordApp/Views/Components/GlassCardView.swift`

**用途：** 基础卡片容器，提供玻璃态效果

**特性：**
- Material 背景（`.regularMaterial`、`.thinMaterial`、`.thickMaterial`）
- 可自定义圆角（默认 16）
- 阴影效果（默认 5px 半径）
- 内边距（默认 20）

**使用示例：**
```swift
GlassCardView(material: .regularMaterial, cornerRadius: 18, padding: 20) {
    VStack(alignment: .leading, spacing: 12) {
        Text("标题")
            .font(.headline)
        Text("内容")
            .font(.body)
            .foregroundColor(.secondary)
    }
}
```

**参数说明：**
- `material`: Material 样式（`.regularMaterial` 默认）
- `cornerRadius`: 圆角半径（16 默认）
- `shadowRadius`: 阴影半径（5 默认）
- `shadowColor`: 阴影颜色（`.black.opacity(0.1)` 默认）
- `padding`: 内边距（20 默认）

### 2. HoverEffect（悬停效果）

**位置：** `WordApp/Views/Components/HoverEffect.swift`

**用途：** 为视图添加鼠标悬停交互效果

**特性：**
- 平滑缩放动画（默认 1.02 倍）
- 阴影增强效果
- Spring 动画（`response: 0.3, dampingFraction: 0.7`）

**使用示例：**
```swift
GlassCardView {
    Text("悬停我")
}
.hoverEffect(scale: 1.03, shadowRadius: 10)
```

**扩展方法：**
```swift
view.hoverEffect(scale: 1.02, shadowRadius: 8)
```

### 3. UserProfileHeader（用户资料头部）

**位置：** `WordApp/Views/Components/UserProfileHeader.swift`

**用途：** 展示用户头像、用户名和编辑按钮

**特性：**
- 大尺寸头像（80x80）带渐变边框
- 用户名和邮箱显示
- 编辑按钮

**使用示例：**
```swift
UserProfileHeader(
    userProfile: userProfile,
    onEditTap: {
        showProfileEdit = true
    }
)
```

### 4. StatisticsGrid（统计网格）

**位置：** `WordApp/Views/Components/StatisticsGrid.swift`

**用途：** 展示统计数据（2x2 网格）

**特性：**
- 4 个统计卡片：见过、学过、记住了、坚持天数
- SF Symbols 多色图标
- 大号数字（36pt，`.rounded` 设计）
- 响应式网格布局

**使用示例：**
```swift
StatisticsGrid(statistics: learningStatistics)
```

**StatisticCard 组件：**
- 图标：28pt，多色渐变
- 数值：36pt，粗体，`.rounded` 设计
- 标题：`.subheadline`，次要颜色

### 5. MenuGrid（功能菜单网格）

**位置：** `WordApp/Views/Components/MenuGrid.swift`

**用途：** 展示功能入口（3 列网格）

**特性：**
- 菜单卡片：图标 + 标题
- 图标：36pt，多色渐变，圆形背景
- 支持 NavigationLink 导航
- 悬停效果

**使用示例：**
```swift
MenuGrid(
    items: [
        MenuItem(
            title: "我的记录",
            icon: "clock.arrow.circlepath",
            color: .blue,
            action: { /* ... */ }
        ),
        // ...
    ],
    columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 3)
)
```

**MenuItem 数据模型：**
- `title`: 标题
- `icon`: SF Symbol 名称
- `color`: 主题颜色
- `action`: 点击操作

### 6. GlassTextField（玻璃态文本输入框）

**位置：** `WordApp/Views/Components/GlassTextField.swift`

**用途：** 所有文本输入框的基础组件，替代标准 `TextField`

**特性：**
- 玻璃态背景（`Material.ultraThinMaterial`）
- 聚焦时的蓝色发光环
- 自动清除按钮（文本不为空时显示）
- 悬停效果（轻微缩放）
- 支持可选的前置图标

**使用示例：**
```swift
// 基础用法
GlassTextField("占位符文本", text: $text)

// 带图标
GlassTextField("搜索单词...", text: $searchText, icon: "magnifyingglass")
GlassTextField("邮箱", text: $email, icon: "envelope")
```

**参数说明：**
- `placeholder`: 占位符文本
- `text`: 文本内容（双向绑定）
- `icon`: 可选的左侧图标（SF Symbol 名称）

**设计细节：**
- 圆角：`Theme.Layout.CornerRadius.large`（通常为 12-16）
- 聚焦时：蓝色发光环（`Theme.Colors.primary.opacity(0.6)`），2px 边框
- 悬停时：轻微缩放（`scale: 1.01`）
- 清除按钮：仅在文本不为空时显示，使用 `xmark.circle.fill` 图标

### 7. GlassDropdown（玻璃态下拉选择器）

**位置：** `WordApp/Views/Components/GlassDropdown.swift`

**用途：** 所有下拉选择器的基础组件，替代标准 `Picker`

**特性：**
- 玻璃态背景（触发器：`Material.regularMaterial`，菜单：`Material.ultraThinMaterial`）
- 点击外部区域自动关闭
- 选中标记（Checkmark）
- 悬停高亮效果
- 平滑的展开/收起动画（Spring 动画）

**使用示例：**
```swift
// 字符串选项
@State private var selectedFruit = "苹果"
let fruits = ["苹果", "香蕉", "橙子", "葡萄"]

GlassDropdown(options: fruits, selection: $selectedFruit)

// 枚举选项（需实现 CustomStringConvertible）
enum Option: String, CaseIterable, CustomStringConvertible {
    case option1 = "选项1"
    case option2 = "选项2"
    
    var description: String { rawValue }
}

@State private var selectedOption: Option = .option1
GlassDropdown(options: Option.allCases, selection: $selectedOption)
```

**参数说明：**
- `options`: 选项列表（必须符合 `Hashable` 和 `CustomStringConvertible`）
- `selection`: 当前选中的值（双向绑定）

**设计细节：**
- 触发器：圆角 `Theme.Layout.CornerRadius.medium`，悬停时显示主色边框
- 菜单：圆角 `Theme.Layout.CornerRadius.medium`，阴影 `radius: 12`
- 选项行：悬停时显示蓝色背景（`Color.blue.opacity(0.2)`）
- 选中标记：使用 `checkmark` 图标，主色
- 动画：Spring（`response: 0.3, dampingFraction: 0.7`）

### 8. ModernButtonStyle（现代化按钮样式）

**位置：** `WordApp/Views/Components/ModernButtonStyle.swift`

**用途：** 所有主要操作按钮的样式

**特性：**
- 渐变背景（从主色到半透明主色）
- 白色高光层（增加质感）
- 悬停和按下效果
- 阴影效果（随悬停增强）
- 支持可选图标

**使用示例：**
```swift
// 基础用法
Button("开始导入") {
    // 操作
}
.buttonStyle(ModernButtonStyle())

// 带图标
Button("开始导入") {
    // 操作
}
.buttonStyle(ModernButtonStyle(icon: "arrow.down.doc.fill"))

// 自定义颜色
Button("保存") {
    // 操作
}
.buttonStyle(ModernButtonStyle(color: .green, icon: "checkmark.circle.fill"))

Button("删除") {
    // 操作
}
.buttonStyle(ModernButtonStyle(color: .red, icon: "trash.fill"))
```

**参数说明：**
- `color`: 按钮颜色（默认 `.blue`）
- `icon`: 可选的图标名称（SF Symbol）

**颜色规范：**
- `.blue` - 主要操作（默认）
- `.green` - 成功/保存操作
- `.red` - 删除/危险操作
- `.indigo` - 次要操作

**设计细节：**
- 圆角：12pt
- 渐变：从 `color` 到 `color.opacity(0.8)`
- 高光层：白色边框（`Color.white.opacity(0.3)`），1px
- 文字颜色：白色（`.foregroundColor(.white)`）
- 悬停：缩放 `1.02`，阴影增强
- 按下：缩放 `0.96`

### 9. ToastView / .toast()（全局消息提示）

**位置：** `WordApp/Views/Components/ToastView.swift`

**用途：** 全局消息提示，替代 Alert 用于非关键消息

**特性：**
- 胶囊形状，显示在屏幕底部中央
- 从底部滑入动画
- 自动隐藏（可配置时长）
- 非侵入式（允许点击穿透）
- 玻璃态背景（`.regularMaterial`）

**使用示例：**
```swift
// 使用修饰符（推荐）
struct MyView: View {
    @State private var showSuccessToast = false
    @State private var showErrorToast = false
    @State private var showInfoToast = false
    
    var body: some View {
        VStack {
            Button("显示成功提示") {
                showSuccessToast = true
            }
            Button("显示错误提示") {
                showErrorToast = true
            }
            Button("显示信息提示") {
                showInfoToast = true
            }
        }
        .toast(isPresenting: $showSuccessToast, type: .success, message: "操作成功！")
        .toast(isPresenting: $showErrorToast, type: .error, message: "操作失败，请重试", duration: 3.0)
        .toast(isPresenting: $showInfoToast, type: .info, message: "这是一条信息提示")
    }
}

// 直接使用 ToastView（高级用法）
ToastView(
    message: "消息内容",
    type: .success,
    isPresenting: $showToast,
    duration: 2.0
)
```

**Toast 类型：**
- `.success` - 成功消息（绿色，`checkmark.circle.fill` 图标）
- `.error` - 错误消息（红色，`xmark.circle.fill` 图标）
- `.info` - 信息消息（蓝色，`info.circle.fill` 图标）

**参数说明：**
- `isPresenting`: 控制显示的绑定（双向）
- `type`: Toast 类型（`.success` / `.error` / `.info`）
- `message`: 消息内容
- `duration`: 显示时长（秒，默认 2.0）

**设计细节：**
- 形状：胶囊（`Capsule()`）
- 背景：`.regularMaterial`
- 阴影：`radius: 10, y: 4`
- 内边距：水平 20pt，垂直 14pt
- 图标：16pt，粗体
- 文字：`.body`，`.rounded` 设计
- 动画：进入（`response: 0.4, dampingFraction: 0.75`），退出（`response: 0.3, dampingFraction: 0.8`）

**使用场景：**
- ✅ 操作成功/失败提示
- ✅ 数据保存提示
- ✅ 非关键错误提示
- ❌ 关键错误（使用 Alert）
- ❌ 需要用户确认的操作（使用 Alert）

### 10. SkeletonModifier / .skeleton()（骨架屏）

**位置：** `WordApp/Views/Components/SkeletonView.swift`

**用途：** 加载状态骨架屏，`view.redacted(reason: .placeholder)` 的增强版

**特性：**
- 闪烁动画（从 leading 到 trailing）
- 使用 `Color.white.opacity(0.1)` 和 `Color.white.opacity(0.3)` 保持玻璃效果
- 连续动画：`withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false))`
- 圆角矩形占位符

**使用示例：**
```swift
// 使用修饰符
Text("内容")
    .skeleton(isLoading: isLoading, width: 200, height: 20)

// 使用 SkeletonText（推荐）
if isLoading {
    SkeletonText(width: 0.8, height: 16)
} else {
    Text("内容")
}

// 使用 SkeletonIcon
if isLoading {
    SkeletonIcon(size: 40)
} else {
    Image(systemName: "star.fill")
}
```

**参数说明：**
- `isLoading`: 是否显示骨架屏
- `width`: 骨架占位符的宽度（nil 表示使用原始宽度，SkeletonText 使用百分比 0.0-1.0）
- `height`: 骨架占位符的高度（SkeletonText/SkeletonIcon 使用固定值）

**设计细节：**
- 闪烁颜色：`Color.white.opacity(0.1)` 到 `Color.white.opacity(0.3)`
- 动画时长：1.5 秒
- 圆角：`Theme.Layout.CornerRadius.medium`（通常为 8）

**❌ 禁止使用：**
- `.redacted(reason: .placeholder)`（应使用 `.skeleton()`）

### 11. ConfettiView / CelebrationView（庆典效果）

**位置：** 
- `WordApp/Views/Components/ConfettiView.swift` - 纸屑效果
- `WordApp/Views/Components/CelebrationView.swift` - 完整庆典效果

**用途：** 庆典效果，用于成功完成学习目标等场景

**特性：**
- 纸屑效果（使用 SwiftUI Canvas 实现轻量级粒子系统）
- 动画图标（使用 TimelineView 实现弹跳和脉冲）
- 发光效果（GlassCardView 阴影增强）
- 自动触发和隐藏

**使用示例：**
```swift
// 使用 CelebrationView（推荐，包含完整效果）
CelebrationView(
    isActive: $showCelebration,
    title: "恭喜完成今日学习目标！",
    subtitle: "你已经掌握了 50 个新单词",
    iconName: "trophy.fill",
    iconColor: .yellow
)

// 直接使用 ConfettiView（高级用法）
ConfettiView(
    isActive: $showConfetti,
    colors: [Theme.Colors.primary, .purple, Theme.Colors.success],
    particleCount: 50,
    duration: 2.0
)
```

**参数说明：**
- `isActive`: 是否显示效果（双向绑定）
- `title`: 标题文本
- `subtitle`: 副标题文本（可选）
- `iconName`: 图标名称（SF Symbol，默认 "trophy.fill"）
- `iconColor`: 图标颜色（默认黄色）
- `colors`: 纸屑颜色列表（默认使用主题颜色：blue, purple, green）
- `particleCount`: 粒子数量（默认 50）
- `duration`: 动画时长（秒，默认 2.0）

**设计细节：**
- 纸屑：使用 Canvas 绘制，包含重力、旋转和生命周期管理
- 图标动画：弹跳（`sin(time * 2) * 0.1 + 1.0`）和脉冲（`sin(time * 3) * 0.15 + 1.0`）
- 发光：阴影随庆祝状态增强（`radius: 20`，`color: iconColor.opacity(0.3)`）

### 12. KeyboardFocusRing / .keyboardFocusRing()（键盘焦点环）

**位置：** `WordApp/Views/Components/KeyboardFocusRing.swift`

**用途：** macOS 键盘焦点环样式，用于键盘导航时的视觉反馈

**特性：**
- 使用主色和透明度（`color.opacity(0.6)`）
- 阴影效果（`color.opacity(0.3)`）
- 自动与 `@FocusState` 集成
- 符合 macOS 设计规范

**使用示例：**
```swift
// 使用修饰符
@FocusState private var isFocused: Bool

GlassCardView {
    Text("可聚焦的内容")
}
.keyboardFocusRing(isFocused: $isFocused)

// 自定义样式
.keyboardFocusRing(
    isFocused: $isFocused,
    color: .green,
    lineWidth: 3,
    cornerRadius: 20,
    shadowRadius: 12
)
```

**参数说明：**
- `isFocused`: 焦点状态绑定（`@FocusState`）
- `color`: 焦点环颜色（默认 `Theme.Colors.primary`）
- `lineWidth`: 焦点环宽度（默认 3）
- `cornerRadius`: 焦点环圆角半径（可选，nil 表示使用视图的圆角）
- `shadowRadius`: 阴影半径（默认 8）

**设计细节：**
- 边框颜色：`color.opacity(0.6)`
- 阴影颜色：`color.opacity(0.3)`
- 边框宽度：3px（默认）
- 阴影半径：8px（默认）

**❌ 禁止使用：**
- 硬编码焦点环样式（应使用 `.keyboardFocusRing()`）

### 13. StudyActivityChart（学习活动图表）

**位置：** `WordApp/Views/Components/StudyActivityChart.swift`

**用途：** Swift Charts 图表容器，专门适配 Glassmorphism 设计

**特性：**
- 使用 `GlassCardView` 作为容器
- `AreaMark` 和渐变填充（从主色到透明）
- `RuleMark` 在悬停时显示单词数量
- 透明背景以显示 Material 效果
- `.chartAnimate()` 加载动画
- 支持悬停交互（`onContinuousHover`）

**使用示例：**
```swift
// 从 DailyLearningRecord 创建
let records: [DailyLearningRecord] = // ... 获取数据
let dataPoints = records.toActivityDataPoints()

StudyActivityChart(
    dataPoints: dataPoints,
    title: "最近 7 天学习活动"
)

// 或直接使用数据点
let dataPoints = [
    StudyActivityDataPoint(date: Date(), wordCount: 25),
    StudyActivityDataPoint(date: Date().addingTimeInterval(86400), wordCount: 30),
    // ...
]

StudyActivityChart(dataPoints: dataPoints)
```

**参数说明：**
- `dataPoints`: 学习活动数据点列表
- `title`: 图表标题（默认 "学习活动"）

**设计细节：**
- 渐变：从 `Theme.Colors.primary.opacity(0.6)` 到 `Theme.Colors.primary.opacity(0.0)`
- 插值方法：`catmullRom`（平滑曲线）
- 背景：透明（`Color.clear`）
- 动画：使用 `.chartAnimate()` 实现平滑过渡
- 悬停：使用 `chartXSelection` 和 `onContinuousHover` 实现交互

**StudyActivityDataPoint 数据模型：**
- `id`: 唯一标识符
- `date`: 日期
- `wordCount`: 单词数量

### 14. EmptyStateView（空状态视图）

**位置：** `WordApp/Views/Components/EmptyStateView.swift`

**用途：** 空状态视图，使用 SF Symbols 组合和浮动动画创建优雅的空状态展示

**特性：**
- SF Symbols 组合（支持多种预设和自定义组合）
- 使用 `symbolRenderingMode(.hierarchical)` 实现多色效果
- 使用 `.phaseAnimator` 实现微妙的"浮动"动画
- 次要描述文本和可选的"行动号召"按钮
- 使用 `GlassCardView` 包装，透明度为 0.5 表示次要状态

**使用示例：**
```swift
// 基础用法（书本和太阳图标）
EmptyStateView(
    title: "开始你的学习之旅",
    description: "还没有任何单词数据，导入你的第一个词书开始学习吧！",
    actionTitle: "开始你的第一课",
    onAction: {
        // 操作
    },
    iconType: .booksWithSun
)

// 无操作按钮
EmptyStateView(
    title: "暂无单词",
    description: "当前词书中还没有单词，请先添加单词或导入词书。",
    iconType: .bookStack
)

// 自定义图标组合
EmptyStateView(
    title: "自定义图标示例",
    description: "这是一个使用自定义图标组合的空状态示例。",
    iconType: .custom(primary: "star.fill", secondary: "moon.fill")
)
```

**参数说明：**
- `title`: 主标题文本
- `description`: 次要描述文本
- `actionTitle`: 行动号召按钮标题（可选）
- `onAction`: 行动号召按钮操作（可选）
- `iconType`: 图标组合类型（默认 `.booksWithSun`）

**图标类型：**
- `.booksWithSun` - 书本和太阳（默认）
- `.bookStack` - 书堆
- `.emptyTray` - 空托盘
- `.magnifyingGlass` - 放大镜
- `.custom(primary:secondary:)` - 自定义图标组合

**设计细节：**
- 使用 `GlassCardView` 包装，透明度 0.5
- 图标使用渐变和 `.hierarchical` 模式
- 浮动动画使用 `.phaseAnimator`，持续时间 1.8-2.5 秒
- 按钮使用 `ModernButtonStyle`
- 圆角：20pt
- 内边距：40pt

**使用场景：**
- ✅ 替换简单的 "No Data" 文本
- ✅ 列表为空时的展示
- ✅ 搜索结果为空时的展示
- ✅ 需要引导用户操作的场景

## 布局结构

### 标准页面布局

```swift
NavigationStack {
    ZStack {
        // 1. 背景渐变
        backgroundGradient
        
        // 2. 主内容
        ScrollView {
            VStack(spacing: 32) {
                // 内容容器（响应式最大宽度）
                VStack(spacing: 32) {
                    // 3. 头部组件（可选）
                    UserProfileHeader(...)
                    
                    // 4. 统计/数据展示（可选）
                    StatisticsGrid(...)
                    
                    // 5. 功能菜单（可选）
                    menuGridSection
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 32)
                .frame(maxWidth: 1000) // 限制最大宽度
            }
        }
    }
    .navigationTitle("页面标题")
}
```

### 背景渐变

**标准背景渐变：**
```swift
LinearGradient(
    colors: [
        Color(NSColor.controlBackgroundColor),
        Color(NSColor.controlBackgroundColor).opacity(0.8),
        Color.blue.opacity(0.03),
        Color.purple.opacity(0.03)
    ],
    startPoint: .topLeading,
    endPoint: .bottomTrailing
)
.ignoresSafeArea()
```

## 颜色系统

### 主题颜色

- **蓝色** (`.blue`): 主要操作、信息展示
- **靛蓝** (`.indigo`): 次要功能
- **绿色** (`.green`): 成功状态、积极数据
- **橙色** (`.orange`): 警告、重要数据
- **红色** (`.red`): 错误、重要提醒

### 图标颜色渐变

```swift
LinearGradient(
    colors: [color, color.opacity(0.7)],
    startPoint: .topLeading,
    endPoint: .bottomTrailing
)
```

### 图标渲染模式

使用 `.symbolRenderingMode(.hierarchical)` 实现多色效果。

## 字体系统

### 标题字体

- **大标题**: `.system(.title, design: .rounded)` - 用户资料
- **标题 2**: `.system(.title2, design: .rounded)` - 章节标题
- **标题 3**: `.system(.title3, design: .rounded)` - 卡片标题

### 正文字体

- **正文**: `.system(.body)` - 主要内容
- **副标题**: `.system(.subheadline)` - 次要信息
- **小字**: `.system(.caption)` - 辅助信息

### 数字字体

- **大数字**: `.system(size: 36, weight: .bold, design: .rounded)` - 统计数据
- **中等数字**: `.system(size: 28, weight: .medium, design: .rounded)` - 次要数据

## 间距系统

### 标准间距

- **极小间距**: 4pt
- **小间距**: 8pt
- **中等间距**: 16pt
- **大间距**: 24pt
- **极大间距**: 32pt

### 布局间距

- **卡片间距**: 16pt
- **章节间距**: 32pt
- **内容内边距**: 24pt（水平），32pt（垂直）

## 圆角系统

- **小圆角**: 8pt
- **中等圆角**: 12pt
- **大圆角**: 16-18pt（卡片）
- **极大圆角**: 20pt（特殊卡片）

## 阴影系统

### 标准阴影

- **小阴影**: `radius: 5, x: 0, y: 2, color: .black.opacity(0.1)`
- **中等阴影**: `radius: 8, x: 0, y: 4, color: .black.opacity(0.15)`
- **大阴影**: `radius: 12, x: 0, y: 6, color: .black.opacity(0.2)`

### 悬停阴影

- **默认**: `radius: 8, x: 0, y: 4, color: .black.opacity(0.15)`
- **增强**: `radius: 12, x: 0, y: 6, color: .black.opacity(0.2)`

## 动画系统

### 悬停动画

```swift
.animation(.spring(response: 0.3, dampingFraction: 0.7), value: isHovered)
```

**参数：**
- `response: 0.3` - 动画响应时间
- `dampingFraction: 0.7` - 阻尼系数（0.7 提供平滑效果）

### 缩放效果

- **默认悬停**: `scale: 1.02`
- **卡片悬停**: `scale: 1.03-1.05`
- **按钮悬停**: `scale: 1.05`

## 响应式设计

### 网格列数

- **桌面（大屏）**: 3 列（功能菜单）
- **桌面（中屏）**: 2 列（统计数据）
- **平板（未来）**: 2-3 列（自适应）

### 最大宽度

- **内容容器**: 1000px（保持可读性）
- **卡片网格**: 自适应（使用 `LazyVGrid`）

## 最佳实践

### 1. 组件使用

✅ **推荐：**
- 使用 `GlassCardView` 作为所有卡片容器
- 使用 `.hoverEffect()` 为交互元素添加悬停效果
- 使用 `StatisticsGrid` 展示统计数据
- 使用 `MenuGrid` 展示功能入口
- 使用 `GlassTextField` 替代所有 `TextField`
- 使用 `GlassDropdown` 替代所有 `Picker`
- 使用 `ModernButtonStyle` 作为主要操作按钮样式
- 使用 `.toast()` 修饰符显示非关键消息提示
- 使用 `.skeleton()` 显示加载状态
- 使用 `CelebrationView` 显示成功庆祝效果
- 使用 `.keyboardFocusRing()` 为可聚焦元素添加焦点环
- 使用 `StudyActivityChart` 展示图表数据
- 使用 `EmptyStateView` 替换简单的 "No Data" 文本

❌ **避免：**
- 直接使用 `CardView`（旧组件）
- 直接使用标准 `TextField`（除非特殊原因）
- 直接使用标准 `Picker`（除非特殊原因）
- 使用标准 `.bordered` 按钮样式（除非次要操作）
- 使用 Alert 显示非关键消息（应使用 Toast）
- 使用 `.redacted(reason: .placeholder)` 显示加载状态（应使用 `.skeleton()`）
- 硬编码焦点环样式（应使用 `.keyboardFocusRing()`）
- 使用简单的 "No Data" 文本（应使用 `EmptyStateView`）
- 硬编码颜色和间距
- 不使用 Material 背景

### 2. 布局结构

✅ **推荐：**
- 使用 `ZStack` + `backgroundGradient` 创建背景
- 使用 `ScrollView` 包裹内容
- 使用 `frame(maxWidth: 1000)` 限制内容宽度
- 使用 `VStack(spacing: 32)` 创建章节间距

❌ **避免：**
- 扁平背景色
- 无限制的内容宽度
- 不一致的间距

### 3. 视觉层次

✅ **推荐：**
- 使用 `.rounded` 字体设计增强可读性
- 使用多色 SF Symbols（`.hierarchical` 模式）
- 使用渐变增强视觉吸引力
- 使用阴影创建深度

❌ **避免：**
- 单一颜色图标
- 扁平设计
- 无阴影效果

## 示例：完整页面

```swift
public struct ExampleView: View {
    @State private var statistics: LearningStatistics?
    
    public var body: some View {
        NavigationStack {
            ZStack {
                // 背景渐变
                backgroundGradient
                
                // 主内容
                ScrollView {
                    VStack(spacing: 32) {
                        VStack(spacing: 32) {
                            // 统计网格
                            StatisticsGrid(statistics: statistics)
                            
                            // 功能菜单
                            MenuGrid(
                                items: menuItems,
                                columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 3)
                            )
                        }
                        .padding(.horizontal, 24)
                        .padding(.vertical, 32)
                        .frame(maxWidth: 1000)
                    }
                }
            }
            .navigationTitle("示例页面")
        }
    }
    
    private var backgroundGradient: some View {
        LinearGradient(
            colors: [
                Color(NSColor.controlBackgroundColor),
                Color(NSColor.controlBackgroundColor).opacity(0.8),
                Color.blue.opacity(0.03),
                Color.purple.opacity(0.03)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
    
    private var menuItems: [MenuItem] {
        [
            MenuItem(title: "功能1", icon: "star.fill", color: .blue, action: {}),
            MenuItem(title: "功能2", icon: "heart.fill", color: .red, action: {})
        ]
    }
}
```

## 迁移指南

### 从旧布局迁移

1. **替换 CardView**
   ```swift
   // 旧代码
   CardView { ... }
   
   // 新代码
   GlassCardView { ... }
   ```

2. **添加悬停效果**
   ```swift
   // 新代码
   GlassCardView { ... }
       .hoverEffect()
   ```

3. **更新背景**
   ```swift
   // 旧代码
   .background(Theme.Colors.background)
   
   // 新代码
   ZStack {
       backgroundGradient
       // 内容
   }
   ```

4. **更新字体**
   ```swift
   // 旧代码
   .font(Theme.Fonts.headline)
   
   // 新代码
   .font(.system(.title2, design: .rounded))
   ```

5. **替换 TextField**
   ```swift
   // 旧代码
   TextField("占位符", text: $text)
       .textFieldStyle(.roundedBorder)
   
   // 新代码
   GlassTextField("占位符", text: $text)
   
   // 带图标
   GlassTextField("搜索...", text: $text, icon: "magnifyingglass")
   ```

6. **替换 Picker**
   ```swift
   // 旧代码
   Picker("选择", selection: $selected) {
       ForEach(options, id: \.self) { option in
           Text(option).tag(option)
       }
   }
   
   // 新代码
   GlassDropdown(options: options, selection: $selected)
   ```

7. **更新按钮样式**
   ```swift
   // 旧代码
   Button("保存") { }
       .buttonStyle(.borderedProminent)
   
   // 新代码
   Button("保存") { }
       .buttonStyle(ModernButtonStyle(icon: "checkmark.circle.fill"))
   ```

8. **添加 Toast 提示**
   ```swift
   // 旧代码
   .alert("成功", isPresented: $showAlert) {
       Button("确定") { }
   } message: {
       Text("操作成功")
   }
   
   // 新代码
   .toast(isPresenting: $showToast, type: .success, message: "操作成功！")
   ```

## 参考实现

- **MyView**: `WordApp/Views/MyView.swift` - 完整示例
- **组件目录**: `WordApp/Views/Components/` - 所有组件
  - `GlassCardView.swift` - 玻璃态卡片
  - `HoverEffect.swift` - 悬停效果
  - `UserProfileHeader.swift` - 用户资料头部
  - `StatisticsGrid.swift` - 统计网格
  - `MenuGrid.swift` - 功能菜单网格
  - `GlassTextField.swift` - 玻璃态文本输入框
  - `GlassDropdown.swift` - 玻璃态下拉选择器
  - `ModernButtonStyle.swift` - 现代化按钮样式
  - `ToastView.swift` - 全局消息提示
  - `SkeletonView.swift` - 骨架屏组件
  - `ConfettiView.swift` - 纸屑效果
  - `CelebrationView.swift` - 庆典效果
  - `KeyboardFocusRing.swift` - 键盘焦点环
  - `StudyActivityChart.swift` - 学习活动图表
  - `EmptyStateView.swift` - 空状态视图

## 更新日志

- **v1.3.0** (2024-12-23): 添加 EmptyStateView 组件规范
- **v1.2.0** (2024-12-23): 添加 SkeletonModifier、ConfettiView、CelebrationView、KeyboardFocusRing、StudyActivityChart 组件规范
- **v1.1.0** (2024-12-23): 添加 GlassTextField、GlassDropdown、ModernButtonStyle、ToastView 组件规范
- **v1.0.0** (2024-12-23): 初始版本，包含所有核心组件和设计规范

