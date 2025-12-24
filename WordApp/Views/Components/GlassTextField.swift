//
//  GlassTextField.swift
//  WordApp
//
//  Created by Agent_UI_Designer on 2024-12-23.
//  玻璃态文本输入框组件，替代标准 TextField，提供现代化的 Glassmorphism 设计
//

import SwiftUI

/// 玻璃态文本输入框组件
/// 使用 Glassmorphism 设计，提供现代化的文本输入体验
/// 支持可选的前置图标和清除按钮
public struct GlassTextField: View {
    /// 占位符文本
    let placeholder: String
    
    /// 文本内容（双向绑定）
    @Binding var text: String
    
    /// 可选的左侧图标（SF Symbol 名称）
    let icon: String?
    
    /// 是否处于聚焦状态
    @FocusState private var isFocused: Bool
    
    /// 是否悬停状态
    @State private var isHovering = false
    
    /// 初始化
    /// - Parameters:
    ///   - placeholder: 占位符文本
    ///   - text: 文本内容（双向绑定）
    ///   - icon: 可选的左侧图标（SF Symbol 名称），例如 "magnifyingglass"
    public init(_ placeholder: String, text: Binding<String>, icon: String? = nil) {
        self.placeholder = placeholder
        self._text = text
        self.icon = icon
    }
    
    public var body: some View {
        HStack(spacing: Theme.Layout.Spacing.small) {
            // 左侧图标（可选）
            if let icon = icon {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Theme.Colors.textSecondary)
                    .frame(width: 20)
            }
            
            // 文本输入框
            TextField(placeholder, text: $text)
                .textFieldStyle(.plain)
                .font(Theme.Fonts.body)
                .foregroundColor(Theme.Colors.textPrimary)
                .focused($isFocused)
            
            // 清除按钮（仅在文本不为空时显示）
            if !text.isEmpty {
                Button(action: {
                    withAnimation(.spring(response: 0.2, dampingFraction: 0.7)) {
                        text = ""
                    }
                    // 清除后保持聚焦状态
                    isFocused = true
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Theme.Colors.textSecondary)
                        .symbolRenderingMode(.hierarchical)
                }
                .buttonStyle(.plain)
                .transition(.scale.combined(with: .opacity))
            }
        }
        .padding(.horizontal, Theme.Layout.Padding.medium)
        .padding(.vertical, Theme.Layout.Padding.small)
        .background(
            ZStack {
                // 玻璃态背景：ultraThinMaterial + 低透明度黑色（创建凹陷效果）
                RoundedRectangle(cornerRadius: Theme.Layout.CornerRadius.large)
                    .fill(Material.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: Theme.Layout.CornerRadius.large)
                            .fill(Color.black.opacity(0.05))
                    )
                
                // 聚焦时的蓝色发光环
                RoundedRectangle(cornerRadius: Theme.Layout.CornerRadius.large)
                    .stroke(
                        isFocused ? Theme.Colors.primary.opacity(0.6) : Color.clear,
                        lineWidth: isFocused ? 2 : 0
                    )
                    .shadow(
                        color: isFocused ? Theme.Colors.primary.opacity(0.4) : .clear,
                        radius: isFocused ? 8 : 0
                    )
                
                // 默认边框（非常微妙）
                RoundedRectangle(cornerRadius: Theme.Layout.CornerRadius.large)
                    .stroke(
                        isFocused ? Color.clear : Theme.Colors.border.opacity(0.2),
                        lineWidth: isFocused ? 0 : 1
                    )
            }
        )
        .shadow(
            color: isFocused ? Theme.Colors.primary.opacity(0.1) : Theme.Colors.shadow,
            radius: isFocused ? 6 : 2,
            x: 0,
            y: isFocused ? 2 : 1
        )
        .scaleEffect(isHovering ? 1.01 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isFocused)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isHovering)
        .animation(.spring(response: 0.2, dampingFraction: 0.7), value: !text.isEmpty)
        .onHover { hovering in
            isHovering = hovering
        }
    }
}

/// 玻璃态文本输入框组件预览
#Preview {
    struct PreviewWrapper: View {
        @State private var searchText = ""
        @State private var profileName = ""
        @State private var profileEmail = ""
        
        var body: some View {
            VStack(spacing: Theme.Layout.Spacing.large) {
                // 搜索框示例
                VStack(alignment: .leading, spacing: Theme.Layout.Spacing.small) {
                    Text("单词搜索")
                        .font(Theme.Fonts.headline)
                        .foregroundColor(Theme.Colors.textPrimary)
                    
                    GlassTextField("Search words...", text: $searchText, icon: "magnifyingglass")
                }
                
                // 个人资料编辑示例
                VStack(alignment: .leading, spacing: Theme.Layout.Spacing.medium) {
                    Text("个人资料编辑")
                        .font(Theme.Fonts.headline)
                        .foregroundColor(Theme.Colors.textPrimary)
                    
                    GlassTextField("用户名", text: $profileName)
                    
                    GlassTextField("邮箱", text: $profileEmail, icon: "envelope")
                }
                
                // 无图标示例
                VStack(alignment: .leading, spacing: Theme.Layout.Spacing.small) {
                    Text("普通输入框")
                        .font(Theme.Fonts.headline)
                        .foregroundColor(Theme.Colors.textPrimary)
                    
                    GlassTextField("输入文本...", text: $searchText)
                }
                
                // 显示当前输入值
                VStack(alignment: .leading, spacing: Theme.Layout.Spacing.tiny) {
                    Text("当前输入：")
                        .font(Theme.Fonts.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                    
                    if !searchText.isEmpty {
                        Text("搜索: \(searchText)")
                            .font(Theme.Fonts.body)
                            .foregroundColor(Theme.Colors.textPrimary)
                    }
                    
                    if !profileName.isEmpty {
                        Text("用户名: \(profileName)")
                            .font(Theme.Fonts.body)
                            .foregroundColor(Theme.Colors.textPrimary)
                    }
                    
                    if !profileEmail.isEmpty {
                        Text("邮箱: \(profileEmail)")
                            .font(Theme.Fonts.body)
                            .foregroundColor(Theme.Colors.textPrimary)
                    }
                }
                .padding(Theme.Layout.Padding.medium)
                .background(
                    RoundedRectangle(cornerRadius: Theme.Layout.CornerRadius.medium)
                        .fill(Material.thinMaterial)
                )
            }
            .padding(Theme.Layout.Padding.large)
            .frame(width: 500, height: 600)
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

