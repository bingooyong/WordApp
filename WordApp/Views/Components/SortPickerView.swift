//
//  SortPickerView.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-12-23.
//  玻璃态排序选择器组件，使用 Popover 避免布局抖动
//

import SwiftUI

/// 玻璃态排序选择器组件
/// 使用 Popover 替代 Menu，彻底解决布局抖动问题
public struct SortPickerView: View {
    /// 当前选中的排序选项（双向绑定）
    @Binding var selection: WordSortOption
    
    /// Popover 显示状态
    @State private var isPopoverPresented = false
    
    /// 悬停状态
    @State private var isHovering = false
    
    /// 选项悬停索引
    @State private var hoveredOptionIndex: Int? = nil
    
    /// 固定宽度（防止布局跳动）
    private let fixedWidth: CGFloat = 160
    
    /// 固定高度（防止布局跳动）
    private let fixedHeight: CGFloat = 32
    
    public init(selection: Binding<WordSortOption>) {
        self._selection = selection
    }
    
    public var body: some View {
        // 触发器按钮（固定尺寸，防止布局跳动）
        triggerButton
            .frame(width: fixedWidth, height: fixedHeight)
            .popover(isPresented: $isPopoverPresented, arrowEdge: .bottom) {
                sortMenuPopover
            }
    }
    
    /// 触发器按钮
    private var triggerButton: some View {
        Button(action: {
            isPopoverPresented.toggle()
        }) {
            HStack(spacing: Theme.Layout.Spacing.small) {
                // 排序图标
                Image(systemName: "arrow.up.and.down.text.horizontal")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Theme.Colors.textSecondary)
                
                // 当前排序名称
                Text(selection.description)
                    .font(.system(.caption, design: .rounded))
                    .foregroundColor(Theme.Colors.textPrimary)
                    .lineLimit(1)
                
                Spacer()
                
                // 下拉箭头
                Image(systemName: "chevron.down")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(Theme.Colors.textSecondary)
                    .rotationEffect(.degrees(isPopoverPresented ? 180 : 0))
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isPopoverPresented)
            }
            .padding(.horizontal, Theme.Layout.Padding.small)
            .padding(.vertical, Theme.Layout.Spacing.tiny)
        }
        .buttonStyle(.plain)
        .background(
            // 胶囊形状背景
            Capsule()
                .fill(Material.regularMaterial)
                .overlay(
                    Capsule()
                        .stroke(
                            isHovering ? Theme.Colors.primary.opacity(0.3) : Color.clear,
                            lineWidth: 0.5
                        )
                )
        )
        .shadow(
            color: isHovering ? .black.opacity(0.15) : .black.opacity(0.08),
            radius: isHovering ? 6 : 4,
            x: 0,
            y: isHovering ? 3 : 2
        )
        .scaleEffect(isHovering ? 1.02 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isHovering)
        .onHover { hovering in
            isHovering = hovering
        }
    }
    
    /// 排序菜单 Popover 内容
    private var sortMenuPopover: some View {
        VStack(spacing: 0) {
            ForEach(Array(WordSortOption.allCases.enumerated()), id: \.element) { index, option in
                sortMenuItem(option: option, index: index, isLast: index == WordSortOption.allCases.count - 1)
            }
        }
        .padding(Theme.Layout.Spacing.tiny)
        .background(
            RoundedRectangle(cornerRadius: Theme.Layout.CornerRadius.large)
                .fill(Material.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.Layout.CornerRadius.large)
                        .stroke(
                            Theme.Colors.border.opacity(0.2),
                            lineWidth: 0.5
                        )
                )
        )
        .frame(width: 180)
        .shadow(
            color: .black.opacity(0.2),
            radius: 16,
            x: 0,
            y: 6
        )
    }
    
    /// 排序菜单项
    private func sortMenuItem(option: WordSortOption, index: Int, isLast: Bool) -> some View {
        VStack(spacing: 0) {
            Button(action: {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    selection = option
                    isPopoverPresented = false
                }
            }) {
                HStack(spacing: Theme.Layout.Spacing.small) {
                    // 选项图标
                    Image(systemName: option.icon)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(Theme.Colors.textSecondary)
                        .frame(width: 20)
                    
                    // 选项文本
                    Text(option.description)
                        .font(.system(.caption, design: .rounded))
                        .foregroundColor(Theme.Colors.textPrimary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    // 选中标记（Checkmark）
                    if selection == option {
                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(Theme.Colors.primary)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .padding(.horizontal, Theme.Layout.Padding.medium)
                .padding(.vertical, Theme.Layout.Padding.small)
                .background(
                    RoundedRectangle(cornerRadius: Theme.Layout.CornerRadius.medium)
                        .fill(
                            hoveredOptionIndex == index
                            ? Theme.Colors.primary.opacity(0.15)
                            : Color.clear
                        )
                )
            }
            .buttonStyle(.plain)
            .onHover { hovering in
                withAnimation(.easeInOut(duration: 0.15)) {
                    hoveredOptionIndex = hovering ? index : nil
                }
            }
            
            // 分隔线（最后一项不显示）
            if !isLast {
                Divider()
                    .background(Theme.Colors.border.opacity(0.2))
                    .padding(.horizontal, Theme.Layout.Padding.small)
            }
        }
    }
}

/// 排序选择器预览
#Preview {
    struct PreviewWrapper: View {
        @State private var selectedSort = WordSortOption.frequency
        
        var body: some View {
            VStack(spacing: Theme.Layout.Spacing.large) {
                Text("排序选择器预览")
                    .font(Theme.Fonts.headline)
                    .foregroundColor(Theme.Colors.textPrimary)
                
                HStack {
                    Text("排序:")
                        .font(.system(.caption, design: .rounded))
                        .foregroundColor(Theme.Colors.textSecondary)
                    
                    SortPickerView(selection: $selectedSort)
                }
                
                Text("当前选择: \(selectedSort.description)")
                    .font(Theme.Fonts.body)
                    .foregroundColor(Theme.Colors.textPrimary)
            }
            .padding(Theme.Layout.Padding.large)
            .frame(width: 400, height: 300)
            .background(
                LinearGradient(
                    colors: [
                        Color.blue.opacity(0.1),
                        Color.purple.opacity(0.1)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        }
    }
    
    return PreviewWrapper()
}

