//
//  ProgressWidgetView.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-12-23.
//  进度 Widget 视图，显示连续学习天数和今日单词目标完成情况
//

import SwiftUI
import WidgetKit

/// 进度 Widget 数据模型
public struct ProgressWidgetData {
    /// 连续学习天数
    public let streak: Int
    
    /// 今日新词目标
    public let dailyNewWordGoal: Int
    
    /// 今日新词完成数
    public let todayNewWordCount: Int
    
    /// 今日复习目标
    public let dailyReviewGoal: Int
    
    /// 今日复习完成数
    public let todayReviewCount: Int
    
    /// 更新时间
    public let updatedAt: Date
    
    public init(
        streak: Int,
        dailyNewWordGoal: Int,
        todayNewWordCount: Int,
        dailyReviewGoal: Int,
        todayReviewCount: Int,
        updatedAt: Date = Date()
    ) {
        self.streak = streak
        self.dailyNewWordGoal = dailyNewWordGoal
        self.todayNewWordCount = todayNewWordCount
        self.dailyReviewGoal = dailyReviewGoal
        self.todayReviewCount = todayReviewCount
        self.updatedAt = updatedAt
    }
    
    /// 今日新词完成百分比
    public var newWordProgress: Double {
        guard dailyNewWordGoal > 0 else { return 0 }
        return min(Double(todayNewWordCount) / Double(dailyNewWordGoal), 1.0)
    }
    
    /// 今日复习完成百分比
    public var reviewProgress: Double {
        guard dailyReviewGoal > 0 else { return 0 }
        return min(Double(todayReviewCount) / Double(dailyReviewGoal), 1.0)
    }
}

/// 进度 Widget 视图（小尺寸）
public struct ProgressWidgetSmallView: View {
    let data: ProgressWidgetData
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 标题
            HStack {
                Image(systemName: "flame.fill")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Theme.Colors.primary)
                
                Text("学习进度")
                    .font(.system(.caption, design: .rounded))
                    .fontWeight(.semibold)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
            
            Spacer()
            
            // 连续天数
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("\(data.streak)")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(Theme.Colors.primary)
                    
                    Text("天")
                        .font(.system(.caption, design: .rounded))
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                
                Text("连续学习")
                    .font(.system(.caption2, design: .rounded))
                    .foregroundColor(Theme.Colors.textSecondary)
            }
            
            Spacer()
            
            // 今日目标完成情况
            VStack(alignment: .leading, spacing: 6) {
                // 新词进度
                progressBar(
                    label: "新词",
                    current: data.todayNewWordCount,
                    goal: data.dailyNewWordGoal,
                    progress: data.newWordProgress
                )
                
                // 复习进度
                progressBar(
                    label: "复习",
                    current: data.todayReviewCount,
                    goal: data.dailyReviewGoal,
                    progress: data.reviewProgress
                )
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .containerBackground(.ultraThinMaterial, for: .widget)
    }
    
    /// 进度条
    private func progressBar(label: String, current: Int, goal: Int, progress: Double) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(label)
                    .font(.system(.caption2, design: .rounded))
                    .foregroundColor(Theme.Colors.textSecondary)
                
                Spacer()
                
                Text("\(current)/\(goal)")
                    .font(.system(.caption2, design: .rounded))
                    .foregroundColor(Theme.Colors.textSecondary)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // 背景
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Theme.Colors.border.opacity(0.2))
                    
                    // 进度
                    RoundedRectangle(cornerRadius: 2)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Theme.Colors.primary,
                                    Theme.Colors.primary.opacity(0.7)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * progress)
                }
            }
            .frame(height: 4)
        }
    }
}

/// 进度 Widget 视图（中等尺寸）
public struct ProgressWidgetMediumView: View {
    let data: ProgressWidgetData
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // 标题
            HStack {
                Image(systemName: "flame.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Theme.Colors.primary, Theme.Colors.primary.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .symbolRenderingMode(.hierarchical)
                
                Text("学习进度")
                    .font(.system(.subheadline, design: .rounded))
                    .fontWeight(.semibold)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
            
            // 连续天数（大号显示）
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("\(data.streak)")
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundColor(Theme.Colors.primary)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("连续学习")
                        .font(.system(.caption, design: .rounded))
                        .foregroundColor(Theme.Colors.textSecondary)
                    
                    Text("天")
                        .font(.system(.caption2, design: .rounded))
                        .foregroundColor(Theme.Colors.textSecondary)
                }
            }
            
            Divider()
            
            // 今日目标完成情况
            VStack(alignment: .leading, spacing: 12) {
                // 新词进度
                progressBar(
                    label: "新词目标",
                    current: data.todayNewWordCount,
                    goal: data.dailyNewWordGoal,
                    progress: data.newWordProgress
                )
                
                // 复习进度
                progressBar(
                    label: "复习目标",
                    current: data.todayReviewCount,
                    goal: data.dailyReviewGoal,
                    progress: data.reviewProgress
                )
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .containerBackground(.ultraThinMaterial, for: .widget)
    }
    
    /// 进度条
    private func progressBar(label: String, current: Int, goal: Int, progress: Double) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label)
                    .font(.system(.caption, design: .rounded))
                    .fontWeight(.medium)
                    .foregroundColor(Theme.Colors.textPrimary)
                
                Spacer()
                
                Text("\(current) / \(goal)")
                    .font(.system(.caption, design: .rounded))
                    .foregroundColor(Theme.Colors.textSecondary)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // 背景
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Theme.Colors.border.opacity(0.2))
                    
                    // 进度
                    RoundedRectangle(cornerRadius: 4)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Theme.Colors.primary,
                                    Theme.Colors.primary.opacity(0.7)
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * progress)
                }
            }
            .frame(height: 6)
        }
    }
}

/// 进度 Widget 视图预览
#Preview("Small", as: .systemSmall) {
    ProgressWidget(kind: "ProgressWidget")
} timeline: {
    ProgressWidgetEntry(
        date: Date(),
        data: ProgressWidgetData(
            streak: 7,
            dailyNewWordGoal: 20,
            todayNewWordCount: 15,
            dailyReviewGoal: 30,
            todayReviewCount: 25
        )
    )
}

#Preview("Medium", as: .systemMedium) {
    ProgressWidget(kind: "ProgressWidget")
} timeline: {
    ProgressWidgetEntry(
        date: Date(),
        data: ProgressWidgetData(
            streak: 7,
            dailyNewWordGoal: 20,
            todayNewWordCount: 15,
            dailyReviewGoal: 30,
            todayReviewCount: 25
        )
    )
}

