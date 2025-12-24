//
//  KeyboardFocusRing.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-12-23.
//  macOS 键盘焦点环样式组件
//

import SwiftUI

/// 键盘焦点环修饰符
/// 为视图添加 macOS 风格的焦点环样式
public struct KeyboardFocusRing: ViewModifier {
    /// 是否获得焦点
    @FocusState.Binding var isFocused: Bool
    
    /// 焦点环颜色（默认使用主题主色）
    let color: Color
    
    /// 焦点环宽度（默认 3）
    let lineWidth: CGFloat
    
    /// 焦点环圆角半径（可选，nil 表示使用视图的圆角）
    let cornerRadius: CGFloat?
    
    /// 阴影半径（默认 8）
    let shadowRadius: CGFloat
    
    /// 初始化
    /// - Parameters:
    ///   - isFocused: 焦点状态绑定
    ///   - color: 焦点环颜色（默认 Theme.Colors.primary）
    ///   - lineWidth: 焦点环宽度（默认 3）
    ///   - cornerRadius: 焦点环圆角半径（可选）
    ///   - shadowRadius: 阴影半径（默认 8）
    public init(
        isFocused: FocusState<Bool>.Binding,
        color: Color = Theme.Colors.primary,
        lineWidth: CGFloat = 3,
        cornerRadius: CGFloat? = nil,
        shadowRadius: CGFloat = 8
    ) {
        self._isFocused = isFocused
        self.color = color
        self.lineWidth = lineWidth
        self.cornerRadius = cornerRadius
        self.shadowRadius = shadowRadius
    }
    
    public func body(content: Content) -> some View {
        content
            .overlay(
                Group {
                    if isFocused {
                        RoundedRectangle(cornerRadius: cornerRadius ?? Theme.Layout.CornerRadius.medium)
                            .stroke(color.opacity(0.6), lineWidth: lineWidth)
                            .shadow(
                                color: color.opacity(0.3),
                                radius: shadowRadius,
                                x: 0,
                                y: shadowRadius / 2
                            )
                    }
                }
            )
            .focused($isFocused)
    }
}

/// View 扩展：添加键盘焦点环
extension View {
    /// 添加键盘焦点环样式
    /// - Parameters:
    ///   - isFocused: 焦点状态绑定
    ///   - color: 焦点环颜色（默认 Theme.Colors.primary）
    ///   - lineWidth: 焦点环宽度（默认 3）
    ///   - cornerRadius: 焦点环圆角半径（可选）
    ///   - shadowRadius: 阴影半径（默认 8）
    /// - Returns: 应用了焦点环样式的视图
    public func keyboardFocusRing(
        isFocused: FocusState<Bool>.Binding,
        color: Color = Theme.Colors.primary,
        lineWidth: CGFloat = 3,
        cornerRadius: CGFloat? = nil,
        shadowRadius: CGFloat = 8
    ) -> some View {
        modifier(KeyboardFocusRing(
            isFocused: isFocused,
            color: color,
            lineWidth: lineWidth,
            cornerRadius: cornerRadius,
            shadowRadius: shadowRadius
        ))
    }
}

/// 键盘焦点环预览
#Preview {
    struct PreviewWrapper: View {
        @FocusState private var isFocused1: Bool
        @FocusState private var isFocused2: Bool
        @FocusState private var isFocused3: Bool
        
        var body: some View {
            VStack(spacing: 20) {
                // 示例 1: 按钮焦点环
                Button("点击我获得焦点") {
                    isFocused1 = true
                }
                .buttonStyle(.borderedProminent)
                .keyboardFocusRing(isFocused: $isFocused1)
                
                // 示例 2: 卡片焦点环
                GlassCardView {
                    Text("可聚焦的卡片")
                        .font(.headline)
                }
                .keyboardFocusRing(isFocused: $isFocused2)
                .onTapGesture {
                    isFocused2 = true
                }
                
                // 示例 3: 自定义颜色和圆角
                GlassCardView(cornerRadius: 20) {
                    Text("自定义焦点环")
                        .font(.headline)
                }
                .keyboardFocusRing(
                    isFocused: $isFocused3,
                    color: .green,
                    cornerRadius: 20,
                    shadowRadius: 12
                )
                .onTapGesture {
                    isFocused3 = true
                }
            }
            .padding(40)
            .frame(width: 600, height: 400)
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

