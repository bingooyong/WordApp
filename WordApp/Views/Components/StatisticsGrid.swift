//
//  StatisticsGrid.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-12-23.
//  统计卡片网格组件，展示学习统计数据
//

import SwiftUI

/// 统计数据项
public struct StatisticItem {
    /// 标题
    let title: String
    /// 数值
    let value: Int
    /// 图标名称
    let icon: String
    /// 颜色
    let color: Color
    
    public init(title: String, value: Int, icon: String, color: Color) {
        self.title = title
        self.value = value
        self.icon = icon
        self.color = color
    }
}

/// 统计卡片组件
public struct StatisticCard: View {
    /// 统计数据项
    let item: StatisticItem
    
    public var body: some View {
        GlassCardView(material: .regularMaterial, cornerRadius: 18, padding: 20) {
            VStack(alignment: .leading, spacing: 12) {
                // 图标
                Image(systemName: item.icon)
                    .font(.system(size: 28, weight: .medium))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [item.color, item.color.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .symbolRenderingMode(.hierarchical)
                
                Spacer()
                
                // 数值
                Text("\(item.value)")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundColor(item.color)
                
                // 标题
                Text(item.title)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .hoverEffect(scale: 1.03, shadowRadius: 10)
    }
}

/// 统计卡片网格组件
public struct StatisticsGrid: View {
    /// 统计数据
    let statistics: LearningStatistics?
    
    /// 列数（响应式）
    let columns: [GridItem]
    
    /// 初始化
    /// - Parameters:
    ///   - statistics: 学习统计数据（可选）
    ///   - columns: 网格列配置（默认 2 列）
    public init(
        statistics: LearningStatistics?,
        columns: [GridItem] = Array(repeating: GridItem(.flexible(), spacing: 16), count: 2)
    ) {
        self.statistics = statistics
        self.columns = columns
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // 标题
            Text("我的数据")
                .font(.system(.title2, design: .rounded))
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            // 统计网格
            if let stats = statistics {
                LazyVGrid(columns: columns, spacing: 16) {
                    StatisticCard(
                        item: StatisticItem(
                            title: "见过(词)",
                            value: stats.wordsSeenCount,
                            icon: "eye.fill",
                            color: .blue
                        )
                    )
                    
                    StatisticCard(
                        item: StatisticItem(
                            title: "学过(词)",
                            value: stats.wordsLearnedCount,
                            icon: "book.fill",
                            color: .indigo
                        )
                    )
                    
                    StatisticCard(
                        item: StatisticItem(
                            title: "记住了(词)",
                            value: stats.wordsRememberedCount,
                            icon: "checkmark.circle.fill",
                            color: .green
                        )
                    )
                    
                    StatisticCard(
                        item: StatisticItem(
                            title: "坚持天数",
                            value: stats.consecutiveDays,
                            icon: "flame.fill",
                            color: .orange
                        )
                    )
                }
            } else {
                // 加载状态
                ProgressView("加载统计数据...")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
            }
        }
    }
}

/// 统计网格预览
#Preview {
    ScrollView {
        VStack(spacing: 24) {
            StatisticsGrid(
                statistics: LearningStatistics(
                    wordsSeenCount: 66,
                    wordsLearnedCount: 66,
                    wordsRememberedCount: 0,
                    consecutiveDays: 0
                )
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

