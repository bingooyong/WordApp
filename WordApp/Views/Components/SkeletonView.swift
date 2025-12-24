//
//  SkeletonView.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-12-23.
//  骨架屏组件，用于加载状态的占位效果
//

import SwiftUI

/// 骨架屏视图修饰符
/// 当 isLoading 为 true 时，将内容替换为闪烁的骨架占位符
public struct SkeletonModifier: ViewModifier {
    /// 是否显示骨架屏
    let isLoading: Bool
    
    /// 骨架占位符的宽度（相对于原始内容）
    let width: CGFloat?
    
    /// 骨架占位符的高度
    let height: CGFloat?
    
    /// 闪烁动画状态
    @State private var shimmerOffset: CGFloat = -1
    
    /// 初始化
    /// - Parameters:
    ///   - isLoading: 是否显示骨架屏
    ///   - width: 骨架占位符的宽度（nil 表示使用原始宽度）
    ///   - height: 骨架占位符的高度（nil 表示使用原始高度）
    public init(isLoading: Bool, width: CGFloat? = nil, height: CGFloat? = nil) {
        self.isLoading = isLoading
        self.width = width
        self.height = height
    }
    
    public func body(content: Content) -> some View {
        Group {
            if isLoading {
                skeletonView
            } else {
                content
            }
        }
        .onAppear {
            if isLoading {
                startShimmerAnimation()
            }
        }
        .onChange(of: isLoading) { newValue in
            if newValue {
                startShimmerAnimation()
            } else {
                stopShimmerAnimation()
            }
        }
    }
    
    /// 骨架占位符视图
    private var skeletonView: some View {
        RoundedRectangle(cornerRadius: Theme.Layout.CornerRadius.medium)
            .fill(
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.1),
                        Color.white.opacity(0.3),
                        Color.white.opacity(0.1)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .overlay(
                // 闪烁效果层
                GeometryReader { geometry in
                    LinearGradient(
                        colors: [
                            Color.clear,
                            Color.white.opacity(0.3),
                            Color.clear
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: geometry.size.width * 0.5)
                    .offset(x: shimmerOffset * geometry.size.width)
                }
            )
            .frame(width: width, height: height)
            .clipped()
    }
    
    /// 开始闪烁动画
    private func startShimmerAnimation() {
        shimmerOffset = -1
        withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
            shimmerOffset = 2
        }
    }
    
    /// 停止闪烁动画
    private func stopShimmerAnimation() {
        withAnimation {
            shimmerOffset = -1
        }
    }
}

/// 骨架文本视图
/// 用于替换文本内容的骨架占位符
public struct SkeletonText: View {
    /// 宽度（相对于父视图的百分比，0.0 到 1.0）
    let width: CGFloat
    
    /// 高度（固定值）
    let height: CGFloat
    
    /// 圆角半径
    let cornerRadius: CGFloat
    
    /// 初始化
    /// - Parameters:
    ///   - width: 宽度（相对于父视图的百分比，默认 0.8）
    ///   - height: 高度（默认 16）
    ///   - cornerRadius: 圆角半径（默认 8）
    public init(width: CGFloat = 0.8, height: CGFloat = 16, cornerRadius: CGFloat = 8) {
        self.width = width
        self.height = height
        self.cornerRadius = cornerRadius
    }
    
    /// 闪烁动画状态
    @State private var shimmerOffset: CGFloat = -1
    
    public var body: some View {
        GeometryReader { geometry in
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.1),
                            Color.white.opacity(0.3),
                            Color.white.opacity(0.1)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .overlay(
                    // 闪烁效果层
                    LinearGradient(
                        colors: [
                            Color.clear,
                            Color.white.opacity(0.4),
                            Color.clear
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: geometry.size.width * 0.4)
                    .offset(x: shimmerOffset * geometry.size.width)
                )
                .frame(width: geometry.size.width * width, height: height)
                .clipped()
        }
        .frame(height: height)
        .onAppear {
            startShimmerAnimation()
        }
    }
    
    /// 开始闪烁动画
    private func startShimmerAnimation() {
        shimmerOffset = -1
        withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
            shimmerOffset = 2
        }
    }
}

/// 骨架图标视图
/// 用于替换图标内容的骨架占位符
public struct SkeletonIcon: View {
    /// 尺寸
    let size: CGFloat
    
    /// 圆角半径
    let cornerRadius: CGFloat
    
    /// 初始化
    /// - Parameters:
    ///   - size: 尺寸（默认 24）
    ///   - cornerRadius: 圆角半径（默认 8）
    public init(size: CGFloat = 24, cornerRadius: CGFloat = 8) {
        self.size = size
        self.cornerRadius = cornerRadius
    }
    
    /// 闪烁动画状态
    @State private var shimmerOffset: CGFloat = -1
    
    public var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.1),
                        Color.white.opacity(0.3),
                        Color.white.opacity(0.1)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .overlay(
                // 闪烁效果层
                GeometryReader { geometry in
                    LinearGradient(
                        colors: [
                            Color.clear,
                            Color.white.opacity(0.4),
                            Color.clear
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: geometry.size.width * 0.4)
                    .offset(x: shimmerOffset * geometry.size.width)
                }
            )
            .frame(width: size, height: size)
            .clipped()
            .onAppear {
                startShimmerAnimation()
            }
    }
    
    /// 开始闪烁动画
    private func startShimmerAnimation() {
        shimmerOffset = -1
        withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
            shimmerOffset = 2
        }
    }
}

/// View 扩展：添加骨架屏功能
extension View {
    /// 应用骨架屏效果
    /// - Parameters:
    ///   - isLoading: 是否显示骨架屏
    ///   - width: 骨架占位符的宽度（nil 表示使用原始宽度）
    ///   - height: 骨架占位符的高度（nil 表示使用原始高度）
    /// - Returns: 应用了骨架屏效果的视图
    public func skeleton(isLoading: Bool, width: CGFloat? = nil, height: CGFloat? = nil) -> some View {
        modifier(SkeletonModifier(isLoading: isLoading, width: width, height: height))
    }
}

/// 骨架屏预览
#Preview {
    struct PreviewWrapper: View {
        @State private var isLoading = true
        
        var body: some View {
            VStack(spacing: Theme.Layout.Spacing.large) {
                // 切换按钮
                Button(isLoading ? "停止加载" : "开始加载") {
                    isLoading.toggle()
                }
                .buttonStyle(ModernButtonStyle())
                
                // 示例 1: 文本骨架
                GlassCardView {
                    VStack(alignment: .leading, spacing: Theme.Layout.Spacing.medium) {
                        if isLoading {
                            SkeletonText(width: 0.9, height: 20)
                            SkeletonText(width: 0.7, height: 16)
                            SkeletonText(width: 0.8, height: 16)
                        } else {
                            Text("标题文本")
                                .font(.title)
                                .fontWeight(.bold)
                            Text("这是副标题文本")
                                .font(.body)
                            Text("这是正文内容")
                                .font(.body)
                        }
                    }
                }
                
                // 示例 2: 图标和文本组合骨架
                GlassCardView {
                    HStack(spacing: Theme.Layout.Spacing.medium) {
                        if isLoading {
                            SkeletonIcon(size: 40)
                            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.small) {
                                SkeletonText(width: 0.8, height: 18)
                                SkeletonText(width: 0.6, height: 14)
                            }
                        } else {
                            Image(systemName: "star.fill")
                                .font(.system(size: 40))
                                .foregroundColor(.yellow)
                            VStack(alignment: .leading, spacing: Theme.Layout.Spacing.small) {
                                Text("功能标题")
                                    .font(.headline)
                                Text("功能描述")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
                
                // 示例 3: 列表骨架
                GlassCardView {
                    VStack(spacing: Theme.Layout.Spacing.medium) {
                        ForEach(0..<3) { _ in
                            HStack(spacing: Theme.Layout.Spacing.medium) {
                                if isLoading {
                                    SkeletonIcon(size: 32)
                                    SkeletonText(width: 0.7, height: 16)
                                    Spacer()
                                    SkeletonText(width: 0.2, height: 14)
                                } else {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.green)
                                    Text("列表项")
                                    Spacer()
                                    Text("值")
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    }
                }
            }
            .padding(Theme.Layout.Padding.large)
            .frame(width: 600, height: 800)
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
        }
    }
    
    return PreviewWrapper()
}

