//
//  CelebrationView.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-12-23.
//  成功庆祝效果组件，包含纸屑效果和动画图标
//

import SwiftUI

/// 庆祝效果视图
/// 包含纸屑效果、动画图标和发光效果
public struct CelebrationView: View {
    /// 是否显示庆祝效果
    @Binding var isActive: Bool
    
    /// 标题文本
    let title: String
    
    /// 副标题文本（可选）
    let subtitle: String?
    
    /// 图标名称（SF Symbol）
    let iconName: String
    
    /// 图标颜色
    let iconColor: Color
    
    /// 纸屑效果
    @State private var showConfetti = false
    
    /// 初始化
    /// - Parameters:
    ///   - isActive: 是否显示庆祝效果（双向绑定）
    ///   - title: 标题文本
    ///   - subtitle: 副标题文本（可选）
    ///   - iconName: 图标名称（SF Symbol，默认 "trophy.fill"）
    ///   - iconColor: 图标颜色（默认黄色渐变）
    public init(
        isActive: Binding<Bool>,
        title: String,
        subtitle: String? = nil,
        iconName: String = "trophy.fill",
        iconColor: Color = .yellow
    ) {
        self._isActive = isActive
        self.title = title
        self.subtitle = subtitle
        self.iconName = iconName
        self.iconColor = iconColor
    }
    
    public var body: some View {
        ZStack {
            // 纸屑效果（背景层）
            if showConfetti {
                ConfettiView(isActive: $showConfetti)
                    .allowsHitTesting(false)
            }
            
            // 主要内容卡片
            GlassCardView(
                material: .regularMaterial,
                cornerRadius: 24,
                padding: 40
            ) {
                VStack(spacing: Theme.Layout.Spacing.large) {
                    // 动画图标
                    animatedIcon
                    
                    // 标题
                    Text(title)
                        .font(.system(.title, design: .rounded))
                        .fontWeight(.bold)
                        .foregroundColor(Theme.Colors.textPrimary)
                        .multilineTextAlignment(.center)
                    
                    // 副标题（如果有）
                    if let subtitle = subtitle {
                        Text(subtitle)
                            .font(.system(.body, design: .rounded))
                            .foregroundColor(Theme.Colors.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                }
            }
            .shadow(
                color: showConfetti ? iconColor.opacity(0.3) : Theme.Colors.shadow,
                radius: showConfetti ? 20 : 5,
                x: 0,
                y: showConfetti ? 10 : 2
            )
            .scaleEffect(showConfetti ? 1.05 : 1.0)
            .animation(.spring(response: 0.5, dampingFraction: 0.7), value: showConfetti)
        }
        .onChange(of: isActive) { newValue in
            if newValue {
                triggerCelebration()
            } else {
                resetCelebration()
            }
        }
        .onAppear {
            if isActive {
                triggerCelebration()
            }
        }
    }
    
    /// 动画图标
    private var animatedIcon: some View {
        // 使用 TimelineView 创建弹跳和脉冲动画（SwiftUI 5.0+ 可以使用 phaseAnimator）
        TimelineView(.periodic(from: .now, by: 0.1)) { timeline in
            let time = timeline.date.timeIntervalSince1970
            let bouncePhase = sin(time * 2) * 0.1 + 1.0 // 弹跳：0.9 到 1.1
            let pulsePhase = sin(time * 3) * 0.15 + 1.0 // 脉冲：0.85 到 1.15
            
            Image(systemName: iconName)
                .font(.system(size: 64, weight: .bold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [
                            iconColor,
                            iconColor.opacity(0.7)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .symbolRenderingMode(.hierarchical)
                .scaleEffect(bouncePhase * pulsePhase)
                .rotationEffect(.degrees(sin(time * 1.5) * 5)) // 轻微旋转
                .shadow(
                    color: iconColor.opacity(0.5),
                    radius: 15,
                    x: 0,
                    y: 5
                )
        }
    }
    
    /// 触发庆祝效果
    private func triggerCelebration() {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
            showConfetti = true
        }
        
        // 2.5 秒后自动关闭纸屑效果
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            withAnimation {
                showConfetti = false
            }
        }
    }
    
    /// 重置庆祝效果
    private func resetCelebration() {
        showConfetti = false
    }
}

/// 庆祝效果预览
#Preview {
    struct PreviewWrapper: View {
        @State private var showCelebration = false
        
        var body: some View {
            ZStack {
                // 背景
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
                
                VStack(spacing: 20) {
                    Button("触发庆祝效果") {
                        showCelebration = true
                    }
                    .buttonStyle(ModernButtonStyle())
                    
                    if showCelebration {
                        CelebrationView(
                            isActive: $showCelebration,
                            title: "恭喜完成今日学习目标！",
                            subtitle: "你已经掌握了 50 个新单词",
                            iconName: "trophy.fill",
                            iconColor: .yellow
                        )
                        .transition(.scale.combined(with: .opacity))
                    }
                }
            }
            .frame(width: 800, height: 600)
        }
    }
    
    return PreviewWrapper()
}

