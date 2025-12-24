//
//  MenuGrid.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-12-23.
//  功能菜单网格组件，展示学习功能入口
//

import SwiftUI

/// 菜单项数据模型
public struct MenuItem {
    /// 标题
    let title: String
    /// 图标名称
    let icon: String
    /// 颜色
    let color: Color
    /// 点击操作
    let action: () -> Void
    
    public init(title: String, icon: String, color: Color, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.color = color
        self.action = action
    }
}

/// 菜单卡片组件
public struct MenuCard: View {
    /// 菜单项
    let item: MenuItem
    
    public var body: some View {
        Button(action: item.action) {
            GlassCardView(material: .regularMaterial, cornerRadius: 18, padding: 24) {
                VStack(spacing: 16) {
                    // 图标
                    Image(systemName: item.icon)
                        .font(.system(size: 36, weight: .medium))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [item.color, item.color.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .symbolRenderingMode(.hierarchical)
                        .frame(width: 64, height: 64)
                        .background(
                            Circle()
                                .fill(item.color.opacity(0.1))
                        )
                    
                    // 标题
                    Text(item.title)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .buttonStyle(.plain)
        .hoverEffect(scale: 1.05, shadowRadius: 12)
    }
}

/// 功能菜单网格组件
public struct MenuGrid: View {
    /// 菜单项列表
    let items: [MenuItem]
    
    /// 列数（响应式）
    let columns: [GridItem]
    
    /// 初始化
    /// - Parameters:
    ///   - items: 菜单项列表
    ///   - columns: 网格列配置（默认 3 列）
    public init(
        items: [MenuItem],
        columns: [GridItem] = Array(repeating: GridItem(.flexible(), spacing: 16), count: 3)
    ) {
        self.items = items
        self.columns = columns
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // 标题
            Text("我的学习")
                .font(.system(.title2, design: .rounded))
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            // 菜单网格
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                    MenuCard(item: item)
                }
            }
        }
    }
}

/// 菜单网格预览
#Preview {
    ScrollView {
        VStack(spacing: 24) {
            MenuGrid(
                items: [
                    MenuItem(
                        title: "我的记录",
                        icon: "clock.arrow.circlepath",
                        color: .blue,
                        action: { print("我的记录") }
                    ),
                    MenuItem(
                        title: "词书",
                        icon: "book.fill",
                        color: .indigo,
                        action: { print("词书") }
                    ),
                    MenuItem(
                        title: "学习日历",
                        icon: "calendar",
                        color: .green,
                        action: { print("学习日历") }
                    ),
                    MenuItem(
                        title: "学习设置",
                        icon: "gearshape.fill",
                        color: .orange,
                        action: { print("学习设置") }
                    ),
                    MenuItem(
                        title: "提醒学习",
                        icon: "bell.fill",
                        color: .red,
                        action: { print("提醒学习") }
                    )
                ]
            )
        }
        .padding()
        .frame(maxWidth: 800)
    }
    .frame(width: 900, height: 600)
    .background(
        LinearGradient(
            colors: [.blue.opacity(0.05), .purple.opacity(0.05)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    )
}

