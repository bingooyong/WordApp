//
//  GlassCardView.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-12-23.
//  玻璃态卡片组件，使用 Material 效果实现现代化的毛玻璃效果
//

import SwiftUI

/// 玻璃态卡片组件
/// 使用 Material 效果实现现代化的毛玻璃效果，符合 macOS 设计规范
public struct GlassCardView<Content: View>: View {
    /// 卡片内容
    let content: Content
    
    /// Material 样式
    let material: Material
    
    /// 圆角半径
    let cornerRadius: CGFloat
    
    /// 阴影配置
    let shadowRadius: CGFloat
    let shadowColor: Color
    
    /// 内边距
    let padding: CGFloat
    
    /// 初始化
    /// - Parameters:
    ///   - material: Material 样式（默认 .regularMaterial）
    ///   - cornerRadius: 圆角半径（默认 16）
    ///   - shadowRadius: 阴影半径（默认 5）
    ///   - shadowColor: 阴影颜色（默认黑色 10% 透明度）
    ///   - padding: 内边距（默认 20）
    ///   - content: 卡片内容视图构建器
    public init(
        material: Material = .regularMaterial,
        cornerRadius: CGFloat = 16,
        shadowRadius: CGFloat = 5,
        shadowColor: Color = .black.opacity(0.1),
        padding: CGFloat = 20,
        @ViewBuilder content: () -> Content
    ) {
        self.content = content()
        self.material = material
        self.cornerRadius = cornerRadius
        self.shadowRadius = shadowRadius
        self.shadowColor = shadowColor
        self.padding = padding
    }
    
    public var body: some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(material)
            )
            .shadow(
                color: shadowColor,
                radius: shadowRadius,
                x: 0,
                y: 2
            )
    }
}

/// 玻璃态卡片预览
#Preview {
    VStack(spacing: 20) {
        GlassCardView {
            VStack(alignment: .leading, spacing: 8) {
                Text("默认样式")
                    .font(.headline)
                Text("使用 .regularMaterial 效果")
                    .font(.body)
                    .foregroundColor(.secondary)
            }
        }
        
        GlassCardView(material: .thinMaterial) {
            VStack(alignment: .leading, spacing: 8) {
                Text("薄材质")
                    .font(.headline)
                Text("使用 .thinMaterial 效果")
                    .font(.body)
                    .foregroundColor(.secondary)
            }
        }
        
        GlassCardView(material: .thickMaterial, cornerRadius: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Text("厚材质")
                    .font(.headline)
                Text("使用 .thickMaterial 效果，更大的圆角")
                    .font(.body)
                    .foregroundColor(.secondary)
            }
        }
    }
    .padding()
    .frame(width: 500, height: 600)
    .background(
        LinearGradient(
            colors: [.blue.opacity(0.1), .purple.opacity(0.1)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    )
}

