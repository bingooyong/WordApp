//
//  CardView.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  通用卡片容器组件，支持自定义样式和内容
//

import SwiftUI

/// 卡片视图样式配置
public struct CardStyle {
    /// 圆角半径
    var cornerRadius: CGFloat
    /// 阴影半径
    var shadowRadius: CGFloat
    /// 阴影颜色
    var shadowColor: Color
    /// 内边距
    var padding: CGFloat
    /// 背景颜色
    var backgroundColor: Color?
    
    /// 默认样式
    public static let `default` = CardStyle(
        cornerRadius: 12,
        shadowRadius: 4,
        shadowColor: .black.opacity(0.1),
        padding: 16,
        backgroundColor: nil
    )
    
    /// 紧凑样式
    public static let compact = CardStyle(
        cornerRadius: 8,
        shadowRadius: 2,
        shadowColor: .black.opacity(0.05),
        padding: 12,
        backgroundColor: nil
    )
    
    /// 大圆角样式
    public static let rounded = CardStyle(
        cornerRadius: 20,
        shadowRadius: 6,
        shadowColor: .black.opacity(0.15),
        padding: 20,
        backgroundColor: nil
    )
}

/// 通用卡片容器组件
/// 提供统一的卡片样式，支持自定义内容和样式配置
public struct CardView<Content: View>: View {
    /// 卡片内容
    let content: Content
    
    /// 卡片样式
    let style: CardStyle
    
    /// 初始化
    /// - Parameters:
    ///   - style: 卡片样式（默认使用 .default）
    ///   - content: 卡片内容视图构建器
    public init(
        style: CardStyle = .default,
        @ViewBuilder content: () -> Content
    ) {
        self.style = style
        self.content = content()
    }
    
    public var body: some View {
        content
            .padding(style.padding)
            .background(
                RoundedRectangle(cornerRadius: style.cornerRadius)
                    .fill(style.backgroundColor ?? Color(NSColor.controlBackgroundColor))
            )
            .shadow(
                color: style.shadowColor,
                radius: style.shadowRadius,
                x: 0,
                y: style.shadowRadius / 2
            )
    }
}

/// 卡片视图预览
#Preview {
    VStack(spacing: 20) {
        // 默认样式
        CardView {
            VStack(alignment: .leading, spacing: 8) {
                Text("默认样式卡片")
                    .font(.headline)
                Text("这是一个使用默认样式的卡片组件")
                    .font(.body)
                    .foregroundColor(.secondary)
            }
        }
        
        // 紧凑样式
        CardView(style: .compact) {
            HStack {
                Text("紧凑样式")
                    .font(.subheadline)
                Spacer()
                Text("更小的内边距和圆角")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        
        // 大圆角样式
        CardView(style: .rounded) {
            VStack(alignment: .leading, spacing: 12) {
                Text("大圆角样式")
                    .font(.title2)
                    .fontWeight(.semibold)
                Text("使用更大的圆角半径，适合突出显示重要内容")
                    .font(.body)
                    .foregroundColor(.secondary)
            }
        }
        
        // 自定义样式
        CardView(
            style: CardStyle(
                cornerRadius: 16,
                shadowRadius: 8,
                shadowColor: .blue.opacity(0.2),
                padding: 24,
                backgroundColor: Color(NSColor.controlBackgroundColor)
            )
        ) {
            Text("自定义样式卡片")
                .font(.title3)
                .fontWeight(.bold)
        }
    }
    .padding()
    .frame(width: 500, height: 600)
}

