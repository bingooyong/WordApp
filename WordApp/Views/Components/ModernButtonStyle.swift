//
//  ModernButtonStyle.swift
//  WordApp
//
//  Created by Agent_ProductDesigner on 2024-12-23.
//  现代化按钮样式，使用渐变背景和玻璃态效果
//

import SwiftUI

/// 现代化按钮样式
/// 使用渐变背景、玻璃态效果和流畅的交互动画
public struct ModernButtonStyle: ButtonStyle {
    /// 按钮颜色（默认蓝色）
    var color: Color = .blue
    
    /// 图标名称（可选）
    var icon: String? = nil
    
    /// 悬停状态
    @State private var isHovering = false
    
    public init(color: Color = .blue, icon: String? = nil) {
        self.color = color
        self.icon = icon
    }
    
    public func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 8) {
            if let icon = icon {
                Image(systemName: icon)
                    .fontWeight(.bold)
            }
            configuration.label
                .fontWeight(.semibold)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
        .background(
            ZStack {
                // 玻璃态/渐变背景
                LinearGradient(
                    colors: [color, color.opacity(0.8)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                
                // 高光层（让按钮看起来有质感）
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.white.opacity(0.3), lineWidth: 1)
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .foregroundColor(.white)
        .shadow(
            color: color.opacity(0.3),
            radius: isHovering ? 8 : 4,
            x: 0,
            y: isHovering ? 4 : 2
        )
        .scaleEffect(
            configuration.isPressed ? 0.96 : (isHovering ? 1.02 : 1.0)
        )
        .animation(.spring(response: 0.3), value: isHovering)
        .animation(.spring(response: 0.2), value: configuration.isPressed)
        .onHover { hover in
            isHovering = hover
        }
    }
}

/// 现代化按钮样式预览
#Preview {
    VStack(spacing: 20) {
        Button("开始导入") {}
            .buttonStyle(ModernButtonStyle(icon: "arrow.down.doc.fill"))
        
        Button("更新数据") {}
            .buttonStyle(ModernButtonStyle(color: .green, icon: "arrow.triangle.2.circlepath"))
        
        Button("取消操作") {}
            .buttonStyle(ModernButtonStyle(color: .red, icon: "xmark.circle.fill"))
        
        Button("无图标按钮") {}
            .buttonStyle(ModernButtonStyle(color: .indigo))
    }
    .padding()
    .frame(width: 400, height: 400)
    .background(
        LinearGradient(
            colors: [.blue.opacity(0.05), .purple.opacity(0.05)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    )
}

