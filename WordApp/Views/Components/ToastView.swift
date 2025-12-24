//
//  ToastView.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-12-23.
//  全局 Toast 通知组件，提供非侵入式的消息提示
//

import SwiftUI

/// Toast 消息类型
public enum ToastType {
    case success
    case error
    case info
    
    /// 图标名称
    var icon: String {
        switch self {
        case .success:
            return "checkmark.circle.fill"
        case .error:
            return "xmark.circle.fill"
        case .info:
            return "info.circle.fill"
        }
    }
    
    /// 图标颜色
    var iconColor: Color {
        switch self {
        case .success:
            return .green
        case .error:
            return .red
        case .info:
            return .blue
        }
    }
}

/// Toast 视图组件
/// 胶囊形状的浮动通知，显示在屏幕底部中央
public struct ToastView: View {
    /// 消息内容
    let message: String
    
    /// Toast 类型
    let type: ToastType
    
    /// 是否显示
    @Binding var isPresenting: Bool
    
    /// 显示时长（秒）
    let duration: Double
    
    /// 动画状态
    @State private var isVisible: Bool = false
    @State private var hideTask: Task<Void, Never>?
    
    public init(
        message: String,
        type: ToastType,
        isPresenting: Binding<Bool>,
        duration: Double = 2.0
    ) {
        self.message = message
        self.type = type
        self._isPresenting = isPresenting
        self.duration = duration
    }
    
    public var body: some View {
        HStack(spacing: 12) {
            // 图标
            Image(systemName: type.icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(type.iconColor)
            
            // 消息文本
            Text(message)
                .font(.system(.body, design: .rounded))
                .foregroundColor(.primary)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .background(
            Capsule()
                .fill(.regularMaterial)
        )
        .shadow(
            color: .black.opacity(0.15),
            radius: 10,
            x: 0,
            y: 4
        )
        .offset(y: isVisible ? 0 : 50)
        .opacity(isVisible ? 1 : 0)
        .onAppear {
            // 进入动画：从底部滑入 + 淡入
            withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                isVisible = true
            }
            
            // 取消之前的隐藏任务
            hideTask?.cancel()
            
            // 自动隐藏：duration 秒后淡出 + 向下滑动
            hideTask = Task {
                try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
                await MainActor.run {
                    hide()
                }
            }
        }
        .onChange(of: isPresenting) { newValue in
            if !newValue && isVisible {
                // 如果外部设置为 false，立即执行退出动画
                hide()
            }
        }
        .onDisappear {
            hideTask?.cancel()
        }
    }
    
    /// 执行退出动画并隐藏
    private func hide() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            isVisible = false
        }
        // 等待动画完成后隐藏
        Task {
            try? await Task.sleep(nanoseconds: 300_000_000) // 0.3秒
            await MainActor.run {
                isPresenting = false
            }
        }
    }
}

/// Toast 修饰符
/// 将 Toast 添加到视图层次结构中
public struct ToastModifier: ViewModifier {
    /// 是否显示 Toast
    @Binding var isPresenting: Bool
    
    /// Toast 类型
    let type: ToastType
    
    /// 消息内容
    let message: String
    
    /// 显示时长（秒）
    let duration: Double
    
    public func body(content: Content) -> some View {
        ZStack {
            content
            
            // Toast 显示在底部中央
            if isPresenting {
                VStack {
                    Spacer()
                    
                    ToastView(
                        message: message,
                        type: type,
                        isPresenting: $isPresenting,
                        duration: duration
                    )
                    .padding(.bottom, 40)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .allowsHitTesting(false) // 允许点击穿透
            }
        }
    }
}

/// View 扩展：添加 Toast 功能
extension View {
    /// 显示 Toast 通知
    /// - Parameters:
    ///   - isPresenting: 控制 Toast 显示的绑定
    ///   - type: Toast 类型（success/error/info）
    ///   - message: 消息内容
    ///   - duration: 显示时长（秒），默认 2.0
    /// - Returns: 应用了 Toast 修饰符的视图
    public func toast(
        isPresenting: Binding<Bool>,
        type: ToastType,
        message: String,
        duration: Double = 2.0
    ) -> some View {
        modifier(ToastModifier(
            isPresenting: isPresenting,
            type: type,
            message: message,
            duration: duration
        ))
    }
}

// MARK: - Preview

#Preview {
    struct ToastPreview: View {
        @State private var showSuccess = false
        @State private var showError = false
        @State private var showInfo = false
        
        var body: some View {
            VStack(spacing: 20) {
                Button("显示成功 Toast") {
                    showSuccess = true
                }
                .buttonStyle(.borderedProminent)
                
                Button("显示错误 Toast") {
                    showError = true
                }
                .buttonStyle(.borderedProminent)
                .tint(.red)
                
                Button("显示信息 Toast") {
                    showInfo = true
                }
                .buttonStyle(.borderedProminent)
                .tint(.blue)
            }
            .frame(width: 800, height: 600)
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
            .toast(isPresenting: $showSuccess, type: .success, message: "保存成功！")
            .toast(isPresenting: $showError, type: .error, message: "操作失败，请重试")
            .toast(isPresenting: $showInfo, type: .info, message: "这是一条信息提示")
        }
    }
    
    return ToastPreview()
}

