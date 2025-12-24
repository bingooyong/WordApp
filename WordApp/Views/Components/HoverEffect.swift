//
//  HoverEffect.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-12-23.
//  悬停效果修饰符，为 macOS 视图添加鼠标悬停交互效果
//

import SwiftUI

/// 悬停效果修饰符
/// 为视图添加鼠标悬停时的缩放和阴影效果
struct HoverEffect: ViewModifier {
    /// 悬停状态
    @State private var isHovered = false
    
    /// 缩放比例（悬停时）
    let scale: CGFloat
    
    /// 阴影半径（悬停时）
    let shadowRadius: CGFloat
    
    /// 初始化
    /// - Parameters:
    ///   - scale: 悬停时的缩放比例（默认 1.02）
    ///   - shadowRadius: 悬停时的阴影半径（默认 8）
    init(scale: CGFloat = 1.02, shadowRadius: CGFloat = 8) {
        self.scale = scale
        self.shadowRadius = shadowRadius
    }
    
    func body(content: Content) -> some View {
        content
            .scaleEffect(isHovered ? scale : 1.0)
            .shadow(
                color: isHovered ? .black.opacity(0.15) : .black.opacity(0.1),
                radius: isHovered ? shadowRadius : 5,
                x: 0,
                y: isHovered ? 4 : 2
            )
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isHovered)
            .onHover { hovering in
                isHovered = hovering
            }
    }
}

/// View 扩展：添加悬停效果
extension View {
    /// 添加悬停效果
    /// - Parameters:
    ///   - scale: 悬停时的缩放比例（默认 1.02）
    ///   - shadowRadius: 悬停时的阴影半径（默认 8）
    /// - Returns: 应用了悬停效果的视图
    public func hoverEffect(scale: CGFloat = 1.02, shadowRadius: CGFloat = 8) -> some View {
        modifier(HoverEffect(scale: scale, shadowRadius: shadowRadius))
    }
}

/// 悬停效果预览
#Preview {
    HStack(spacing: 20) {
        GlassCardView {
            VStack(spacing: 8) {
                Image(systemName: "book.fill")
                    .font(.system(size: 32))
                    .foregroundColor(.blue)
                Text("悬停我")
                    .font(.headline)
            }
        }
        .hoverEffect()
        
        GlassCardView {
            VStack(spacing: 8) {
                Image(systemName: "calendar")
                    .font(.system(size: 32))
                    .foregroundColor(.green)
                Text("悬停我")
                    .font(.headline)
            }
        }
        .hoverEffect(scale: 1.05, shadowRadius: 10)
    }
    .padding()
    .frame(width: 400, height: 300)
    .background(
        LinearGradient(
            colors: [.blue.opacity(0.1), .purple.opacity(0.1)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    )
}

