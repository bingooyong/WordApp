//
//  GlassDropdown.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-12-23.
//  玻璃态下拉选择组件，替代原生 Picker，提供现代化的 Glassmorphism 设计
//

import SwiftUI

/// 触发器宽度偏好键（用于传递触发器宽度给下拉菜单）
private struct TriggerWidthKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

/// 玻璃态下拉选择组件
/// 使用 Glassmorphism 设计，提供现代化的下拉选择体验
/// - Generic `T`: 必须符合 `Hashable` 和 `CustomStringConvertible` 协议
public struct GlassDropdown<T: Hashable & CustomStringConvertible>: View {
    /// 选项列表
    let options: [T]
    
    /// 当前选中的值（双向绑定）
    @Binding var selection: T
    
    /// 是否展开下拉菜单
    @State private var isExpanded = false
    
    /// 触发器悬停状态
    @State private var isHoveringTrigger = false
    
    /// 选项行悬停索引
    @State private var hoveredOptionIndex: Int? = nil
    
    /// 触发器宽度（从 PreferenceKey 获取）
    @State private var triggerWidth: CGFloat = 0
    
    /// 初始化
    /// - Parameters:
    ///   - options: 选项列表
    ///   - selection: 当前选中的值（双向绑定）
    public init(options: [T], selection: Binding<T>) {
        self.options = options
        self._selection = selection
    }
    
    public var body: some View {
        ZStack(alignment: .topLeading) {
            // 触发器按钮
            triggerView
                .background(
                    GeometryReader { geometry in
                        Color.clear
                            .preference(key: TriggerWidthKey.self, value: geometry.size.width)
                    }
                )
                .onPreferenceChange(TriggerWidthKey.self) { width in
                    triggerWidth = width
                }
                .zIndex(1001) // 确保触发器在最上层，不会被背景层拦截点击
            
            // 下拉菜单（浮动层）
            if isExpanded {
                dropdownMenu
                    .transition(.asymmetric(
                        insertion: .scale(scale: 0.95, anchor: .top).combined(with: .opacity),
                        removal: .scale(scale: 0.95, anchor: .top).combined(with: .opacity)
                    ))
                    .zIndex(1002) // 确保菜单在最上层，不会被背景层拦截点击
            }
        }
        .background(
            // 点击外部区域关闭菜单的背景层（仅在菜单展开时激活）
            // 注意：这个背景层会拦截所有点击，但菜单和触发器使用更高的 zIndex，所以不会被拦截
            Group {
                if isExpanded {
                    Color.clear
                        .contentShape(Rectangle())
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .onTapGesture {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                isExpanded = false
                            }
                        }
                }
            }
        )
    }
    
    /// 触发器视图
    private var triggerView: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                isExpanded.toggle()
            }
        }) {
            HStack(spacing: Theme.Layout.Spacing.small) {
                // 当前选中文本
                Text(selection.description)
                    .font(Theme.Fonts.body)
                    .foregroundColor(Theme.Colors.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                // 下拉箭头图标
                Image(systemName: "chevron.down")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Theme.Colors.textSecondary)
                    .rotationEffect(.degrees(isExpanded ? 180 : 0))
                    .animation(.spring(response: 0.3), value: isExpanded)
            }
            .padding(.horizontal, Theme.Layout.Padding.medium)
            .padding(.vertical, Theme.Layout.Padding.small)
        }
        .buttonStyle(.plain)
        .background(
            // 使用 GlassCardView 的样式
            RoundedRectangle(cornerRadius: Theme.Layout.CornerRadius.medium)
                .fill(Material.regularMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.Layout.CornerRadius.medium)
                        .stroke(
                            isHoveringTrigger ? Theme.Colors.primary.opacity(0.3) : Color.clear,
                            lineWidth: 1
                        )
                )
        )
        .shadow(
            color: isHoveringTrigger ? .black.opacity(0.15) : .black.opacity(0.1),
            radius: isHoveringTrigger ? 8 : 5,
            x: 0,
            y: isHoveringTrigger ? 4 : 2
        )
        .scaleEffect(isHoveringTrigger ? 1.02 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isHoveringTrigger)
        .onHover { hovering in
            isHoveringTrigger = hovering
        }
    }
    
    /// 下拉菜单视图
    private var dropdownMenu: some View {
        VStack(spacing: 0) {
            ForEach(Array(options.enumerated()), id: \.element) { index, option in
                optionRow(option: option, index: index, isLast: index == options.count - 1)
            }
        }
        .background(
            RoundedRectangle(cornerRadius: Theme.Layout.CornerRadius.medium)
                .fill(Material.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.Layout.CornerRadius.medium)
                        .stroke(Theme.Colors.border.opacity(0.3), lineWidth: 1)
                )
        )
        .shadow(
            color: .black.opacity(0.2),
            radius: 12,
            x: 0,
            y: 4
        )
        .frame(width: triggerWidth > 0 ? triggerWidth : nil)
        .padding(.top, 4) // 菜单出现在触发器下方，间距 4px
        .fixedSize(horizontal: false, vertical: true)
    }
    
    /// 选项行视图
    private func optionRow(option: T, index: Int, isLast: Bool) -> some View {
        VStack(spacing: 0) {
            Button(action: {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    selection = option
                    isExpanded = false
                }
            }) {
                HStack(spacing: Theme.Layout.Spacing.medium) {
                    // 选项文本
                    Text(option.description)
                        .font(Theme.Fonts.body)
                        .foregroundColor(Theme.Colors.textPrimary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    // 选中标记（Checkmark）
                    if selection == option {
                        Image(systemName: "checkmark")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Theme.Colors.primary)
                    }
                }
                .padding(.horizontal, Theme.Layout.Padding.medium)
                .padding(.vertical, Theme.Layout.Padding.small)
                .background(
                    hoveredOptionIndex == index ? Color.blue.opacity(0.2) : Color.clear
                )
            }
            .buttonStyle(.plain)
            .onHover { hovering in
                hoveredOptionIndex = hovering ? index : nil
            }
            
            // 分隔线（最后一项不显示）
            if !isLast {
                Divider()
                    .background(Theme.Colors.border.opacity(0.3))
            }
        }
    }
}

/// 玻璃态下拉选择组件预览
#Preview {
    struct PreviewWrapper: View {
        @State private var selectedFruit = "苹果"
        @State private var selectedNumber = 1
        
        let fruits = ["苹果", "香蕉", "橙子", "葡萄", "草莓"]
        let numbers = [1, 2, 3, 4, 5]
        
        var body: some View {
            VStack(spacing: Theme.Layout.Spacing.large) {
                // 水果选择器
                VStack(alignment: .leading, spacing: Theme.Layout.Spacing.small) {
                    Text("选择水果")
                        .font(Theme.Fonts.headline)
                        .foregroundColor(Theme.Colors.textPrimary)
                    
                    GlassDropdown(options: fruits, selection: $selectedFruit)
                }
                
                // 数字选择器
                VStack(alignment: .leading, spacing: Theme.Layout.Spacing.small) {
                    Text("选择数字")
                        .font(Theme.Fonts.headline)
                        .foregroundColor(Theme.Colors.textPrimary)
                    
                    GlassDropdown(options: numbers, selection: $selectedNumber)
                }
                
                // 显示选中值
                VStack(alignment: .leading, spacing: Theme.Layout.Spacing.tiny) {
                    Text("当前选择：")
                        .font(Theme.Fonts.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                    
                    Text("水果: \(selectedFruit)")
                        .font(Theme.Fonts.body)
                        .foregroundColor(Theme.Colors.textPrimary)
                    
                    Text("数字: \(selectedNumber)")
                        .font(Theme.Fonts.body)
                        .foregroundColor(Theme.Colors.textPrimary)
                }
                .padding(Theme.Layout.Padding.medium)
                .background(
                    RoundedRectangle(cornerRadius: Theme.Layout.CornerRadius.medium)
                        .fill(Material.thinMaterial)
                )
            }
            .padding(Theme.Layout.Padding.large)
            .frame(width: 400, height: 500)
            .background(
                LinearGradient(
                    colors: [.blue.opacity(0.1), .purple.opacity(0.1)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        }
    }
    
    return PreviewWrapper()
}

