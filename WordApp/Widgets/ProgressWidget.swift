//
//  ProgressWidget.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-12-23.
//  进度 Widget 配置和 Timeline Provider
//

import SwiftUI
import WidgetKit

/// 进度 Widget Entry
public struct ProgressWidgetEntry: TimelineEntry {
    public let date: Date
    public let data: ProgressWidgetData?
    
    public init(date: Date = Date(), data: ProgressWidgetData? = nil) {
        self.date = date
        self.data = data
    }
}

/// 进度 Widget Timeline Provider
public struct ProgressWidgetProvider: TimelineProvider {
    public typealias Entry = ProgressWidgetEntry
    
    public init() {}
    
    public func placeholder(in context: Context) -> Entry {
        Entry(
            data: ProgressWidgetData(
                streak: 7,
                dailyNewWordGoal: 20,
                todayNewWordCount: 15,
                dailyReviewGoal: 30,
                todayReviewCount: 25
            )
        )
    }
    
    public func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) {
        let entry = loadProgressData()
        completion(entry)
    }
    
    public func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
        let currentEntry = loadProgressData()
        
        // 每 15 分钟更新一次（确保进度实时更新）
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: Date()) ?? Date()
        let timeline = Timeline(entries: [currentEntry], policy: .after(nextUpdate))
        
        completion(timeline)
    }
    
    /// 加载进度数据
    private func loadProgressData() -> Entry {
        // 从数据库加载数据
        // 注意：Widget Extension 需要与主 App 共享数据
        // 可以使用 App Group 或共享数据库文件
        
        // 临时实现：返回示例数据
        // 实际实现需要：
        // 1. 从 CheckInService 获取连续学习天数
        // 2. 从 LearningTaskService 获取今日目标和完成情况
        // 3. 从 DailyLearningRecordService 获取今日学习记录
        
        let data = ProgressWidgetData(
            streak: 7,
            dailyNewWordGoal: 20,
            todayNewWordCount: 15,
            dailyReviewGoal: 30,
            todayReviewCount: 25
        )
        
        return Entry(data: data)
    }
}

/// 进度 Widget 配置
public struct ProgressWidget: Widget {
    public let kind: String = "ProgressWidget"
    
    public init() {}
    
    public var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: ProgressWidgetProvider()) { entry in
            ProgressWidgetView(entry: entry)
        }
        .configurationDisplayName("学习进度")
        .description("显示连续学习天数和今日单词目标完成情况")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

/// 进度 Widget 视图（根据 family 选择）
struct ProgressWidgetView: View {
    let entry: ProgressWidgetEntry
    @Environment(\.widgetFamily) var family
    
    var body: some View {
        Group {
            if let data = entry.data {
                switch family {
                case .systemSmall:
                    ProgressWidgetSmallView(data: data)
                case .systemMedium:
                    ProgressWidgetMediumView(data: data)
                default:
                    ProgressWidgetSmallView(data: data)
                }
            } else {
                // 占位视图
                VStack {
                    Text("加载中...")
                        .font(Theme.Fonts.body)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .containerBackground(.ultraThinMaterial, for: .widget)
}

