//
//  EmptyStateView.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-12-23.
//  空状态视图组件，使用 SF Symbols 组合和浮动动画
//

import SwiftUI

/// 空状态视图组件
/// 使用 SF Symbols 组合、浮动动画和 GlassCardView 创建优雅的空状态展示
public struct EmptyStateView: View {
    /// 主标题
    let title: String
    
    /// 次要描述文本
    let description: String
    
    /// 行动号召按钮标题（可选）
    let actionTitle: String?
    
    /// 行动号召按钮操作（可选）
    let onAction: (() -> Void)?
    
    /// 图标组合类型
    let iconType: IconType
    
    /// 图标类型枚举
    public enum IconType {
        case booksWithSun      // 书本和太阳
        case bookStack         // 书堆
        case emptyTray         // 空托盘
        case magnifyingGlass   // 放大镜
        case custom(primary: String, secondary: String?) // 自定义图标组合
    }
    
    /// 初始化
    /// - Parameters:
    ///   - title: 主标题
    ///   - description: 次要描述文本
    ///   - actionTitle: 行动号召按钮标题（可选）
    ///   - onAction: 行动号召按钮操作（可选）
    ///   - iconType: 图标组合类型（默认 .booksWithSun）
    public init(
        title: String,
        description: String,
        actionTitle: String? = nil,
        onAction: (() -> Void)? = nil,
        iconType: IconType = .booksWithSun
    ) {
        self.title = title
        self.description = description
        self.actionTitle = actionTitle
        self.onAction = onAction
        self.iconType = iconType
    }
    
    public var body: some View {
        GlassCardView(
            material: .regularMaterial,
            cornerRadius: 20,
            padding: 40
        ) {
            VStack(spacing: 24) {
                // 图标组合（带浮动动画）
                iconComposition
                    .frame(height: 120)
                
                // 文本内容
                VStack(spacing: 12) {
                    Text(title)
                        .font(.system(.title2, design: .rounded))
                        .fontWeight(.semibold)
                        .foregroundColor(Theme.Colors.textPrimary)
                        .multilineTextAlignment(.center)
                    
                    Text(description)
                        .font(.system(.body, design: .rounded))
                        .foregroundColor(Theme.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                }
                
                // 行动号召按钮
                if let actionTitle = actionTitle, let onAction = onAction {
                    Button(action: onAction) {
                        Text(actionTitle)
                    }
                    .buttonStyle(ModernButtonStyle(icon: "arrow.right.circle.fill"))
                    .padding(.top, 8)
                }
            }
        }
        .opacity(0.5) // 次要状态透明度
    }
    
    /// 图标组合视图（带浮动动画）
    private var iconComposition: some View {
        ZStack {
            switch iconType {
            case .booksWithSun:
                booksWithSunIcons
            case .bookStack:
                bookStackIcons
            case .emptyTray:
                emptyTrayIcon
            case .magnifyingGlass:
                magnifyingGlassIcon
            case .custom(let primary, let secondary):
                customIcons(primary: primary, secondary: secondary)
            }
        }
    }
    
    /// 书本和太阳图标组合
    private var booksWithSunIcons: some View {
        ZStack {
            // 太阳图标（背景，较大）
            Image(systemName: "sun.max.fill")
                .font(.system(size: 64, weight: .bold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [
                            Color.yellow.opacity(0.8),
                            Color.orange.opacity(0.6)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .symbolRenderingMode(.hierarchical)
                .offset(y: -10)
                .phaseAnimator([0, 1, 0]) { content, phase in
                    content
                        .scaleEffect(0.9 + phase * 0.1)
                        .opacity(0.7 + phase * 0.3)
                } animation: { phase in
                    .easeInOut(duration: 2.0)
                        .delay(phase == 0 ? 0 : 0.1)
                }
            
            // 书本图标（前景，较小）
            Image(systemName: "books.vertical.fill")
                .font(.system(size: 48, weight: .semibold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [
                            Theme.Colors.primary,
                            Theme.Colors.primary.opacity(0.7)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .symbolRenderingMode(.hierarchical)
                .offset(y: 10)
                .phaseAnimator([0, 1, 0]) { content, phase in
                    content
                        .offset(y: 10 + phase * 8)
                        .scaleEffect(1.0 - phase * 0.05)
                } animation: { phase in
                    .easeInOut(duration: 1.8)
                        .delay(phase == 0 ? 0.2 : 0)
                }
        }
    }
    
    /// 书堆图标
    private var bookStackIcons: some View {
        Image(systemName: "books.vertical.fill")
            .font(.system(size: 64, weight: .bold))
            .foregroundStyle(
                LinearGradient(
                    colors: [
                        Theme.Colors.primary,
                        Theme.Colors.primary.opacity(0.7),
                        Color.purple.opacity(0.6)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .symbolRenderingMode(.hierarchical)
            .phaseAnimator([0, 1, 0]) { content, phase in
                content
                    .offset(y: phase * 6)
                    .rotationEffect(.degrees(phase * 3))
            } animation: { phase in
                .easeInOut(duration: 2.0)
            }
    }
    
    /// 空托盘图标
    private var emptyTrayIcon: some View {
        Image(systemName: "tray.fill")
            .font(.system(size: 64, weight: .bold))
            .foregroundStyle(
                LinearGradient(
                    colors: [
                        Theme.Colors.textSecondary,
                        Theme.Colors.textSecondary.opacity(0.6)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .symbolRenderingMode(.hierarchical)
            .phaseAnimator([0, 1, 0]) { content, phase in
                content
                    .scaleEffect(0.95 + phase * 0.1)
                    .opacity(0.6 + phase * 0.4)
            } animation: { phase in
                .easeInOut(duration: 2.5)
            }
    }
    
    /// 放大镜图标
    private var magnifyingGlassIcon: some View {
        Image(systemName: "magnifyingglass")
            .font(.system(size: 64, weight: .bold))
            .foregroundStyle(
                LinearGradient(
                    colors: [
                        Theme.Colors.primary,
                        Theme.Colors.primary.opacity(0.7)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .symbolRenderingMode(.hierarchical)
            .phaseAnimator([0, 1, 0]) { content, phase in
                content
                    .scaleEffect(0.9 + phase * 0.15)
                    .rotationEffect(.degrees(phase * 10))
            } animation: { phase in
                .easeInOut(duration: 2.2)
            }
    }
    
    /// 自定义图标组合
    private func customIcons(primary: String, secondary: String?) -> some View {
        ZStack {
            if let secondary = secondary {
                // 次要图标（背景）
                Image(systemName: secondary)
                    .font(.system(size: 64, weight: .bold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                Theme.Colors.textSecondary,
                                Theme.Colors.textSecondary.opacity(0.6)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .symbolRenderingMode(.hierarchical)
                    .offset(y: -10)
                    .phaseAnimator([0, 1, 0]) { content, phase in
                        content
                            .scaleEffect(0.9 + phase * 0.1)
                            .opacity(0.7 + phase * 0.3)
                    } animation: { phase in
                        .easeInOut(duration: 2.0)
                            .delay(phase == 0 ? 0 : 0.1)
                    }
            }
            
            // 主要图标（前景）
            Image(systemName: primary)
                .font(.system(size: secondary != nil ? 48 : 64, weight: .semibold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [
                            Theme.Colors.primary,
                            Theme.Colors.primary.opacity(0.7)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .symbolRenderingMode(.hierarchical)
                .offset(y: secondary != nil ? 10 : 0)
                .phaseAnimator([0, 1, 0]) { content, phase in
                    content
                        .offset(y: (secondary != nil ? 10 : 0) + phase * 8)
                        .scaleEffect(1.0 - phase * 0.05)
                } animation: { phase in
                    .easeInOut(duration: 1.8)
                        .delay(phase == 0 ? 0.2 : 0)
                }
        }
    }
}

/// 空状态视图预览
#Preview {
    struct PreviewWrapper: View {
        @State private var showAction = false
        
        var body: some View {
            ScrollView {
                VStack(spacing: 32) {
                    // 书本和太阳
                    EmptyStateView(
                        title: "开始你的学习之旅",
                        description: "还没有任何单词数据，导入你的第一个词书开始学习吧！",
                        actionTitle: "开始你的第一课",
                        onAction: { showAction = true },
                        iconType: .booksWithSun
                    )
                    
                    // 书堆
                    EmptyStateView(
                        title: "暂无单词",
                        description: "当前词书中还没有单词，请先添加单词或导入词书。",
                        iconType: .bookStack
                    )
                    
                    // 空托盘
                    EmptyStateView(
                        title: "未找到匹配的单词",
                        description: "尝试调整搜索条件或筛选选项，看看能否找到你想要的内容。",
                        actionTitle: "清除筛选",
                        onAction: { showAction = true },
                        iconType: .emptyTray
                    )
                    
                    // 放大镜
                    EmptyStateView(
                        title: "搜索无结果",
                        description: "没有找到匹配的单词，请尝试使用不同的关键词。",
                        iconType: .magnifyingGlass
                    )
                    
                    // 自定义图标
                    EmptyStateView(
                        title: "自定义图标示例",
                        description: "这是一个使用自定义图标组合的空状态示例。",
                        iconType: .custom(primary: "star.fill", secondary: "moon.fill")
                    )
                }
                .padding(40)
            }
            .frame(width: 1000, height: 800)
            .background(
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
            )
            .alert("操作触发", isPresented: $showAction) {
                Button("确定", role: .cancel) { }
            } message: {
                Text("这是一个示例操作")
            }
        }
    }
    
    return PreviewWrapper()
}

